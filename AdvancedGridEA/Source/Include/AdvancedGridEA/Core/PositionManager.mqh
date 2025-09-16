//+------------------------------------------------------------------+
//|                                        PositionManager.mqh     |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Position management system for grid trading and martingale      |
//+------------------------------------------------------------------+

#ifndef POSITION_MANAGER_MQH
#define POSITION_MANAGER_MQH

#include <Trade\Trade.mqh>
#include <Trade\PositionInfo.mqh>
#include "..\Enums\TradingEnums.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Position Information Structure                                   |
//+------------------------------------------------------------------+
struct SPositionInfo
{
    ulong                 ticket;
    ENUM_POSITION_TYPE   type;
    double                volume;
    double                openPrice;
    double                currentPrice;
    double                profit;
    datetime              openTime;
    int                   level;
    double                gridPrice;
};

//+------------------------------------------------------------------+
//| Grid Level Information                                           |
//+------------------------------------------------------------------+
struct SGridLevel
{
    int                   level;
    double                price;
    double                lotSize;
    bool                  hasPosition;
    ulong                 ticket;
    ENUM_POSITION_TYPE   type;
};

//+------------------------------------------------------------------+
//| Position Manager Class                                           |
//+------------------------------------------------------------------+
class CPositionManager
{
private:
    CLogger*              m_logger;
    CTrade*               m_trade;
    CPositionInfo         m_positionInfo;
    
    // Grid management
    SGridLevel            m_gridLevels[];
    int                   m_currentLevel;
    double                m_basePrice;
    double                m_gridSpacing;
    
    // Position tracking
    SPositionInfo         m_positions[];
    int                   m_totalPositions;
    double                m_totalVolume;
    double                m_averagePrice;
    double                m_totalProfit;
    
    // Martingale progression
    double                m_currentLotSize;
    int                   m_consecutiveLosses;
    
public:
                         CPositionManager(CLogger* logger, CTrade* trade);
                        ~CPositionManager();
    
    bool                  Initialize();
    bool                  UpdatePositions();
    
    // Grid management
    bool                  InitializeGrid(double basePrice, ENUM_POSITION_TYPE type);
    bool                  AddGridLevel(double price, double lotSize, ENUM_POSITION_TYPE type);
    bool                  CheckGridTriggers();
    double                CalculateGridSpacing();
    
    // Position operations
    bool                  OpenPosition(ENUM_POSITION_TYPE type, double lotSize, 
                                     double price = 0, double sl = 0, double tp = 0);
    bool                  ClosePosition(ulong ticket);
    bool                  CloseAllPositions(ENUM_POSITION_TYPE type = WRONG_VALUE);
    int                   ClosePositions(ENUM_ORDER_TYPE orderType);
    bool                  ModifyPosition(ulong ticket, double sl, double tp);
    
    // Lot size calculations
    double                CalculateNextLotSize();
    double                CalculateLotSizeForLevel(int level);
    double                GetBaseLotSize();
    
    // Information getters
    int                   GetTotalPositions() const { return m_totalPositions; }
    double                GetTotalVolume() const { return m_totalVolume; }
    double                GetAveragePrice() const { return m_averagePrice; }
    double                GetTotalProfit() const { return m_totalProfit; }
    int                   GetCurrentLevel() const { return m_currentLevel; }
    int                   GetCurrentLevel(ENUM_ORDER_TYPE orderType);
    
    // Risk assessment
    double                GetMaxExposure();
    double                GetDrawdownRisk();
    bool                  IsMaxLevelsReached();
    
private:
    void                  UpdateGridLevels();
    void                  CalculateAveragePrice();
    void                  SortPositionsByPrice();
    bool                  LoadExistingPositions();
    void                  ResetGrid();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CPositionManager::CPositionManager(CLogger* logger, CTrade* trade)
{
    m_logger = logger;
    m_trade = trade;
    
    m_currentLevel = 0;
    m_basePrice = 0.0;
    m_gridSpacing = 0.0;
    m_totalPositions = 0;
    m_totalVolume = 0.0;
    m_averagePrice = 0.0;
    m_totalProfit = 0.0;
    m_currentLotSize = 0.0;
    m_consecutiveLosses = 0;
    
    ArrayResize(m_gridLevels, MaxLevels);
    ArrayResize(m_positions, 100); // Initial capacity
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CPositionManager::~CPositionManager()
{
    // Cleanup arrays
    ArrayFree(m_gridLevels);
    ArrayFree(m_positions);
}

//+------------------------------------------------------------------+
//| Initialize Position Manager                                      |
//+------------------------------------------------------------------+
bool CPositionManager::Initialize()
{
    if(m_logger == NULL || m_trade == NULL)
    {
        Print("ERROR: Position Manager - Invalid logger or trade object");
        return false;
    }
    
    m_logger.Info("Initializing Position Manager...");
    
    // Load existing positions
    if(!LoadExistingPositions())
    {
        m_logger.Warning("Failed to load existing positions");
    }
    
    // Calculate grid spacing
    m_gridSpacing = CalculateGridSpacing();
    
    m_logger.Info(StringFormat("Position Manager initialized - Grid spacing: %.1f pips", 
                              m_gridSpacing));
    
    return true;
}

//+------------------------------------------------------------------+
//| Update Position Information                                      |
//+------------------------------------------------------------------+
bool CPositionManager::UpdatePositions()
{
    m_totalPositions = 0;
    m_totalVolume = 0.0;
    m_totalProfit = 0.0;
    
    // Reset position array
    ArrayResize(m_positions, 0);
    
    // Scan all positions with our magic number
    for(int i = PositionsTotal() - 1; i >= 0; i--)
    {
        if(!m_positionInfo.SelectByIndex(i))
            continue;
            
        if(m_positionInfo.Magic() != MagicNumber || 
           m_positionInfo.Symbol() != _Symbol)
            continue;
        
        // Add position to our tracking
        SPositionInfo pos;
        pos.ticket = m_positionInfo.Ticket();
        pos.type = m_positionInfo.PositionType();
        pos.volume = m_positionInfo.Volume();
        pos.openPrice = m_positionInfo.PriceOpen();
        pos.currentPrice = m_positionInfo.PriceCurrent();
        pos.profit = m_positionInfo.Profit();
        pos.openTime = m_positionInfo.Time();
        
        // Calculate grid level
        pos.level = (int)MathRound(MathAbs(pos.openPrice - m_basePrice) / m_gridSpacing);
        pos.gridPrice = m_basePrice + (pos.level * m_gridSpacing * 
                                      (pos.type == POSITION_TYPE_BUY ? -1 : 1));
        
        // Add to array
        ArrayResize(m_positions, m_totalPositions + 1);
        m_positions[m_totalPositions] = pos;
        
        m_totalPositions++;
        m_totalVolume += pos.volume;
        m_totalProfit += pos.profit;
    }
    
    // Update calculations
    CalculateAveragePrice();
    UpdateGridLevels();
    
    return true;
}

//+------------------------------------------------------------------+
//| Calculate Grid Spacing                                          |
//+------------------------------------------------------------------+
double CPositionManager::CalculateGridSpacing()
{
    double spacing = PSAmount;
    
    // Apply multiplier
    spacing *= PSMultiplier;
    
    // Convert to points
    double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
    int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
    
    if(digits == 3 || digits == 5)
        spacing *= 10; // Account for 5-digit brokers
    
    return spacing * point;
}

//+------------------------------------------------------------------+
//| Open New Position                                               |
//+------------------------------------------------------------------+
bool CPositionManager::OpenPosition(ENUM_POSITION_TYPE type, double lotSize, 
                                   double price, double sl, double tp)
{
    if(m_trade == NULL)
    {
        m_logger.Error("Trade object not initialized");
        return false;
    }
    
    // Validate lot size
    double minLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
    double maxLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
    double stepLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
    
    lotSize = MathMax(minLot, MathMin(maxLot, lotSize));
    lotSize = MathRound(lotSize / stepLot) * stepLot;
    
    // Execute trade
    bool result = false;
    if(type == POSITION_TYPE_BUY)
    {
        if(price == 0) price = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
        result = m_trade.Buy(lotSize, _Symbol, price, sl, tp);
    }
    else
    {
        if(price == 0) price = SymbolInfoDouble(_Symbol, SYMBOL_BID);
        result = m_trade.Sell(lotSize, _Symbol, price, sl, tp);
    }
    
    if(result)
    {
        m_logger.LogTrade(
            type == POSITION_TYPE_BUY ? "BUY" : "SELL",
            lotSize, price, sl, tp, m_trade.ResultRetcode()
        );
        
        // Update current level
        m_currentLevel++;
        
        // Update lot size for next position
        m_currentLotSize = CalculateNextLotSize();
    }
    else
    {
        m_logger.Error(StringFormat("Failed to open position: %d - %s", 
                                   m_trade.ResultRetcode(), m_trade.ResultComment()));
    }
    
    return result;
}

//+------------------------------------------------------------------+
//| Calculate Next Lot Size (Martingale)                           |
//+------------------------------------------------------------------+
double CPositionManager::CalculateNextLotSize()
{
    double baseLot = GetBaseLotSize();
    double nextLot = baseLot;
    
    // Apply martingale progression
    if(m_currentLevel > 0 && (m_currentLevel % LSMultiplierInterval) == 0)
    {
        nextLot = m_currentLotSize * LSMultiplier;
    }
    else
    {
        nextLot = m_currentLotSize;
    }
    
    // Ensure within limits
    nextLot = MathMin(nextLot, MaxLotSize);
    
    return nextLot;
}

//+------------------------------------------------------------------+
//| Get Base Lot Size                                              |
//+------------------------------------------------------------------+
double CPositionManager::GetBaseLotSize()
{
    double lotSize = LSAmount;
    
    switch(StartingLotSizeType)
    {
        case LOT_TYPE_FIXED:
            // Use fixed lot size
            break;
            
        case LOT_TYPE_RISK_BASED:
            // Calculate based on risk percentage
            double balance = AccountInfoDouble(ACCOUNT_BALANCE);
            double riskAmount = balance * (LSAmount / 100.0);
            double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
            double stopLoss = PSAmount * SymbolInfoDouble(_Symbol, SYMBOL_POINT);
            
            if(tickValue > 0 && stopLoss > 0)
            {
                lotSize = riskAmount / (stopLoss / SymbolInfoDouble(_Symbol, SYMBOL_POINT) * tickValue);
            }
            break;
            
        case LOT_TYPE_BALANCE_PERCENT:
            // Calculate as percentage of balance
            lotSize = AccountInfoDouble(ACCOUNT_BALANCE) * (LSAmount / 100.0) / 1000.0;
            break;
    }
    
    // Apply auto-scaling if enabled
    if(AutoScale && PerCashAmount > 0)
    {
        double currentBalance = AccountInfoDouble(ACCOUNT_BALANCE);
        double scaleFactor = currentBalance / PerCashAmount;
        lotSize *= scaleFactor;
    }
    
    // Apply randomization if enabled
    if(RandomizeLSAmount && MaxLSOffset > 0)
    {
        double randomFactor = 1.0 + (MathRand() % (MaxLSOffset * 2) - MaxLSOffset) / 100.0;
        lotSize *= randomFactor;
    }
    
    return lotSize;
}

#endif // POSITION_MANAGER_MQH//+------------------------------------------------------------------+
//| Load Existing Positions                                         |
//+------------------------------------------------------------------+
bool CPositionManager::LoadExistingPositions()
{
    m_logger.Info("Loading existing positions...");
    
    int positionsFound = 0;
    double totalVolume = 0.0;
    double weightedPriceSum = 0.0;
    
    // Scan all positions with our magic number
    for(int i = PositionsTotal() - 1; i >= 0; i--)
    {
        if(!m_positionInfo.SelectByIndex(i))
            continue;
            
        if(m_positionInfo.Magic() != MagicNumber || 
           m_positionInfo.Symbol() != _Symbol)
            continue;
        
        positionsFound++;
        double volume = m_positionInfo.Volume();
        double openPrice = m_positionInfo.PriceOpen();
        
        totalVolume += volume;
        weightedPriceSum += openPrice * volume;
        
        m_logger.Debug(StringFormat("Found position: Ticket=%d, Type=%s, Volume=%.2f, Price=%.5f",
                                   m_positionInfo.Ticket(),
                                   m_positionInfo.PositionType() == POSITION_TYPE_BUY ? "BUY" : "SELL",
                                   volume, openPrice));
    }
    
    if(positionsFound > 0)
    {
        m_averagePrice = weightedPriceSum / totalVolume;
        m_basePrice = m_averagePrice; // Use average as base for grid
        m_currentLevel = positionsFound;
        
        m_logger.Info(StringFormat("Loaded %d existing positions - Average price: %.5f, Current level: %d",
                                  positionsFound, m_averagePrice, m_currentLevel));
    }
    else
    {
        m_logger.Info("No existing positions found");
        ResetGrid();
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Reset Grid                                                       |
//+------------------------------------------------------------------+
void CPositionManager::ResetGrid()
{
    m_currentLevel = 0;
    m_basePrice = 0.0;
    m_averagePrice = 0.0;
    m_totalVolume = 0.0;
    m_totalProfit = 0.0;
    
    // Clear grid levels
    for(int i = 0; i < ArraySize(m_gridLevels); i++)
    {
        m_gridLevels[i].level = i;
        m_gridLevels[i].price = 0.0;
        m_gridLevels[i].lotSize = 0.0;
        m_gridLevels[i].hasPosition = false;
        m_gridLevels[i].ticket = 0;
        m_gridLevels[i].type = WRONG_VALUE;
    }
    
    m_logger.Debug("Grid reset completed");
}

//+------------------------------------------------------------------+
//| Initialize Grid                                                  |
//+------------------------------------------------------------------+
bool CPositionManager::InitializeGrid(double basePrice, ENUM_POSITION_TYPE type)
{
    if(basePrice <= 0)
    {
        m_logger.Error("Invalid base price for grid initialization");
        return false;
    }
    
    m_basePrice = basePrice;
    m_currentLevel = 0;
    
    // Calculate grid levels based on direction and spacing
    double currentPrice = basePrice;
    double spacing = m_gridSpacing;
    
    for(int i = 0; i < MaxLevels; i++)
    {
        m_gridLevels[i].level = i;
        m_gridLevels[i].hasPosition = false;
        m_gridLevels[i].ticket = 0;
        m_gridLevels[i].type = type;
        
        // Calculate lot size for this level
        m_gridLevels[i].lotSize = CalculateLotSizeForLevel(i);
        
        // Calculate price for this level based on PS Direction
        switch(PSDirection)
        {
            case PS_DIRECTION_UP:
                m_gridLevels[i].price = basePrice + (i * spacing);
                break;
                
            case PS_DIRECTION_DOWN:
                m_gridLevels[i].price = basePrice - (i * spacing);
                break;
                
            case PS_DIRECTION_BOTH:
                // Alternate up and down
                if(i == 0)
                    m_gridLevels[i].price = basePrice;
                else if(i % 2 == 1)
                    m_gridLevels[i].price = basePrice - ((i + 1) / 2 * spacing);
                else
                    m_gridLevels[i].price = basePrice + (i / 2 * spacing);
                break;
                
            case PS_DIRECTION_COUNTDOWN:
                // Start from furthest level and work back
                m_gridLevels[i].price = basePrice - ((MaxLevels - i) * spacing);
                break;
        }
        
        m_logger.Debug(StringFormat("Grid Level %d: Price=%.5f, LotSize=%.2f",
                                   i, m_gridLevels[i].price, m_gridLevels[i].lotSize));
    }
    
    m_logger.Info(StringFormat("Grid initialized - Base: %.5f, Spacing: %.1f pips, Levels: %d",
                              basePrice, spacing / SymbolInfoDouble(_Symbol, SYMBOL_POINT), MaxLevels));
    
    return true;
}

//+------------------------------------------------------------------+
//| Add Grid Level                                                   |
//+------------------------------------------------------------------+
bool CPositionManager::AddGridLevel(double price, double lotSize, ENUM_POSITION_TYPE type)
{
    if(m_currentLevel >= MaxLevels)
    {
        m_logger.Warning("Cannot add grid level - maximum levels reached");
        return false;
    }
    
    // Find the appropriate level for this price
    int targetLevel = -1;
    double minDistance = DBL_MAX;
    
    for(int i = 0; i < MaxLevels; i++)
    {
        if(!m_gridLevels[i].hasPosition)
        {
            double distance = MathAbs(m_gridLevels[i].price - price);
            if(distance < minDistance)
            {
                minDistance = distance;
                targetLevel = i;
            }
        }
    }
    
    if(targetLevel == -1)
    {
        m_logger.Error("No available grid level found");
        return false;
    }
    
    // Update grid level
    m_gridLevels[targetLevel].price = price;
    m_gridLevels[targetLevel].lotSize = lotSize;
    m_gridLevels[targetLevel].type = type;
    m_gridLevels[targetLevel].hasPosition = false; // Will be set when position is opened
    
    m_logger.Debug(StringFormat("Grid level %d added - Price: %.5f, Lot: %.2f",
                                targetLevel, price, lotSize));
    
    return true;
}

//+------------------------------------------------------------------+
//| Check Grid Triggers                                             |
//+------------------------------------------------------------------+
bool CPositionManager::CheckGridTriggers()
{
    if(m_basePrice == 0.0)
    {
        // Initialize grid if not set
        double currentPrice = (SymbolInfoDouble(_Symbol, SYMBOL_BID) + SymbolInfoDouble(_Symbol, SYMBOL_ASK)) / 2.0;
        
        ENUM_POSITION_TYPE gridType = POSITION_TYPE_BUY;
        if(AllowTradeDirection == TRADE_DIRECTION_SELL)
            gridType = POSITION_TYPE_SELL;
        
        InitializeGrid(currentPrice, gridType);
        return true;
    }
    
    double currentBid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
    double currentAsk = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
    
    // Check each grid level for triggers
    for(int i = 0; i < MaxLevels; i++)
    {
        if(m_gridLevels[i].hasPosition)
            continue; // Level already has position
        
        bool triggerHit = false;
        ENUM_POSITION_TYPE posType = m_gridLevels[i].type;
        
        // Check if price has hit this grid level
        if(posType == POSITION_TYPE_BUY)
        {
            triggerHit = (currentAsk <= m_gridLevels[i].price);
        }
        else if(posType == POSITION_TYPE_SELL)
        {
            triggerHit = (currentBid >= m_gridLevels[i].price);
        }
        
        if(triggerHit)
        {
            m_logger.Info(StringFormat("Grid trigger hit - Level %d, Price: %.5f, Type: %s",
                                      i, m_gridLevels[i].price,
                                      posType == POSITION_TYPE_BUY ? "BUY" : "SELL"));
            
            // Open position at this level
            if(OpenPosition(posType, m_gridLevels[i].lotSize, m_gridLevels[i].price))
            {
                m_gridLevels[i].hasPosition = true;
                // Ticket will be updated in UpdatePositions()
            }
        }
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Update Grid Levels                                              |
//+------------------------------------------------------------------+
void CPositionManager::UpdateGridLevels()
{
    // Reset all grid level position flags
    for(int i = 0; i < MaxLevels; i++)
    {
        m_gridLevels[i].hasPosition = false;
        m_gridLevels[i].ticket = 0;
    }
    
    // Match existing positions to grid levels
    for(int i = 0; i < m_totalPositions; i++)
    {
        double posPrice = m_positions[i].openPrice;
        int closestLevel = -1;
        double minDistance = DBL_MAX;
        
        // Find closest grid level
        for(int j = 0; j < MaxLevels; j++)
        {
            double distance = MathAbs(m_gridLevels[j].price - posPrice);
            if(distance < minDistance)
            {
                minDistance = distance;
                closestLevel = j;
            }
        }
        
        if(closestLevel != -1 && minDistance < m_gridSpacing * 0.5) // Within half spacing
        {
            m_gridLevels[closestLevel].hasPosition = true;
            m_gridLevels[closestLevel].ticket = m_positions[i].ticket;
            m_gridLevels[closestLevel].type = m_positions[i].type;
        }
    }
}

//+------------------------------------------------------------------+
//| Calculate Average Price                                          |
//+------------------------------------------------------------------+
void CPositionManager::CalculateAveragePrice()
{
    if(m_totalPositions == 0 || m_totalVolume == 0)
    {
        m_averagePrice = 0.0;
        return;
    }
    
    double weightedSum = 0.0;
    
    for(int i = 0; i < m_totalPositions; i++)
    {
        weightedSum += m_positions[i].openPrice * m_positions[i].volume;
    }
    
    m_averagePrice = weightedSum / m_totalVolume;
}

//+------------------------------------------------------------------+
//| Sort Positions by Price                                         |
//+------------------------------------------------------------------+
void CPositionManager::SortPositionsByPrice()
{
    if(m_totalPositions <= 1)
        return;
    
    // Simple bubble sort for positions array
    for(int i = 0; i < m_totalPositions - 1; i++)
    {
        for(int j = 0; j < m_totalPositions - i - 1; j++)
        {
            if(m_positions[j].openPrice > m_positions[j + 1].openPrice)
            {
                // Swap positions
                SPositionInfo temp = m_positions[j];
                m_positions[j] = m_positions[j + 1];
                m_positions[j + 1] = temp;
            }
        }
    }
}

//+------------------------------------------------------------------+
//| Calculate Lot Size for Level                                    |
//+------------------------------------------------------------------+
double CPositionManager::CalculateLotSizeForLevel(int level)
{
    double baseLot = GetBaseLotSize();
    double lotSize = baseLot;
    
    // Apply martingale progression
    int multiplierApplications = level / LSMultiplierInterval;
    
    for(int i = 0; i < multiplierApplications; i++)
    {
        lotSize *= LSMultiplier;
    }
    
    // Ensure within limits
    lotSize = MathMin(lotSize, MaxLotSize);
    
    // Ensure lot size step compliance
    double stepLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
    if(stepLot > 0)
    {
        lotSize = MathRound(lotSize / stepLot) * stepLot;
    }
    
    return lotSize;
}

//+------------------------------------------------------------------+
//| Get Maximum Exposure                                            |
//+------------------------------------------------------------------+
double CPositionManager::GetMaxExposure()
{
    double maxExposure = 0.0;
    
    // Calculate maximum possible exposure if all grid levels are filled
    for(int i = 0; i < MaxLevels; i++)
    {
        double levelLotSize = CalculateLotSizeForLevel(i);
        maxExposure += levelLotSize * 100000; // Convert to base currency
    }
    
    return maxExposure;
}

//+------------------------------------------------------------------+
//| Get Drawdown Risk                                               |
//+------------------------------------------------------------------+
double CPositionManager::GetDrawdownRisk()
{
    if(m_totalPositions == 0)
        return 0.0;
    
    double currentPrice = (SymbolInfoDouble(_Symbol, SYMBOL_BID) + SymbolInfoDouble(_Symbol, SYMBOL_ASK)) / 2.0;
    double worstCasePrice = 0.0;
    
    // Calculate worst-case scenario price movement
    if(m_positions[0].type == POSITION_TYPE_BUY)
    {
        // For buy positions, worst case is price going down
        worstCasePrice = m_averagePrice - (m_gridSpacing * MaxLevels);
    }
    else
    {
        // For sell positions, worst case is price going up
        worstCasePrice = m_averagePrice + (m_gridSpacing * MaxLevels);
    }
    
    // Calculate potential loss
    double potentialLoss = 0.0;
    for(int i = 0; i < m_totalPositions; i++)
    {
        double priceDiff = 0.0;
        if(m_positions[i].type == POSITION_TYPE_BUY)
        {
            priceDiff = worstCasePrice - m_positions[i].openPrice;
        }
        else
        {
            priceDiff = m_positions[i].openPrice - worstCasePrice;
        }
        
        double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
        double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
        
        if(tickSize > 0)
        {
            double ticks = priceDiff / tickSize;
            potentialLoss += ticks * tickValue * m_positions[i].volume;
        }
    }
    
    // Convert to percentage of account balance
    double balance = AccountInfoDouble(ACCOUNT_BALANCE);
    if(balance > 0)
    {
        return (MathAbs(potentialLoss) / balance) * 100.0;
    }
    
    return 0.0;
}

//+------------------------------------------------------------------+
//| Check if Max Levels Reached                                     |
//+------------------------------------------------------------------+
bool CPositionManager::IsMaxLevelsReached()
{
    return m_currentLevel >= MaxLevels;
}

#endif // POSITION_MANAGER_MQH//+------------------------------------------------------------------+
//| Close Position                                                   |
//+------------------------------------------------------------------+
bool CPositionManager::ClosePosition(ulong ticket)
{
    if(m_trade == NULL)
    {
        m_logger.Error("Trade object not initialized");
        return false;
    }
    
    // Select position by ticket
    if(!PositionSelectByTicket(ticket))
    {
        m_logger.Warning(StringFormat("Position not found: %d", ticket));
        return false;
    }
    
    // Verify it's our position
    if(PositionGetInteger(POSITION_MAGIC) != MagicNumber ||
       PositionGetString(POSITION_SYMBOL) != _Symbol)
    {
        m_logger.Warning(StringFormat("Position %d does not belong to this EA", ticket));
        return false;
    }
    
    // Close the position
    bool result = m_trade.PositionClose(ticket);
    
    if(result)
    {
        m_logger.LogTrade("CLOSE", PositionGetDouble(POSITION_VOLUME), 
                         PositionGetDouble(POSITION_PRICE_CURRENT), 0, 0, 
                         m_trade.ResultRetcode());
        
        // Update grid level
        for(int i = 0; i < MaxLevels; i++)
        {
            if(m_gridLevels[i].ticket == ticket)
            {
                m_gridLevels[i].hasPosition = false;
                m_gridLevels[i].ticket = 0;
                break;
            }
        }
        
        // Decrease current level if this was the latest position
        if(m_currentLevel > 0)
            m_currentLevel--;
    }
    else
    {
        m_logger.Error(StringFormat("Failed to close position %d: %d - %s", 
                                   ticket, m_trade.ResultRetcode(), m_trade.ResultComment()));
    }
    
    return result;
}

//+------------------------------------------------------------------+
//| Close All Positions                                             |
//+------------------------------------------------------------------+
bool CPositionManager::CloseAllPositions(ENUM_POSITION_TYPE type)
{
    bool allClosed = true;
    int closedCount = 0;
    
    // Collect tickets first to avoid modification during iteration
    ulong tickets[];
    int ticketCount = 0;
    
    for(int i = PositionsTotal() - 1; i >= 0; i--)
    {
        if(!m_positionInfo.SelectByIndex(i))
            continue;
            
        if(m_positionInfo.Magic() != MagicNumber || 
           m_positionInfo.Symbol() != _Symbol)
            continue;
        
        // Check type filter
        if(type != WRONG_VALUE && m_positionInfo.PositionType() != type)
            continue;
        
        ArrayResize(tickets, ticketCount + 1);
        tickets[ticketCount] = m_positionInfo.Ticket();
        ticketCount++;
    }
    
    // Close all collected positions
    for(int i = 0; i < ticketCount; i++)
    {
        if(ClosePosition(tickets[i]))
        {
            closedCount++;
        }
        else
        {
            allClosed = false;
        }
    }
    
    if(closedCount > 0)
    {
        m_logger.Info(StringFormat("Closed %d positions", closedCount));
        
        // Reset grid if all positions closed
        if(type == WRONG_VALUE) // All positions
        {
            ResetGrid();
        }
    }
    
    return allClosed;
}

//+------------------------------------------------------------------+
//| Modify Position                                                  |
//+------------------------------------------------------------------+
bool CPositionManager::ModifyPosition(ulong ticket, double sl, double tp)
{
    if(m_trade == NULL)
    {
        m_logger.Error("Trade object not initialized");
        return false;
    }
    
    // Select position by ticket
    if(!PositionSelectByTicket(ticket))
    {
        m_logger.Warning(StringFormat("Position not found for modification: %d", ticket));
        return false;
    }
    
    // Verify it's our position
    if(PositionGetInteger(POSITION_MAGIC) != MagicNumber ||
       PositionGetString(POSITION_SYMBOL) != _Symbol)
    {
        m_logger.Warning(StringFormat("Position %d does not belong to this EA", ticket));
        return false;
    }
    
    // Get current values
    double currentSL = PositionGetDouble(POSITION_SL);
    double currentTP = PositionGetDouble(POSITION_TP);
    
    // Check if modification is needed
    if(MathAbs(currentSL - sl) < SymbolInfoDouble(_Symbol, SYMBOL_POINT) &&
       MathAbs(currentTP - tp) < SymbolInfoDouble(_Symbol, SYMBOL_POINT))
    {
        return true; // No change needed
    }
    
    // Modify the position
    bool result = m_trade.PositionModify(ticket, sl, tp);
    
    if(result)
    {
        m_logger.Info(StringFormat("Position %d modified - SL: %.5f, TP: %.5f", ticket, sl, tp));
    }
    else
    {
        m_logger.Error(StringFormat("Failed to modify position %d: %d - %s", 
                                   ticket, m_trade.ResultRetcode(), m_trade.ResultComment()));
    }
    
    return result;
}

//+------------------------------------------------------------------+
//| Enhanced Calculate Next Lot Size with Martingale Logic         |
//+------------------------------------------------------------------+
double CPositionManager::CalculateNextLotSize()
{
    double baseLot = GetBaseLotSize();
    double nextLot = baseLot;
    
    // Determine current progression state
    int progressionLevel = m_currentLevel;
    
    // Apply martingale progression based on level and interval
    if(progressionLevel > 0)
    {
        int multiplierApplications = progressionLevel / LSMultiplierInterval;
        
        // Apply multiplier for each interval reached
        for(int i = 0; i < multiplierApplications; i++)
        {
            nextLot *= LSMultiplier;
        }
        
        m_logger.Debug(StringFormat("Martingale progression - Level: %d, Applications: %d, Lot: %.2f",
                                   progressionLevel, multiplierApplications, nextLot));
    }
    
    // Apply consecutive loss multiplier if tracking losses
    if(m_consecutiveLosses > 0)
    {
        double lossMultiplier = MathPow(LSMultiplier, m_consecutiveLosses);
        nextLot *= lossMultiplier;
        
        m_logger.Debug(StringFormat("Loss progression - Consecutive losses: %d, Multiplier: %.2f, Lot: %.2f",
                                   m_consecutiveLosses, lossMultiplier, nextLot));
    }
    
    // Ensure within limits
    nextLot = MathMin(nextLot, MaxLotSize);
    
    // Ensure lot size step compliance
    double minLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
    double maxLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
    double stepLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
    
    nextLot = MathMax(minLot, MathMin(maxLot, nextLot));
    
    if(stepLot > 0)
    {
        nextLot = MathRound(nextLot / stepLot) * stepLot;
    }
    
    m_currentLotSize = nextLot;
    
    return nextLot;
}

//+------------------------------------------------------------------+
//| Track Trading Results for Martingale                           |
//+------------------------------------------------------------------+
void CPositionManager::UpdateTradingResults()
{
    static double lastBalance = 0.0;
    double currentBalance = AccountInfoDouble(ACCOUNT_BALANCE);
    
    if(lastBalance == 0.0)
    {
        lastBalance = currentBalance;
        return;
    }
    
    // Check if balance changed (indicating closed trade)
    if(MathAbs(currentBalance - lastBalance) > 0.01)
    {
        if(currentBalance > lastBalance)
        {
            // Profit - reset consecutive losses
            m_consecutiveLosses = 0;
            m_logger.Debug("Profitable trade detected - consecutive losses reset");
        }
        else
        {
            // Loss - increment consecutive losses
            m_consecutiveLosses++;
            m_logger.Debug(StringFormat("Loss detected - consecutive losses: %d", m_consecutiveLosses));
        }
        
        lastBalance = currentBalance;
    }
}

//+------------------------------------------------------------------+
//| Calculate Position Risk for Level                              |
//+------------------------------------------------------------------+
double CPositionManager::CalculatePositionRisk(double lotSize, double stopLoss)
{
    if(stopLoss <= 0)
        return 0.0;
    
    double currentPrice = (SymbolInfoDouble(_Symbol, SYMBOL_BID) + SymbolInfoDouble(_Symbol, SYMBOL_ASK)) / 2.0;
    double priceDifference = MathAbs(currentPrice - stopLoss);
    
    // Calculate risk in account currency
    double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
    double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
    
    if(tickSize > 0)
    {
        double ticks = priceDifference / tickSize;
        double riskAmount = ticks * tickValue * lotSize;
        
        return riskAmount;
    }
    
    return 0.0;
}

//+------------------------------------------------------------------+
//| Get Progression Statistics                                      |
//+------------------------------------------------------------------+
string CPositionManager::GetProgressionStats()
{
    string stats = StringFormat("Progression Stats - Current Level: %d | Consecutive Losses: %d | Current Lot: %.2f | Total Volume: %.2f",
                               m_currentLevel, m_consecutiveLosses, m_currentLotSize, m_totalVolume);
    
    // Add grid occupancy
    int occupiedLevels = 0;
    for(int i = 0; i < MaxLevels; i++)
    {
        if(m_gridLevels[i].hasPosition)
            occupiedLevels++;
    }
    
    stats += StringFormat(" | Grid Occupancy: %d/%d", occupiedLevels, MaxLevels);
    
    return stats;
}

//+------------------------------------------------------------------+
//| Reset Martingale Progression                                   |
//+------------------------------------------------------------------+
void CPositionManager::ResetProgression()
{
    m_currentLevel = 0;
    m_consecutiveLosses = 0;
    m_currentLotSize = GetBaseLotSize();
    
    m_logger.Info("Martingale progression reset");
}

//+------------------------------------------------------------------+
//| Check if Progression Limit Reached                             |
//+------------------------------------------------------------------+
bool CPositionManager::IsProgressionLimitReached()
{
    // Check if we've reached maximum levels
    if(m_currentLevel >= MaxLevels)
    {
        m_logger.Warning("Maximum progression levels reached");
        return true;
    }
    
    // Check if next lot size would exceed maximum
    double nextLot = CalculateNextLotSize();
    if(nextLot >= MaxLotSize)
    {
        m_logger.Warning("Next lot size would exceed maximum allowed");
        return true;
    }
    
    // Check if total exposure would be too high
    double maxExposure = GetMaxExposure();
    double balance = AccountInfoDouble(ACCOUNT_BALANCE);
    double exposurePercent = (maxExposure / balance) * 100.0;
    
    if(exposurePercent > 50.0) // 50% of balance exposure limit
    {
        m_logger.Warning(StringFormat("Maximum exposure limit approaching: %.1f%%", exposurePercent));
        return true;
    }
    
    return false;
}

//+------------------------------------------------------------------+
//| Calculate Optimal Grid Spacing Based on Volatility            |
//+------------------------------------------------------------------+
double CPositionManager::CalculateOptimalSpacing()
{
    // Get ATR for volatility-based spacing
    int atrHandle = iATR(_Symbol, PERIOD_CURRENT, 14);
    if(atrHandle == INVALID_HANDLE)
    {
        m_logger.Warning("Failed to create ATR indicator, using fixed spacing");
        return CalculateGridSpacing();
    }
    
    double atrValues[];
    if(CopyBuffer(atrHandle, 0, 0, 1, atrValues) != 1)
    {
        IndicatorRelease(atrHandle);
        m_logger.Warning("Failed to get ATR values, using fixed spacing");
        return CalculateGridSpacing();
    }
    
    IndicatorRelease(atrHandle);
    
    // Use ATR as base for spacing
    double atr = atrValues[0];
    double baseSpacing = PSAmount * SymbolInfoDouble(_Symbol, SYMBOL_POINT);
    
    // Adjust spacing based on volatility
    double volatilityMultiplier = atr / (50 * SymbolInfoDouble(_Symbol, SYMBOL_POINT)); // Normalize to 50 pips
    volatilityMultiplier = MathMax(0.5, MathMin(2.0, volatilityMultiplier)); // Limit between 0.5x and 2x
    
    double optimalSpacing = baseSpacing * volatilityMultiplier * PSMultiplier;
    
    m_logger.Debug(StringFormat("Optimal spacing calculated - ATR: %.5f, Multiplier: %.2f, Spacing: %.1f pips",
                                atr, volatilityMultiplier, optimalSpacing / SymbolInfoDouble(_Symbol, SYMBOL_POINT)));
    
    return optimalSpacing;
}//+------------------------------------------------------------------+
//| Include correlation data structures                             |
//+------------------------------------------------------------------+
#include "..\Data\CorrelationData.mqh"

//+------------------------------------------------------------------+
//| Position Correlation Analysis Methods                           |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Calculate Position Correlation                                  |
//+------------------------------------------------------------------+
double CPositionManager::CalculatePositionCorrelation(ulong ticket1, ulong ticket2)
{
    // For grid trading, positions in the same direction have high correlation
    // Positions in opposite directions have negative correlation
    
    if(!PositionSelectByTicket(ticket1) || !PositionSelectByTicket(ticket2))
        return 0.0;
    
    ENUM_POSITION_TYPE type1 = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
    double price1 = PositionGetDouble(POSITION_PRICE_OPEN);
    
    if(!PositionSelectByTicket(ticket2))
        return 0.0;
    
    ENUM_POSITION_TYPE type2 = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
    double price2 = PositionGetDouble(POSITION_PRICE_OPEN);
    
    // Same direction positions
    if(type1 == type2)
    {
        // Closer prices have higher correlation
        double priceDiff = MathAbs(price1 - price2);
        double maxSpacing = m_gridSpacing * 5; // 5 levels max correlation distance
        
        if(priceDiff <= maxSpacing)
        {
            return 0.9 - (priceDiff / maxSpacing) * 0.4; // 0.9 to 0.5 correlation
        }
        else
        {
            return 0.3; // Base correlation for same direction
        }
    }
    else
    {
        // Opposite direction positions have negative correlation
        return -0.7;
    }
}

//+------------------------------------------------------------------+
//| Analyze Position Exposure                                       |
//+------------------------------------------------------------------+
SExposureAnalysis CPositionManager::AnalyzeExposure()
{
    SExposureAnalysis exposure;
    
    // Initialize structure
    exposure.totalLongExposure = 0.0;
    exposure.totalShortExposure = 0.0;
    exposure.netExposure = 0.0;
    exposure.grossExposure = 0.0;
    exposure.exposureRatio = 0.0;
    exposure.correlationRisk = 0.0;
    exposure.diversificationBenefit = 0.0;
    exposure.lastUpdate = TimeCurrent();
    
    // Calculate basic exposure metrics
    for(int i = 0; i < m_totalPositions; i++)
    {
        double positionValue = m_positions[i].volume * 100000; // Convert to base currency
        
        if(m_positions[i].type == POSITION_TYPE_BUY)
        {
            exposure.totalLongExposure += positionValue;
        }
        else
        {
            exposure.totalShortExposure += positionValue;
        }
    }
    
    // Calculate derived metrics
    exposure.netExposure = exposure.totalLongExposure - exposure.totalShortExposure;
    exposure.grossExposure = exposure.totalLongExposure + exposure.totalShortExposure;
    
    if(exposure.totalShortExposure > 0)
    {
        exposure.exposureRatio = exposure.totalLongExposure / exposure.totalShortExposure;
    }
    else if(exposure.totalLongExposure > 0)
    {
        exposure.exposureRatio = 999.0; // Effectively infinite
    }
    
    // Calculate correlation risk
    exposure.correlationRisk = CalculateCorrelationRisk();
    
    // Calculate diversification benefit
    exposure.diversificationBenefit = CalculateDiversificationBenefit();
    
    m_logger.Debug(StringFormat("Exposure Analysis - Long: %.2f, Short: %.2f, Net: %.2f, Gross: %.2f, Ratio: %.2f",
                                exposure.totalLongExposure, exposure.totalShortExposure, 
                                exposure.netExposure, exposure.grossExposure, exposure.exposureRatio));
    
    return exposure;
}

//+------------------------------------------------------------------+
//| Calculate Correlation Risk                                      |
//+------------------------------------------------------------------+
double CPositionManager::CalculateCorrelationRisk()
{
    if(m_totalPositions < 2)
        return 0.0;
    
    double totalCorrelationRisk = 0.0;
    int correlationPairs = 0;
    
    // Calculate pairwise correlations
    for(int i = 0; i < m_totalPositions; i++)
    {
        for(int j = i + 1; j < m_totalPositions; j++)
        {
            double correlation = CalculatePositionCorrelation(m_positions[i].ticket, m_positions[j].ticket);
            
            // Weight correlation by position sizes
            double weight1 = m_positions[i].volume / m_totalVolume;
            double weight2 = m_positions[j].volume / m_totalVolume;
            double weightedCorrelation = correlation * weight1 * weight2;
            
            totalCorrelationRisk += MathAbs(weightedCorrelation);
            correlationPairs++;
        }
    }
    
    if(correlationPairs > 0)
    {
        return totalCorrelationRisk / correlationPairs;
    }
    
    return 0.0;
}

//+------------------------------------------------------------------+
//| Calculate Diversification Benefit                              |
//+------------------------------------------------------------------+
double CPositionManager::CalculateDiversificationBenefit()
{
    if(m_totalPositions < 2)
        return 0.0;
    
    // Simple diversification benefit calculation
    // More positions with lower correlation = higher benefit
    
    double averageCorrelation = CalculateCorrelationRisk();
    double positionFactor = MathMin(m_totalPositions / 10.0, 1.0); // Max benefit at 10 positions
    
    // Benefit is inverse of correlation, scaled by position count
    double benefit = (1.0 - averageCorrelation) * positionFactor;
    
    return MathMax(0.0, MathMin(1.0, benefit));
}

//+------------------------------------------------------------------+
//| Create Position Risk Profiles                                  |
//+------------------------------------------------------------------+
void CPositionManager::CreateRiskProfiles(SPositionRiskProfile &profiles[])
{
    ArrayResize(profiles, m_totalPositions);
    
    for(int i = 0; i < m_totalPositions; i++)
    {
        profiles[i].ticket = m_positions[i].ticket;
        profiles[i].type = m_positions[i].type;
        profiles[i].volume = m_positions[i].volume;
        profiles[i].openPrice = m_positions[i].openPrice;
        profiles[i].currentPrice = m_positions[i].currentPrice;
        profiles[i].unrealizedPnL = m_positions[i].profit;
        profiles[i].gridLevel = m_positions[i].level;
        profiles[i].openTime = m_positions[i].openTime;
        
        // Calculate individual risk contribution
        profiles[i].riskContribution = CalculateIndividualRisk(m_positions[i]);
        
        // Calculate correlation adjustment
        profiles[i].correlationAdjustment = CalculateCorrelationAdjustment(m_positions[i].ticket);
        
        // Calculate adjusted risk
        profiles[i].adjustedRisk = profiles[i].riskContribution * (1.0 + profiles[i].correlationAdjustment);
    }
}

//+------------------------------------------------------------------+
//| Calculate Individual Position Risk                             |
//+------------------------------------------------------------------+
double CPositionManager::CalculateIndividualRisk(const SPositionInfo &position)
{
    // Calculate risk based on position size and distance from average
    double positionValue = position.volume * 100000;
    double priceDifference = MathAbs(position.openPrice - m_averagePrice);
    
    // Risk increases with position size and distance from average
    double sizeRisk = positionValue / (AccountInfoDouble(ACCOUNT_BALANCE) * 0.01); // 1% of balance as base
    double priceRisk = priceDifference / (m_gridSpacing * 5); // 5 grid levels as base
    
    return sizeRisk * (1.0 + priceRisk);
}

//+------------------------------------------------------------------+
//| Calculate Correlation Adjustment for Position                  |
//+------------------------------------------------------------------+
double CPositionManager::CalculateCorrelationAdjustment(ulong ticket)
{
    double totalAdjustment = 0.0;
    int correlationCount = 0;
    
    for(int i = 0; i < m_totalPositions; i++)
    {
        if(m_positions[i].ticket == ticket)
            continue;
        
        double correlation = CalculatePositionCorrelation(ticket, m_positions[i].ticket);
        double weight = m_positions[i].volume / m_totalVolume;
        
        totalAdjustment += correlation * weight;
        correlationCount++;
    }
    
    if(correlationCount > 0)
    {
        return totalAdjustment / correlationCount;
    }
    
    return 0.0;
}

//+------------------------------------------------------------------+
//| Get Exposure Summary                                            |
//+------------------------------------------------------------------+
string CPositionManager::GetExposureSummary()
{
    SExposureAnalysis exposure = AnalyzeExposure();
    
    string summary = StringFormat("EXPOSURE SUMMARY:\n");
    summary += StringFormat("Long Exposure: %.2f | Short Exposure: %.2f\n", 
                           exposure.totalLongExposure, exposure.totalShortExposure);
    summary += StringFormat("Net Exposure: %.2f | Gross Exposure: %.2f\n", 
                           exposure.netExposure, exposure.grossExposure);
    summary += StringFormat("Exposure Ratio: %.2f | Correlation Risk: %.3f\n", 
                           exposure.exposureRatio, exposure.correlationRisk);
    summary += StringFormat("Diversification Benefit: %.3f", exposure.diversificationBenefit);
    
    return summary;
}

//+------------------------------------------------------------------+
//| Check Exposure Limits                                          |
//+------------------------------------------------------------------+
bool CPositionManager::CheckExposureLimits()
{
    SExposureAnalysis exposure = AnalyzeExposure();
    double balance = AccountInfoDouble(ACCOUNT_BALANCE);
    
    // Check gross exposure limit (default 10% of balance)
    double maxGrossExposure = balance * 0.10;
    if(exposure.grossExposure > maxGrossExposure)
    {
        m_logger.Warning(StringFormat("Gross exposure limit exceeded: %.2f > %.2f", 
                                     exposure.grossExposure, maxGrossExposure));
        return false;
    }
    
    // Check net exposure limit (default 5% of balance)
    double maxNetExposure = balance * 0.05;
    if(MathAbs(exposure.netExposure) > maxNetExposure)
    {
        m_logger.Warning(StringFormat("Net exposure limit exceeded: %.2f > %.2f", 
                                     MathAbs(exposure.netExposure), maxNetExposure));
        return false;
    }
    
    // Check correlation risk limit
    if(exposure.correlationRisk > 0.8)
    {
        m_logger.Warning(StringFormat("High correlation risk detected: %.3f", exposure.correlationRisk));
        return false;
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Optimize Position Allocation                                   |
//+------------------------------------------------------------------+
bool CPositionManager::OptimizeAllocation()
{
    if(m_totalPositions < 2)
        return true;
    
    // Create risk profiles
    SPositionRiskProfile profiles[];
    CreateRiskProfiles(profiles);
    
    // Identify high-risk positions
    double avgRisk = 0.0;
    for(int i = 0; i < ArraySize(profiles); i++)
    {
        avgRisk += profiles[i].adjustedRisk;
    }
    avgRisk /= ArraySize(profiles);
    
    // Log positions with above-average risk
    for(int i = 0; i < ArraySize(profiles); i++)
    {
        if(profiles[i].adjustedRisk > avgRisk * 1.5)
        {
            m_logger.Warning(StringFormat("High-risk position detected: Ticket=%d, Risk=%.3f, Avg=%.3f",
                                         profiles[i].ticket, profiles[i].adjustedRisk, avgRisk));
        }
    }
    
    return true;
}//+------------------------------------------------------------------+
//| Advanced Grid Trigger System                                    |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Enhanced Check Grid Triggers with Advanced Logic               |
//+------------------------------------------------------------------+
bool CPositionManager::CheckGridTriggers()
{
    if(m_basePrice == 0.0)
    {
        // Initialize grid if not set
        double currentPrice = (SymbolInfoDouble(_Symbol, SYMBOL_BID) + SymbolInfoDouble(_Symbol, SYMBOL_ASK)) / 2.0;
        
        ENUM_POSITION_TYPE gridType = POSITION_TYPE_BUY;
        if(AllowTradeDirection == TRADE_DIRECTION_SELL)
            gridType = POSITION_TYPE_SELL;
        
        InitializeGrid(currentPrice, gridType);
        return true;
    }
    
    // Update grid spacing based on volatility if enabled
    if(true) // Could be a parameter
    {
        double newSpacing = CalculateOptimalSpacing();
        if(MathAbs(newSpacing - m_gridSpacing) > m_gridSpacing * 0.1) // 10% change threshold
        {
            m_gridSpacing = newSpacing;
            RecalculateGridLevels();
        }
    }
    
    double currentBid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
    double currentAsk = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
    double currentSpread = currentAsk - currentBid;
    
    // Check spread conditions
    if(!IsSpreadAcceptable(currentSpread))
    {
        m_logger.Debug("Grid triggers suspended due to high spread");
        return true;
    }
    
    // Check each grid level for triggers
    bool triggersFound = false;
    
    for(int i = 0; i < MaxLevels; i++)
    {
        if(m_gridLevels[i].hasPosition)
            continue; // Level already has position
        
        if(CheckIndividualGridTrigger(i, currentBid, currentAsk))
        {
            triggersFound = true;
        }
    }
    
    // Update grid state after processing triggers
    if(triggersFound)
    {
        UpdateGridState();
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Check Individual Grid Trigger                                  |
//+------------------------------------------------------------------+
bool CPositionManager::CheckIndividualGridTrigger(int level, double bid, double ask)
{
    if(level < 0 || level >= MaxLevels)
        return false;
    
    if(m_gridLevels[level].hasPosition)
        return false;
    
    bool triggerHit = false;
    ENUM_POSITION_TYPE posType = m_gridLevels[level].type;
    double triggerPrice = m_gridLevels[level].price;
    
    // Enhanced trigger detection with hysteresis
    double hysteresis = m_gridSpacing * 0.1; // 10% of spacing as hysteresis
    
    if(posType == POSITION_TYPE_BUY)
    {
        // Buy trigger: price drops to or below trigger level
        triggerHit = (ask <= triggerPrice + hysteresis);
    }
    else if(posType == POSITION_TYPE_SELL)
    {
        // Sell trigger: price rises to or above trigger level
        triggerHit = (bid >= triggerPrice - hysteresis);
    }
    
    if(triggerHit)
    {
        // Additional validation before triggering
        if(ValidateGridTrigger(level, posType))
        {
            return ExecuteGridTrigger(level, posType);
        }
    }
    
    return false;
}

//+------------------------------------------------------------------+
//| Validate Grid Trigger                                          |
//+------------------------------------------------------------------+
bool CPositionManager::ValidateGridTrigger(int level, ENUM_POSITION_TYPE posType)
{
    // Check if we're at maximum positions
    if(IsMaxLevelsReached())
    {
        m_logger.Debug(StringFormat("Grid trigger validation failed - max levels reached: %d", level));
        return false;
    }
    
    // Check lot size validity
    double lotSize = m_gridLevels[level].lotSize;
    if(lotSize <= 0 || lotSize > MaxLotSize)
    {
        m_logger.Warning(StringFormat("Grid trigger validation failed - invalid lot size: %.2f", lotSize));
        return false;
    }
    
    // Check exposure limits
    if(!CheckExposureLimits())
    {
        m_logger.Debug("Grid trigger validation failed - exposure limits exceeded");
        return false;
    }
    
    // Check margin requirements
    double requiredMargin = 0.0;
    double price = (posType == POSITION_TYPE_BUY) ? 
                   SymbolInfoDouble(_Symbol, SYMBOL_ASK) : 
                   SymbolInfoDouble(_Symbol, SYMBOL_BID);
    
    if(!OrderCalcMargin(posType == POSITION_TYPE_BUY ? ORDER_TYPE_BUY : ORDER_TYPE_SELL, 
                       _Symbol, lotSize, price, requiredMargin))
    {
        m_logger.Warning("Failed to calculate margin requirement for grid trigger");
        return false;
    }
    
    double freeMargin = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
    if(freeMargin < requiredMargin * 2.0) // Require 2x margin as buffer
    {
        m_logger.Warning(StringFormat("Insufficient margin for grid trigger - Required: %.2f, Available: %.2f",
                                     requiredMargin, freeMargin));
        return false;
    }
    
    // Check time-based restrictions
    if(!IsGridTriggerTimeAllowed())
    {
        m_logger.Debug("Grid trigger validation failed - time restrictions");
        return false;
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Execute Grid Trigger                                           |
//+------------------------------------------------------------------+
bool CPositionManager::ExecuteGridTrigger(int level, ENUM_POSITION_TYPE posType)
{
    double lotSize = m_gridLevels[level].lotSize;
    double triggerPrice = m_gridLevels[level].price;
    
    m_logger.Info(StringFormat("Executing grid trigger - Level: %d, Type: %s, Price: %.5f, Lot: %.2f",
                              level, posType == POSITION_TYPE_BUY ? "BUY" : "SELL", 
                              triggerPrice, lotSize));
    
    // Calculate stop loss and take profit for this level
    double stopLoss = CalculateGridStopLoss(level, posType);
    double takeProfit = CalculateGridTakeProfit(level, posType);
    
    // Execute the position
    bool result = OpenPosition(posType, lotSize, 0, stopLoss, takeProfit);
    
    if(result)
    {
        m_gridLevels[level].hasPosition = true;
        m_gridLevels[level].ticket = m_trade.ResultOrder(); // Get the order ticket
        
        // Update current level
        m_currentLevel = MathMax(m_currentLevel, level + 1);
        
        m_logger.Info(StringFormat("Grid trigger executed successfully - Level: %d, Ticket: %d",
                                  level, m_gridLevels[level].ticket));
        
        // Update trading results for martingale
        UpdateTradingResults();
        
        return true;
    }
    else
    {
        m_logger.Error(StringFormat("Grid trigger execution failed - Level: %d, Error: %d",
                                   level, m_trade.ResultRetcode()));
        return false;
    }
}

//+------------------------------------------------------------------+
//| Calculate Grid Stop Loss                                       |
//+------------------------------------------------------------------+
double CPositionManager::CalculateGridStopLoss(int level, ENUM_POSITION_TYPE posType)
{
    // For grid trading, stop loss is typically set at a significant distance
    // or not used at all to allow for recovery
    
    double stopLoss = 0.0; // No stop loss by default
    
    // Optional: Set stop loss at maximum grid distance
    if(false) // Could be a parameter
    {
        double maxDistance = m_gridSpacing * MaxLevels * 1.5;
        
        if(posType == POSITION_TYPE_BUY)
        {
            stopLoss = m_gridLevels[level].price - maxDistance;
        }
        else
        {
            stopLoss = m_gridLevels[level].price + maxDistance;
        }
        
        // Ensure stop loss is valid
        double minStopLevel = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * SymbolInfoDouble(_Symbol, SYMBOL_POINT);
        double currentPrice = (posType == POSITION_TYPE_BUY) ? 
                             SymbolInfoDouble(_Symbol, SYMBOL_ASK) : 
                             SymbolInfoDouble(_Symbol, SYMBOL_BID);
        
        if(posType == POSITION_TYPE_BUY)
        {
            stopLoss = MathMin(stopLoss, currentPrice - minStopLevel);
        }
        else
        {
            stopLoss = MathMax(stopLoss, currentPrice + minStopLevel);
        }
    }
    
    return stopLoss;
}

//+------------------------------------------------------------------+
//| Calculate Grid Take Profit                                     |
//+------------------------------------------------------------------+
double CPositionManager::CalculateGridTakeProfit(int level, ENUM_POSITION_TYPE posType)
{
    // Take profit can be set at next grid level or at a fixed distance
    double takeProfit = 0.0;
    
    // Option 1: Take profit at next grid level
    if(level > 0)
    {
        if(posType == POSITION_TYPE_BUY)
        {
            takeProfit = m_gridLevels[level - 1].price; // Previous level (higher price)
        }
        else
        {
            takeProfit = m_gridLevels[level - 1].price; // Previous level (lower price)
        }
    }
    else
    {
        // For first level, use fixed distance
        double tpDistance = m_gridSpacing * 1.5;
        
        if(posType == POSITION_TYPE_BUY)
        {
            takeProfit = m_gridLevels[level].price + tpDistance;
        }
        else
        {
            takeProfit = m_gridLevels[level].price - tpDistance;
        }
    }
    
    // Validate take profit level
    double minStopLevel = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * SymbolInfoDouble(_Symbol, SYMBOL_POINT);
    double currentPrice = (posType == POSITION_TYPE_BUY) ? 
                         SymbolInfoDouble(_Symbol, SYMBOL_ASK) : 
                         SymbolInfoDouble(_Symbol, SYMBOL_BID);
    
    if(posType == POSITION_TYPE_BUY)
    {
        takeProfit = MathMax(takeProfit, currentPrice + minStopLevel);
    }
    else
    {
        takeProfit = MathMin(takeProfit, currentPrice - minStopLevel);
    }
    
    return takeProfit;
}

//+------------------------------------------------------------------+
//| Check if Spread is Acceptable                                  |
//+------------------------------------------------------------------+
bool CPositionManager::IsSpreadAcceptable(double spread)
{
    double maxSpread = 50.0 * SymbolInfoDouble(_Symbol, SYMBOL_POINT); // 5 pips max
    return spread <= maxSpread;
}

//+------------------------------------------------------------------+
//| Check if Grid Trigger Time is Allowed                         |
//+------------------------------------------------------------------+
bool CPositionManager::IsGridTriggerTimeAllowed()
{
    // Check trading session restrictions
    datetime currentTime = TimeCurrent();
    MqlDateTime timeStruct;
    TimeToStruct(currentTime, timeStruct);
    
    // Avoid low liquidity hours (example: 22:00 - 02:00 GMT)
    if(timeStruct.hour >= 22 || timeStruct.hour <= 2)
    {
        return false;
    }
    
    // Check minimum time between triggers
    static datetime lastTriggerTime = 0;
    if(currentTime - lastTriggerTime < 60) // 1 minute minimum
    {
        return false;
    }
    
    lastTriggerTime = currentTime;
    return true;
}

//+------------------------------------------------------------------+
//| Recalculate Grid Levels                                        |
//+------------------------------------------------------------------+
void CPositionManager::RecalculateGridLevels()
{
    if(m_basePrice == 0.0)
        return;
    
    m_logger.Info("Recalculating grid levels with new spacing");
    
    // Store existing position information
    bool hasPositions[100]; // Assuming max 100 levels
    ulong tickets[100];
    
    for(int i = 0; i < MaxLevels && i < 100; i++)
    {
        hasPositions[i] = m_gridLevels[i].hasPosition;
        tickets[i] = m_gridLevels[i].ticket;
    }
    
    // Recalculate prices with new spacing
    for(int i = 0; i < MaxLevels; i++)
    {
        // Recalculate price for this level
        switch(PSDirection)
        {
            case PS_DIRECTION_UP:
                m_gridLevels[i].price = m_basePrice + (i * m_gridSpacing);
                break;
                
            case PS_DIRECTION_DOWN:
                m_gridLevels[i].price = m_basePrice - (i * m_gridSpacing);
                break;
                
            case PS_DIRECTION_BOTH:
                if(i == 0)
                    m_gridLevels[i].price = m_basePrice;
                else if(i % 2 == 1)
                    m_gridLevels[i].price = m_basePrice - ((i + 1) / 2 * m_gridSpacing);
                else
                    m_gridLevels[i].price = m_basePrice + (i / 2 * m_gridSpacing);
                break;
                
            case PS_DIRECTION_COUNTDOWN:
                m_gridLevels[i].price = m_basePrice - ((MaxLevels - i) * m_gridSpacing);
                break;
        }
        
        // Restore position information
        if(i < 100)
        {
            m_gridLevels[i].hasPosition = hasPositions[i];
            m_gridLevels[i].ticket = tickets[i];
        }
        
        // Recalculate lot size
        m_gridLevels[i].lotSize = CalculateLotSizeForLevel(i);
    }
}

//+------------------------------------------------------------------+
//| Update Grid State                                              |
//+------------------------------------------------------------------+
void CPositionManager::UpdateGridState()
{
    // Update position tracking
    UpdatePositions();
    
    // Update grid level assignments
    UpdateGridLevels();
    
    // Log current grid state
    LogGridState();
}

//+------------------------------------------------------------------+
//| Log Grid State                                                 |
//+------------------------------------------------------------------+
void CPositionManager::LogGridState()
{
    int occupiedLevels = 0;
    double totalGridVolume = 0.0;
    
    for(int i = 0; i < MaxLevels; i++)
    {
        if(m_gridLevels[i].hasPosition)
        {
            occupiedLevels++;
            totalGridVolume += m_gridLevels[i].lotSize;
        }
    }
    
    m_logger.Debug(StringFormat("Grid State - Occupied: %d/%d levels, Total Volume: %.2f, Spacing: %.1f pips",
                                occupiedLevels, MaxLevels, totalGridVolume, 
                                m_gridSpacing / SymbolInfoDouble(_Symbol, SYMBOL_POINT)));
}//+------------------------------------------------------------------+
//| Advanced Position Modification System                           |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Enhanced Position Modification with Validation                 |
//+------------------------------------------------------------------+
bool CPositionManager::ModifyPosition(ulong ticket, double sl, double tp)
{
    if(m_trade == NULL)
    {
        m_logger.Error("Trade object not initialized");
        return false;
    }
    
    // Select position by ticket
    if(!PositionSelectByTicket(ticket))
    {
        m_logger.Warning(StringFormat("Position not found for modification: %d", ticket));
        return false;
    }
    
    // Verify it's our position
    if(PositionGetInteger(POSITION_MAGIC) != MagicNumber ||
       PositionGetString(POSITION_SYMBOL) != _Symbol)
    {
        m_logger.Warning(StringFormat("Position %d does not belong to this EA", ticket));
        return false;
    }
    
    // Get current values
    double currentSL = PositionGetDouble(POSITION_SL);
    double currentTP = PositionGetDouble(POSITION_TP);
    double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
    double currentPrice = PositionGetDouble(POSITION_PRICE_CURRENT);
    ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
    
    // Validate new stop loss and take profit levels
    if(!ValidateModificationLevels(posType, openPrice, currentPrice, sl, tp))
    {
        return false;
    }
    
    // Check if modification is actually needed
    double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
    if(MathAbs(currentSL - sl) < point && MathAbs(currentTP - tp) < point)
    {
        return true; // No change needed
    }
    
    // Log the modification attempt
    m_logger.Debug(StringFormat("Modifying position %d - Current SL: %.5f->%.5f, TP: %.5f->%.5f",
                                ticket, currentSL, sl, currentTP, tp));
    
    // Attempt modification
    bool result = m_trade.PositionModify(ticket, sl, tp);
    
    if(result)
    {
        m_logger.Info(StringFormat("Position %d modified successfully - SL: %.5f, TP: %.5f", ticket, sl, tp));
        
        // Update grid level information if applicable
        UpdateGridLevelModification(ticket, sl, tp);
    }
    else
    {
        m_logger.Error(StringFormat("Failed to modify position %d: %d - %s", 
                                   ticket, m_trade.ResultRetcode(), m_trade.ResultComment()));
    }
    
    return result;
}

//+------------------------------------------------------------------+
//| Validate Modification Levels                                   |
//+------------------------------------------------------------------+
bool CPositionManager::ValidateModificationLevels(ENUM_POSITION_TYPE posType, double openPrice, 
                                                  double currentPrice, double sl, double tp)
{
    double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
    int stopsLevel = (int)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL);
    double minDistance = stopsLevel * point;
    
    // Validate stop loss
    if(sl > 0)
    {
        if(posType == POSITION_TYPE_BUY)
        {
            if(sl >= currentPrice - minDistance)
            {
                m_logger.Warning(StringFormat("Invalid SL for BUY: %.5f too close to current price %.5f", sl, currentPrice));
                return false;
            }
        }
        else // SELL
        {
            if(sl <= currentPrice + minDistance)
            {
                m_logger.Warning(StringFormat("Invalid SL for SELL: %.5f too close to current price %.5f", sl, currentPrice));
                return false;
            }
        }
    }
    
    // Validate take profit
    if(tp > 0)
    {
        if(posType == POSITION_TYPE_BUY)
        {
            if(tp <= currentPrice + minDistance)
            {
                m_logger.Warning(StringFormat("Invalid TP for BUY: %.5f too close to current price %.5f", tp, currentPrice));
                return false;
            }
        }
        else // SELL
        {
            if(tp >= currentPrice - minDistance)
            {
                m_logger.Warning(StringFormat("Invalid TP for SELL: %.5f too close to current price %.5f", tp, currentPrice));
                return false;
            }
        }
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Update Grid Level Modification                                 |
//+------------------------------------------------------------------+
void CPositionManager::UpdateGridLevelModification(ulong ticket, double sl, double tp)
{
    for(int i = 0; i < MaxLevels; i++)
    {
        if(m_gridLevels[i].ticket == ticket)
        {
            m_logger.Debug(StringFormat("Updated grid level %d modification - SL: %.5f, TP: %.5f", i, sl, tp));
            break;
        }
    }
}

//+------------------------------------------------------------------+
//| Implement Trailing Stop Logic                                  |
//+------------------------------------------------------------------+
bool CPositionManager::UpdateTrailingStops()
{
    bool anyUpdated = false;
    
    for(int i = 0; i < m_totalPositions; i++)
    {
        if(UpdatePositionTrailingStop(m_positions[i].ticket))
        {
            anyUpdated = true;
        }
    }
    
    return anyUpdated;
}

//+------------------------------------------------------------------+
//| Update Individual Position Trailing Stop                       |
//+------------------------------------------------------------------+
bool CPositionManager::UpdatePositionTrailingStop(ulong ticket)
{
    if(!PositionSelectByTicket(ticket))
        return false;
    
    ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
    double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
    double currentPrice = PositionGetDouble(POSITION_PRICE_CURRENT);
    double currentSL = PositionGetDouble(POSITION_SL);
    double currentTP = PositionGetDouble(POSITION_TP);
    double profit = PositionGetDouble(POSITION_PROFIT);
    
    // Only trail profitable positions
    if(profit <= 0)
        return false;
    
    // Calculate trailing stop distance (could be parameter)
    double trailDistance = m_gridSpacing * 0.5; // Half grid spacing
    double newSL = currentSL;
    
    if(posType == POSITION_TYPE_BUY)
    {
        double potentialSL = currentPrice - trailDistance;
        if(potentialSL > currentSL || currentSL == 0)
        {
            newSL = potentialSL;
        }
    }
    else // SELL
    {
        double potentialSL = currentPrice + trailDistance;
        if(potentialSL < currentSL || currentSL == 0)
        {
            newSL = potentialSL;
        }
    }
    
    // Update if there's a meaningful change
    if(MathAbs(newSL - currentSL) > SymbolInfoDouble(_Symbol, SYMBOL_POINT))
    {
        return ModifyPosition(ticket, newSL, currentTP);
    }
    
    return false;
}

//+------------------------------------------------------------------+
//| Implement Break-Even Logic                                     |
//+------------------------------------------------------------------+
bool CPositionManager::UpdateBreakEvenStops()
{
    bool anyUpdated = false;
    
    for(int i = 0; i < m_totalPositions; i++)
    {
        if(UpdatePositionBreakEven(m_positions[i].ticket))
        {
            anyUpdated = true;
        }
    }
    
    return anyUpdated;
}

//+------------------------------------------------------------------+
//| Update Individual Position Break-Even                          |
//+------------------------------------------------------------------+
bool CPositionManager::UpdatePositionBreakEven(ulong ticket)
{
    if(!PositionSelectByTicket(ticket))
        return false;
    
    ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
    double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
    double currentPrice = PositionGetDouble(POSITION_PRICE_CURRENT);
    double currentSL = PositionGetDouble(POSITION_SL);
    double currentTP = PositionGetDouble(POSITION_TP);
    
    // Check if position is profitable enough for break-even
    double breakEvenTrigger = m_gridSpacing * 0.3; // 30% of grid spacing profit needed
    bool shouldBreakEven = false;
    
    if(posType == POSITION_TYPE_BUY)
    {
        shouldBreakEven = (currentPrice >= openPrice + breakEvenTrigger);
    }
    else // SELL
    {
        shouldBreakEven = (currentPrice <= openPrice - breakEvenTrigger);
    }
    
    if(shouldBreakEven)
    {
        // Check if stop loss is not already at or better than break-even
        bool needsUpdate = false;
        
        if(posType == POSITION_TYPE_BUY)
        {
            needsUpdate = (currentSL < openPrice);
        }
        else // SELL
        {
            needsUpdate = (currentSL > openPrice || currentSL == 0);
        }
        
        if(needsUpdate)
        {
            m_logger.Info(StringFormat("Moving position %d to break-even", ticket));
            return ModifyPosition(ticket, openPrice, currentTP);
        }
    }
    
    return false;
}

//+------------------------------------------------------------------+
//| Implement Dynamic Take Profit Adjustment                       |
//+------------------------------------------------------------------+
bool CPositionManager::UpdateDynamicTakeProfits()
{
    bool anyUpdated = false;
    
    for(int i = 0; i < m_totalPositions; i++)
    {
        if(UpdatePositionDynamicTP(m_positions[i].ticket))
        {
            anyUpdated = true;
        }
    }
    
    return anyUpdated;
}

//+------------------------------------------------------------------+
//| Update Individual Position Dynamic Take Profit                 |
//+------------------------------------------------------------------+
bool CPositionManager::UpdatePositionDynamicTP(ulong ticket)
{
    if(!PositionSelectByTicket(ticket))
        return false;
    
    ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
    double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
    double currentPrice = PositionGetDouble(POSITION_PRICE_CURRENT);
    double currentSL = PositionGetDouble(POSITION_SL);
    double currentTP = PositionGetDouble(POSITION_TP);
    double profit = PositionGetDouble(POSITION_PROFIT);
    
    // Only adjust TP for significantly profitable positions
    if(profit <= 0)
        return false;
    
    // Calculate dynamic TP based on current market conditions
    double volatility = GetCurrentVolatility();
    double dynamicTPDistance = m_gridSpacing * (1.0 + volatility); // Adjust based on volatility
    
    double newTP = 0;
    
    if(posType == POSITION_TYPE_BUY)
    {
        newTP = currentPrice + dynamicTPDistance;
    }
    else // SELL
    {
        newTP = currentPrice - dynamicTPDistance;
    }
    
    // Only update if the new TP is significantly different and better
    if(MathAbs(newTP - currentTP) > m_gridSpacing * 0.1) // 10% of grid spacing threshold
    {
        if((posType == POSITION_TYPE_BUY && newTP > currentTP) ||
           (posType == POSITION_TYPE_SELL && newTP < currentTP) ||
           currentTP == 0)
        {
            return ModifyPosition(ticket, currentSL, newTP);
        }
    }
    
    return false;
}

//+------------------------------------------------------------------+
//| Get Current Market Volatility                                  |
//+------------------------------------------------------------------+
double CPositionManager::GetCurrentVolatility()
{
    // Simple volatility calculation using recent price range
    double high = iHigh(_Symbol, PERIOD_CURRENT, 1);
    double low = iLow(_Symbol, PERIOD_CURRENT, 1);
    double range = high - low;
    
    // Normalize to grid spacing
    double normalizedVolatility = range / m_gridSpacing;
    
    return MathMax(0.1, MathMin(2.0, normalizedVolatility)); // Limit between 0.1 and 2.0
}

//+------------------------------------------------------------------+
//| Comprehensive Position Management Update                       |
//+------------------------------------------------------------------+
bool CPositionManager::UpdatePositionManagement()
{
    bool anyUpdated = false;
    
    // Update trailing stops
    if(UpdateTrailingStops())
    {
        anyUpdated = true;
        m_logger.Debug("Trailing stops updated");
    }
    
    // Update break-even stops
    if(UpdateBreakEvenStops())
    {
        anyUpdated = true;
        m_logger.Debug("Break-even stops updated");
    }
    
    // Update dynamic take profits
    if(UpdateDynamicTakeProfits())
    {
        anyUpdated = true;
        m_logger.Debug("Dynamic take profits updated");
    }
    
    return anyUpdated;
}

//+------------------------------------------------------------------+
//| Get Position Modification Statistics                           |
//+------------------------------------------------------------------+
string CPositionManager::GetModificationStats()
{
    int positionsWithSL = 0;
    int positionsWithTP = 0;
    int profitablePositions = 0;
    
    for(int i = 0; i < m_totalPositions; i++)
    {
        if(PositionSelectByTicket(m_positions[i].ticket))
        {
            if(PositionGetDouble(POSITION_SL) > 0)
                positionsWithSL++;
            
            if(PositionGetDouble(POSITION_TP) > 0)
                positionsWithTP++;
            
            if(PositionGetDouble(POSITION_PROFIT) > 0)
                profitablePositions++;
        }
    }
    
    return StringFormat("Modification Stats - Positions: %d | With SL: %d | With TP: %d | Profitable: %d",
                       m_totalPositions, positionsWithSL, positionsWithTP, profitablePositions);
}

//+------------------------------------------------------------------+
//| Get Current Level for Specific Order Type                       |
//+------------------------------------------------------------------+
int CPositionManager::GetCurrentLevel(ENUM_ORDER_TYPE orderType)
{
    int maxLevel = 0;
    ENUM_POSITION_TYPE posType = (orderType == ORDER_TYPE_BUY) ? POSITION_TYPE_BUY : POSITION_TYPE_SELL;

    // Find the highest level for the specified position type
    for(int i = 0; i < PositionsTotal(); i++)
    {
        if(PositionGetTicket(i) > 0)
        {
            if(PositionGetInteger(POSITION_MAGIC) == m_magicNumber &&
               PositionGetString(POSITION_SYMBOL) == m_symbol &&
               PositionGetInteger(POSITION_TYPE) == posType)
            {
                // Calculate level based on price distance from first position
                double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
                double currentPrice = (posType == POSITION_TYPE_BUY) ?
                                    SymbolInfoDouble(m_symbol, SYMBOL_ASK) :
                                    SymbolInfoDouble(m_symbol, SYMBOL_BID);

                int level = (int)MathAbs(openPrice - currentPrice) / (m_gridSpacing * _Point);
                if(level > maxLevel)
                    maxLevel = level;
            }
        }
    }

    return maxLevel;
}

//+------------------------------------------------------------------+
//| Close Positions by Order Type                                   |
//+------------------------------------------------------------------+
int CPositionManager::ClosePositions(ENUM_ORDER_TYPE orderType)
{
    ENUM_POSITION_TYPE posType = (orderType == ORDER_TYPE_BUY) ? POSITION_TYPE_BUY : POSITION_TYPE_SELL;

    int closedCount = 0;
    ulong tickets[];

    // Collect tickets first
    for(int i = 0; i < PositionsTotal(); i++)
    {
        if(PositionGetTicket(i) > 0)
        {
            if(PositionGetInteger(POSITION_MAGIC) == m_magicNumber &&
               PositionGetString(POSITION_SYMBOL) == m_symbol &&
               PositionGetInteger(POSITION_TYPE) == posType)
            {
                ArrayResize(tickets, ArraySize(tickets) + 1);
                tickets[ArraySize(tickets) - 1] = PositionGetTicket(i);
            }
        }
    }

    // Close collected positions
    for(int i = 0; i < ArraySize(tickets); i++)
    {
        if(ClosePosition(tickets[i]))
        {
            closedCount++;
        }
    }

    if(closedCount > 0)
    {
        m_logger.Info(StringFormat("Closed %d %s positions", closedCount,
                                  posType == POSITION_TYPE_BUY ? "BUY" : "SELL"));
        UpdatePositions();
    }

    return closedCount;
}

#endif // POSITION_MANAGER_MQH
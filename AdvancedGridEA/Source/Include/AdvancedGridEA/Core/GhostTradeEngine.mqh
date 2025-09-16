//+------------------------------------------------------------------+
//|                                       GhostTradeEngine.mqh     |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Ghost trading simulation engine for virtual position tracking  |
//+------------------------------------------------------------------+

#ifndef GHOST_TRADE_ENGINE_MQH
#define GHOST_TRADE_ENGINE_MQH

#include "..\Data\GhostTradeData.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Ghost Trade Engine Class                                        |
//+------------------------------------------------------------------+
class CGhostTradeEngine
{
private:
    CLogger*              m_logger;
    SGhostTrade           m_ghostTrades[];
    SGhostTradeStats      m_stats;
    SGhostTradeConfig     m_config;
    ulong                 m_nextTicket;
    int                   m_activeTrades;
    
public:
                         CGhostTradeEngine(CLogger* logger);
                        ~CGhostTradeEngine();
    
    bool                  Initialize();
    void                  UpdateGhostTrades();
    
    // Trade execution
    ulong                 OpenGhostTrade(ENUM_POSITION_TYPE type, double volume, double price, 
                                        double sl = 0, double tp = 0, string comment = "");
    bool                  CloseGhostTrade(ulong ticket, double price = 0);
    bool                  ModifyGhostTrade(ulong ticket, double sl, double tp);
    
    // Trade management
    void                  CloseAllGhostTrades();
    void                  UpdateTradeProfit(SGhostTrade &trade);
    bool                  CheckStopLevels(SGhostTrade &trade);
    
    // Statistics and analysis
    void                  UpdateStatistics();
    SGhostTradeStats      GetStatistics() const { return m_stats; }
    SGhostTrade*          GetGhostTrade(ulong ticket);
    int                   GetActiveTradesCount() const { return m_activeTrades; }
    
    // Configuration
    void                  SetConfiguration(const SGhostTradeConfig &config);
    SGhostTradeConfig     GetConfiguration() const { return m_config; }
    
    // Reporting
    string                GetTradesSummary();
    string                GetPerformanceSummary();
    
private:
    void                  InitializeConfiguration();
    double                CalculateCommission(double volume);
    double                CalculateSwap(const SGhostTrade &trade);
    int                   FindTradeIndex(ulong ticket);
    void                  RemoveTrade(int index);
    void                  LogTradeAction(string action, const SGhostTrade &trade);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CGhostTradeEngine::CGhostTradeEngine(CLogger* logger)
{
    m_logger = logger;
    m_nextTicket = 1000000; // Start ghost tickets at 1,000,000
    m_activeTrades = 0;
    
    // Initialize arrays
    ArrayResize(m_ghostTrades, 0);
    
    // Initialize statistics
    m_stats.totalTrades = 0;
    m_stats.winningTrades = 0;
    m_stats.losingTrades = 0;
    m_stats.totalProfit = 0.0;
    m_stats.totalLoss = 0.0;
    m_stats.netProfit = 0.0;
    m_stats.winRate = 0.0;
    m_stats.profitFactor = 0.0;
    m_stats.averageWin = 0.0;
    m_stats.averageLoss = 0.0;
    m_stats.largestWin = 0.0;
    m_stats.largestLoss = 0.0;
    m_stats.maxDrawdown = 0.0;
    m_stats.maxRunup = 0.0;
    m_stats.lastUpdate = 0;
    
    InitializeConfiguration();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CGhostTradeEngine::~CGhostTradeEngine()
{
    ArrayFree(m_ghostTrades);
}

//+------------------------------------------------------------------+
//| Initialize Ghost Trade Engine                                   |
//+------------------------------------------------------------------+
bool CGhostTradeEngine::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Ghost Trade Engine - Invalid logger object");
        return false;
    }
    
    m_logger.Info("Initializing Ghost Trade Engine...");
    
    // Clear any existing trades
    ArrayResize(m_ghostTrades, 0);
    m_activeTrades = 0;
    
    // Reset statistics
    UpdateStatistics();
    
    m_logger.Info(StringFormat("Ghost Trade Engine initialized - Max trades: %d, Spread: %.1f pips", 
                              m_config.maxGhostTrades, m_config.simulatedSpread));
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CGhostTradeEngine::InitializeConfiguration()
{
    m_config.enableGhostTrading = UseGhostTrades;
    m_config.useRealSpread = true;
    m_config.useRealCommission = false;
    m_config.useRealSwap = false;
    m_config.simulatedSpread = 2.0; // 2 pips default
    m_config.simulatedCommission = 7.0; // $7 per lot
    m_config.simulatedSwap = -3.0; // -$3 per lot per day
    m_config.maxGhostTrades = GTLevels;
    m_config.logGhostTrades = true;
    m_config.compareWithReal = true;
}//+------------------------------------------------------------------+
//| Update Ghost Trades                                            |
//+------------------------------------------------------------------+
void CGhostTradeEngine::UpdateGhostTrades()
{
    if(!m_config.enableGhostTrading)
        return;
    
    double currentBid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
    double currentAsk = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
    
    for(int i = ArraySize(m_ghostTrades) - 1; i >= 0; i--)
    {
        if(m_ghostTrades[i].status != GHOST_TRADE_ACTIVE)
            continue;
        
        // Update current price
        m_ghostTrades[i].currentPrice = (m_ghostTrades[i].type == POSITION_TYPE_BUY) ? currentBid : currentAsk;
        
        // Update profit
        UpdateTradeProfit(m_ghostTrades[i]);
        
        // Check stop levels
        if(CheckStopLevels(m_ghostTrades[i]))
        {
            // Trade was closed by stop level
            m_activeTrades--;
            if(m_config.logGhostTrades)
            {
                LogTradeAction("CLOSED_BY_STOP", m_ghostTrades[i]);
            }
        }
    }
    
    // Update statistics
    UpdateStatistics();
}

//+------------------------------------------------------------------+
//| Open Ghost Trade                                               |
//+------------------------------------------------------------------+
ulong CGhostTradeEngine::OpenGhostTrade(ENUM_POSITION_TYPE type, double volume, double price, 
                                       double sl = 0, double tp = 0, string comment = "")
{
    if(!m_config.enableGhostTrading)
        return 0;
    
    if(m_activeTrades >= m_config.maxGhostTrades)
    {
        m_logger.Warning("Cannot open ghost trade - maximum trades reached");
        return 0;
    }
    
    // Create new ghost trade
    int newIndex = ArraySize(m_ghostTrades);
    ArrayResize(m_ghostTrades, newIndex + 1);
    
    SGhostTrade newTrade;
    newTrade.ghostTicket = m_nextTicket++;
    newTrade.type = type;
    newTrade.volume = volume;
    newTrade.openPrice = (price > 0) ? price : ((type == POSITION_TYPE_BUY) ? 
                        SymbolInfoDouble(_Symbol, SYMBOL_ASK) : SymbolInfoDouble(_Symbol, SYMBOL_BID));
    newTrade.closePrice = 0;
    newTrade.stopLoss = sl;
    newTrade.takeProfit = tp;
    newTrade.openTime = TimeCurrent();
    newTrade.closeTime = 0;
    newTrade.profit = 0;
    newTrade.commission = CalculateCommission(volume);
    newTrade.swap = 0;
    newTrade.status = GHOST_TRADE_ACTIVE;
    newTrade.comment = comment;
    newTrade.gridLevel = -1; // Will be set externally if needed
    newTrade.maxProfit = 0;
    newTrade.maxLoss = 0;
    newTrade.currentPrice = newTrade.openPrice;
    
    m_ghostTrades[newIndex] = newTrade;
    m_activeTrades++;
    
    if(m_config.logGhostTrades)
    {
        LogTradeAction("OPENED", newTrade);
    }
    
    m_logger.Debug(StringFormat("Ghost trade opened - Ticket: %d, Type: %s, Volume: %.2f, Price: %.5f",
                                newTrade.ghostTicket, type == POSITION_TYPE_BUY ? "BUY" : "SELL",
                                volume, newTrade.openPrice));
    
    return newTrade.ghostTicket;
}

//+------------------------------------------------------------------+
//| Close Ghost Trade                                              |
//+------------------------------------------------------------------+
bool CGhostTradeEngine::CloseGhostTrade(ulong ticket, double price = 0)
{
    int index = FindTradeIndex(ticket);
    if(index < 0)
    {
        m_logger.Warning(StringFormat("Ghost trade not found: %d", ticket));
        return false;
    }
    
    if(m_ghostTrades[index].status != GHOST_TRADE_ACTIVE)
    {
        m_logger.Warning(StringFormat("Ghost trade %d is not active", ticket));
        return false;
    }
    
    // Set close price
    if(price <= 0)
    {
        m_ghostTrades[index].closePrice = (m_ghostTrades[index].type == POSITION_TYPE_BUY) ? 
                                         SymbolInfoDouble(_Symbol, SYMBOL_BID) : 
                                         SymbolInfoDouble(_Symbol, SYMBOL_ASK);
    }
    else
    {
        m_ghostTrades[index].closePrice = price;
    }
    
    m_ghostTrades[index].closeTime = TimeCurrent();
    
    // Calculate final profit
    UpdateTradeProfit(m_ghostTrades[index]);
    
    // Add swap for holding period
    double holdingDays = (double)(m_ghostTrades[index].closeTime - m_ghostTrades[index].openTime) / 86400.0;
    m_ghostTrades[index].swap = CalculateSwap(m_ghostTrades[index]) * holdingDays;
    
    // Set final status
    m_ghostTrades[index].status = (m_ghostTrades[index].profit >= 0) ? 
                                 GHOST_TRADE_CLOSED_PROFIT : GHOST_TRADE_CLOSED_LOSS;
    
    m_activeTrades--;
    
    if(m_config.logGhostTrades)
    {
        LogTradeAction("CLOSED", m_ghostTrades[index]);
    }
    
    m_logger.Debug(StringFormat("Ghost trade closed - Ticket: %d, Profit: %.2f", 
                                ticket, m_ghostTrades[index].profit));
    
    return true;
}

//+------------------------------------------------------------------+
//| Modify Ghost Trade                                             |
//+------------------------------------------------------------------+
bool CGhostTradeEngine::ModifyGhostTrade(ulong ticket, double sl, double tp)
{
    int index = FindTradeIndex(ticket);
    if(index < 0)
        return false;
    
    if(m_ghostTrades[index].status != GHOST_TRADE_ACTIVE)
        return false;
    
    m_ghostTrades[index].stopLoss = sl;
    m_ghostTrades[index].takeProfit = tp;
    
    if(m_config.logGhostTrades)
    {
        m_logger.Debug(StringFormat("Ghost trade modified - Ticket: %d, SL: %.5f, TP: %.5f", 
                                   ticket, sl, tp));
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Close All Ghost Trades                                         |
//+------------------------------------------------------------------+
void CGhostTradeEngine::CloseAllGhostTrades()
{
    for(int i = ArraySize(m_ghostTrades) - 1; i >= 0; i--)
    {
        if(m_ghostTrades[i].status == GHOST_TRADE_ACTIVE)
        {
            CloseGhostTrade(m_ghostTrades[i].ghostTicket);
        }
    }
    
    m_logger.Info("All ghost trades closed");
}

//+------------------------------------------------------------------+
//| Update Trade Profit                                            |
//+------------------------------------------------------------------+
void CGhostTradeEngine::UpdateTradeProfit(SGhostTrade &trade)
{
    if(trade.status != GHOST_TRADE_ACTIVE)
        return;
    
    double priceDiff = 0;
    double currentPrice = trade.currentPrice;
    
    if(trade.type == POSITION_TYPE_BUY)
    {
        priceDiff = currentPrice - trade.openPrice;
    }
    else
    {
        priceDiff = trade.openPrice - currentPrice;
    }
    
    // Calculate profit in account currency
    double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
    double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
    
    if(tickSize > 0)
    {
        double ticks = priceDiff / tickSize;
        trade.profit = ticks * tickValue * trade.volume - trade.commission;
    }
    
    // Update max profit/loss
    if(trade.profit > trade.maxProfit)
        trade.maxProfit = trade.profit;
    
    if(trade.profit < trade.maxLoss)
        trade.maxLoss = trade.profit;
}

//+------------------------------------------------------------------+
//| Check Stop Levels                                              |
//+------------------------------------------------------------------+
bool CGhostTradeEngine::CheckStopLevels(SGhostTrade &trade)
{
    if(trade.status != GHOST_TRADE_ACTIVE)
        return false;
    
    double currentPrice = trade.currentPrice;
    bool shouldClose = false;
    
    // Check stop loss
    if(trade.stopLoss > 0)
    {
        if((trade.type == POSITION_TYPE_BUY && currentPrice <= trade.stopLoss) ||
           (trade.type == POSITION_TYPE_SELL && currentPrice >= trade.stopLoss))
        {
            trade.closePrice = trade.stopLoss;
            shouldClose = true;
        }
    }
    
    // Check take profit
    if(trade.takeProfit > 0 && !shouldClose)
    {
        if((trade.type == POSITION_TYPE_BUY && currentPrice >= trade.takeProfit) ||
           (trade.type == POSITION_TYPE_SELL && currentPrice <= trade.takeProfit))
        {
            trade.closePrice = trade.takeProfit;
            shouldClose = true;
        }
    }
    
    if(shouldClose)
    {
        trade.closeTime = TimeCurrent();
        UpdateTradeProfit(trade);
        
        // Add swap
        double holdingDays = (double)(trade.closeTime - trade.openTime) / 86400.0;
        trade.swap = CalculateSwap(trade) * holdingDays;
        
        trade.status = (trade.profit >= 0) ? GHOST_TRADE_CLOSED_PROFIT : GHOST_TRADE_CLOSED_LOSS;
        
        return true;
    }
    
    return false;
}//+------------------------------------------------------------------+
//| Update Statistics                                              |
//+------------------------------------------------------------------+
void CGhostTradeEngine::UpdateStatistics()
{
    m_stats.totalTrades = 0;
    m_stats.winningTrades = 0;
    m_stats.losingTrades = 0;
    m_stats.totalProfit = 0.0;
    m_stats.totalLoss = 0.0;
    m_stats.largestWin = 0.0;
    m_stats.largestLoss = 0.0;
    
    for(int i = 0; i < ArraySize(m_ghostTrades); i++)
    {
        if(m_ghostTrades[i].status == GHOST_TRADE_CLOSED_PROFIT || 
           m_ghostTrades[i].status == GHOST_TRADE_CLOSED_LOSS)
        {
            m_stats.totalTrades++;
            
            double finalProfit = m_ghostTrades[i].profit + m_ghostTrades[i].swap;
            
            if(finalProfit >= 0)
            {
                m_stats.winningTrades++;
                m_stats.totalProfit += finalProfit;
                if(finalProfit > m_stats.largestWin)
                    m_stats.largestWin = finalProfit;
            }
            else
            {
                m_stats.losingTrades++;
                m_stats.totalLoss += MathAbs(finalProfit);
                if(MathAbs(finalProfit) > m_stats.largestLoss)
                    m_stats.largestLoss = MathAbs(finalProfit);
            }
        }
    }
    
    // Calculate derived statistics
    m_stats.netProfit = m_stats.totalProfit - m_stats.totalLoss;
    
    if(m_stats.totalTrades > 0)
    {
        m_stats.winRate = (double)m_stats.winningTrades / m_stats.totalTrades * 100.0;
    }
    
    if(m_stats.totalLoss > 0)
    {
        m_stats.profitFactor = m_stats.totalProfit / m_stats.totalLoss;
    }
    
    if(m_stats.winningTrades > 0)
    {
        m_stats.averageWin = m_stats.totalProfit / m_stats.winningTrades;
    }
    
    if(m_stats.losingTrades > 0)
    {
        m_stats.averageLoss = m_stats.totalLoss / m_stats.losingTrades;
    }
    
    m_stats.lastUpdate = TimeCurrent();
}

//+------------------------------------------------------------------+
//| Get Ghost Trade by Ticket                                      |
//+------------------------------------------------------------------+
SGhostTrade* CGhostTradeEngine::GetGhostTrade(ulong ticket)
{
    int index = FindTradeIndex(ticket);
    if(index >= 0)
        return GetPointer(m_ghostTrades[index]);
    
    return NULL;
}

//+------------------------------------------------------------------+
//| Set Configuration                                              |
//+------------------------------------------------------------------+
void CGhostTradeEngine::SetConfiguration(const SGhostTradeConfig &config)
{
    m_config = config;
    m_logger.Info("Ghost trade configuration updated");
}

//+------------------------------------------------------------------+
//| Get Trades Summary                                             |
//+------------------------------------------------------------------+
string CGhostTradeEngine::GetTradesSummary()
{
    string summary = StringFormat("GHOST TRADES SUMMARY:\n");
    summary += StringFormat("Active Trades: %d/%d\n", m_activeTrades, m_config.maxGhostTrades);
    summary += StringFormat("Total Trades: %d\n", m_stats.totalTrades);
    summary += StringFormat("Winning: %d | Losing: %d\n", m_stats.winningTrades, m_stats.losingTrades);
    summary += StringFormat("Win Rate: %.1f%%\n", m_stats.winRate);
    summary += StringFormat("Net Profit: %.2f\n", m_stats.netProfit);
    
    return summary;
}

//+------------------------------------------------------------------+
//| Get Performance Summary                                        |
//+------------------------------------------------------------------+
string CGhostTradeEngine::GetPerformanceSummary()
{
    string summary = StringFormat("GHOST PERFORMANCE:\n");
    summary += StringFormat("Profit Factor: %.2f\n", m_stats.profitFactor);
    summary += StringFormat("Average Win: %.2f | Average Loss: %.2f\n", m_stats.averageWin, m_stats.averageLoss);
    summary += StringFormat("Largest Win: %.2f | Largest Loss: %.2f\n", m_stats.largestWin, m_stats.largestLoss);
    summary += StringFormat("Total Profit: %.2f | Total Loss: %.2f\n", m_stats.totalProfit, m_stats.totalLoss);
    
    return summary;
}

//+------------------------------------------------------------------+
//| Calculate Commission                                           |
//+------------------------------------------------------------------+
double CGhostTradeEngine::CalculateCommission(double volume)
{
    if(m_config.useRealCommission)
    {
        // Would need to get real commission from account
        return 0.0; // Placeholder
    }
    
    return m_config.simulatedCommission * volume;
}

//+------------------------------------------------------------------+
//| Calculate Swap                                                 |
//+------------------------------------------------------------------+
double CGhostTradeEngine::CalculateSwap(const SGhostTrade &trade)
{
    if(m_config.useRealSwap)
    {
        // Would need to get real swap from symbol
        return 0.0; // Placeholder
    }
    
    return m_config.simulatedSwap * trade.volume;
}

//+------------------------------------------------------------------+
//| Find Trade Index                                               |
//+------------------------------------------------------------------+
int CGhostTradeEngine::FindTradeIndex(ulong ticket)
{
    for(int i = 0; i < ArraySize(m_ghostTrades); i++)
    {
        if(m_ghostTrades[i].ghostTicket == ticket)
            return i;
    }
    
    return -1;
}

//+------------------------------------------------------------------+
//| Remove Trade                                                   |
//+------------------------------------------------------------------+
void CGhostTradeEngine::RemoveTrade(int index)
{
    if(index < 0 || index >= ArraySize(m_ghostTrades))
        return;
    
    // Shift array elements
    for(int i = index; i < ArraySize(m_ghostTrades) - 1; i++)
    {
        m_ghostTrades[i] = m_ghostTrades[i + 1];
    }
    
    ArrayResize(m_ghostTrades, ArraySize(m_ghostTrades) - 1);
}

//+------------------------------------------------------------------+
//| Log Trade Action                                               |
//+------------------------------------------------------------------+
void CGhostTradeEngine::LogTradeAction(string action, const SGhostTrade &trade)
{
    if(m_logger == NULL)
        return;
    
    string logMessage = StringFormat("GHOST %s - Ticket: %d, Type: %s, Volume: %.2f, Price: %.5f, Profit: %.2f",
                                   action, trade.ghostTicket,
                                   trade.type == POSITION_TYPE_BUY ? "BUY" : "SELL",
                                   trade.volume, 
                                   action == "OPENED" ? trade.openPrice : trade.closePrice,
                                   trade.profit);
    
    m_logger.LogTrade(action, trade.volume, 
                     action == "OPENED" ? trade.openPrice : trade.closePrice,
                     trade.stopLoss, trade.takeProfit, 0, logMessage);
}

#endif // GHOST_TRADE_ENGINE_MQH
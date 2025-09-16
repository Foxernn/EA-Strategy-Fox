//+------------------------------------------------------------------+
//|                                        SignalGenerator.mqh     |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Signal generation system with multiple filters                  |
//+------------------------------------------------------------------+

#ifndef SIGNAL_GENERATOR_MQH
#define SIGNAL_GENERATOR_MQH

#include "..\Enums\TradingEnums.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Signal Information Structure                                     |
//+------------------------------------------------------------------+
struct SSignalInfo
{
    ENUM_SIGNAL_TYPE     type;
    double                strength;
    datetime              timestamp;
    string                source;
    double                entryPrice;
    double                stopLoss;
    double                takeProfit;
};

//+------------------------------------------------------------------+
//| Moving Average Data Structure                                   |
//+------------------------------------------------------------------+
struct SMAData
{
    int                   handleFast;
    int                   handleSlow;
    double                valueFast[];
    double                valueSlow[];
    bool                  isInitialized;
};

//+------------------------------------------------------------------+
//| Signal Generator Class                                           |
//+------------------------------------------------------------------+
class CSignalGenerator
{
private:
    CLogger*              m_logger;
    
    // Signal state
    SSignalInfo           m_lastSignal;
    datetime              m_lastSignalTime;
    datetime              m_lastEntryTime;
    
    // Moving Average data
    SMAData               m_maData;
    
    // Filter states
    bool                  m_maFilterActive;
    bool                  m_candlestickFilterActive;
    bool                  m_timeFilterActive;
    
    // Timing controls
    datetime              m_nextAllowedEntry;
    int                   m_entryDelaySeconds;
    
public:
                         CSignalGenerator(CLogger* logger);
                        ~CSignalGenerator();
    
    bool                  Initialize();
    ENUM_SIGNAL_TYPE     GenerateSignal();
    SSignalInfo           GetLastSignal() const { return m_lastSignal; }
    
    // Signal generation methods
    ENUM_SIGNAL_TYPE     CheckMASignal();
    ENUM_SIGNAL_TYPE     CheckCandlestickSignal();
    ENUM_SIGNAL_TYPE     CheckDirectionalBias();
    
    // Filter methods
    bool                  PassesMAFilter(ENUM_SIGNAL_TYPE signal);
    bool                  PassesCandlestickFilter(ENUM_SIGNAL_TYPE signal);
    bool                  PassesTimeFilter();
    bool                  PassesDelayFilter();
    
    // Utility methods
    bool                  IsNewBar();
    double                GetSignalStrength(ENUM_SIGNAL_TYPE signal);
    void                  UpdateIndicators();
    
private:
    bool                  InitializeIndicators();
    void                  CleanupIndicators();
    bool                  UpdateMAData();
    ENUM_SIGNAL_TYPE     AnalyzeMAPattern();
    bool                  IsBullishCandle(int index = 1);
    bool                  IsBearishCandle(int index = 1);
    void                  ApplyEntryDelay();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CSignalGenerator::CSignalGenerator(CLogger* logger)
{
    m_logger = logger;
    
    // Initialize signal state
    m_lastSignal.type = SIGNAL_NONE;
    m_lastSignal.strength = 0.0;
    m_lastSignal.timestamp = 0;
    m_lastSignal.source = "";
    m_lastSignal.entryPrice = 0.0;
    m_lastSignal.stopLoss = 0.0;
    m_lastSignal.takeProfit = 0.0;
    
    m_lastSignalTime = 0;
    m_lastEntryTime = 0;
    m_nextAllowedEntry = 0;
    m_entryDelaySeconds = 0;
    
    // Initialize filter states
    m_maFilterActive = UseMAFilter;
    m_candlestickFilterActive = UseCandlestickFilter;
    m_timeFilterActive = false;
    
    // Initialize MA data
    m_maData.handleFast = INVALID_HANDLE;
    m_maData.handleSlow = INVALID_HANDLE;
    m_maData.isInitialized = false;
    ArraySetAsSeries(m_maData.valueFast, true);
    ArraySetAsSeries(m_maData.valueSlow, true);
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CSignalGenerator::~CSignalGenerator()
{
    CleanupIndicators();
}

//+------------------------------------------------------------------+
//| Initialize Signal Generator                                      |
//+------------------------------------------------------------------+
bool CSignalGenerator::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Signal Generator - Invalid logger object");
        return false;
    }
    
    m_logger.Info("Initializing Signal Generator...");
    
    // Initialize indicators
    if(!InitializeIndicators())
    {
        m_logger.Error("Failed to initialize indicators");
        return false;
    }
    
    m_logger.Info("Signal Generator initialized successfully");
    return true;
}

//+------------------------------------------------------------------+
//| Generate Trading Signal                                          |
//+------------------------------------------------------------------+
ENUM_SIGNAL_TYPE CSignalGenerator::GenerateSignal()
{
    // Update indicators first
    UpdateIndicators();
    
    // Check if we can generate new signals
    if(!PassesDelayFilter())
    {
        return SIGNAL_NONE;
    }
    
    // Check time filters
    if(!PassesTimeFilter())
    {
        return SIGNAL_NONE;
    }
    
    ENUM_SIGNAL_TYPE signal = SIGNAL_NONE;
    
    // Generate base signal
    if(m_maFilterActive)
    {
        signal = CheckMASignal();
    }
    else
    {
        signal = CheckDirectionalBias();
    }
    
    // Apply filters
    if(signal != SIGNAL_NONE)
    {
        if(m_candlestickFilterActive && !PassesCandlestickFilter(signal))
        {
            m_logger.Debug("Signal filtered out by candlestick filter");
            signal = SIGNAL_NONE;
        }
        
        if(m_maFilterActive && !PassesMAFilter(signal))
        {
            m_logger.Debug("Signal filtered out by MA filter");
            signal = SIGNAL_NONE;
        }
    }
    
    // Apply entry direction inversion if enabled
    if(InvertEntryDirection && signal != SIGNAL_NONE)
    {
        if(signal == SIGNAL_BUY)
            signal = SIGNAL_SELL;
        else if(signal == SIGNAL_SELL)
            signal = SIGNAL_BUY;
    }
    
    // Update signal information
    if(signal != SIGNAL_NONE)
    {
        m_lastSignal.type = signal;
        m_lastSignal.strength = GetSignalStrength(signal);
        m_lastSignal.timestamp = TimeCurrent();
        m_lastSignal.source = "SignalGenerator";
        
        // Set entry price
        if(signal == SIGNAL_BUY)
            m_lastSignal.entryPrice = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
        else
            m_lastSignal.entryPrice = SymbolInfoDouble(_Symbol, SYMBOL_BID);
        
        m_logger.LogSignal(signal, StringFormat("Strength: %.2f", m_lastSignal.strength));
        
        // Apply entry delay if enabled
        if(UseEntryDelay)
        {
            ApplyEntryDelay();
        }
    }
    
    return signal;
}

//+------------------------------------------------------------------+
//| Check Moving Average Signal                                     |
//+------------------------------------------------------------------+
ENUM_SIGNAL_TYPE CSignalGenerator::CheckMASignal()
{
    if(!m_maData.isInitialized)
        return SIGNAL_NONE;
    
    // Update MA data
    if(!UpdateMAData())
        return SIGNAL_NONE;
    
    return AnalyzeMAPattern();
}

//+------------------------------------------------------------------+
//| Check Directional Bias                                         |
//+------------------------------------------------------------------+
ENUM_SIGNAL_TYPE CSignalGenerator::CheckDirectionalBias()
{
    // Simple directional bias based on allowed trade direction
    switch(AllowTradeDirection)
    {
        case TRADE_DIRECTION_BUY:
            return SIGNAL_BUY;
        case TRADE_DIRECTION_SELL:
            return SIGNAL_SELL;
        case TRADE_DIRECTION_BOTH:
            // Use simple price action or random for both directions
            if(IsBullishCandle())
                return SIGNAL_BUY;
            else if(IsBearishCandle())
                return SIGNAL_SELL;
            break;
    }
    
    return SIGNAL_NONE;
}

//+------------------------------------------------------------------+
//| Analyze Moving Average Pattern                                  |
//+------------------------------------------------------------------+
ENUM_SIGNAL_TYPE CSignalGenerator::AnalyzeMAPattern()
{
    if(ArraySize(m_maData.valueFast) < 3 || ArraySize(m_maData.valueSlow) < 3)
        return SIGNAL_NONE;
    
    double fastCurrent = m_maData.valueFast[0];
    double fastPrevious = m_maData.valueFast[1];
    double slowCurrent = m_maData.valueSlow[0];
    double slowPrevious = m_maData.valueSlow[1];
    
    switch(MAFilterType)
    {
        case MA_FILTER_CROSSES:
            // Check for crossover
            if(fastPrevious <= slowPrevious && fastCurrent > slowCurrent)
                return SIGNAL_BUY;
            else if(fastPrevious >= slowPrevious && fastCurrent < slowCurrent)
                return SIGNAL_SELL;
            break;
            
        case MA_FILTER_ABOVE_BELOW:
            // Check price position relative to MA
            double price = (SymbolInfoDouble(_Symbol, SYMBOL_BID) + SymbolInfoDouble(_Symbol, SYMBOL_ASK)) / 2.0;
            if(price > fastCurrent && fastCurrent > slowCurrent)
                return SIGNAL_BUY;
            else if(price < fastCurrent && fastCurrent < slowCurrent)
                return SIGNAL_SELL;
            break;
            
        case MA_FILTER_SLOPE:
            // Check MA slope direction
            double fastSlope = fastCurrent - fastPrevious;
            double slowSlope = slowCurrent - slowPrevious;
            
            if(fastSlope > 0 && slowSlope > 0 && fastCurrent > slowCurrent)
                return SIGNAL_BUY;
            else if(fastSlope < 0 && slowSlope < 0 && fastCurrent < slowCurrent)
                return SIGNAL_SELL;
            break;
    }
    
    return SIGNAL_NONE;
}

//+------------------------------------------------------------------+
//| Passes MA Filter                                               |
//+------------------------------------------------------------------+
bool CSignalGenerator::PassesMAFilter(ENUM_SIGNAL_TYPE signal)
{
    if(!UseMAFilter || !m_maData.isInitialized)
        return true;
    
    if(ArraySize(m_maData.valueFast) < 2 || ArraySize(m_maData.valueSlow) < 2)
        return false;
    
    double fastCurrent = m_maData.valueFast[0];
    double slowCurrent = m_maData.valueSlow[0];
    
    // Check MA alignment with signal direction
    if(signal == SIGNAL_BUY)
        return fastCurrent > slowCurrent;
    else if(signal == SIGNAL_SELL)
        return fastCurrent < slowCurrent;
    
    return true;
}

//+------------------------------------------------------------------+
//| Passes Candlestick Filter                                      |
//+------------------------------------------------------------------+
bool CSignalGenerator::PassesCandlestickFilter(ENUM_SIGNAL_TYPE signal)
{
    if(!UseCandlestickFilter)
        return true;
    
    // Check if current time is within CSF active hours
    datetime currentTime = TimeCurrent();
    MqlDateTime timeStruct;
    TimeToStruct(currentTime, timeStruct);
    
    if(timeStruct.hour < CSFStart)
        return false;
    
    // Check minimum time between CS trades
    if(MinTimeBetweenCSTrades > 0)
    {
        if(currentTime - m_lastEntryTime < MinTimeBetweenCSTrades * 60)
            return false;
    }
    
    // Check candlestick pattern alignment
    if(signal == SIGNAL_BUY && !IsBullishCandle())
        return false;
    else if(signal == SIGNAL_SELL && !IsBearishCandle())
        return false;
    
    return true;
}

//+------------------------------------------------------------------+
//| Passes Time Filter                                             |
//+------------------------------------------------------------------+
bool CSignalGenerator::PassesTimeFilter()
{
    // Basic time filter - can be expanded with trading sessions
    datetime currentTime = TimeCurrent();
    MqlDateTime timeStruct;
    TimeToStruct(currentTime, timeStruct);
    
    // Avoid trading during low liquidity hours (example: 22:00 - 02:00 GMT)
    if(timeStruct.hour >= 22 || timeStruct.hour <= 2)
        return false;
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Indicators                                           |
//+------------------------------------------------------------------+
bool CSignalGenerator::InitializeIndicators()
{
    if(UseMAFilter)
    {
        // Create MA handles
        m_maData.handleFast = iMA(_Symbol, PERIOD_CURRENT, MAPeriodFast, 0, MAMethod, MAAppliedPrice);
        m_maData.handleSlow = iMA(_Symbol, PERIOD_CURRENT, MAPeriodSlow, 0, MAMethod, MAAppliedPrice);
        
        if(m_maData.handleFast == INVALID_HANDLE || m_maData.handleSlow == INVALID_HANDLE)
        {
            m_logger.Error("Failed to create MA indicators");
            return false;
        }
        
        m_maData.isInitialized = true;
        m_logger.Info("MA indicators initialized successfully");
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Update Indicators                                               |
//+------------------------------------------------------------------+
void CSignalGenerator::UpdateIndicators()
{
    if(UseMAFilter && m_maData.isInitialized)
    {
        UpdateMAData();
    }
}

//+------------------------------------------------------------------+
//| Update Moving Average Data                                      |
//+------------------------------------------------------------------+
bool CSignalGenerator::UpdateMAData()
{
    if(!m_maData.isInitialized)
        return false;
    
    // Copy MA values
    if(CopyBuffer(m_maData.handleFast, 0, 0, 3, m_maData.valueFast) != 3)
    {
        m_logger.Warning("Failed to copy fast MA data");
        return false;
    }
    
    if(CopyBuffer(m_maData.handleSlow, 0, 0, 3, m_maData.valueSlow) != 3)
    {
        m_logger.Warning("Failed to copy slow MA data");
        return false;
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Check if passes delay filter                                    |
//+------------------------------------------------------------------+
bool CSignalGenerator::PassesDelayFilter()
{
    if(!UseEntryDelay)
        return true;
    
    return TimeCurrent() >= m_nextAllowedEntry;
}

//+------------------------------------------------------------------+
//| Apply entry delay                                               |
//+------------------------------------------------------------------+
void CSignalGenerator::ApplyEntryDelay()
{
    int delay = MaxDelay;
    
    if(RandomizeDelay && MaxDelay > 0)
    {
        delay = MathRand() % MaxDelay + 1;
    }
    
    m_nextAllowedEntry = TimeCurrent() + delay;
    m_logger.Debug(StringFormat("Entry delay applied: %d seconds", delay));
}

//+------------------------------------------------------------------+
//| Get signal strength                                             |
//+------------------------------------------------------------------+
double CSignalGenerator::GetSignalStrength(ENUM_SIGNAL_TYPE signal)
{
    double strength = 0.5; // Base strength
    
    // Add strength based on MA alignment
    if(UseMAFilter && m_maData.isInitialized)
    {
        if(ArraySize(m_maData.valueFast) >= 2 && ArraySize(m_maData.valueSlow) >= 2)
        {
            double separation = MathAbs(m_maData.valueFast[0] - m_maData.valueSlow[0]);
            double avgPrice = (m_maData.valueFast[0] + m_maData.valueSlow[0]) / 2.0;
            double separationPercent = (separation / avgPrice) * 100.0;
            
            strength += MathMin(separationPercent * 10.0, 0.4);
        }
    }
    
    // Add strength based on candlestick patterns
    if(UseCandlestickFilter)
    {
        if((signal == SIGNAL_BUY && IsBullishCandle()) || 
           (signal == SIGNAL_SELL && IsBearishCandle()))
        {
            strength += 0.1;
        }
    }
    
    return MathMin(strength, 1.0);
}

//+------------------------------------------------------------------+
//| Check if current candle is bullish                             |
//+------------------------------------------------------------------+
bool CSignalGenerator::IsBullishCandle(int index = 1)
{
    double open = iOpen(_Symbol, PERIOD_CURRENT, index);
    double close = iClose(_Symbol, PERIOD_CURRENT, index);
    
    return close > open;
}

//+------------------------------------------------------------------+
//| Check if current candle is bearish                             |
//+------------------------------------------------------------------+
bool CSignalGenerator::IsBearishCandle(int index = 1)
{
    double open = iOpen(_Symbol, PERIOD_CURRENT, index);
    double close = iClose(_Symbol, PERIOD_CURRENT, index);
    
    return close < open;
}

//+------------------------------------------------------------------+
//| Cleanup indicators                                              |
//+------------------------------------------------------------------+
void CSignalGenerator::CleanupIndicators()
{
    if(m_maData.handleFast != INVALID_HANDLE)
    {
        IndicatorRelease(m_maData.handleFast);
        m_maData.handleFast = INVALID_HANDLE;
    }
    
    if(m_maData.handleSlow != INVALID_HANDLE)
    {
        IndicatorRelease(m_maData.handleSlow);
        m_maData.handleSlow = INVALID_HANDLE;
    }
    
    m_maData.isInitialized = false;
}

#endif // SIGNAL_GENERATOR_MQH//+------------------------------------------------------------------+
//| Advanced Moving Average Filter System                           |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Enhanced MA Data Structure                                      |
//+------------------------------------------------------------------+
struct SAdvancedMAData
{
    int                   handleFast;
    int                   handleSlow;
    int                   handleTrend;        // Additional MA for trend confirmation
    double                valueFast[];
    double                valueSlow[];
    double                valueTrend[];
    double                slopeFast[];
    double                slopeSlow[];
    bool                  isInitialized;
    datetime              lastUpdate;
    double                crossoverStrength;
    double                trendAlignment;
};

//+------------------------------------------------------------------+
//| Replace existing MA data with advanced version                 |
//+------------------------------------------------------------------+
// Update the class to use SAdvancedMAData instead of SMAData
SAdvancedMAData          m_advancedMAData;

//+------------------------------------------------------------------+
//| Enhanced Initialize Indicators                                 |
//+------------------------------------------------------------------+
bool CSignalGenerator::InitializeIndicators()
{
    if(UseMAFilter)
    {
        // Create MA handles with different periods
        m_advancedMAData.handleFast = iMA(_Symbol, PERIOD_CURRENT, MAPeriodFast, 0, MAMethod, MAAppliedPrice);
        m_advancedMAData.handleSlow = iMA(_Symbol, PERIOD_CURRENT, MAPeriodSlow, 0, MAMethod, MAAppliedPrice);
        
        // Add trend confirmation MA (longer period)
        int trendPeriod = MAPeriodSlow * 2;
        m_advancedMAData.handleTrend = iMA(_Symbol, PERIOD_CURRENT, trendPeriod, 0, MAMethod, MAAppliedPrice);
        
        if(m_advancedMAData.handleFast == INVALID_HANDLE || 
           m_advancedMAData.handleSlow == INVALID_HANDLE ||
           m_advancedMAData.handleTrend == INVALID_HANDLE)
        {
            m_logger.Error("Failed to create advanced MA indicators");
            return false;
        }
        
        // Initialize arrays
        ArraySetAsSeries(m_advancedMAData.valueFast, true);
        ArraySetAsSeries(m_advancedMAData.valueSlow, true);
        ArraySetAsSeries(m_advancedMAData.valueTrend, true);
        ArraySetAsSeries(m_advancedMAData.slopeFast, true);
        ArraySetAsSeries(m_advancedMAData.slopeSlow, true);
        
        m_advancedMAData.isInitialized = true;
        m_advancedMAData.lastUpdate = 0;
        m_advancedMAData.crossoverStrength = 0.0;
        m_advancedMAData.trendAlignment = 0.0;
        
        m_logger.Info(StringFormat("Advanced MA indicators initialized - Fast: %d, Slow: %d, Trend: %d",
                                  MAPeriodFast, MAPeriodSlow, trendPeriod));
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Enhanced Update MA Data                                        |
//+------------------------------------------------------------------+
bool CSignalGenerator::UpdateMAData()
{
    if(!m_advancedMAData.isInitialized)
        return false;
    
    // Check if update is needed (avoid excessive calculations)
    datetime currentTime = TimeCurrent();
    if(currentTime - m_advancedMAData.lastUpdate < 60) // Update max once per minute
        return true;
    
    // Copy MA values (need more data for slope calculations)
    if(CopyBuffer(m_advancedMAData.handleFast, 0, 0, 10, m_advancedMAData.valueFast) != 10)
    {
        m_logger.Warning("Failed to copy fast MA data");
        return false;
    }
    
    if(CopyBuffer(m_advancedMAData.handleSlow, 0, 0, 10, m_advancedMAData.valueSlow) != 10)
    {
        m_logger.Warning("Failed to copy slow MA data");
        return false;
    }
    
    if(CopyBuffer(m_advancedMAData.handleTrend, 0, 0, 10, m_advancedMAData.valueTrend) != 10)
    {
        m_logger.Warning("Failed to copy trend MA data");
        return false;
    }
    
    // Calculate slopes
    CalculateMASlopes();
    
    // Calculate crossover strength
    CalculateCrossoverStrength();
    
    // Calculate trend alignment
    CalculateTrendAlignment();
    
    m_advancedMAData.lastUpdate = currentTime;
    
    return true;
}

//+------------------------------------------------------------------+
//| Calculate MA Slopes                                            |
//+------------------------------------------------------------------+
void CSignalGenerator::CalculateMASlopes()
{
    ArrayResize(m_advancedMAData.slopeFast, 5);
    ArrayResize(m_advancedMAData.slopeSlow, 5);
    ArraySetAsSeries(m_advancedMAData.slopeFast, true);
    ArraySetAsSeries(m_advancedMAData.slopeSlow, true);
    
    // Calculate slopes over different periods
    for(int i = 0; i < 5; i++)
    {
        if(i + 2 < ArraySize(m_advancedMAData.valueFast))
        {
            m_advancedMAData.slopeFast[i] = m_advancedMAData.valueFast[i] - m_advancedMAData.valueFast[i + 2];
        }
        
        if(i + 2 < ArraySize(m_advancedMAData.valueSlow))
        {
            m_advancedMAData.slopeSlow[i] = m_advancedMAData.valueSlow[i] - m_advancedMAData.valueSlow[i + 2];
        }
    }
}

//+------------------------------------------------------------------+
//| Calculate Crossover Strength                                   |
//+------------------------------------------------------------------+
void CSignalGenerator::CalculateCrossoverStrength()
{
    if(ArraySize(m_advancedMAData.valueFast) < 5 || ArraySize(m_advancedMAData.valueSlow) < 5)
    {
        m_advancedMAData.crossoverStrength = 0.0;
        return;
    }
    
    double currentSeparation = m_advancedMAData.valueFast[0] - m_advancedMAData.valueSlow[0];
    double previousSeparation = m_advancedMAData.valueFast[1] - m_advancedMAData.valueSlow[1];
    
    // Strength based on rate of change in separation
    double separationChange = currentSeparation - previousSeparation;
    double avgPrice = (m_advancedMAData.valueFast[0] + m_advancedMAData.valueSlow[0]) / 2.0;
    
    if(avgPrice > 0)
    {
        m_advancedMAData.crossoverStrength = (separationChange / avgPrice) * 10000; // Convert to basis points
    }
    else
    {
        m_advancedMAData.crossoverStrength = 0.0;
    }
}

//+------------------------------------------------------------------+
//| Calculate Trend Alignment                                      |
//+------------------------------------------------------------------+
void CSignalGenerator::CalculateTrendAlignment()
{
    if(ArraySize(m_advancedMAData.valueFast) < 3 || 
       ArraySize(m_advancedMAData.valueSlow) < 3 || 
       ArraySize(m_advancedMAData.valueTrend) < 3)
    {
        m_advancedMAData.trendAlignment = 0.0;
        return;
    }
    
    double fastCurrent = m_advancedMAData.valueFast[0];
    double slowCurrent = m_advancedMAData.valueSlow[0];
    double trendCurrent = m_advancedMAData.valueTrend[0];
    
    // Perfect alignment: Fast > Slow > Trend (bullish) or Fast < Slow < Trend (bearish)
    double alignment = 0.0;
    
    if(fastCurrent > slowCurrent && slowCurrent > trendCurrent)
    {
        // Bullish alignment
        alignment = 1.0;
    }
    else if(fastCurrent < slowCurrent && slowCurrent < trendCurrent)
    {
        // Bearish alignment
        alignment = -1.0;
    }
    else
    {
        // Partial alignment - calculate based on relative positions
        double fastSlowRatio = (fastCurrent - slowCurrent) / slowCurrent;
        double slowTrendRatio = (slowCurrent - trendCurrent) / trendCurrent;
        
        if(fastSlowRatio * slowTrendRatio > 0) // Same direction
        {
            alignment = (fastSlowRatio + slowTrendRatio) / 2.0;
            alignment = MathMax(-1.0, MathMin(1.0, alignment * 100)); // Scale and limit
        }
    }
    
    m_advancedMAData.trendAlignment = alignment;
}

//+------------------------------------------------------------------+
//| Enhanced Analyze MA Pattern                                    |
//+------------------------------------------------------------------+
ENUM_SIGNAL_TYPE CSignalGenerator::AnalyzeMAPattern()
{
    if(ArraySize(m_advancedMAData.valueFast) < 5 || ArraySize(m_advancedMAData.valueSlow) < 5)
        return SIGNAL_NONE;
    
    double fastCurrent = m_advancedMAData.valueFast[0];
    double fastPrevious = m_advancedMAData.valueFast[1];
    double slowCurrent = m_advancedMAData.valueSlow[0];
    double slowPrevious = m_advancedMAData.valueSlow[1];
    
    ENUM_SIGNAL_TYPE signal = SIGNAL_NONE;
    
    switch(MAFilterType)
    {
        case MA_FILTER_CROSSES:
            signal = AnalyzeMACrossover(fastCurrent, fastPrevious, slowCurrent, slowPrevious);
            break;
            
        case MA_FILTER_ABOVE_BELOW:
            signal = AnalyzeMAPosition();
            break;
            
        case MA_FILTER_SLOPE:
            signal = AnalyzeMASlope();
            break;
    }
    
    // Apply additional filters for signal quality
    if(signal != SIGNAL_NONE)
    {
        signal = ApplyAdvancedMAFilters(signal);
    }
    
    return signal;
}

//+------------------------------------------------------------------+
//| Analyze MA Crossover with Enhanced Logic                       |
//+------------------------------------------------------------------+
ENUM_SIGNAL_TYPE CSignalGenerator::AnalyzeMACrossover(double fastCurrent, double fastPrevious, 
                                                     double slowCurrent, double slowPrevious)
{
    // Basic crossover detection
    bool bullishCross = (fastPrevious <= slowPrevious && fastCurrent > slowCurrent);
    bool bearishCross = (fastPrevious >= slowPrevious && fastCurrent < slowCurrent);
    
    if(!bullishCross && !bearishCross)
        return SIGNAL_NONE;
    
    // Enhanced validation
    
    // 1. Check crossover strength
    if(MathAbs(m_advancedMAData.crossoverStrength) < 0.5) // Minimum strength threshold
    {
        m_logger.Debug("MA crossover rejected - insufficient strength");
        return SIGNAL_NONE;
    }
    
    // 2. Check trend alignment
    if(bullishCross && m_advancedMAData.trendAlignment < -0.3)
    {
        m_logger.Debug("Bullish MA crossover rejected - bearish trend alignment");
        return SIGNAL_NONE;
    }
    
    if(bearishCross && m_advancedMAData.trendAlignment > 0.3)
    {
        m_logger.Debug("Bearish MA crossover rejected - bullish trend alignment");
        return SIGNAL_NONE;
    }
    
    // 3. Check for false crossovers (too close to previous crossover)
    if(!ValidateCrossoverTiming())
    {
        m_logger.Debug("MA crossover rejected - too soon after previous crossover");
        return SIGNAL_NONE;
    }
    
    return bullishCross ? SIGNAL_BUY : SIGNAL_SELL;
}

//+------------------------------------------------------------------+
//| Analyze MA Position                                            |
//+------------------------------------------------------------------+
ENUM_SIGNAL_TYPE CSignalGenerator::AnalyzeMAPosition()
{
    double price = (SymbolInfoDouble(_Symbol, SYMBOL_BID) + SymbolInfoDouble(_Symbol, SYMBOL_ASK)) / 2.0;
    double fastCurrent = m_advancedMAData.valueFast[0];
    double slowCurrent = m_advancedMAData.valueSlow[0];
    double trendCurrent = m_advancedMAData.valueTrend[0];
    
    // Enhanced position analysis with trend confirmation
    bool bullishSetup = (price > fastCurrent && fastCurrent > slowCurrent && slowCurrent > trendCurrent);
    bool bearishSetup = (price < fastCurrent && fastCurrent < slowCurrent && slowCurrent < trendCurrent);
    
    if(bullishSetup)
    {
        // Additional validation for bullish signal
        if(m_advancedMAData.slopeFast[0] > 0 && m_advancedMAData.slopeSlow[0] > 0)
        {
            return SIGNAL_BUY;
        }
    }
    else if(bearishSetup)
    {
        // Additional validation for bearish signal
        if(m_advancedMAData.slopeFast[0] < 0 && m_advancedMAData.slopeSlow[0] < 0)
        {
            return SIGNAL_SELL;
        }
    }
    
    return SIGNAL_NONE;
}

//+------------------------------------------------------------------+
//| Analyze MA Slope                                               |
//+------------------------------------------------------------------+
ENUM_SIGNAL_TYPE CSignalGenerator::AnalyzeMASlope()
{
    if(ArraySize(m_advancedMAData.slopeFast) < 3 || ArraySize(m_advancedMAData.slopeSlow) < 3)
        return SIGNAL_NONE;
    
    // Check for consistent slope direction
    bool fastBullish = (m_advancedMAData.slopeFast[0] > 0 && m_advancedMAData.slopeFast[1] > 0);
    bool fastBearish = (m_advancedMAData.slopeFast[0] < 0 && m_advancedMAData.slopeFast[1] < 0);
    bool slowBullish = (m_advancedMAData.slopeSlow[0] > 0 && m_advancedMAData.slopeSlow[1] > 0);
    bool slowBearish = (m_advancedMAData.slopeSlow[0] < 0 && m_advancedMAData.slopeSlow[1] < 0);
    
    // Check for slope acceleration
    bool fastAccelerating = (MathAbs(m_advancedMAData.slopeFast[0]) > MathAbs(m_advancedMAData.slopeFast[1]));
    
    if(fastBullish && slowBullish && fastAccelerating)
    {
        return SIGNAL_BUY;
    }
    else if(fastBearish && slowBearish && fastAccelerating)
    {
        return SIGNAL_SELL;
    }
    
    return SIGNAL_NONE;
}

//+------------------------------------------------------------------+
//| Apply Advanced MA Filters                                      |
//+------------------------------------------------------------------+
ENUM_SIGNAL_TYPE CSignalGenerator::ApplyAdvancedMAFilters(ENUM_SIGNAL_TYPE signal)
{
    // Filter 1: Minimum separation between MAs
    double separation = MathAbs(m_advancedMAData.valueFast[0] - m_advancedMAData.valueSlow[0]);
    double avgPrice = (m_advancedMAData.valueFast[0] + m_advancedMAData.valueSlow[0]) / 2.0;
    double separationPercent = (separation / avgPrice) * 100.0;
    
    if(separationPercent < 0.01) // Minimum 0.01% separation
    {
        m_logger.Debug("MA signal rejected - insufficient separation");
        return SIGNAL_NONE;
    }
    
    // Filter 2: Volume confirmation (if available)
    // This would require volume data implementation
    
    // Filter 3: Market volatility filter
    double volatility = GetMarketVolatility();
    if(volatility > 2.0) // High volatility threshold
    {
        m_logger.Debug("MA signal rejected - high market volatility");
        return SIGNAL_NONE;
    }
    
    return signal;
}

//+------------------------------------------------------------------+
//| Validate Crossover Timing                                      |
//+------------------------------------------------------------------+
bool CSignalGenerator::ValidateCrossoverTiming()
{
    static datetime lastCrossoverTime = 0;
    datetime currentTime = TimeCurrent();
    
    // Minimum time between crossovers (prevent whipsaws)
    int minInterval = 3600; // 1 hour
    
    if(currentTime - lastCrossoverTime < minInterval)
    {
        return false;
    }
    
    lastCrossoverTime = currentTime;
    return true;
}

//+------------------------------------------------------------------+
//| Get Market Volatility                                          |
//+------------------------------------------------------------------+
double CSignalGenerator::GetMarketVolatility()
{
    // Simple volatility calculation using ATR
    int atrHandle = iATR(_Symbol, PERIOD_CURRENT, 14);
    if(atrHandle == INVALID_HANDLE)
        return 1.0; // Default volatility
    
    double atrValues[];
    if(CopyBuffer(atrHandle, 0, 0, 1, atrValues) != 1)
    {
        IndicatorRelease(atrHandle);
        return 1.0;
    }
    
    IndicatorRelease(atrHandle);
    
    // Normalize ATR to average price
    double avgPrice = (SymbolInfoDouble(_Symbol, SYMBOL_BID) + SymbolInfoDouble(_Symbol, SYMBOL_ASK)) / 2.0;
    return (atrValues[0] / avgPrice) * 100.0; // Return as percentage
}

//+------------------------------------------------------------------+
//| Get MA Filter Statistics                                       |
//+------------------------------------------------------------------+
string CSignalGenerator::GetMAFilterStats()
{
    if(!m_advancedMAData.isInitialized)
        return "MA Filter: Not initialized";
    
    return StringFormat("MA Filter Stats - Crossover Strength: %.2f | Trend Alignment: %.2f | Fast Slope: %.5f | Slow Slope: %.5f",
                       m_advancedMAData.crossoverStrength, m_advancedMAData.trendAlignment,
                       ArraySize(m_advancedMAData.slopeFast) > 0 ? m_advancedMAData.slopeFast[0] : 0.0,
                       ArraySize(m_advancedMAData.slopeSlow) > 0 ? m_advancedMAData.slopeSlow[0] : 0.0);
}//+------------------------------------------------------------------+
//| Include candlestick pattern data                               |
//+------------------------------------------------------------------+
#include "..\Data\CandlestickPatterns.mqh"

//+------------------------------------------------------------------+
//| Candlestick Pattern Recognition System                         |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Pattern Recognition Data                                        |
//+------------------------------------------------------------------+
SPatternFilterConfig     m_patternConfig;
SPatternResult           m_lastPattern;
SCandlestickData         m_candleData[];

//+------------------------------------------------------------------+
//| Initialize Pattern Recognition                                  |
//+------------------------------------------------------------------+
void CSignalGenerator::InitializePatternRecognition()
{
    // Configure pattern filter
    m_patternConfig.enableSingleCandle = true;
    m_patternConfig.enableTwoCandle = true;
    m_patternConfig.enableThreeCandle = true;
    m_patternConfig.minBodySize = 0.3;        // 30% of total range
    m_patternConfig.minConfidence = 0.6;      // 60% confidence
    m_patternConfig.minStrength = STRENGTH_MODERATE;
    m_patternConfig.requireVolumeConfirmation = false; // Volume not always available
    m_patternConfig.requireTrendConfirmation = true;
    
    // Initialize arrays
    ArrayResize(m_candleData, 10);
    ArraySetAsSeries(m_candleData, true);
    
    // Initialize last pattern
    m_lastPattern.pattern = PATTERN_NONE;
    m_lastPattern.strength = STRENGTH_WEAK;
    m_lastPattern.signal = SIGNAL_NONE;
    m_lastPattern.confidence = 0.0;
    m_lastPattern.description = "";
    m_lastPattern.timestamp = 0;
    m_lastPattern.candleIndex = 0;
    
    m_logger.Info("Candlestick pattern recognition initialized");
}

//+------------------------------------------------------------------+
//| Enhanced Check Candlestick Signal                              |
//+------------------------------------------------------------------+
ENUM_SIGNAL_TYPE CSignalGenerator::CheckCandlestickSignal()
{
    if(!UseCandlestickFilter)
        return SIGNAL_NONE;
    
    // Update candlestick data
    if(!UpdateCandlestickData())
        return SIGNAL_NONE;
    
    // Recognize patterns
    SPatternResult pattern = RecognizePatterns();
    
    if(pattern.pattern == PATTERN_NONE)
        return SIGNAL_NONE;
    
    // Validate pattern
    if(!ValidatePattern(pattern))
        return SIGNAL_NONE;
    
    // Store last pattern
    m_lastPattern = pattern;
    
    m_logger.LogSignal(pattern.signal, StringFormat("Pattern: %s, Strength: %d, Confidence: %.2f",
                                                   GetPatternName(pattern.pattern), pattern.strength, pattern.confidence));
    
    return pattern.signal;
}

//+------------------------------------------------------------------+
//| Update Candlestick Data                                        |
//+------------------------------------------------------------------+
bool CSignalGenerator::UpdateCandlestickData()
{
    // Get OHLC data for last 10 candles
    double opens[], highs[], lows[], closes[];
    datetime times[];
    
    if(CopyOpen(_Symbol, CSFTimeframe, 0, 10, opens) != 10 ||
       CopyHigh(_Symbol, CSFTimeframe, 0, 10, highs) != 10 ||
       CopyLow(_Symbol, CSFTimeframe, 0, 10, lows) != 10 ||
       CopyClose(_Symbol, CSFTimeframe, 0, 10, closes) != 10 ||
       CopyTime(_Symbol, CSFTimeframe, 0, 10, times) != 10)
    {
        m_logger.Warning("Failed to copy candlestick data");
        return false;
    }
    
    // Set arrays as series
    ArraySetAsSeries(opens, true);
    ArraySetAsSeries(highs, true);
    ArraySetAsSeries(lows, true);
    ArraySetAsSeries(closes, true);
    ArraySetAsSeries(times, true);
    
    // Process each candle
    for(int i = 0; i < 10; i++)
    {
        m_candleData[i].open = opens[i];
        m_candleData[i].high = highs[i];
        m_candleData[i].low = lows[i];
        m_candleData[i].close = closes[i];
        m_candleData[i].time = times[i];
        
        // Calculate derived values
        CalculateCandleProperties(m_candleData[i]);
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Calculate Candle Properties                                    |
//+------------------------------------------------------------------+
void CSignalGenerator::CalculateCandleProperties(SCandlestickData &candle)
{
    candle.bodySize = MathAbs(candle.close - candle.open);
    candle.totalRange = candle.high - candle.low;
    candle.upperShadow = candle.high - MathMax(candle.open, candle.close);
    candle.lowerShadow = MathMin(candle.open, candle.close) - candle.low;
    
    candle.isBullish = (candle.close > candle.open);
    candle.isBearish = (candle.close < candle.open);
    candle.isDoji = (candle.bodySize <= candle.totalRange * 0.1); // Body < 10% of range
}

//+------------------------------------------------------------------+
//| Recognize Patterns                                             |
//+------------------------------------------------------------------+
SPatternResult CSignalGenerator::RecognizePatterns()
{
    SPatternResult bestPattern;
    bestPattern.pattern = PATTERN_NONE;
    bestPattern.confidence = 0.0;
    
    // Check single candle patterns
    if(m_patternConfig.enableSingleCandle)
    {
        SPatternResult singlePattern = RecognizeSingleCandlePatterns();
        if(singlePattern.confidence > bestPattern.confidence)
            bestPattern = singlePattern;
    }
    
    // Check two candle patterns
    if(m_patternConfig.enableTwoCandle)
    {
        SPatternResult twoPattern = RecognizeTwoCandlePatterns();
        if(twoPattern.confidence > bestPattern.confidence)
            bestPattern = twoPattern;
    }
    
    // Check three candle patterns
    if(m_patternConfig.enableThreeCandle)
    {
        SPatternResult threePattern = RecognizeThreeCandlePatterns();
        if(threePattern.confidence > bestPattern.confidence)
            bestPattern = threePattern;
    }
    
    return bestPattern;
}

//+------------------------------------------------------------------+
//| Recognize Single Candle Patterns                              |
//+------------------------------------------------------------------+
SPatternResult CSignalGenerator::RecognizeSingleCandlePatterns()
{
    SPatternResult result;
    result.pattern = PATTERN_NONE;
    result.confidence = 0.0;
    result.candleIndex = 1; // Previous candle
    
    SCandlestickData candle = m_candleData[1]; // Previous completed candle
    
    // Doji Pattern
    if(candle.isDoji)
    {
        result.pattern = PATTERN_DOJI;
        result.confidence = 0.7;
        result.signal = SIGNAL_NONE; // Doji is indecision
        result.description = "Doji - Market indecision";
        result.strength = STRENGTH_MODERATE;
    }
    
    // Hammer Pattern (bullish reversal)
    else if(IsHammer(candle))
    {
        result.pattern = PATTERN_HAMMER;
        result.confidence = 0.8;
        result.signal = SIGNAL_BUY;
        result.description = "Hammer - Bullish reversal";
        result.strength = STRENGTH_STRONG;
    }
    
    // Shooting Star Pattern (bearish reversal)
    else if(IsShootingStar(candle))
    {
        result.pattern = PATTERN_SHOOTING_STAR;
        result.confidence = 0.8;
        result.signal = SIGNAL_SELL;
        result.description = "Shooting Star - Bearish reversal";
        result.strength = STRENGTH_STRONG;
    }
    
    // Marubozu Patterns
    else if(IsMarubozuBullish(candle))
    {
        result.pattern = PATTERN_MARUBOZU_BULLISH;
        result.confidence = 0.75;
        result.signal = SIGNAL_BUY;
        result.description = "Bullish Marubozu - Strong bullish";
        result.strength = STRENGTH_STRONG;
    }
    
    else if(IsMarubozuBearish(candle))
    {
        result.pattern = PATTERN_MARUBOZU_BEARISH;
        result.confidence = 0.75;
        result.signal = SIGNAL_SELL;
        result.description = "Bearish Marubozu - Strong bearish";
        result.strength = STRENGTH_STRONG;
    }
    
    result.timestamp = candle.time;
    return result;
}

//+------------------------------------------------------------------+
//| Recognize Two Candle Patterns                                 |
//+------------------------------------------------------------------+
SPatternResult CSignalGenerator::RecognizeTwoCandlePatterns()
{
    SPatternResult result;
    result.pattern = PATTERN_NONE;
    result.confidence = 0.0;
    result.candleIndex = 1;
    
    SCandlestickData current = m_candleData[1];
    SCandlestickData previous = m_candleData[2];
    
    // Bullish Engulfing
    if(IsBullishEngulfing(previous, current))
    {
        result.pattern = PATTERN_BULLISH_ENGULFING;
        result.confidence = 0.85;
        result.signal = SIGNAL_BUY;
        result.description = "Bullish Engulfing - Strong bullish reversal";
        result.strength = STRENGTH_VERY_STRONG;
    }
    
    // Bearish Engulfing
    else if(IsBearishEngulfing(previous, current))
    {
        result.pattern = PATTERN_BEARISH_ENGULFING;
        result.confidence = 0.85;
        result.signal = SIGNAL_SELL;
        result.description = "Bearish Engulfing - Strong bearish reversal";
        result.strength = STRENGTH_VERY_STRONG;
    }
    
    // Piercing Line
    else if(IsPiercingLine(previous, current))
    {
        result.pattern = PATTERN_PIERCING_LINE;
        result.confidence = 0.75;
        result.signal = SIGNAL_BUY;
        result.description = "Piercing Line - Bullish reversal";
        result.strength = STRENGTH_STRONG;
    }
    
    // Dark Cloud Cover
    else if(IsDarkCloudCover(previous, current))
    {
        result.pattern = PATTERN_DARK_CLOUD_COVER;
        result.confidence = 0.75;
        result.signal = SIGNAL_SELL;
        result.description = "Dark Cloud Cover - Bearish reversal";
        result.strength = STRENGTH_STRONG;
    }
    
    result.timestamp = current.time;
    return result;
}

//+------------------------------------------------------------------+
//| Recognize Three Candle Patterns                               |
//+------------------------------------------------------------------+
SPatternResult CSignalGenerator::RecognizeThreeCandlePatterns()
{
    SPatternResult result;
    result.pattern = PATTERN_NONE;
    result.confidence = 0.0;
    result.candleIndex = 1;
    
    if(ArraySize(m_candleData) < 4)
        return result;
    
    SCandlestickData candle1 = m_candleData[3]; // Oldest
    SCandlestickData candle2 = m_candleData[2]; // Middle
    SCandlestickData candle3 = m_candleData[1]; // Most recent
    
    // Morning Star
    if(IsMorningStar(candle1, candle2, candle3))
    {
        result.pattern = PATTERN_MORNING_STAR;
        result.confidence = 0.9;
        result.signal = SIGNAL_BUY;
        result.description = "Morning Star - Strong bullish reversal";
        result.strength = STRENGTH_VERY_STRONG;
    }
    
    // Evening Star
    else if(IsEveningStar(candle1, candle2, candle3))
    {
        result.pattern = PATTERN_EVENING_STAR;
        result.confidence = 0.9;
        result.signal = SIGNAL_SELL;
        result.description = "Evening Star - Strong bearish reversal";
        result.strength = STRENGTH_VERY_STRONG;
    }
    
    // Three White Soldiers
    else if(IsThreeWhiteSoldiers(candle1, candle2, candle3))
    {
        result.pattern = PATTERN_THREE_WHITE_SOLDIERS;
        result.confidence = 0.85;
        result.signal = SIGNAL_BUY;
        result.description = "Three White Soldiers - Strong bullish continuation";
        result.strength = STRENGTH_VERY_STRONG;
    }
    
    // Three Black Crows
    else if(IsThreeBlackCrows(candle1, candle2, candle3))
    {
        result.pattern = PATTERN_THREE_BLACK_CROWS;
        result.confidence = 0.85;
        result.signal = SIGNAL_SELL;
        result.description = "Three Black Crows - Strong bearish continuation";
        result.strength = STRENGTH_VERY_STRONG;
    }
    
    result.timestamp = candle3.time;
    return result;
}

//+------------------------------------------------------------------+
//| Pattern Recognition Helper Functions                           |
//+------------------------------------------------------------------+

bool CSignalGenerator::IsHammer(const SCandlestickData &candle)
{
    // Hammer: Small body at top, long lower shadow, little/no upper shadow
    double bodyRatio = candle.bodySize / candle.totalRange;
    double lowerShadowRatio = candle.lowerShadow / candle.totalRange;
    double upperShadowRatio = candle.upperShadow / candle.totalRange;
    
    return (bodyRatio <= 0.3 && lowerShadowRatio >= 0.6 && upperShadowRatio <= 0.1);
}

bool CSignalGenerator::IsShootingStar(const SCandlestickData &candle)
{
    // Shooting Star: Small body at bottom, long upper shadow, little/no lower shadow
    double bodyRatio = candle.bodySize / candle.totalRange;
    double upperShadowRatio = candle.upperShadow / candle.totalRange;
    double lowerShadowRatio = candle.lowerShadow / candle.totalRange;
    
    return (bodyRatio <= 0.3 && upperShadowRatio >= 0.6 && lowerShadowRatio <= 0.1);
}

bool CSignalGenerator::IsMarubozuBullish(const SCandlestickData &candle)
{
    // Bullish Marubozu: Large bullish body with little/no shadows
    double bodyRatio = candle.bodySize / candle.totalRange;
    double shadowRatio = (candle.upperShadow + candle.lowerShadow) / candle.totalRange;
    
    return (candle.isBullish && bodyRatio >= 0.9 && shadowRatio <= 0.1);
}

bool CSignalGenerator::IsMarubozuBearish(const SCandlestickData &candle)
{
    // Bearish Marubozu: Large bearish body with little/no shadows
    double bodyRatio = candle.bodySize / candle.totalRange;
    double shadowRatio = (candle.upperShadow + candle.lowerShadow) / candle.totalRange;
    
    return (candle.isBearish && bodyRatio >= 0.9 && shadowRatio <= 0.1);
}

bool CSignalGenerator::IsBullishEngulfing(const SCandlestickData &prev, const SCandlestickData &curr)
{
    // Bullish Engulfing: Bearish candle followed by larger bullish candle that engulfs it
    return (prev.isBearish && curr.isBullish && 
            curr.open < prev.close && curr.close > prev.open &&
            curr.bodySize > prev.bodySize);
}

bool CSignalGenerator::IsBearishEngulfing(const SCandlestickData &prev, const SCandlestickData &curr)
{
    // Bearish Engulfing: Bullish candle followed by larger bearish candle that engulfs it
    return (prev.isBullish && curr.isBearish && 
            curr.open > prev.close && curr.close < prev.open &&
            curr.bodySize > prev.bodySize);
}

bool CSignalGenerator::IsPiercingLine(const SCandlestickData &prev, const SCandlestickData &curr)
{
    // Piercing Line: Bearish candle followed by bullish candle that opens below and closes above midpoint
    double prevMidpoint = prev.open - (prev.bodySize / 2.0);
    return (prev.isBearish && curr.isBullish && 
            curr.open < prev.low && curr.close > prevMidpoint && curr.close < prev.open);
}

bool CSignalGenerator::IsDarkCloudCover(const SCandlestickData &prev, const SCandlestickData &curr)
{
    // Dark Cloud Cover: Bullish candle followed by bearish candle that opens above and closes below midpoint
    double prevMidpoint = prev.open + (prev.bodySize / 2.0);
    return (prev.isBullish && curr.isBearish && 
            curr.open > prev.high && curr.close < prevMidpoint && curr.close > prev.open);
}

bool CSignalGenerator::IsMorningStar(const SCandlestickData &first, const SCandlestickData &second, const SCandlestickData &third)
{
    // Morning Star: Bearish, small body (doji/spinning top), bullish
    return (first.isBearish && second.bodySize < first.bodySize * 0.5 && third.isBullish &&
            third.close > (first.open + first.close) / 2.0);
}

bool CSignalGenerator::IsEveningStar(const SCandlestickData &first, const SCandlestickData &second, const SCandlestickData &third)
{
    // Evening Star: Bullish, small body (doji/spinning top), bearish
    return (first.isBullish && second.bodySize < first.bodySize * 0.5 && third.isBearish &&
            third.close < (first.open + first.close) / 2.0);
}

bool CSignalGenerator::IsThreeWhiteSoldiers(const SCandlestickData &first, const SCandlestickData &second, const SCandlestickData &third)
{
    // Three White Soldiers: Three consecutive bullish candles with increasing closes
    return (first.isBullish && second.isBullish && third.isBullish &&
            second.close > first.close && third.close > second.close &&
            second.open > first.open && third.open > second.open);
}

bool CSignalGenerator::IsThreeBlackCrows(const SCandlestickData &first, const SCandlestickData &second, const SCandlestickData &third)
{
    // Three Black Crows: Three consecutive bearish candles with decreasing closes
    return (first.isBearish && second.isBearish && third.isBearish &&
            second.close < first.close && third.close < second.close &&
            second.open < first.open && third.open < second.open);
}

//+------------------------------------------------------------------+
//| Validate Pattern                                               |
//+------------------------------------------------------------------+
bool CSignalGenerator::ValidatePattern(const SPatternResult &pattern)
{
    // Check minimum confidence
    if(pattern.confidence < m_patternConfig.minConfidence)
        return false;
    
    // Check minimum strength
    if(pattern.strength < m_patternConfig.minStrength)
        return false;
    
    // Check trend confirmation if required
    if(m_patternConfig.requireTrendConfirmation)
    {
        if(!ValidatePatternTrendAlignment(pattern))
            return false;
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Validate Pattern Trend Alignment                              |
//+------------------------------------------------------------------+
bool CSignalGenerator::ValidatePatternTrendAlignment(const SPatternResult &pattern)
{
    // Use MA trend alignment if available
    if(UseMAFilter && m_advancedMAData.isInitialized)
    {
        if(pattern.signal == SIGNAL_BUY && m_advancedMAData.trendAlignment < -0.2)
            return false; // Bullish pattern in bearish trend
        
        if(pattern.signal == SIGNAL_SELL && m_advancedMAData.trendAlignment > 0.2)
            return false; // Bearish pattern in bullish trend
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Get Pattern Name                                              |
//+------------------------------------------------------------------+
string CSignalGenerator::GetPatternName(ENUM_CANDLESTICK_PATTERN pattern)
{
    switch(pattern)
    {
        case PATTERN_DOJI: return "Doji";
        case PATTERN_HAMMER: return "Hammer";
        case PATTERN_SHOOTING_STAR: return "Shooting Star";
        case PATTERN_MARUBOZU_BULLISH: return "Bullish Marubozu";
        case PATTERN_MARUBOZU_BEARISH: return "Bearish Marubozu";
        case PATTERN_BULLISH_ENGULFING: return "Bullish Engulfing";
        case PATTERN_BEARISH_ENGULFING: return "Bearish Engulfing";
        case PATTERN_PIERCING_LINE: return "Piercing Line";
        case PATTERN_DARK_CLOUD_COVER: return "Dark Cloud Cover";
        case PATTERN_MORNING_STAR: return "Morning Star";
        case PATTERN_EVENING_STAR: return "Evening Star";
        case PATTERN_THREE_WHITE_SOLDIERS: return "Three White Soldiers";
        case PATTERN_THREE_BLACK_CROWS: return "Three Black Crows";
        default: return "Unknown";
    }
}//+------------------------------------------------------------------+
//| Include time filter data                                       |
//+------------------------------------------------------------------+
#include "..\Data\TimeFilters.mqh"

//+------------------------------------------------------------------+
//| Time-based Filtering System                                    |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Time Filter Data                                               |
//+------------------------------------------------------------------+
STimeFilterConfig        m_timeConfig;
SMarketCondition         m_marketCondition;
STradingSession          m_sessions[5];
SNewsEvent               m_upcomingNews[];

//+------------------------------------------------------------------+
//| Initialize Time-based Filtering                               |
//+------------------------------------------------------------------+
void CSignalGenerator::InitializeTimeFiltering()
{
    // Configure time filter settings
    m_timeConfig.enableSessionFilter = true;
    m_timeConfig.enableNewsFilter = false; // Disabled by default (requires news feed)
    m_timeConfig.enableHolidayFilter = true;
    m_timeConfig.enableVolatilityFilter = true;
    
    // Session preferences
    m_timeConfig.allowAsianSession = true;
    m_timeConfig.allowEuropeanSession = true;
    m_timeConfig.allowAmericanSession = true;
    m_timeConfig.allowOverlapSessions = true;
    m_timeConfig.allowWeekendTrading = false;
    
    // Daily time restrictions
    m_timeConfig.dailyStartHour = 0;
    m_timeConfig.dailyStartMinute = 0;
    m_timeConfig.dailyEndHour = 23;
    m_timeConfig.dailyEndMinute = 59;
    
    // News settings
    m_timeConfig.newsAvoidanceMinutes = 30;
    m_timeConfig.maxAllowedNewsImpact = NEWS_IMPACT_MEDIUM;
    
    // Volatility settings
    m_timeConfig.maxVolatilityThreshold = 3.0;
    m_timeConfig.minVolatilityThreshold = 0.5;
    
    // Initialize trading sessions (GMT times)
    InitializeTradingSessions();
    
    // Initialize market condition
    m_marketCondition.currentSession = SESSION_UNKNOWN;
    m_marketCondition.currentVolatility = 1.0;
    m_marketCondition.currentSpread = 0.0;
    m_marketCondition.isNewsTime = false;
    m_marketCondition.isHoliday = false;
    m_marketCondition.isTradingAllowed = true;
    m_marketCondition.restrictionReason = "";
    m_marketCondition.lastUpdate = 0;
    
    m_logger.Info("Time-based filtering initialized");
}

//+------------------------------------------------------------------+
//| Initialize Trading Sessions                                    |
//+------------------------------------------------------------------+
void CSignalGenerator::InitializeTradingSessions()
{
    // Asian Session (Tokyo) - 23:00-08:00 GMT
    m_sessions[0].sessionName = "Asian";
    m_sessions[0].startHour = 23;
    m_sessions[0].startMinute = 0;
    m_sessions[0].endHour = 8;
    m_sessions[0].endMinute = 0;
    m_sessions[0].allowTrading = m_timeConfig.allowAsianSession;
    m_sessions[0].volatilityMultiplier = 0.8;
    m_sessions[0].spreadMultiplier = 1.2;
    
    // European Session (London) - 07:00-16:00 GMT
    m_sessions[1].sessionName = "European";
    m_sessions[1].startHour = 7;
    m_sessions[1].startMinute = 0;
    m_sessions[1].endHour = 16;
    m_sessions[1].endMinute = 0;
    m_sessions[1].allowTrading = m_timeConfig.allowEuropeanSession;
    m_sessions[1].volatilityMultiplier = 1.2;
    m_sessions[1].spreadMultiplier = 0.8;
    
    // American Session (New York) - 12:00-21:00 GMT
    m_sessions[2].sessionName = "American";
    m_sessions[2].startHour = 12;
    m_sessions[2].startMinute = 0;
    m_sessions[2].endHour = 21;
    m_sessions[2].endMinute = 0;
    m_sessions[2].allowTrading = m_timeConfig.allowAmericanSession;
    m_sessions[2].volatilityMultiplier = 1.3;
    m_sessions[2].spreadMultiplier = 0.9;
    
    // Asian-European Overlap - 07:00-08:00 GMT
    m_sessions[3].sessionName = "Asian-European Overlap";
    m_sessions[3].startHour = 7;
    m_sessions[3].startMinute = 0;
    m_sessions[3].endHour = 8;
    m_sessions[3].endMinute = 0;
    m_sessions[3].allowTrading = m_timeConfig.allowOverlapSessions;
    m_sessions[3].volatilityMultiplier = 1.4;
    m_sessions[3].spreadMultiplier = 0.7;
    
    // European-US Overlap - 12:00-16:00 GMT
    m_sessions[4].sessionName = "European-US Overlap";
    m_sessions[4].startHour = 12;
    m_sessions[4].startMinute = 0;
    m_sessions[4].endHour = 16;
    m_sessions[4].endMinute = 0;
    m_sessions[4].allowTrading = m_timeConfig.allowOverlapSessions;
    m_sessions[4].volatilityMultiplier = 1.5;
    m_sessions[4].spreadMultiplier = 0.6;
}

//+------------------------------------------------------------------+
//| Enhanced Passes Time Filter                                    |
//+------------------------------------------------------------------+
bool CSignalGenerator::PassesTimeFilter()
{
    // Update market condition
    UpdateMarketCondition();
    
    if(!m_marketCondition.isTradingAllowed)
    {
        m_logger.Debug(StringFormat("Time filter restriction: %s", m_marketCondition.restrictionReason));
        return false;
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Update Market Condition                                        |
//+------------------------------------------------------------------+
void CSignalGenerator::UpdateMarketCondition()
{
    datetime currentTime = TimeCurrent();
    
    // Update only if needed (every minute)
    if(currentTime - m_marketCondition.lastUpdate < 60)
        return;
    
    MqlDateTime timeStruct;
    TimeToStruct(currentTime, timeStruct);
    
    // Reset condition
    m_marketCondition.isTradingAllowed = true;
    m_marketCondition.restrictionReason = "";
    
    // Check session filter
    if(m_timeConfig.enableSessionFilter)
    {
        if(!CheckSessionFilter(timeStruct))
            return;
    }
    
    // Check daily time restrictions
    if(!CheckDailyTimeRestrictions(timeStruct))
        return;
    
    // Check weekend trading
    if(!CheckWeekendTrading(timeStruct))
        return;
    
    // Check holiday filter
    if(m_timeConfig.enableHolidayFilter)
    {
        if(!CheckHolidayFilter(timeStruct))
            return;
    }
    
    // Check volatility filter
    if(m_timeConfig.enableVolatilityFilter)
    {
        if(!CheckVolatilityFilter())
            return;
    }
    
    // Check news filter
    if(m_timeConfig.enableNewsFilter)
    {
        if(!CheckNewsFilter(currentTime))
            return;
    }
    
    m_marketCondition.lastUpdate = currentTime;
}

//+------------------------------------------------------------------+
//| Check Session Filter                                           |
//+------------------------------------------------------------------+
bool CSignalGenerator::CheckSessionFilter(const MqlDateTime &timeStruct)
{
    ENUM_TRADING_SESSION currentSession = GetCurrentSession(timeStruct);
    m_marketCondition.currentSession = currentSession;
    
    switch(currentSession)
    {
        case SESSION_ASIAN:
            if(!m_timeConfig.allowAsianSession)
            {
                m_marketCondition.isTradingAllowed = false;
                m_marketCondition.restrictionReason = "Asian session not allowed";
                return false;
            }
            break;
            
        case SESSION_EUROPEAN:
            if(!m_timeConfig.allowEuropeanSession)
            {
                m_marketCondition.isTradingAllowed = false;
                m_marketCondition.restrictionReason = "European session not allowed";
                return false;
            }
            break;
            
        case SESSION_AMERICAN:
            if(!m_timeConfig.allowAmericanSession)
            {
                m_marketCondition.isTradingAllowed = false;
                m_marketCondition.restrictionReason = "American session not allowed";
                return false;
            }
            break;
            
        case SESSION_OVERLAP_ASIAN_EUR:
        case SESSION_OVERLAP_EUR_US:
            if(!m_timeConfig.allowOverlapSessions)
            {
                m_marketCondition.isTradingAllowed = false;
                m_marketCondition.restrictionReason = "Overlap sessions not allowed";
                return false;
            }
            break;
            
        case SESSION_WEEKEND:
            if(!m_timeConfig.allowWeekendTrading)
            {
                m_marketCondition.isTradingAllowed = false;
                m_marketCondition.restrictionReason = "Weekend trading not allowed";
                return false;
            }
            break;
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Get Current Session                                            |
//+------------------------------------------------------------------+
ENUM_TRADING_SESSION CSignalGenerator::GetCurrentSession(const MqlDateTime &timeStruct)
{
    int currentHour = timeStruct.hour;
    int dayOfWeek = timeStruct.day_of_week;
    
    // Check for weekend
    if(dayOfWeek == 0 || dayOfWeek == 6) // Sunday or Saturday
        return SESSION_WEEKEND;
    
    // Check for overlaps first (more specific)
    if((currentHour >= 7 && currentHour < 8)) // Asian-European overlap
        return SESSION_OVERLAP_ASIAN_EUR;
    
    if((currentHour >= 12 && currentHour < 16)) // European-US overlap
        return SESSION_OVERLAP_EUR_US;
    
    // Check individual sessions
    if((currentHour >= 23) || (currentHour < 8)) // Asian session
        return SESSION_ASIAN;
    
    if(currentHour >= 7 && currentHour < 16) // European session
        return SESSION_EUROPEAN;
    
    if(currentHour >= 12 && currentHour < 21) // American session
        return SESSION_AMERICAN;
    
    return SESSION_UNKNOWN;
}

//+------------------------------------------------------------------+
//| Check Daily Time Restrictions                                 |
//+------------------------------------------------------------------+
bool CSignalGenerator::CheckDailyTimeRestrictions(const MqlDateTime &timeStruct)
{
    int currentMinutes = timeStruct.hour * 60 + timeStruct.min;
    int startMinutes = m_timeConfig.dailyStartHour * 60 + m_timeConfig.dailyStartMinute;
    int endMinutes = m_timeConfig.dailyEndHour * 60 + m_timeConfig.dailyEndMinute;
    
    if(startMinutes <= endMinutes)
    {
        // Normal day range
        if(currentMinutes < startMinutes || currentMinutes > endMinutes)
        {
            m_marketCondition.isTradingAllowed = false;
            m_marketCondition.restrictionReason = "Outside daily trading hours";
            return false;
        }
    }
    else
    {
        // Overnight range (e.g., 22:00 to 06:00)
        if(currentMinutes < startMinutes && currentMinutes > endMinutes)
        {
            m_marketCondition.isTradingAllowed = false;
            m_marketCondition.restrictionReason = "Outside daily trading hours";
            return false;
        }
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Check Weekend Trading                                          |
//+------------------------------------------------------------------+
bool CSignalGenerator::CheckWeekendTrading(const MqlDateTime &timeStruct)
{
    if(!m_timeConfig.allowWeekendTrading)
    {
        if(timeStruct.day_of_week == 0 || timeStruct.day_of_week == 6)
        {
            m_marketCondition.isTradingAllowed = false;
            m_marketCondition.restrictionReason = "Weekend trading not allowed";
            return false;
        }
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Check Holiday Filter                                          |
//+------------------------------------------------------------------+
bool CSignalGenerator::CheckHolidayFilter(const MqlDateTime &timeStruct)
{
    // Simple holiday check - can be expanded with holiday calendar
    
    // Christmas Day
    if(timeStruct.mon == 12 && timeStruct.day == 25)
    {
        m_marketCondition.isTradingAllowed = false;
        m_marketCondition.restrictionReason = "Christmas Day holiday";
        return false;
    }
    
    // New Year's Day
    if(timeStruct.mon == 1 && timeStruct.day == 1)
    {
        m_marketCondition.isTradingAllowed = false;
        m_marketCondition.restrictionReason = "New Year's Day holiday";
        return false;
    }
    
    // Add more holidays as needed
    
    return true;
}

//+------------------------------------------------------------------+
//| Check Volatility Filter                                       |
//+------------------------------------------------------------------+
bool CSignalGenerator::CheckVolatilityFilter()
{
    double currentVolatility = GetCurrentVolatility();
    m_marketCondition.currentVolatility = currentVolatility;
    
    if(currentVolatility > m_timeConfig.maxVolatilityThreshold)
    {
        m_marketCondition.isTradingAllowed = false;
        m_marketCondition.restrictionReason = StringFormat("Volatility too high: %.2f", currentVolatility);
        return false;
    }
    
    if(currentVolatility < m_timeConfig.minVolatilityThreshold)
    {
        m_marketCondition.isTradingAllowed = false;
        m_marketCondition.restrictionReason = StringFormat("Volatility too low: %.2f", currentVolatility);
        return false;
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Check News Filter                                             |
//+------------------------------------------------------------------+
bool CSignalGenerator::CheckNewsFilter(datetime currentTime)
{
    // This would require integration with a news feed
    // For now, implement basic time-based news avoidance
    
    MqlDateTime timeStruct;
    TimeToStruct(currentTime, timeStruct);
    
    // Avoid trading during typical news release times
    // Major news often released at :00 and :30 minutes
    if(timeStruct.min >= 0 && timeStruct.min <= m_timeConfig.newsAvoidanceMinutes)
    {
        // Check if this is a major news hour (8:30, 10:00, 14:00, 15:00 GMT)
        if(timeStruct.hour == 8 || timeStruct.hour == 10 || 
           timeStruct.hour == 14 || timeStruct.hour == 15)
        {
            m_marketCondition.isNewsTime = true;
            m_marketCondition.isTradingAllowed = false;
            m_marketCondition.restrictionReason = "News avoidance period";
            return false;
        }
    }
    
    m_marketCondition.isNewsTime = false;
    return true;
}

//+------------------------------------------------------------------+
//| Get Market Condition Summary                                  |
//+------------------------------------------------------------------+
string CSignalGenerator::GetMarketConditionSummary()
{
    string sessionName = "";
    switch(m_marketCondition.currentSession)
    {
        case SESSION_ASIAN: sessionName = "Asian"; break;
        case SESSION_EUROPEAN: sessionName = "European"; break;
        case SESSION_AMERICAN: sessionName = "American"; break;
        case SESSION_OVERLAP_ASIAN_EUR: sessionName = "Asian-EUR Overlap"; break;
        case SESSION_OVERLAP_EUR_US: sessionName = "EUR-US Overlap"; break;
        case SESSION_WEEKEND: sessionName = "Weekend"; break;
        default: sessionName = "Unknown"; break;
    }
    
    string summary = StringFormat("Market Condition - Session: %s | Volatility: %.2f | Spread: %.1f | News: %s | Trading: %s",
                                 sessionName, m_marketCondition.currentVolatility, m_marketCondition.currentSpread,
                                 m_marketCondition.isNewsTime ? "Yes" : "No",
                                 m_marketCondition.isTradingAllowed ? "Allowed" : "Restricted");
    
    if(!m_marketCondition.isTradingAllowed)
    {
        summary += " | Reason: " + m_marketCondition.restrictionReason;
    }
    
    return summary;
}

//+------------------------------------------------------------------+
//| Get Session Volatility Multiplier                             |
//+------------------------------------------------------------------+
double CSignalGenerator::GetSessionVolatilityMultiplier()
{
    for(int i = 0; i < 5; i++)
    {
        if(IsTimeInSession(m_sessions[i]))
        {
            return m_sessions[i].volatilityMultiplier;
        }
    }
    
    return 1.0; // Default multiplier
}

//+------------------------------------------------------------------+
//| Check if Time is in Session                                   |
//+------------------------------------------------------------------+
bool CSignalGenerator::IsTimeInSession(const STradingSession &session)
{
    MqlDateTime timeStruct;
    TimeToStruct(TimeCurrent(), timeStruct);
    
    int currentMinutes = timeStruct.hour * 60 + timeStruct.min;
    int startMinutes = session.startHour * 60 + session.startMinute;
    int endMinutes = session.endHour * 60 + session.endMinute;
    
    if(startMinutes <= endMinutes)
    {
        return (currentMinutes >= startMinutes && currentMinutes <= endMinutes);
    }
    else
    {
        // Overnight session
        return (currentMinutes >= startMinutes || currentMinutes <= endMinutes);
    }
}//+------------------------------------------------------------------+
//| Multi-factor Signal Strength Assessment System                 |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Signal Strength Components Structure                           |
//+------------------------------------------------------------------+
struct SSignalStrengthComponents
{
    double                maStrength;           // Moving average component
    double                candlestickStrength; // Candlestick pattern component
    double                timeStrength;         // Time-based component
    double                volatilityStrength;   // Volatility component
    double                trendStrength;        // Trend alignment component
    double                momentumStrength;     // Momentum component
    double                volumeStrength;       // Volume component (if available)
    double                correlationStrength;  // Cross-pair correlation
    double                overallStrength;      // Combined strength
    double                confidence;           // Confidence level
};

//+------------------------------------------------------------------+
//| Enhanced Get Signal Strength                                   |
//+------------------------------------------------------------------+
double CSignalGenerator::GetSignalStrength(ENUM_SIGNAL_TYPE signal)
{
    SSignalStrengthComponents components = CalculateSignalStrengthComponents(signal);
    return components.overallStrength;
}

//+------------------------------------------------------------------+
//| Calculate Signal Strength Components                           |
//+------------------------------------------------------------------+
SSignalStrengthComponents CSignalGenerator::CalculateSignalStrengthComponents(ENUM_SIGNAL_TYPE signal)
{
    SSignalStrengthComponents components;
    
    // Initialize all components
    components.maStrength = 0.0;
    components.candlestickStrength = 0.0;
    components.timeStrength = 0.0;
    components.volatilityStrength = 0.0;
    components.trendStrength = 0.0;
    components.momentumStrength = 0.0;
    components.volumeStrength = 0.0;
    components.correlationStrength = 0.0;
    components.overallStrength = 0.0;
    components.confidence = 0.0;
    
    if(signal == SIGNAL_NONE)
        return components;
    
    // Calculate individual strength components
    components.maStrength = CalculateMAStrength(signal);
    components.candlestickStrength = CalculateCandlestickStrength(signal);
    components.timeStrength = CalculateTimeStrength(signal);
    components.volatilityStrength = CalculateVolatilityStrength(signal);
    components.trendStrength = CalculateTrendStrength(signal);
    components.momentumStrength = CalculateMomentumStrength(signal);
    components.volumeStrength = CalculateVolumeStrength(signal);
    components.correlationStrength = CalculateCorrelationStrength(signal);
    
    // Calculate weighted overall strength
    components.overallStrength = CalculateWeightedStrength(components);
    
    // Calculate confidence level
    components.confidence = CalculateSignalConfidence(components);
    
    return components;
}

//+------------------------------------------------------------------+
//| Calculate MA Strength Component                                |
//+------------------------------------------------------------------+
double CSignalGenerator::CalculateMAStrength(ENUM_SIGNAL_TYPE signal)
{
    if(!UseMAFilter || !m_advancedMAData.isInitialized)
        return 0.5; // Neutral strength
    
    double strength = 0.5; // Base strength
    
    // Factor 1: Crossover strength
    if(MathAbs(m_advancedMAData.crossoverStrength) > 0)
    {
        double crossoverFactor = MathMin(MathAbs(m_advancedMAData.crossoverStrength) / 2.0, 0.3);
        if((signal == SIGNAL_BUY && m_advancedMAData.crossoverStrength > 0) ||
           (signal == SIGNAL_SELL && m_advancedMAData.crossoverStrength < 0))
        {
            strength += crossoverFactor;
        }
        else
        {
            strength -= crossoverFactor;
        }
    }
    
    // Factor 2: Trend alignment
    if(MathAbs(m_advancedMAData.trendAlignment) > 0)
    {
        double alignmentFactor = MathMin(MathAbs(m_advancedMAData.trendAlignment), 0.25);
        if((signal == SIGNAL_BUY && m_advancedMAData.trendAlignment > 0) ||
           (signal == SIGNAL_SELL && m_advancedMAData.trendAlignment < 0))
        {
            strength += alignmentFactor;
        }
        else
        {
            strength -= alignmentFactor;
        }
    }
    
    // Factor 3: MA separation
    if(ArraySize(m_advancedMAData.valueFast) >= 2 && ArraySize(m_advancedMAData.valueSlow) >= 2)
    {
        double separation = MathAbs(m_advancedMAData.valueFast[0] - m_advancedMAData.valueSlow[0]);
        double avgPrice = (m_advancedMAData.valueFast[0] + m_advancedMAData.valueSlow[0]) / 2.0;
        
        if(avgPrice > 0)
        {
            double separationPercent = (separation / avgPrice) * 100.0;
            double separationFactor = MathMin(separationPercent * 5.0, 0.2); // Max 0.2 contribution
            strength += separationFactor;
        }
    }
    
    return MathMax(0.0, MathMin(1.0, strength));
}

//+------------------------------------------------------------------+
//| Calculate Candlestick Strength Component                      |
//+------------------------------------------------------------------+
double CSignalGenerator::CalculateCandlestickStrength(ENUM_SIGNAL_TYPE signal)
{
    if(!UseCandlestickFilter)
        return 0.5; // Neutral strength
    
    // Use last pattern result if available
    if(m_lastPattern.pattern != PATTERN_NONE && m_lastPattern.signal == signal)
    {
        double baseStrength = m_lastPattern.confidence;
        
        // Adjust based on pattern strength
        switch(m_lastPattern.strength)
        {
            case STRENGTH_WEAK:
                baseStrength *= 0.7;
                break;
            case STRENGTH_MODERATE:
                baseStrength *= 0.85;
                break;
            case STRENGTH_STRONG:
                baseStrength *= 1.0;
                break;
            case STRENGTH_VERY_STRONG:
                baseStrength *= 1.15;
                break;
        }
        
        return MathMax(0.0, MathMin(1.0, baseStrength));
    }
    
    // If no pattern or pattern doesn't match signal, check basic candle properties
    if(ArraySize(m_candleData) >= 2)
    {
        SCandlestickData currentCandle = m_candleData[1];
        
        if(signal == SIGNAL_BUY && currentCandle.isBullish)
        {
            double bodyRatio = currentCandle.bodySize / currentCandle.totalRange;
            return 0.5 + (bodyRatio * 0.3); // 0.5 to 0.8 range
        }
        else if(signal == SIGNAL_SELL && currentCandle.isBearish)
        {
            double bodyRatio = currentCandle.bodySize / currentCandle.totalRange;
            return 0.5 + (bodyRatio * 0.3); // 0.5 to 0.8 range
        }
    }
    
    return 0.4; // Slightly negative if pattern doesn't support signal
}

//+------------------------------------------------------------------+
//| Calculate Time Strength Component                             |
//+------------------------------------------------------------------+
double CSignalGenerator::CalculateTimeStrength(ENUM_SIGNAL_TYPE signal)
{
    double strength = 0.5; // Base strength
    
    // Factor 1: Trading session
    ENUM_TRADING_SESSION currentSession = m_marketCondition.currentSession;
    switch(currentSession)
    {
        case SESSION_OVERLAP_EUR_US:
            strength += 0.3; // Highest volatility and volume
            break;
        case SESSION_OVERLAP_ASIAN_EUR:
            strength += 0.2;
            break;
        case SESSION_EUROPEAN:
        case SESSION_AMERICAN:
            strength += 0.1;
            break;
        case SESSION_ASIAN:
            strength += 0.05;
            break;
        case SESSION_WEEKEND:
            strength -= 0.3;
            break;
    }
    
    // Factor 2: Time of day (avoid low liquidity periods)
    MqlDateTime timeStruct;
    TimeToStruct(TimeCurrent(), timeStruct);
    
    if(timeStruct.hour >= 22 || timeStruct.hour <= 2) // Low liquidity hours
    {
        strength -= 0.2;
    }
    else if(timeStruct.hour >= 8 && timeStruct.hour <= 17) // High liquidity hours
    {
        strength += 0.1;
    }
    
    // Factor 3: Day of week
    switch(timeStruct.day_of_week)
    {
        case 1: // Monday
            strength += 0.05; // Good volatility after weekend
            break;
        case 2: // Tuesday
        case 3: // Wednesday
        case 4: // Thursday
            strength += 0.1; // Best trading days
            break;
        case 5: // Friday
            strength -= 0.05; // Position squaring
            break;
    }
    
    return MathMax(0.0, MathMin(1.0, strength));
}

//+------------------------------------------------------------------+
//| Calculate Volatility Strength Component                       |
//+------------------------------------------------------------------+
double CSignalGenerator::CalculateVolatilityStrength(ENUM_SIGNAL_TYPE signal)
{
    double currentVolatility = m_marketCondition.currentVolatility;
    
    // Optimal volatility range: 1.0 - 2.0
    double strength = 0.5;
    
    if(currentVolatility >= 1.0 && currentVolatility <= 2.0)
    {
        // Optimal range
        strength = 0.8 + (0.2 * (2.0 - MathAbs(currentVolatility - 1.5)) / 0.5);
    }
    else if(currentVolatility < 1.0)
    {
        // Low volatility - reduce strength
        strength = 0.3 + (currentVolatility * 0.5);
    }
    else if(currentVolatility > 2.0)
    {
        // High volatility - reduce strength due to noise
        strength = 0.8 - MathMin((currentVolatility - 2.0) * 0.2, 0.4);
    }
    
    return MathMax(0.0, MathMin(1.0, strength));
}

//+------------------------------------------------------------------+
//| Calculate Trend Strength Component                            |
//+------------------------------------------------------------------+
double CSignalGenerator::CalculateTrendStrength(ENUM_SIGNAL_TYPE signal)
{
    double strength = 0.5; // Base strength
    
    // Use MA trend alignment if available
    if(UseMAFilter && m_advancedMAData.isInitialized)
    {
        double trendAlignment = m_advancedMAData.trendAlignment;
        
        if((signal == SIGNAL_BUY && trendAlignment > 0) ||
           (signal == SIGNAL_SELL && trendAlignment < 0))
        {
            // Signal aligns with trend
            strength += MathAbs(trendAlignment) * 0.4;
        }
        else
        {
            // Signal against trend
            strength -= MathAbs(trendAlignment) * 0.3;
        }
    }
    
    // Additional trend analysis using price action
    double trendScore = CalculatePriceTrendScore();
    if((signal == SIGNAL_BUY && trendScore > 0) ||
       (signal == SIGNAL_SELL && trendScore < 0))
    {
        strength += MathAbs(trendScore) * 0.2;
    }
    else
    {
        strength -= MathAbs(trendScore) * 0.15;
    }
    
    return MathMax(0.0, MathMin(1.0, strength));
}

//+------------------------------------------------------------------+
//| Calculate Momentum Strength Component                         |
//+------------------------------------------------------------------+
double CSignalGenerator::CalculateMomentumStrength(ENUM_SIGNAL_TYPE signal)
{
    // Simple momentum calculation using recent price changes
    double closes[];
    if(CopyClose(_Symbol, PERIOD_CURRENT, 0, 5, closes) != 5)
        return 0.5;
    
    ArraySetAsSeries(closes, true);
    
    // Calculate short-term momentum
    double momentum1 = closes[0] - closes[1];
    double momentum2 = closes[1] - closes[2];
    double momentum3 = closes[2] - closes[3];
    
    double avgMomentum = (momentum1 + momentum2 + momentum3) / 3.0;
    double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
    double normalizedMomentum = avgMomentum / (point * 10); // Normalize to 10 pips
    
    double strength = 0.5;
    
    if((signal == SIGNAL_BUY && normalizedMomentum > 0) ||
       (signal == SIGNAL_SELL && normalizedMomentum < 0))
    {
        strength += MathMin(MathAbs(normalizedMomentum) * 0.3, 0.3);
    }
    else
    {
        strength -= MathMin(MathAbs(normalizedMomentum) * 0.2, 0.2);
    }
    
    return MathMax(0.0, MathMin(1.0, strength));
}

//+------------------------------------------------------------------+
//| Calculate Volume Strength Component                           |
//+------------------------------------------------------------------+
double CSignalGenerator::CalculateVolumeStrength(ENUM_SIGNAL_TYPE signal)
{
    // Volume analysis (if tick volume is available)
    long volumes[];
    if(CopyTickVolume(_Symbol, PERIOD_CURRENT, 0, 5, volumes) != 5)
        return 0.5; // Neutral if no volume data
    
    ArraySetAsSeries(volumes, true);
    
    // Calculate average volume
    long avgVolume = (volumes[1] + volumes[2] + volumes[3] + volumes[4]) / 4;
    long currentVolume = volumes[0];
    
    double volumeRatio = (double)currentVolume / (double)avgVolume;
    
    double strength = 0.5;
    
    // Higher volume generally supports the signal
    if(volumeRatio > 1.2) // 20% above average
    {
        strength += MathMin((volumeRatio - 1.0) * 0.3, 0.3);
    }
    else if(volumeRatio < 0.8) // 20% below average
    {
        strength -= (1.0 - volumeRatio) * 0.2;
    }
    
    return MathMax(0.0, MathMin(1.0, strength));
}

//+------------------------------------------------------------------+
//| Calculate Correlation Strength Component                      |
//+------------------------------------------------------------------+
double CSignalGenerator::CalculateCorrelationStrength(ENUM_SIGNAL_TYPE signal)
{
    // This would analyze correlation with related currency pairs
    // For now, return neutral strength
    return 0.5;
}

//+------------------------------------------------------------------+
//| Calculate Weighted Overall Strength                           |
//+------------------------------------------------------------------+
double CSignalGenerator::CalculateWeightedStrength(const SSignalStrengthComponents &components)
{
    // Define weights for each component
    double maWeight = UseMAFilter ? 0.25 : 0.0;
    double candlestickWeight = UseCandlestickFilter ? 0.20 : 0.0;
    double timeWeight = 0.15;
    double volatilityWeight = 0.10;
    double trendWeight = 0.15;
    double momentumWeight = 0.10;
    double volumeWeight = 0.05;
    double correlationWeight = 0.0; // Not implemented yet
    
    // Normalize weights
    double totalWeight = maWeight + candlestickWeight + timeWeight + volatilityWeight + 
                        trendWeight + momentumWeight + volumeWeight + correlationWeight;
    
    if(totalWeight == 0)
        return 0.5;
    
    // Calculate weighted average
    double weightedSum = (components.maStrength * maWeight +
                         components.candlestickStrength * candlestickWeight +
                         components.timeStrength * timeWeight +
                         components.volatilityStrength * volatilityWeight +
                         components.trendStrength * trendWeight +
                         components.momentumStrength * momentumWeight +
                         components.volumeStrength * volumeWeight +
                         components.correlationStrength * correlationWeight);
    
    return weightedSum / totalWeight;
}

//+------------------------------------------------------------------+
//| Calculate Signal Confidence                                   |
//+------------------------------------------------------------------+
double CSignalGenerator::CalculateSignalConfidence(const SSignalStrengthComponents &components)
{
    // Confidence based on consistency across components
    double strengths[] = {
        components.maStrength,
        components.candlestickStrength,
        components.timeStrength,
        components.volatilityStrength,
        components.trendStrength,
        components.momentumStrength,
        components.volumeStrength
    };
    
    int activeComponents = 0;
    double sumStrengths = 0.0;
    double sumSquaredDeviations = 0.0;
    
    // Calculate mean of active components
    for(int i = 0; i < ArraySize(strengths); i++)
    {
        if(strengths[i] > 0.0) // Only count active components
        {
            sumStrengths += strengths[i];
            activeComponents++;
        }
    }
    
    if(activeComponents == 0)
        return 0.0;
    
    double meanStrength = sumStrengths / activeComponents;
    
    // Calculate standard deviation
    for(int i = 0; i < ArraySize(strengths); i++)
    {
        if(strengths[i] > 0.0)
        {
            double deviation = strengths[i] - meanStrength;
            sumSquaredDeviations += deviation * deviation;
        }
    }
    
    double standardDeviation = MathSqrt(sumSquaredDeviations / activeComponents);
    
    // Confidence is higher when components agree (low standard deviation)
    double confidence = 1.0 - (standardDeviation * 2.0); // Scale standard deviation
    confidence = MathMax(0.0, MathMin(1.0, confidence));
    
    // Boost confidence for high overall strength
    if(components.overallStrength > 0.7)
    {
        confidence += (components.overallStrength - 0.7) * 0.5;
    }
    
    return MathMax(0.0, MathMin(1.0, confidence));
}

//+------------------------------------------------------------------+
//| Calculate Price Trend Score                                   |
//+------------------------------------------------------------------+
double CSignalGenerator::CalculatePriceTrendScore()
{
    double closes[];
    if(CopyClose(_Symbol, PERIOD_CURRENT, 0, 10, closes) != 10)
        return 0.0;
    
    ArraySetAsSeries(closes, true);
    
    // Simple trend score based on price progression
    int upMoves = 0;
    int downMoves = 0;
    
    for(int i = 0; i < 9; i++)
    {
        if(closes[i] > closes[i + 1])
            upMoves++;
        else if(closes[i] < closes[i + 1])
            downMoves++;
    }
    
    // Return score between -1 and 1
    return (double)(upMoves - downMoves) / 9.0;
}

//+------------------------------------------------------------------+
//| Get Signal Strength Summary                                   |
//+------------------------------------------------------------------+
string CSignalGenerator::GetSignalStrengthSummary(ENUM_SIGNAL_TYPE signal)
{
    SSignalStrengthComponents components = CalculateSignalStrengthComponents(signal);
    
    string summary = StringFormat("Signal Strength Analysis for %s:\n", 
                                 signal == SIGNAL_BUY ? "BUY" : "SELL");
    summary += StringFormat("MA: %.2f | Candle: %.2f | Time: %.2f | Volatility: %.2f\n",
                           components.maStrength, components.candlestickStrength,
                           components.timeStrength, components.volatilityStrength);
    summary += StringFormat("Trend: %.2f | Momentum: %.2f | Volume: %.2f\n",
                           components.trendStrength, components.momentumStrength,
                           components.volumeStrength);
    summary += StringFormat("Overall: %.2f | Confidence: %.2f",
                           components.overallStrength, components.confidence);
    
    return summary;
}//+------------------------------------------------------------------+
//| Entry Delay and Randomization System                           |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Entry Timing Control Structure                                 |
//+------------------------------------------------------------------+
struct SEntryTimingControl
{
    datetime              nextAllowedEntry;
    datetime              lastSignalTime;
    datetime              lastEntryTime;
    int                   currentDelay;
    int                   consecutiveSignals;
    bool                  delayActive;
    string                delayReason;
};

//+------------------------------------------------------------------+
//| Signal Randomization Configuration                             |
//+------------------------------------------------------------------+
struct SSignalRandomization
{
    bool                  enableRandomDelay;
    bool                  enableSignalSkipping;
    bool                  enableEntryPriceRandomization;
    int                   minDelay;
    int                   maxDelay;
    double                skipProbability;
    double                priceRandomizationPips;
    int                   randomSeed;
};

//+------------------------------------------------------------------+
//| Entry timing and randomization data                           |
//+------------------------------------------------------------------+
SEntryTimingControl      m_entryTiming;
SSignalRandomization     m_randomization;

//+------------------------------------------------------------------+
//| Initialize Entry Timing Controls                              |
//+------------------------------------------------------------------+
void CSignalGenerator::InitializeEntryTiming()
{
    // Initialize entry timing control
    m_entryTiming.nextAllowedEntry = 0;
    m_entryTiming.lastSignalTime = 0;
    m_entryTiming.lastEntryTime = 0;
    m_entryTiming.currentDelay = 0;
    m_entryTiming.consecutiveSignals = 0;
    m_entryTiming.delayActive = false;
    m_entryTiming.delayReason = "";
    
    // Initialize randomization settings
    m_randomization.enableRandomDelay = RandomizeDelay;
    m_randomization.enableSignalSkipping = false; // Could be a parameter
    m_randomization.enableEntryPriceRandomization = false; // Could be a parameter
    m_randomization.minDelay = 1;
    m_randomization.maxDelay = MaxDelay;
    m_randomization.skipProbability = 0.1; // 10% chance to skip signal
    m_randomization.priceRandomizationPips = 2.0; // ±2 pips
    m_randomization.randomSeed = (int)TimeCurrent();
    
    // Seed random number generator
    MathSrand(m_randomization.randomSeed);
    
    m_logger.Info("Entry timing controls initialized");
}

//+------------------------------------------------------------------+
//| Enhanced Passes Delay Filter                                  |
//+------------------------------------------------------------------+
bool CSignalGenerator::PassesDelayFilter()
{
    datetime currentTime = TimeCurrent();
    
    // Check if delay is active
    if(m_entryTiming.delayActive)
    {
        if(currentTime < m_entryTiming.nextAllowedEntry)
        {
            m_logger.Debug(StringFormat("Entry delayed: %s (remaining: %d seconds)",
                                       m_entryTiming.delayReason,
                                       (int)(m_entryTiming.nextAllowedEntry - currentTime)));
            return false;
        }
        else
        {
            // Delay period expired
            m_entryTiming.delayActive = false;
            m_entryTiming.delayReason = "";
            m_logger.Debug("Entry delay period expired");
        }
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Enhanced Apply Entry Delay                                    |
//+------------------------------------------------------------------+
void CSignalGenerator::ApplyEntryDelay()
{
    if(!UseEntryDelay)
        return;
    
    datetime currentTime = TimeCurrent();
    int delaySeconds = CalculateDelayDuration();
    
    m_entryTiming.nextAllowedEntry = currentTime + delaySeconds;
    m_entryTiming.currentDelay = delaySeconds;
    m_entryTiming.delayActive = true;
    m_entryTiming.delayReason = "Standard entry delay";
    
    m_logger.Debug(StringFormat("Entry delay applied: %d seconds", delaySeconds));
}

//+------------------------------------------------------------------+
//| Calculate Delay Duration                                       |
//+------------------------------------------------------------------+
int CSignalGenerator::CalculateDelayDuration()
{
    int delay = MaxDelay;
    
    if(m_randomization.enableRandomDelay && MaxDelay > 0)
    {
        // Random delay between min and max
        int range = m_randomization.maxDelay - m_randomization.minDelay + 1;
        delay = m_randomization.minDelay + (MathRand() % range);
    }
    
    // Apply adaptive delay based on market conditions
    delay = ApplyAdaptiveDelay(delay);
    
    return delay;
}

//+------------------------------------------------------------------+
//| Apply Adaptive Delay Based on Market Conditions               |
//+------------------------------------------------------------------+
int CSignalGenerator::ApplyAdaptiveDelay(int baseDelay)
{
    double multiplier = 1.0;
    
    // Increase delay during high volatility
    if(m_marketCondition.currentVolatility > 2.0)
    {
        multiplier *= 1.5;
        m_entryTiming.delayReason = "High volatility delay";
    }
    
    // Increase delay during news times
    if(m_marketCondition.isNewsTime)
    {
        multiplier *= 2.0;
        m_entryTiming.delayReason = "News avoidance delay";
    }
    
    // Increase delay for consecutive signals (prevent overtrading)
    if(m_entryTiming.consecutiveSignals > 3)
    {
        multiplier *= (1.0 + (m_entryTiming.consecutiveSignals - 3) * 0.2);
        m_entryTiming.delayReason = "Consecutive signal delay";
    }
    
    // Reduce delay during optimal trading sessions
    if(m_marketCondition.currentSession == SESSION_OVERLAP_EUR_US)
    {
        multiplier *= 0.7;
    }
    
    int adaptedDelay = (int)(baseDelay * multiplier);
    return MathMax(0, MathMin(adaptedDelay, MaxDelay * 3)); // Cap at 3x max delay
}

//+------------------------------------------------------------------+
//| Check Signal Randomization                                    |
//+------------------------------------------------------------------+
bool CSignalGenerator::PassesSignalRandomization(ENUM_SIGNAL_TYPE signal)
{
    // Signal skipping randomization
    if(m_randomization.enableSignalSkipping)
    {
        double randomValue = (double)MathRand() / 32767.0; // Normalize to 0-1
        if(randomValue < m_randomization.skipProbability)
        {
            m_logger.Debug("Signal randomly skipped");
            return false;
        }
    }
    
    // Additional randomization based on signal strength
    SSignalStrengthComponents components = CalculateSignalStrengthComponents(signal);
    
    // Lower strength signals have higher chance of being skipped
    if(components.overallStrength < 0.6)
    {
        double skipChance = (0.6 - components.overallStrength) * 0.3; // Up to 18% skip chance
        double randomValue = (double)MathRand() / 32767.0;
        
        if(randomValue < skipChance)
        {
            m_logger.Debug(StringFormat("Weak signal randomly skipped (strength: %.2f)", 
                                       components.overallStrength));
            return false;
        }
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Apply Entry Price Randomization                               |
//+------------------------------------------------------------------+
double CSignalGenerator::ApplyEntryPriceRandomization(double basePrice, ENUM_SIGNAL_TYPE signal)
{
    if(!m_randomization.enableEntryPriceRandomization)
        return basePrice;
    
    double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
    double maxRandomization = m_randomization.priceRandomizationPips * point;
    
    // Random value between -1 and 1
    double randomFactor = ((double)MathRand() / 16383.5) - 1.0;
    double priceAdjustment = randomFactor * maxRandomization;
    
    double adjustedPrice = basePrice + priceAdjustment;
    
    // Ensure price is still reasonable
    double currentBid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
    double currentAsk = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
    
    if(signal == SIGNAL_BUY)
    {
        adjustedPrice = MathMax(adjustedPrice, currentAsk - maxRandomization);
        adjustedPrice = MathMin(adjustedPrice, currentAsk + maxRandomization);
    }
    else if(signal == SIGNAL_SELL)
    {
        adjustedPrice = MathMax(adjustedPrice, currentBid - maxRandomization);
        adjustedPrice = MathMin(adjustedPrice, currentBid + maxRandomization);
    }
    
    if(MathAbs(adjustedPrice - basePrice) > point)
    {
        m_logger.Debug(StringFormat("Entry price randomized: %.5f -> %.5f", basePrice, adjustedPrice));
    }
    
    return adjustedPrice;
}

//+------------------------------------------------------------------+
//| Update Entry Timing Statistics                                |
//+------------------------------------------------------------------+
void CSignalGenerator::UpdateEntryTimingStats(ENUM_SIGNAL_TYPE signal)
{
    datetime currentTime = TimeCurrent();
    
    // Update signal timing
    if(signal != SIGNAL_NONE)
    {
        if(currentTime - m_entryTiming.lastSignalTime < 300) // Within 5 minutes
        {
            m_entryTiming.consecutiveSignals++;
        }
        else
        {
            m_entryTiming.consecutiveSignals = 1;
        }
        
        m_entryTiming.lastSignalTime = currentTime;
    }
}

//+------------------------------------------------------------------+
//| Update Entry Execution Statistics                             |
//+------------------------------------------------------------------+
void CSignalGenerator::UpdateEntryExecutionStats()
{
    m_entryTiming.lastEntryTime = TimeCurrent();
    m_entryTiming.consecutiveSignals = 0; // Reset after successful entry
}

//+------------------------------------------------------------------+
//| Apply Smart Entry Delay                                       |
//+------------------------------------------------------------------+
void CSignalGenerator::ApplySmartEntryDelay(ENUM_SIGNAL_TYPE signal, double signalStrength)
{
    if(!UseEntryDelay)
        return;
    
    // Calculate base delay
    int baseDelay = CalculateDelayDuration();
    
    // Adjust delay based on signal strength
    double strengthMultiplier = 1.0;
    
    if(signalStrength > 0.8)
    {
        // Strong signals get reduced delay
        strengthMultiplier = 0.5;
        m_entryTiming.delayReason = "Strong signal - reduced delay";
    }
    else if(signalStrength < 0.5)
    {
        // Weak signals get increased delay
        strengthMultiplier = 1.5;
        m_entryTiming.delayReason = "Weak signal - increased delay";
    }
    
    // Apply market condition adjustments
    strengthMultiplier *= GetMarketConditionDelayMultiplier();
    
    int finalDelay = (int)(baseDelay * strengthMultiplier);
    finalDelay = MathMax(0, MathMin(finalDelay, MaxDelay * 2));
    
    datetime currentTime = TimeCurrent();
    m_entryTiming.nextAllowedEntry = currentTime + finalDelay;
    m_entryTiming.currentDelay = finalDelay;
    m_entryTiming.delayActive = true;
    
    m_logger.Debug(StringFormat("Smart entry delay applied: %d seconds (strength: %.2f, multiplier: %.2f)",
                                finalDelay, signalStrength, strengthMultiplier));
}

//+------------------------------------------------------------------+
//| Get Market Condition Delay Multiplier                         |
//+------------------------------------------------------------------+
double CSignalGenerator::GetMarketConditionDelayMultiplier()
{
    double multiplier = 1.0;
    
    // Session-based adjustments
    switch(m_marketCondition.currentSession)
    {
        case SESSION_OVERLAP_EUR_US:
            multiplier *= 0.7; // Reduce delay during high activity
            break;
        case SESSION_ASIAN:
            multiplier *= 1.3; // Increase delay during low activity
            break;
        case SESSION_WEEKEND:
            multiplier *= 2.0; // Significant delay during weekend
            break;
    }
    
    // Volatility-based adjustments
    if(m_marketCondition.currentVolatility > 2.5)
    {
        multiplier *= 1.5; // Increase delay during extreme volatility
    }
    else if(m_marketCondition.currentVolatility < 0.5)
    {
        multiplier *= 1.2; // Slight increase during low volatility
    }
    
    return multiplier;
}

//+------------------------------------------------------------------+
//| Check Minimum Time Between Entries                            |
//+------------------------------------------------------------------+
bool CSignalGenerator::CheckMinimumEntryInterval()
{
    if(MinTimeBetweenCSTrades <= 0)
        return true;
    
    datetime currentTime = TimeCurrent();
    int minInterval = MinTimeBetweenCSTrades * 60; // Convert minutes to seconds
    
    if(currentTime - m_entryTiming.lastEntryTime < minInterval)
    {
        m_logger.Debug(StringFormat("Minimum entry interval not met: %d seconds remaining",
                                   (int)(minInterval - (currentTime - m_entryTiming.lastEntryTime))));
        return false;
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Get Entry Timing Statistics                                   |
//+------------------------------------------------------------------+
string CSignalGenerator::GetEntryTimingStats()
{
    datetime currentTime = TimeCurrent();
    
    string stats = StringFormat("Entry Timing Stats:\n");
    stats += StringFormat("Delay Active: %s", m_entryTiming.delayActive ? "Yes" : "No");
    
    if(m_entryTiming.delayActive)
    {
        int remaining = (int)(m_entryTiming.nextAllowedEntry - currentTime);
        stats += StringFormat(" (%d sec remaining)", remaining);
        stats += StringFormat("\nDelay Reason: %s", m_entryTiming.delayReason);
    }
    
    stats += StringFormat("\nCurrent Delay: %d sec", m_entryTiming.currentDelay);
    stats += StringFormat("\nConsecutive Signals: %d", m_entryTiming.consecutiveSignals);
    
    if(m_entryTiming.lastSignalTime > 0)
    {
        int timeSinceSignal = (int)(currentTime - m_entryTiming.lastSignalTime);
        stats += StringFormat("\nLast Signal: %d sec ago", timeSinceSignal);
    }
    
    if(m_entryTiming.lastEntryTime > 0)
    {
        int timeSinceEntry = (int)(currentTime - m_entryTiming.lastEntryTime);
        stats += StringFormat("\nLast Entry: %d sec ago", timeSinceEntry);
    }
    
    return stats;
}

//+------------------------------------------------------------------+
//| Reset Entry Timing Controls                                   |
//+------------------------------------------------------------------+
void CSignalGenerator::ResetEntryTiming()
{
    m_entryTiming.nextAllowedEntry = 0;
    m_entryTiming.currentDelay = 0;
    m_entryTiming.consecutiveSignals = 0;
    m_entryTiming.delayActive = false;
    m_entryTiming.delayReason = "";
    
    m_logger.Info("Entry timing controls reset");
}
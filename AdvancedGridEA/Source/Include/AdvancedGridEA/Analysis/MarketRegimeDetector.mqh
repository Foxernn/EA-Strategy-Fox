//+------------------------------------------------------------------+
//|                                MarketRegimeDetector.mqh        |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Market regime detection for trending, ranging, and volatile states |
//+------------------------------------------------------------------+

#ifndef MARKET_REGIME_DETECTOR_MQH
#define MARKET_REGIME_DETECTOR_MQH

#include "..\Data\MarketRegimeData.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Market Regime Detector Class                                   |
//+------------------------------------------------------------------+
class CMarketRegimeDetector
{
private:
    CLogger*              m_logger;
    SRegimeDetectionConfig m_config;
    SMarketCondition      m_currentCondition;
    SRegimeStatistics     m_statistics;
    SMarketMicrostructure m_microstructure;
    
    // Historical regime data
    ENUM_MARKET_REGIME   m_regimeHistory[];
    double                m_confidenceHistory[];
    datetime              m_timeHistory[];
    int                   m_historySize;
    
    // Market data
    double                m_prices[];
    double                m_highs[];
    double                m_lows[];
    double                m_volumes[];
    int                   m_dataSize;
    
    // Technical indicators
    int                   m_atrHandle;
    int                   m_adxHandle;
    int                   m_rsiHandle;
    int                   m_macdHandle;
    
public:
                         CMarketRegimeDetector(CLogger* logger);
                        ~CMarketRegimeDetector();
    
    bool                  Initialize();
    void                  UpdateRegimeDetection();
    
    // Main analysis methods
    ENUM_MARKET_REGIME   DetectCurrentRegime();
    double                CalculateRegimeConfidence(ENUM_MARKET_REGIME regime);
    void                  AnalyzeMarketCondition();
    
    // Specific regime detection
    bool                  IsTrendingMarket();
    bool                  IsRangingMarket();
    bool                  IsVolatileMarket();
    bool                  IsBreakoutMarket();
    bool                  IsReversalMarket();
    
    // Trend analysis
    double                CalculateTrendStrength();
    double                CalculateTrendSlope();
    double                CalculateTrendR2();
    ENUM_SIGNAL_TYPE     GetTrendDirection();
    
    // Range analysis
    void                  IdentifyRangeBounds();
    double                CalculateRangeSize();
    bool                  IsNearRangeBreakout();
    
    // Volatility analysis
    double                CalculateVolatility();
    double                CalculateVolatilityPercentile();
    bool                  IsVolatilityExpanding();
    
    // Support/Resistance analysis
    void                  FindKeyLevels();
    bool                  IsNearKeyLevel(double price, double tolerance = 0.001);
    
    // Market microstructure
    void                  AnalyzeMicrostructure();
    void                  AnalyzePriceAction();
    void                  AnalyzeVolumeProfile();
    
    // Getters
    SMarketCondition      GetCurrentCondition() const { return m_currentCondition; }
    SRegimeStatistics     GetStatistics() const { return m_statistics; }
    SMarketMicrostructure GetMicrostructure() const { return m_microstructure; }
    
    // Configuration
    void                  SetConfiguration(const SRegimeDetectionConfig &config);
    SRegimeDetectionConfig GetConfiguration() const { return m_config; }
    
    // Reporting
    string                GetRegimeReport();
    string                GetRegimeSummary();
    string                GetStatisticsReport();
    
private:
    void                  InitializeConfiguration();
    void                  InitializeIndicators();
    void                  UpdateMarketData();
    void                  UpdateStatistics();
    void                  UpdateHistory(ENUM_MARKET_REGIME regime, double confidence);
    
    // Helper methods
    double                CalculateLinearRegression(const double &data[], int period, double &r2);
    double                CalculateStandardDeviation(const double &data[], int period);
    double                CalculatePercentile(const double &data[], int period, double percentile);
    bool                  IsDataValid();
    
    // Regime validation
    bool                  ValidateRegimeChange(ENUM_MARKET_REGIME newRegime);
    void                  LogRegimeChange(ENUM_MARKET_REGIME oldRegime, ENUM_MARKET_REGIME newRegime);
    
    // Technical analysis helpers
    double                GetIndicatorValue(int handle, int buffer = 0, int shift = 0);
    double                CalculateRSI(int period);
    double                CalculateADX(int period);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CMarketRegimeDetector::CMarketRegimeDetector(CLogger* logger)
{
    m_logger = logger;
    m_historySize = 1000;
    m_dataSize = 200;
    
    // Initialize arrays
    ArrayResize(m_regimeHistory, 0);
    ArrayResize(m_confidenceHistory, 0);
    ArrayResize(m_timeHistory, 0);
    ArrayResize(m_prices, m_dataSize);
    ArrayResize(m_highs, m_dataSize);
    ArrayResize(m_lows, m_dataSize);
    ArrayResize(m_volumes, m_dataSize);
    
    // Initialize structures
    ZeroMemory(m_currentCondition);
    ZeroMemory(m_statistics);
    ZeroMemory(m_microstructure);
    
    // Initialize handles
    m_atrHandle = INVALID_HANDLE;
    m_adxHandle = INVALID_HANDLE;
    m_rsiHandle = INVALID_HANDLE;
    m_macdHandle = INVALID_HANDLE;
    
    InitializeConfiguration();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CMarketRegimeDetector::~CMarketRegimeDetector()
{
    // Release indicator handles
    if(m_atrHandle != INVALID_HANDLE)
        IndicatorRelease(m_atrHandle);
    if(m_adxHandle != INVALID_HANDLE)
        IndicatorRelease(m_adxHandle);
    if(m_rsiHandle != INVALID_HANDLE)
        IndicatorRelease(m_rsiHandle);
    if(m_macdHandle != INVALID_HANDLE)
        IndicatorRelease(m_macdHandle);
    
    // Free arrays
    ArrayFree(m_regimeHistory);
    ArrayFree(m_confidenceHistory);
    ArrayFree(m_timeHistory);
    ArrayFree(m_prices);
    ArrayFree(m_highs);
    ArrayFree(m_lows);
    ArrayFree(m_volumes);
}

//+------------------------------------------------------------------+
//| Initialize Detector                                            |
//+------------------------------------------------------------------+
bool CMarketRegimeDetector::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Market Regime Detector - Invalid logger");
        return false;
    }
    
    m_logger.Info("Initializing Market Regime Detector...");
    
    // Initialize indicators
    InitializeIndicators();
    
    // Update market data
    UpdateMarketData();
    
    // Set initial condition
    m_currentCondition.regime = REGIME_UNKNOWN;
    m_currentCondition.confidence = 0.0;
    m_currentCondition.lastUpdate = TimeCurrent();
    m_currentCondition.isValid = false;
    
    m_logger.Info("Market Regime Detector initialized successfully");
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CMarketRegimeDetector::InitializeConfiguration()
{
    m_config.enableRegimeDetection = true;
    
    // Analysis periods
    m_config.shortPeriod = 20;
    m_config.mediumPeriod = 50;
    m_config.longPeriod = 100;
    
    // Trend detection thresholds
    m_config.minTrendStrength = 0.6;
    m_config.minTrendR2 = 0.7;
    m_config.trendSlopeThreshold = 0.0001;
    m_config.minTrendBars = 10;
    
    // Range detection thresholds
    m_config.maxRangeSlope = 0.0001;
    m_config.minRangeSize = 50; // pips
    m_config.minRangeBars = 15;
    m_config.rangeBreakoutThreshold = 0.002; // 0.2%
    
    // Volatility thresholds
    m_config.highVolatilityThreshold = 0.8; // 80th percentile
    m_config.lowVolatilityThreshold = 0.2;  // 20th percentile
    m_config.volatilityExpansionThreshold = 1.5; // 50% increase
    
    // Confidence thresholds
    m_config.minConfidenceLevel = 0.6;
    m_config.regimeChangeThreshold = 0.7;
    
    // Update settings
    m_config.updateFrequency = 1; // Every bar
    m_config.adaptiveThresholds = true;
    m_config.useMultiTimeframe = false;
}

//+------------------------------------------------------------------+
//| Initialize Indicators                                          |
//+------------------------------------------------------------------+
void CMarketRegimeDetector::InitializeIndicators()
{
    m_atrHandle = iATR(_Symbol, PERIOD_CURRENT, 14);
    m_adxHandle = iADX(_Symbol, PERIOD_CURRENT, 14);
    m_rsiHandle = iRSI(_Symbol, PERIOD_CURRENT, 14, PRICE_CLOSE);
    m_macdHandle = iMACD(_Symbol, PERIOD_CURRENT, 12, 26, 9, PRICE_CLOSE);
    
    if(m_atrHandle == INVALID_HANDLE || m_adxHandle == INVALID_HANDLE ||
       m_rsiHandle == INVALID_HANDLE || m_macdHandle == INVALID_HANDLE)
    {
        if(m_logger != NULL)
            m_logger.Error("Failed to initialize regime detection indicators");
    }
}

//+------------------------------------------------------------------+
//| Update Regime Detection                                        |
//+------------------------------------------------------------------+
void CMarketRegimeDetector::UpdateRegimeDetection()
{
    if(!m_config.enableRegimeDetection)
        return;
    
    // Update market data
    UpdateMarketData();
    
    if(!IsDataValid())
        return;
    
    // Detect current regime
    ENUM_MARKET_REGIME oldRegime = m_currentCondition.regime;
    ENUM_MARKET_REGIME newRegime = DetectCurrentRegime();
    
    // Calculate confidence
    double confidence = CalculateRegimeConfidence(newRegime);
    
    // Validate regime change
    if(newRegime != oldRegime && ValidateRegimeChange(newRegime))
    {
        LogRegimeChange(oldRegime, newRegime);
        m_currentCondition.regime = newRegime;
    }
    
    m_currentCondition.confidence = confidence;
    m_currentCondition.lastUpdate = TimeCurrent();
    
    // Analyze market condition
    AnalyzeMarketCondition();
    
    // Analyze microstructure
    AnalyzeMicrostructure();
    
    // Update history
    UpdateHistory(m_currentCondition.regime, confidence);
    
    // Update statistics
    UpdateStatistics();
    
    m_logger.Debug(StringFormat("Market Regime: %s, Confidence: %.2f, Trend Strength: %.2f",
                                EnumToString(m_currentCondition.regime),
                                m_currentCondition.confidence,
                                m_currentCondition.trendStrength));
}

//+------------------------------------------------------------------+
//| Detect Current Regime                                         |
//+------------------------------------------------------------------+
ENUM_MARKET_REGIME CMarketRegimeDetector::DetectCurrentRegime()
{
    // Check for trending market first
    if(IsTrendingMarket())
    {
        ENUM_SIGNAL_TYPE direction = GetTrendDirection();
        return (direction == SIGNAL_BUY) ? REGIME_TRENDING_UP : REGIME_TRENDING_DOWN;
    }
    
    // Check for breakout
    if(IsBreakoutMarket())
        return REGIME_BREAKOUT;
    
    // Check for reversal
    if(IsReversalMarket())
        return REGIME_REVERSAL;
    
    // Check for high volatility
    if(IsVolatileMarket())
        return REGIME_VOLATILE;
    
    // Check for ranging market
    if(IsRangingMarket())
        return REGIME_RANGING;
    
    return REGIME_UNKNOWN;
}

//+------------------------------------------------------------------+
//| Is Trending Market                                            |
//+------------------------------------------------------------------+
bool CMarketRegimeDetector::IsTrendingMarket()
{
    double trendStrength = CalculateTrendStrength();
    double trendR2 = CalculateTrendR2();
    double trendSlope = MathAbs(CalculateTrendSlope());
    
    return (trendStrength >= m_config.minTrendStrength &&
            trendR2 >= m_config.minTrendR2 &&
            trendSlope >= m_config.trendSlopeThreshold);
}

//+------------------------------------------------------------------+
//| Is Ranging Market                                             |
//+------------------------------------------------------------------+
bool CMarketRegimeDetector::IsRangingMarket()
{
    double trendSlope = MathAbs(CalculateTrendSlope());
    double rangeSize = CalculateRangeSize();
    
    return (trendSlope <= m_config.maxRangeSlope &&
            rangeSize >= m_config.minRangeSize);
}

//+------------------------------------------------------------------+
//| Is Volatile Market                                            |
//+------------------------------------------------------------------+
bool CMarketRegimeDetector::IsVolatileMarket()
{
    double volatility = CalculateVolatility();
    double volatilityPercentile = CalculateVolatilityPercentile();
    
    return (volatilityPercentile >= m_config.highVolatilityThreshold ||
            IsVolatilityExpanding());
}

//+------------------------------------------------------------------+
//| Calculate Trend Strength                                      |
//+------------------------------------------------------------------+
double CMarketRegimeDetector::CalculateTrendStrength()
{
    // Use ADX as primary trend strength indicator
    double adx = GetIndicatorValue(m_adxHandle);
    
    if(adx > 0)
        return adx / 100.0; // Normalize to 0-1
    
    return 0.0;
}

//+------------------------------------------------------------------+
//| Calculate Trend Slope                                         |
//+------------------------------------------------------------------+
double CMarketRegimeDetector::CalculateTrendSlope()
{
    if(m_dataSize < m_config.mediumPeriod)
        return 0.0;
    
    double r2;
    return CalculateLinearRegression(m_prices, m_config.mediumPeriod, r2);
}

//+------------------------------------------------------------------+
//| Get Trend Direction                                           |
//+------------------------------------------------------------------+
ENUM_SIGNAL_TYPE CMarketRegimeDetector::GetTrendDirection()
{
    double slope = CalculateTrendSlope();
    
    if(slope > m_config.trendSlopeThreshold)
        return SIGNAL_BUY;
    else if(slope < -m_config.trendSlopeThreshold)
        return SIGNAL_SELL;
    
    return SIGNAL_NONE;
}

//+------------------------------------------------------------------+
//| Update Market Data                                            |
//+------------------------------------------------------------------+
void CMarketRegimeDetector::UpdateMarketData()
{
    // Copy price data
    CopyClose(_Symbol, PERIOD_CURRENT, 0, m_dataSize, m_prices);
    CopyHigh(_Symbol, PERIOD_CURRENT, 0, m_dataSize, m_highs);
    CopyLow(_Symbol, PERIOD_CURRENT, 0, m_dataSize, m_lows);
    CopyTickVolume(_Symbol, PERIOD_CURRENT, 0, m_dataSize, m_volumes);
}

//+------------------------------------------------------------------+
//| Get Indicator Value                                           |
//+------------------------------------------------------------------+
double CMarketRegimeDetector::GetIndicatorValue(int handle, int buffer = 0, int shift = 0)
{
    if(handle == INVALID_HANDLE)
        return 0.0;
    
    double value[1];
    if(CopyBuffer(handle, buffer, shift, 1, value) <= 0)
        return 0.0;
    
    return value[0];
}

//+------------------------------------------------------------------+
//| Is Data Valid                                                 |
//+------------------------------------------------------------------+
bool CMarketRegimeDetector::IsDataValid()
{
    return (ArraySize(m_prices) >= m_config.longPeriod &&
            m_atrHandle != INVALID_HANDLE &&
            m_adxHandle != INVALID_HANDLE);
}

#endif // MARKET_REGIME_DETECTOR_MQH//+------------------------------------------------------------------+
//| Additional Analysis Methods                                     |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Calculate Trend R2                                            |
//+------------------------------------------------------------------+
double CMarketRegimeDetector::CalculateTrendR2()
{
    if(m_dataSize < m_config.mediumPeriod)
        return 0.0;
    
    double r2;
    CalculateLinearRegression(m_prices, m_config.mediumPeriod, r2);
    return r2;
}

//+------------------------------------------------------------------+
//| Is Breakout Market                                            |
//+------------------------------------------------------------------+
bool CMarketRegimeDetector::IsBreakoutMarket()
{
    IdentifyRangeBounds();
    return IsNearRangeBreakout();
}

//+------------------------------------------------------------------+
//| Is Reversal Market                                            |
//+------------------------------------------------------------------+
bool CMarketRegimeDetector::IsReversalMarket()
{
    // Check for divergence between price and momentum
    double rsi = GetIndicatorValue(m_rsiHandle);
    double currentPrice = m_prices[0];
    
    // Simple reversal detection based on RSI extremes
    return ((rsi > 70 && GetTrendDirection() == SIGNAL_BUY) ||
            (rsi < 30 && GetTrendDirection() == SIGNAL_SELL));
}

//+------------------------------------------------------------------+
//| Identify Range Bounds                                         |
//+------------------------------------------------------------------+
void CMarketRegimeDetector::IdentifyRangeBounds()
{
    if(m_dataSize < m_config.mediumPeriod)
        return;
    
    // Find highest high and lowest low in recent period
    double highestHigh = 0.0;
    double lowestLow = DBL_MAX;
    
    for(int i = 0; i < m_config.mediumPeriod && i < m_dataSize; i++)
    {
        if(m_highs[i] > highestHigh)
            highestHigh = m_highs[i];
        if(m_lows[i] < lowestLow)
            lowestLow = m_lows[i];
    }
    
    m_currentCondition.rangeHigh = highestHigh;
    m_currentCondition.rangeLow = lowestLow;
    m_currentCondition.rangeMidpoint = (highestHigh + lowestLow) / 2.0;
    m_currentCondition.rangeSize = highestHigh - lowestLow;
}

//+------------------------------------------------------------------+
//| Calculate Range Size                                          |
//+------------------------------------------------------------------+
double CMarketRegimeDetector::CalculateRangeSize()
{
    IdentifyRangeBounds();
    
    // Convert to pips
    double pipSize = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
    if(pipSize > 0)
        return m_currentCondition.rangeSize / pipSize;
    
    return 0.0;
}

//+------------------------------------------------------------------+
//| Is Near Range Breakout                                        |
//+------------------------------------------------------------------+
bool CMarketRegimeDetector::IsNearRangeBreakout()
{
    if(m_currentCondition.rangeSize == 0)
        return false;
    
    double currentPrice = m_prices[0];
    double breakoutThreshold = m_currentCondition.rangeSize * m_config.rangeBreakoutThreshold;
    
    return (currentPrice > m_currentCondition.rangeHigh - breakoutThreshold ||
            currentPrice < m_currentCondition.rangeLow + breakoutThreshold);
}

//+------------------------------------------------------------------+
//| Calculate Volatility                                          |
//+------------------------------------------------------------------+
double CMarketRegimeDetector::CalculateVolatility()
{
    double atr = GetIndicatorValue(m_atrHandle);
    double currentPrice = m_prices[0];
    
    if(currentPrice > 0)
        return atr / currentPrice; // Normalized volatility
    
    return 0.0;
}

//+------------------------------------------------------------------+
//| Calculate Volatility Percentile                               |
//+------------------------------------------------------------------+
double CMarketRegimeDetector::CalculateVolatilityPercentile()
{
    if(m_dataSize < m_config.longPeriod)
        return 0.5;
    
    // Get ATR values for percentile calculation
    double atrValues[100];
    for(int i = 0; i < 100 && i < m_dataSize; i++)
    {
        atrValues[i] = GetIndicatorValue(m_atrHandle, 0, i);
    }
    
    double currentATR = atrValues[0];
    return CalculatePercentile(atrValues, 100, currentATR);
}

//+------------------------------------------------------------------+
//| Is Volatility Expanding                                       |
//+------------------------------------------------------------------+
bool CMarketRegimeDetector::IsVolatilityExpanding()
{
    double currentATR = GetIndicatorValue(m_atrHandle, 0, 0);
    double previousATR = GetIndicatorValue(m_atrHandle, 0, m_config.shortPeriod);
    
    if(previousATR > 0)
    {
        double expansion = currentATR / previousATR;
        return (expansion >= m_config.volatilityExpansionThreshold);
    }
    
    return false;
}

//+------------------------------------------------------------------+
//| Calculate Regime Confidence                                   |
//+------------------------------------------------------------------+
double CMarketRegimeDetector::CalculateRegimeConfidence(ENUM_MARKET_REGIME regime)
{
    double confidence = 0.0;
    
    switch(regime)
    {
        case REGIME_TRENDING_UP:
        case REGIME_TRENDING_DOWN:
            {
                double trendStrength = CalculateTrendStrength();
                double trendR2 = CalculateTrendR2();
                confidence = (trendStrength + trendR2) / 2.0;
            }
            break;
            
        case REGIME_RANGING:
            {
                double rangeSize = CalculateRangeSize();
                double trendSlope = MathAbs(CalculateTrendSlope());
                confidence = (rangeSize >= m_config.minRangeSize && trendSlope <= m_config.maxRangeSlope) ? 0.8 : 0.4;
            }
            break;
            
        case REGIME_VOLATILE:
            {
                double volatilityPercentile = CalculateVolatilityPercentile();
                confidence = volatilityPercentile;
            }
            break;
            
        case REGIME_BREAKOUT:
        case REGIME_REVERSAL:
            confidence = 0.6; // Moderate confidence for transition states
            break;
            
        default:
            confidence = 0.0;
            break;
    }
    
    return MathMax(0.0, MathMin(1.0, confidence));
}

//+------------------------------------------------------------------+
//| Analyze Market Condition                                      |
//+------------------------------------------------------------------+
void CMarketRegimeDetector::AnalyzeMarketCondition()
{
    // Update trend characteristics
    m_currentCondition.trendStrength = CalculateTrendStrength();
    m_currentCondition.trendSlope = CalculateTrendSlope();
    m_currentCondition.trendR2 = CalculateTrendR2();
    
    // Update volatility characteristics
    m_currentCondition.volatility = CalculateVolatility();
    m_currentCondition.atr = GetIndicatorValue(m_atrHandle);
    m_currentCondition.volatilityPercentile = CalculateVolatilityPercentile();
    m_currentCondition.isVolatilityExpanding = IsVolatilityExpanding();
    
    // Update momentum
    m_currentCondition.momentum = (GetIndicatorValue(m_rsiHandle) - 50.0) / 50.0; // Normalized RSI
    
    // Find key levels
    FindKeyLevels();
    
    m_currentCondition.isValid = true;
}

//+------------------------------------------------------------------+
//| Find Key Levels                                               |
//+------------------------------------------------------------------+
void CMarketRegimeDetector::FindKeyLevels()
{
    // Simple implementation - find recent highs and lows
    m_currentCondition.levelCount = 0;
    
    // Add range bounds as key levels
    if(m_currentCondition.rangeHigh > 0)
    {
        m_currentCondition.keyLevels[m_currentCondition.levelCount++] = m_currentCondition.rangeHigh;
    }
    
    if(m_currentCondition.rangeLow > 0)
    {
        m_currentCondition.keyLevels[m_currentCondition.levelCount++] = m_currentCondition.rangeLow;
    }
    
    if(m_currentCondition.rangeMidpoint > 0)
    {
        m_currentCondition.keyLevels[m_currentCondition.levelCount++] = m_currentCondition.rangeMidpoint;
    }
}

//+------------------------------------------------------------------+
//| Analyze Microstructure                                        |
//+------------------------------------------------------------------+
void CMarketRegimeDetector::AnalyzeMicrostructure()
{
    AnalyzePriceAction();
    AnalyzeVolumeProfile();
    
    // Update technical indicators
    m_microstructure.rsi = GetIndicatorValue(m_rsiHandle);
    m_microstructure.adx = GetIndicatorValue(m_adxHandle);
    m_microstructure.macd = GetIndicatorValue(m_macdHandle, 0, 0);
    
    m_microstructure.lastUpdate = TimeCurrent();
}

//+------------------------------------------------------------------+
//| Analyze Price Action                                          |
//+------------------------------------------------------------------+
void CMarketRegimeDetector::AnalyzePriceAction()
{
    int bullishCandles = 0;
    int bearishCandles = 0;
    int dojiCandles = 0;
    double totalBodyToWick = 0.0;
    
    int period = MathMin(m_config.shortPeriod, m_dataSize);
    
    for(int i = 0; i < period; i++)
    {
        if(i >= ArraySize(m_prices) - 1)
            break;
        
        double open = iOpen(_Symbol, PERIOD_CURRENT, i);
        double close = m_prices[i];
        double high = m_highs[i];
        double low = m_lows[i];
        
        double body = MathAbs(close - open);
        double range = high - low;
        double wick = range - body;
        
        if(range > 0)
        {
            totalBodyToWick += (wick > 0) ? body / wick : 1.0;
            
            if(body / range < 0.1)
                dojiCandles++;
            else if(close > open)
                bullishCandles++;
            else
                bearishCandles++;
        }
    }
    
    if(period > 0)
    {
        m_microstructure.bodyToWickRatio = totalBodyToWick / period;
        m_microstructure.bullishCandlePercent = (double)bullishCandles / period * 100.0;
        m_microstructure.bearishCandlePercent = (double)bearishCandles / period * 100.0;
        m_microstructure.dojiPercent = (double)dojiCandles / period * 100.0;
    }
}

//+------------------------------------------------------------------+
//| Analyze Volume Profile                                        |
//+------------------------------------------------------------------+
void CMarketRegimeDetector::AnalyzeVolumeProfile()
{
    if(m_dataSize < m_config.shortPeriod)
        return;
    
    double totalVolume = 0.0;
    for(int i = 0; i < m_config.shortPeriod; i++)
    {
        totalVolume += m_volumes[i];
    }
    
    m_microstructure.averageVolume = totalVolume / m_config.shortPeriod;
    
    // Calculate volume trend (simplified)
    double recentVolume = 0.0;
    double olderVolume = 0.0;
    int halfPeriod = m_config.shortPeriod / 2;
    
    for(int i = 0; i < halfPeriod; i++)
    {
        recentVolume += m_volumes[i];
        olderVolume += m_volumes[i + halfPeriod];
    }
    
    if(olderVolume > 0)
        m_microstructure.volumeTrend = (recentVolume - olderVolume) / olderVolume;
}

//+------------------------------------------------------------------+
//| Helper Methods                                                 |
//+------------------------------------------------------------------+

double CMarketRegimeDetector::CalculateLinearRegression(const double &data[], int period, double &r2)
{
    if(period < 2 || ArraySize(data) < period)
    {
        r2 = 0.0;
        return 0.0;
    }
    
    double sumX = 0.0, sumY = 0.0, sumXY = 0.0, sumX2 = 0.0, sumY2 = 0.0;
    
    for(int i = 0; i < period; i++)
    {
        double x = i;
        double y = data[i];
        
        sumX += x;
        sumY += y;
        sumXY += x * y;
        sumX2 += x * x;
        sumY2 += y * y;
    }
    
    double n = period;
    double denominator = n * sumX2 - sumX * sumX;
    
    if(denominator == 0)
    {
        r2 = 0.0;
        return 0.0;
    }
    
    double slope = (n * sumXY - sumX * sumY) / denominator;
    
    // Calculate R-squared
    double yMean = sumY / n;
    double ssTotal = 0.0, ssRes = 0.0;
    
    for(int i = 0; i < period; i++)
    {
        double x = i;
        double y = data[i];
        double yPred = slope * x + (sumY - slope * sumX) / n;
        
        ssTotal += (y - yMean) * (y - yMean);
        ssRes += (y - yPred) * (y - yPred);
    }
    
    r2 = (ssTotal > 0) ? 1.0 - ssRes / ssTotal : 0.0;
    
    return slope;
}

double CMarketRegimeDetector::CalculatePercentile(const double &data[], int period, double value)
{
    if(period < 1)
        return 0.5;
    
    int count = 0;
    for(int i = 0; i < period; i++)
    {
        if(data[i] <= value)
            count++;
    }
    
    return (double)count / period;
}

void CMarketRegimeDetector::UpdateHistory(ENUM_MARKET_REGIME regime, double confidence)
{
    int newSize = ArraySize(m_regimeHistory) + 1;
    
    if(newSize > m_historySize)
    {
        // Remove oldest entry
        for(int i = 0; i < ArraySize(m_regimeHistory) - 1; i++)
        {
            m_regimeHistory[i] = m_regimeHistory[i + 1];
            m_confidenceHistory[i] = m_confidenceHistory[i + 1];
            m_timeHistory[i] = m_timeHistory[i + 1];
        }
        newSize = m_historySize;
    }
    
    ArrayResize(m_regimeHistory, newSize);
    ArrayResize(m_confidenceHistory, newSize);
    ArrayResize(m_timeHistory, newSize);
    
    m_regimeHistory[newSize - 1] = regime;
    m_confidenceHistory[newSize - 1] = confidence;
    m_timeHistory[newSize - 1] = TimeCurrent();
}

bool CMarketRegimeDetector::ValidateRegimeChange(ENUM_MARKET_REGIME newRegime)
{
    // Require minimum confidence for regime change
    double confidence = CalculateRegimeConfidence(newRegime);
    return (confidence >= m_config.regimeChangeThreshold);
}

void CMarketRegimeDetector::LogRegimeChange(ENUM_MARKET_REGIME oldRegime, ENUM_MARKET_REGIME newRegime)
{
    if(m_logger != NULL)
    {
        m_logger.Info(StringFormat("Market regime changed: %s -> %s",
                                  EnumToString(oldRegime), EnumToString(newRegime)));
    }
}

void CMarketRegimeDetector::UpdateStatistics()
{
    // Update regime statistics
    m_statistics.totalBars = ArraySize(m_regimeHistory);
    
    if(m_statistics.totalBars > 0)
    {
        // Count regime occurrences
        m_statistics.trendingUpBars = 0;
        m_statistics.trendingDownBars = 0;
        m_statistics.rangingBars = 0;
        m_statistics.volatileBars = 0;
        
        for(int i = 0; i < m_statistics.totalBars; i++)
        {
            switch(m_regimeHistory[i])
            {
                case REGIME_TRENDING_UP:
                    m_statistics.trendingUpBars++;
                    break;
                case REGIME_TRENDING_DOWN:
                    m_statistics.trendingDownBars++;
                    break;
                case REGIME_RANGING:
                    m_statistics.rangingBars++;
                    break;
                case REGIME_VOLATILE:
                    m_statistics.volatileBars++;
                    break;
            }
        }
        
        // Calculate percentages
        m_statistics.trendingUpPercent = (double)m_statistics.trendingUpBars / m_statistics.totalBars * 100.0;
        m_statistics.trendingDownPercent = (double)m_statistics.trendingDownBars / m_statistics.totalBars * 100.0;
        m_statistics.rangingPercent = (double)m_statistics.rangingBars / m_statistics.totalBars * 100.0;
        m_statistics.volatilePercent = (double)m_statistics.volatileBars / m_statistics.totalBars * 100.0;
    }
    
    m_statistics.lastUpdate = TimeCurrent();
}

void CMarketRegimeDetector::SetConfiguration(const SRegimeDetectionConfig &config)
{
    m_config = config;
    if(m_logger != NULL)
        m_logger.Info("Market regime detection configuration updated");
}

string CMarketRegimeDetector::GetRegimeReport()
{
    string report = "=== MARKET REGIME ANALYSIS REPORT ===\n\n";
    
    report += StringFormat("Current Regime: %s\n", EnumToString(m_currentCondition.regime));
    report += StringFormat("Confidence: %.2f\n", m_currentCondition.confidence);
    report += StringFormat("Trend Strength: %.2f\n", m_currentCondition.trendStrength);
    report += StringFormat("Volatility: %.3f\n", m_currentCondition.volatility);
    report += StringFormat("Momentum: %.2f\n", m_currentCondition.momentum);
    report += StringFormat("Last Update: %s\n\n", TimeToString(m_currentCondition.lastUpdate));
    
    report += "REGIME DISTRIBUTION:\n";
    report += StringFormat("Trending Up: %.1f%%\n", m_statistics.trendingUpPercent);
    report += StringFormat("Trending Down: %.1f%%\n", m_statistics.trendingDownPercent);
    report += StringFormat("Ranging: %.1f%%\n", m_statistics.rangingPercent);
    report += StringFormat("Volatile: %.1f%%\n", m_statistics.volatilePercent);
    
    return report;
}

#endif // MARKET_REGIME_DETECTOR_MQH
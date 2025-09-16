//+------------------------------------------------------------------+
//|                                    MarketRegimeData.mqh        |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Market regime detection data structures and definitions         |
//+------------------------------------------------------------------+

#ifndef MARKET_REGIME_DATA_MQH
#define MARKET_REGIME_DATA_MQH

//+------------------------------------------------------------------+
//| Market Regime Enumeration                                       |
//+------------------------------------------------------------------+
enum ENUM_MARKET_REGIME
{
    REGIME_TRENDING_UP,      // Strong upward trend
    REGIME_TRENDING_DOWN,    // Strong downward trend
    REGIME_RANGING,          // Sideways/consolidation
    REGIME_VOLATILE,         // High volatility, no clear direction
    REGIME_BREAKOUT,         // Breaking out of range
    REGIME_REVERSAL,         // Trend reversal in progress
    REGIME_UNKNOWN           // Insufficient data or unclear
};

//+------------------------------------------------------------------+
//| Market Condition Structure                                       |
//+------------------------------------------------------------------+
struct SMarketCondition
{
    ENUM_MARKET_REGIME   regime;
    double                confidence;
    double                trendStrength;
    double                volatility;
    double                momentum;
    double                rangeSize;
    bool                  isValid;
    datetime              lastUpdate;
    
    // Trend characteristics
    double                trendSlope;
    double                trendR2;           // R-squared for trend line
    int                   trendDuration;     // Bars in current trend
    double                trendStartPrice;
    double                trendCurrentPrice;
    
    // Range characteristics
    double                rangeHigh;
    double                rangeLow;
    double                rangeMidpoint;
    int                   rangeDuration;
    double                rangeBreakoutLevel;
    
    // Volatility characteristics
    double                atr;
    double                volatilityPercentile;
    double                volatilityTrend;
    bool                  isVolatilityExpanding;
    
    // Support/Resistance levels
    double                keyLevels[10];
    int                   levelCount;
};

//+------------------------------------------------------------------+
//| Regime Detection Configuration                                   |
//+------------------------------------------------------------------+
struct SRegimeDetectionConfig
{
    bool                  enableRegimeDetection;
    
    // Analysis periods
    int                   shortPeriod;       // Short-term analysis
    int                   mediumPeriod;      // Medium-term analysis
    int                   longPeriod;        // Long-term analysis
    
    // Trend detection thresholds
    double                minTrendStrength;
    double                minTrendR2;
    double                trendSlopeThreshold;
    int                   minTrendBars;
    
    // Range detection thresholds
    double                maxRangeSlope;
    double                minRangeSize;
    int                   minRangeBars;
    double                rangeBreakoutThreshold;
    
    // Volatility thresholds
    double                highVolatilityThreshold;
    double                lowVolatilityThreshold;
    double                volatilityExpansionThreshold;
    
    // Confidence thresholds
    double                minConfidenceLevel;
    double                regimeChangeThreshold;
    
    // Update settings
    int                   updateFrequency;   // Bars between updates
    bool                  adaptiveThresholds;
    bool                  useMultiTimeframe;
};

//+------------------------------------------------------------------+
//| Regime Statistics                                               |
//+------------------------------------------------------------------+
struct SRegimeStatistics
{
    // Regime distribution
    int                   trendingUpBars;
    int                   trendingDownBars;
    int                   rangingBars;
    int                   volatileBars;
    int                   totalBars;
    
    // Regime percentages
    double                trendingUpPercent;
    double                trendingDownPercent;
    double                rangingPercent;
    double                volatilePercent;
    
    // Performance metrics
    double                averageTrendDuration;
    double                averageRangeDuration;
    double                averageVolatilityDuration;
    double                regimeAccuracy;
    
    // Transition analysis
    int                   regimeChanges;
    double                averageRegimeConfidence;
    
    datetime              lastUpdate;
};

//+------------------------------------------------------------------+
//| Market Microstructure Data                                      |
//+------------------------------------------------------------------+
struct SMarketMicrostructure
{
    // Price action metrics
    double                bodyToWickRatio;
    double                bullishCandlePercent;
    double                bearishCandlePercent;
    double                dojiPercent;
    
    // Volume analysis
    double                averageVolume;
    double                volumeTrend;
    double                volumeVolatility;
    bool                  isVolumeConfirming;
    
    // Momentum indicators
    double                rsi;
    double                macd;
    double                adx;
    double                stochastic;
    
    // Market breadth
    double                advanceDeclineRatio;
    double                newHighsLows;
    double                marketSentiment;
    
    datetime              lastUpdate;
};

#endif // MARKET_REGIME_DATA_MQH
//+------------------------------------------------------------------+
//|                                    MultiTimeframeData.mqh      |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Multi-timeframe analysis data structures and definitions        |
//+------------------------------------------------------------------+

#ifndef MULTI_TIMEFRAME_DATA_MQH
#define MULTI_TIMEFRAME_DATA_MQH

//+------------------------------------------------------------------+
//| Timeframe Analysis Structure                                    |
//+------------------------------------------------------------------+
struct STimeframeAnalysis
{
    ENUM_TIMEFRAMES       timeframe;
    ENUM_SIGNAL_TYPE     trendDirection;
    double                trendStrength;
    double                momentum;
    double                volatility;
    bool                  isValid;
    datetime              lastUpdate;
    
    // Technical indicators
    double                maFast;
    double                maSlow;
    double                rsi;
    double                atr;
    double                adx;
    
    // Price action
    double                support;
    double                resistance;
    double                pivotPoint;
    bool                  breakoutDetected;
};

//+------------------------------------------------------------------+
//| Multi-Timeframe Signal Structure                               |
//+------------------------------------------------------------------+
struct SMultiTimeframeSignal
{
    ENUM_SIGNAL_TYPE     primarySignal;
    double                signalStrength;
    double                confidence;
    int                   confirmingTimeframes;
    int                   conflictingTimeframes;
    bool                  isValid;
    datetime              signalTime;
    
    // Individual timeframe signals
    STimeframeAnalysis    timeframes[6]; // M1, M5, M15, H1, H4, D1
    
    // Consensus analysis
    double                trendAlignment;
    double                momentumAlignment;
    double                volatilityScore;
    bool                  majorTrendConfirmation;
};

//+------------------------------------------------------------------+
//| Timeframe Weight Configuration                                  |
//+------------------------------------------------------------------+
struct STimeframeWeights
{
    double                m1Weight;
    double                m5Weight;
    double                m15Weight;
    double                h1Weight;
    double                h4Weight;
    double                d1Weight;
    
    // Analysis preferences
    bool                  requireMajorTrendAlignment;
    bool                  enableMinorTimeframes;
    double                minimumConfidence;
    int                   minimumConfirmingTimeframes;
};

//+------------------------------------------------------------------+
//| Multi-Timeframe Configuration                                  |
//+------------------------------------------------------------------+
struct SMultiTimeframeConfig
{
    bool                  enableMultiTimeframe;
    STimeframeWeights    weights;
    
    // Technical indicator settings
    int                   maFastPeriod;
    int                   maSlowPeriod;
    int                   rsiPeriod;
    int                   atrPeriod;
    int                   adxPeriod;
    
    // Analysis settings
    bool                  enableTrendAnalysis;
    bool                  enableMomentumAnalysis;
    bool                  enableVolatilityAnalysis;
    bool                  enableSupportResistance;
    
    // Signal filtering
    double                trendAlignmentThreshold;
    double                momentumThreshold;
    double                volatilityThreshold;
    
    // Update frequency
    int                   updateIntervalSeconds;
    bool                  updateOnNewBar;
};

#endif // MULTI_TIMEFRAME_DATA_MQH
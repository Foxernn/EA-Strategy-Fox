//+------------------------------------------------------------------+
//|                                         PatternData.mqh       |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Advanced pattern recognition data structures and definitions    |
//+------------------------------------------------------------------+

#ifndef PATTERN_DATA_MQH
#define PATTERN_DATA_MQH

//+------------------------------------------------------------------+
//| Pattern Type Enumeration                                        |
//+------------------------------------------------------------------+
enum ENUM_PATTERN_TYPE
{
    // Single candlestick patterns
    PATTERN_DOJI,
    PATTERN_HAMMER,
    PATTERN_SHOOTING_STAR,
    PATTERN_ENGULFING_BULL,
    PATTERN_ENGULFING_BEAR,
    
    // Multi-bar patterns
    PATTERN_MORNING_STAR,
    PATTERN_EVENING_STAR,
    PATTERN_THREE_WHITE_SOLDIERS,
    PATTERN_THREE_BLACK_CROWS,
    PATTERN_INSIDE_BAR,
    PATTERN_OUTSIDE_BAR,
    
    // Chart patterns
    PATTERN_HEAD_SHOULDERS,
    PATTERN_INVERSE_HEAD_SHOULDERS,
    PATTERN_DOUBLE_TOP,
    PATTERN_DOUBLE_BOTTOM,
    PATTERN_TRIANGLE_ASCENDING,
    PATTERN_TRIANGLE_DESCENDING,
    PATTERN_TRIANGLE_SYMMETRICAL,
    PATTERN_WEDGE_RISING,
    PATTERN_WEDGE_FALLING,
    PATTERN_FLAG_BULL,
    PATTERN_FLAG_BEAR,
    PATTERN_PENNANT,
    
    // Harmonic patterns
    PATTERN_GARTLEY_BULL,
    PATTERN_GARTLEY_BEAR,
    PATTERN_BUTTERFLY_BULL,
    PATTERN_BUTTERFLY_BEAR,
    PATTERN_BAT_BULL,
    PATTERN_BAT_BEAR,
    PATTERN_CRAB_BULL,
    PATTERN_CRAB_BEAR,
    PATTERN_CYPHER_BULL,
    PATTERN_CYPHER_BEAR,
    
    PATTERN_NONE
};

//+------------------------------------------------------------------+
//| Pattern Quality Enumeration                                     |
//+------------------------------------------------------------------+
enum ENUM_PATTERN_QUALITY
{
    PATTERN_QUALITY_POOR,
    PATTERN_QUALITY_FAIR,
    PATTERN_QUALITY_GOOD,
    PATTERN_QUALITY_EXCELLENT
};

//+------------------------------------------------------------------+
//| Pattern Structure                                               |
//+------------------------------------------------------------------+
struct SPattern
{
    ENUM_PATTERN_TYPE    type;
    ENUM_PATTERN_QUALITY quality;
    ENUM_SIGNAL_TYPE     signal;
    double                strength;
    double                reliability;
    int                   startBar;
    int                   endBar;
    datetime              detectionTime;
    
    // Pattern-specific data
    double                keyLevels[5];      // Support/resistance levels
    double                fibonacciLevels[4]; // For harmonic patterns
    double                targetPrice;
    double                stopLossPrice;
    
    // Validation metrics
    bool                  isValid;
    bool                  isConfirmed;
    double                confirmationPrice;
    int                   barsToConfirmation;
    
    // Pattern geometry (for chart patterns)
    double                patternHeight;
    double                patternWidth;
    double                symmetryScore;
    double                volumeConfirmation;
};

//+------------------------------------------------------------------+
//| Harmonic Pattern Ratios                                        |
//+------------------------------------------------------------------+
struct SHarmonicRatios
{
    double                xaRatio;
    double                abRatio;
    double                bcRatio;
    double                cdRatio;
    double                tolerance;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Pattern Recognition Configuration                               |
//+------------------------------------------------------------------+
struct SPatternConfig
{
    // General settings
    bool                  enablePatternRecognition;
    bool                  enableCandlestickPatterns;
    bool                  enableChartPatterns;
    bool                  enableHarmonicPatterns;
    
    // Detection sensitivity
    double                minPatternStrength;
    double                minReliability;
    int                   maxBarsBack;
    int                   minPatternBars;
    int                   maxPatternBars;
    
    // Candlestick pattern settings
    double                dojiBodyRatio;
    double                hammerWickRatio;
    double                engulfingMinRatio;
    
    // Chart pattern settings
    double                minPatternHeight;
    double                maxPatternHeight;
    double                symmetryTolerance;
    bool                  requireVolumeConfirmation;
    
    // Harmonic pattern settings
    double                fibonacciTolerance;
    bool                  strictHarmonicRules;
    double                minHarmonicRetracement;
    double                maxHarmonicExtension;
    
    // Filtering
    bool                  filterByTimeframe;
    bool                  filterByTrend;
    bool                  filterByVolatility;
    double                minVolatilityThreshold;
    
    // Confirmation
    bool                  requireConfirmation;
    int                   confirmationBars;
    double                confirmationThreshold;
};

//+------------------------------------------------------------------+
//| Pattern Statistics                                             |
//+------------------------------------------------------------------+
struct SPatternStats
{
    int                   totalPatternsDetected;
    int                   confirmedPatterns;
    int                   successfulPatterns;
    double                overallAccuracy;
    double                averageStrength;
    
    // By pattern type
    int                   candlestickPatterns;
    int                   chartPatterns;
    int                   harmonicPatterns;
    
    // Performance metrics
    double                averageTargetHit;
    double                averageStopHit;
    double                profitFactor;
    
    datetime              lastUpdate;
};

#endif // PATTERN_DATA_MQH
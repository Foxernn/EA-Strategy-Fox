//+------------------------------------------------------------------+
//|                                     CandlestickPatterns.mqh    |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Candlestick pattern recognition data structures and definitions |
//+------------------------------------------------------------------+

#ifndef CANDLESTICK_PATTERNS_MQH
#define CANDLESTICK_PATTERNS_MQH

//+------------------------------------------------------------------+
//| Candlestick Pattern Types                                       |
//+------------------------------------------------------------------+
enum ENUM_CANDLESTICK_PATTERN
{
    PATTERN_NONE,                    // No pattern
    
    // Single Candle Patterns
    PATTERN_DOJI,                    // Doji
    PATTERN_HAMMER,                  // Hammer
    PATTERN_HANGING_MAN,             // Hanging Man
    PATTERN_SHOOTING_STAR,           // Shooting Star
    PATTERN_INVERTED_HAMMER,         // Inverted Hammer
    PATTERN_MARUBOZU_BULLISH,        // Bullish Marubozu
    PATTERN_MARUBOZU_BEARISH,        // Bearish Marubozu
    PATTERN_SPINNING_TOP,            // Spinning Top
    
    // Two Candle Patterns
    PATTERN_BULLISH_ENGULFING,       // Bullish Engulfing
    PATTERN_BEARISH_ENGULFING,       // Bearish Engulfing
    PATTERN_PIERCING_LINE,           // Piercing Line
    PATTERN_DARK_CLOUD_COVER,       // Dark Cloud Cover
    PATTERN_TWEEZER_TOPS,            // Tweezer Tops
    PATTERN_TWEEZER_BOTTOMS,         // Tweezer Bottoms
    
    // Three Candle Patterns
    PATTERN_MORNING_STAR,            // Morning Star
    PATTERN_EVENING_STAR,            // Evening Star
    PATTERN_THREE_WHITE_SOLDIERS,    // Three White Soldiers
    PATTERN_THREE_BLACK_CROWS,       // Three Black Crows
    PATTERN_INSIDE_BAR,              // Inside Bar
    PATTERN_OUTSIDE_BAR              // Outside Bar
};

//+------------------------------------------------------------------+
//| Pattern Strength Enumeration                                    |
//+------------------------------------------------------------------+
enum ENUM_PATTERN_STRENGTH
{
    STRENGTH_WEAK,                   // Weak pattern
    STRENGTH_MODERATE,               // Moderate pattern
    STRENGTH_STRONG,                 // Strong pattern
    STRENGTH_VERY_STRONG            // Very strong pattern
};

//+------------------------------------------------------------------+
//| Candlestick Data Structure                                      |
//+------------------------------------------------------------------+
struct SCandlestickData
{
    double                open;
    double                high;
    double                low;
    double                close;
    double                bodySize;
    double                upperShadow;
    double                lowerShadow;
    double                totalRange;
    bool                  isBullish;
    bool                  isBearish;
    bool                  isDoji;
    datetime              time;
};

//+------------------------------------------------------------------+
//| Pattern Recognition Result                                       |
//+------------------------------------------------------------------+
struct SPatternResult
{
    ENUM_CANDLESTICK_PATTERN pattern;
    ENUM_PATTERN_STRENGTH   strength;
    ENUM_SIGNAL_TYPE        signal;
    double                  confidence;
    string                  description;
    datetime                timestamp;
    int                     candleIndex;
};

//+------------------------------------------------------------------+
//| Pattern Filter Configuration                                    |
//+------------------------------------------------------------------+
struct SPatternFilterConfig
{
    bool                    enableSingleCandle;
    bool                    enableTwoCandle;
    bool                    enableThreeCandle;
    double                  minBodySize;        // Minimum body size as % of range
    double                  minConfidence;      // Minimum confidence level
    ENUM_PATTERN_STRENGTH  minStrength;       // Minimum pattern strength
    bool                    requireVolumeConfirmation;
    bool                    requireTrendConfirmation;
};

#endif // CANDLESTICK_PATTERNS_MQH
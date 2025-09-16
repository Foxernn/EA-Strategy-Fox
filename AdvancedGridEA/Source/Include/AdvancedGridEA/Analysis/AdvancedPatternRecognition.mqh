//+------------------------------------------------------------------+
//|                            AdvancedPatternRecognition.mqh      |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Advanced pattern recognition with harmonic and chart patterns  |
//+------------------------------------------------------------------+

#ifndef ADVANCED_PATTERN_RECOGNITION_MQH
#define ADVANCED_PATTERN_RECOGNITION_MQH

#include "..\Data\PatternData.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Advanced Pattern Recognition Class                             |
//+------------------------------------------------------------------+
class CAdvancedPatternRecognition
{
private:
    CLogger*              m_logger;
    SPatternConfig        m_config;
    SPatternStats         m_stats;
    
    // Detected patterns
    SPattern              m_patterns[];
    int                   m_maxPatterns;
    
    // Market data cache
    double                m_high[];
    double                m_low[];
    double                m_open[];
    double                m_close[];
    double                m_volume[];
    int                   m_dataSize;
    
public:
                         CAdvancedPatternRecognition(CLogger* logger);
                        ~CAdvancedPatternRecognition();
    
    bool                  Initialize();
    void                  UpdatePatternRecognition();
    
    // Pattern detection methods
    void                  DetectAllPatterns();
    void                  DetectCandlestickPatterns();
    void                  DetectChartPatterns();
    void                  DetectHarmonicPatterns();
    
    // Specific pattern detection
    bool                  DetectDoji(int bar);
    bool                  DetectHammer(int bar);
    bool                  DetectEngulfing(int bar);
    bool                  DetectMorningStar(int bar);
    bool                  DetectHeadAndShoulders(int startBar, int endBar);
    bool                  DetectDoubleTop(int startBar, int endBar);
    bool                  DetectTriangle(int startBar, int endBar);
    bool                  DetectGartley(int startBar, int endBar);
    bool                  DetectButterfly(int startBar, int endBar);
    
    // Pattern validation
    bool                  ValidatePattern(SPattern &pattern);
    void                  ConfirmPattern(SPattern &pattern);
    double                CalculatePatternStrength(const SPattern &pattern);
    double                CalculatePatternReliability(const SPattern &pattern);
    
    // Harmonic pattern analysis
    SHarmonicRatios      CalculateHarmonicRatios(double x, double a, double b, double c, double d);
    bool                  ValidateHarmonicRatios(const SHarmonicRatios &ratios, ENUM_PATTERN_TYPE type);
    void                  CalculateFibonacciLevels(SPattern &pattern);
    
    // Pattern management
    void                  AddPattern(const SPattern &pattern);
    void                  RemoveOldPatterns();
    SPattern*             GetLatestPattern(ENUM_PATTERN_TYPE type = PATTERN_NONE);
    SPattern*             GetStrongestPattern();
    
    // Analysis and reporting
    SPatternStats         GetStatistics() const { return m_stats; }
    string                GetPatternReport();
    string                GetPatternSummary();
    
    // Configuration
    void                  SetConfiguration(const SPatternConfig &config);
    SPatternConfig        GetConfiguration() const { return m_config; }
    
private:
    void                  InitializeConfiguration();
    void                  UpdateMarketData();
    void                  UpdateStatistics();
    
    // Helper methods
    double                GetBodySize(int bar);
    double                GetWickSize(int bar, bool upper);
    double                GetCandleRange(int bar);
    bool                  IsBullishCandle(int bar);
    bool                  IsBearishCandle(int bar);
    
    // Geometric analysis
    double                CalculateSlope(int bar1, int bar2, bool useHigh);
    double                FindPivotHigh(int startBar, int endBar, int minBars = 2);
    double                FindPivotLow(int startBar, int endBar, int minBars = 2);
    bool                  IsBreakout(double level, int bar, bool upward);
    
    // Fibonacci calculations
    double                CalculateFibonacci(double start, double end, double ratio);
    bool                  IsFibonacciLevel(double price, double start, double end, double tolerance);
    
    // Pattern quality assessment
    ENUM_PATTERN_QUALITY CalculatePatternQuality(const SPattern &pattern);
    double                CalculateSymmetryScore(const SPattern &pattern);
    double                CalculateVolumeConfirmation(const SPattern &pattern);
    
    // Logging and debugging
    void                  LogPatternDetection(const SPattern &pattern);
    void                  LogPatternConfirmation(const SPattern &pattern);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CAdvancedPatternRecognition::CAdvancedPatternRecognition(CLogger* logger)
{
    m_logger = logger;
    m_maxPatterns = 100;
    m_dataSize = 500; // Bars to analyze
    
    // Initialize arrays
    ArrayResize(m_patterns, 0);
    ArrayResize(m_high, m_dataSize);
    ArrayResize(m_low, m_dataSize);
    ArrayResize(m_open, m_dataSize);
    ArrayResize(m_close, m_dataSize);
    ArrayResize(m_volume, m_dataSize);
    
    // Initialize statistics
    ZeroMemory(m_stats);
    
    InitializeConfiguration();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CAdvancedPatternRecognition::~CAdvancedPatternRecognition()
{
    ArrayFree(m_patterns);
    ArrayFree(m_high);
    ArrayFree(m_low);
    ArrayFree(m_open);
    ArrayFree(m_close);
    ArrayFree(m_volume);
}

//+------------------------------------------------------------------+
//| Initialize Pattern Recognition                                 |
//+------------------------------------------------------------------+
bool CAdvancedPatternRecognition::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Advanced Pattern Recognition - Invalid logger");
        return false;
    }
    
    m_logger.Info("Initializing Advanced Pattern Recognition...");
    
    // Update market data
    UpdateMarketData();
    
    // Reset statistics
    ZeroMemory(m_stats);
    m_stats.lastUpdate = TimeCurrent();
    
    m_logger.Info("Advanced Pattern Recognition initialized successfully");
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CAdvancedPatternRecognition::InitializeConfiguration()
{
    m_config.enablePatternRecognition = true;
    m_config.enableCandlestickPatterns = true;
    m_config.enableChartPatterns = true;
    m_config.enableHarmonicPatterns = true;
    
    // Detection sensitivity
    m_config.minPatternStrength = 0.6;
    m_config.minReliability = 0.7;
    m_config.maxBarsBack = 100;
    m_config.minPatternBars = 3;
    m_config.maxPatternBars = 50;
    
    // Candlestick pattern settings
    m_config.dojiBodyRatio = 0.1;        // Body < 10% of range
    m_config.hammerWickRatio = 2.0;      // Wick > 2x body
    m_config.engulfingMinRatio = 1.1;    // 110% engulfing
    
    // Chart pattern settings
    m_config.minPatternHeight = 50;      // Minimum pips
    m_config.maxPatternHeight = 500;     // Maximum pips
    m_config.symmetryTolerance = 0.2;    // 20% tolerance
    m_config.requireVolumeConfirmation = false;
    
    // Harmonic pattern settings
    m_config.fibonacciTolerance = 0.05;  // 5% tolerance
    m_config.strictHarmonicRules = true;
    m_config.minHarmonicRetracement = 0.382;
    m_config.maxHarmonicExtension = 2.618;
    
    // Filtering
    m_config.filterByTimeframe = false;
    m_config.filterByTrend = false;
    m_config.filterByVolatility = false;
    m_config.minVolatilityThreshold = 0.001;
    
    // Confirmation
    m_config.requireConfirmation = true;
    m_config.confirmationBars = 3;
    m_config.confirmationThreshold = 0.5;
}

//+------------------------------------------------------------------+
//| Update Pattern Recognition                                      |
//+------------------------------------------------------------------+
void CAdvancedPatternRecognition::UpdatePatternRecognition()
{
    if(!m_config.enablePatternRecognition)
        return;
    
    // Update market data
    UpdateMarketData();
    
    // Detect all patterns
    DetectAllPatterns();
    
    // Validate and confirm existing patterns
    for(int i = ArraySize(m_patterns) - 1; i >= 0; i--)
    {
        if(!ValidatePattern(m_patterns[i]))
        {
            // Remove invalid pattern
            for(int j = i; j < ArraySize(m_patterns) - 1; j++)
            {
                m_patterns[j] = m_patterns[j + 1];
            }
            ArrayResize(m_patterns, ArraySize(m_patterns) - 1);
        }
        else if(!m_patterns[i].isConfirmed)
        {
            ConfirmPattern(m_patterns[i]);
        }
    }
    
    // Remove old patterns
    RemoveOldPatterns();
    
    // Update statistics
    UpdateStatistics();
}

//+------------------------------------------------------------------+
//| Detect All Patterns                                           |
//+------------------------------------------------------------------+
void CAdvancedPatternRecognition::DetectAllPatterns()
{
    if(m_config.enableCandlestickPatterns)
        DetectCandlestickPatterns();
    
    if(m_config.enableChartPatterns)
        DetectChartPatterns();
    
    if(m_config.enableHarmonicPatterns)
        DetectHarmonicPatterns();
}

//+------------------------------------------------------------------+
//| Detect Candlestick Patterns                                   |
//+------------------------------------------------------------------+
void CAdvancedPatternRecognition::DetectCandlestickPatterns()
{
    for(int i = 1; i < m_config.maxBarsBack && i < m_dataSize - 3; i++)
    {
        // Single candle patterns
        if(DetectDoji(i))
        {
            SPattern pattern;
            ZeroMemory(pattern);
            pattern.type = PATTERN_DOJI;
            pattern.startBar = i;
            pattern.endBar = i;
            pattern.signal = SIGNAL_NONE; // Doji is neutral
            pattern.strength = CalculatePatternStrength(pattern);
            pattern.reliability = CalculatePatternReliability(pattern);
            pattern.detectionTime = TimeCurrent();
            pattern.isValid = true;
            
            AddPattern(pattern);
        }
        
        if(DetectHammer(i))
        {
            SPattern pattern;
            ZeroMemory(pattern);
            pattern.type = PATTERN_HAMMER;
            pattern.startBar = i;
            pattern.endBar = i;
            pattern.signal = SIGNAL_BUY; // Hammer is bullish
            pattern.strength = CalculatePatternStrength(pattern);
            pattern.reliability = CalculatePatternReliability(pattern);
            pattern.detectionTime = TimeCurrent();
            pattern.isValid = true;
            
            AddPattern(pattern);
        }
        
        // Multi-candle patterns
        if(i >= 2 && DetectEngulfing(i))
        {
            SPattern pattern;
            ZeroMemory(pattern);
            pattern.type = IsBullishCandle(i) ? PATTERN_ENGULFING_BULL : PATTERN_ENGULFING_BEAR;
            pattern.startBar = i - 1;
            pattern.endBar = i;
            pattern.signal = IsBullishCandle(i) ? SIGNAL_BUY : SIGNAL_SELL;
            pattern.strength = CalculatePatternStrength(pattern);
            pattern.reliability = CalculatePatternReliability(pattern);
            pattern.detectionTime = TimeCurrent();
            pattern.isValid = true;
            
            AddPattern(pattern);
        }
        
        if(i >= 3 && DetectMorningStar(i))
        {
            SPattern pattern;
            ZeroMemory(pattern);
            pattern.type = PATTERN_MORNING_STAR;
            pattern.startBar = i - 2;
            pattern.endBar = i;
            pattern.signal = SIGNAL_BUY;
            pattern.strength = CalculatePatternStrength(pattern);
            pattern.reliability = CalculatePatternReliability(pattern);
            pattern.detectionTime = TimeCurrent();
            pattern.isValid = true;
            
            AddPattern(pattern);
        }
    }
}

//+------------------------------------------------------------------+
//| Detect Chart Patterns                                         |
//+------------------------------------------------------------------+
void CAdvancedPatternRecognition::DetectChartPatterns()
{
    // Scan for chart patterns over different time windows
    for(int window = m_config.minPatternBars; window <= m_config.maxPatternBars; window += 5)
    {
        for(int start = window; start < m_config.maxBarsBack && start < m_dataSize - window; start++)
        {
            int end = start - window;
            
            if(DetectHeadAndShoulders(start, end))
            {
                SPattern pattern;
                ZeroMemory(pattern);
                pattern.type = PATTERN_HEAD_SHOULDERS;
                pattern.startBar = start;
                pattern.endBar = end;
                pattern.signal = SIGNAL_SELL;
                pattern.strength = CalculatePatternStrength(pattern);
                pattern.reliability = CalculatePatternReliability(pattern);
                pattern.detectionTime = TimeCurrent();
                pattern.isValid = true;
                
                AddPattern(pattern);
            }
            
            if(DetectDoubleTop(start, end))
            {
                SPattern pattern;
                ZeroMemory(pattern);
                pattern.type = PATTERN_DOUBLE_TOP;
                pattern.startBar = start;
                pattern.endBar = end;
                pattern.signal = SIGNAL_SELL;
                pattern.strength = CalculatePatternStrength(pattern);
                pattern.reliability = CalculatePatternReliability(pattern);
                pattern.detectionTime = TimeCurrent();
                pattern.isValid = true;
                
                AddPattern(pattern);
            }
            
            if(DetectTriangle(start, end))
            {
                SPattern pattern;
                ZeroMemory(pattern);
                pattern.type = PATTERN_TRIANGLE_SYMMETRICAL;
                pattern.startBar = start;
                pattern.endBar = end;
                pattern.signal = SIGNAL_NONE; // Direction depends on breakout
                pattern.strength = CalculatePatternStrength(pattern);
                pattern.reliability = CalculatePatternReliability(pattern);
                pattern.detectionTime = TimeCurrent();
                pattern.isValid = true;
                
                AddPattern(pattern);
            }
        }
    }
}

//+------------------------------------------------------------------+
//| Detect Harmonic Patterns                                      |
//+------------------------------------------------------------------+
void CAdvancedPatternRecognition::DetectHarmonicPatterns()
{
    // Scan for harmonic patterns (requires 5 points: X, A, B, C, D)
    for(int window = 20; window <= 80; window += 10)
    {
        for(int start = window; start < m_config.maxBarsBack && start < m_dataSize - window; start++)
        {
            int end = start - window;
            
            if(DetectGartley(start, end))
            {
                SPattern pattern;
                ZeroMemory(pattern);
                pattern.type = PATTERN_GARTLEY_BULL; // Determine bull/bear based on analysis
                pattern.startBar = start;
                pattern.endBar = end;
                pattern.signal = SIGNAL_BUY;
                pattern.strength = CalculatePatternStrength(pattern);
                pattern.reliability = CalculatePatternReliability(pattern);
                pattern.detectionTime = TimeCurrent();
                pattern.isValid = true;
                
                CalculateFibonacciLevels(pattern);
                AddPattern(pattern);
            }
            
            if(DetectButterfly(start, end))
            {
                SPattern pattern;
                ZeroMemory(pattern);
                pattern.type = PATTERN_BUTTERFLY_BULL;
                pattern.startBar = start;
                pattern.endBar = end;
                pattern.signal = SIGNAL_BUY;
                pattern.strength = CalculatePatternStrength(pattern);
                pattern.reliability = CalculatePatternReliability(pattern);
                pattern.detectionTime = TimeCurrent();
                pattern.isValid = true;
                
                CalculateFibonacciLevels(pattern);
                AddPattern(pattern);
            }
        }
    }
}

#endif // ADVANCED_PATTERN_RECOGNITION_MQH//+------------------------------------------------------------------+
//| Specific Pattern Detection Methods                             |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Detect Doji Pattern                                           |
//+------------------------------------------------------------------+
bool CAdvancedPatternRecognition::DetectDoji(int bar)
{
    if(bar >= m_dataSize)
        return false;
    
    double bodySize = GetBodySize(bar);
    double candleRange = GetCandleRange(bar);
    
    if(candleRange == 0)
        return false;
    
    double bodyRatio = bodySize / candleRange;
    
    return (bodyRatio <= m_config.dojiBodyRatio);
}

//+------------------------------------------------------------------+
//| Detect Hammer Pattern                                         |
//+------------------------------------------------------------------+
bool CAdvancedPatternRecognition::DetectHammer(int bar)
{
    if(bar >= m_dataSize)
        return false;
    
    double bodySize = GetBodySize(bar);
    double lowerWick = GetWickSize(bar, false);
    double upperWick = GetWickSize(bar, true);
    
    if(bodySize == 0)
        return false;
    
    // Hammer: long lower wick, small body, small upper wick
    return (lowerWick >= bodySize * m_config.hammerWickRatio && 
            upperWick <= bodySize * 0.5);
}

//+------------------------------------------------------------------+
//| Detect Engulfing Pattern                                      |
//+------------------------------------------------------------------+
bool CAdvancedPatternRecognition::DetectEngulfing(int bar)
{
    if(bar >= m_dataSize - 1)
        return false;
    
    int prevBar = bar + 1;
    
    double currentBody = GetBodySize(bar);
    double prevBody = GetBodySize(prevBar);
    
    if(prevBody == 0)
        return false;
    
    double engulfingRatio = currentBody / prevBody;
    
    // Check if current candle engulfs previous candle
    bool bullishEngulfing = IsBullishCandle(bar) && IsBearishCandle(prevBar) &&
                           m_close[bar] > m_open[prevBar] && m_open[bar] < m_close[prevBar];
    
    bool bearishEngulfing = IsBearishCandle(bar) && IsBullishCandle(prevBar) &&
                           m_close[bar] < m_open[prevBar] && m_open[bar] > m_close[prevBar];
    
    return (engulfingRatio >= m_config.engulfingMinRatio && (bullishEngulfing || bearishEngulfing));
}

//+------------------------------------------------------------------+
//| Detect Morning Star Pattern                                   |
//+------------------------------------------------------------------+
bool CAdvancedPatternRecognition::DetectMorningStar(int bar)
{
    if(bar >= m_dataSize - 2)
        return false;
    
    int bar1 = bar + 2; // First candle
    int bar2 = bar + 1; // Star candle
    int bar3 = bar;     // Third candle
    
    // First candle should be bearish
    if(!IsBearishCandle(bar1))
        return false;
    
    // Star candle should be small (doji or small body)
    double starBodyRatio = GetBodySize(bar2) / GetCandleRange(bar2);
    if(starBodyRatio > m_config.dojiBodyRatio * 2)
        return false;
    
    // Third candle should be bullish and close above midpoint of first candle
    if(!IsBullishCandle(bar3))
        return false;
    
    double firstMidpoint = (m_open[bar1] + m_close[bar1]) / 2.0;
    return (m_close[bar3] > firstMidpoint);
}

//+------------------------------------------------------------------+
//| Detect Head and Shoulders Pattern                             |
//+------------------------------------------------------------------+
bool CAdvancedPatternRecognition::DetectHeadAndShoulders(int startBar, int endBar)
{
    if(startBar - endBar < 15) // Minimum bars for H&S
        return false;
    
    // Find three peaks
    double leftShoulder = FindPivotHigh(startBar, startBar - 5);
    double head = FindPivotHigh(startBar - 5, startBar - 10);
    double rightShoulder = FindPivotHigh(startBar - 10, endBar);
    
    if(leftShoulder == 0 || head == 0 || rightShoulder == 0)
        return false;
    
    // Head should be higher than shoulders
    if(head <= leftShoulder || head <= rightShoulder)
        return false;
    
    // Shoulders should be approximately equal (within tolerance)
    double shoulderDiff = MathAbs(leftShoulder - rightShoulder);
    double avgShoulder = (leftShoulder + rightShoulder) / 2.0;
    
    if(avgShoulder > 0 && shoulderDiff / avgShoulder > m_config.symmetryTolerance)
        return false;
    
    return true;
}

//+------------------------------------------------------------------+
//| Detect Double Top Pattern                                     |
//+------------------------------------------------------------------+
bool CAdvancedPatternRecognition::DetectDoubleTop(int startBar, int endBar)
{
    if(startBar - endBar < 10) // Minimum bars for double top
        return false;
    
    // Find two peaks
    double firstPeak = FindPivotHigh(startBar, startBar - 5);
    double secondPeak = FindPivotHigh(startBar - 5, endBar);
    
    if(firstPeak == 0 || secondPeak == 0)
        return false;
    
    // Peaks should be approximately equal
    double peakDiff = MathAbs(firstPeak - secondPeak);
    double avgPeak = (firstPeak + secondPeak) / 2.0;
    
    if(avgPeak > 0 && peakDiff / avgPeak > m_config.symmetryTolerance)
        return false;
    
    // There should be a valley between peaks
    double valley = FindPivotLow(startBar - 2, startBar - 8);
    if(valley == 0 || valley >= MathMin(firstPeak, secondPeak))
        return false;
    
    return true;
}

//+------------------------------------------------------------------+
//| Detect Triangle Pattern                                       |
//+------------------------------------------------------------------+
bool CAdvancedPatternRecognition::DetectTriangle(int startBar, int endBar)
{
    if(startBar - endBar < 15) // Minimum bars for triangle
        return false;
    
    // Calculate trend lines for highs and lows
    double highSlope = CalculateSlope(startBar, endBar, true);
    double lowSlope = CalculateSlope(startBar, endBar, false);
    
    // For symmetrical triangle, slopes should converge
    // High slope should be negative, low slope should be positive
    return (highSlope < -0.0001 && lowSlope > 0.0001);
}

//+------------------------------------------------------------------+
//| Detect Gartley Pattern                                        |
//+------------------------------------------------------------------+
bool CAdvancedPatternRecognition::DetectGartley(int startBar, int endBar)
{
    if(startBar - endBar < 20) // Minimum bars for Gartley
        return false;
    
    // Find 5 points: X, A, B, C, D
    int range = startBar - endBar;
    int xBar = startBar;
    int aBar = startBar - range / 4;
    int bBar = startBar - range / 2;
    int cBar = startBar - 3 * range / 4;
    int dBar = endBar;
    
    double x = m_high[xBar];
    double a = m_low[aBar];
    double b = m_high[bBar];
    double c = m_low[cBar];
    double d = m_high[dBar];
    
    // Calculate harmonic ratios
    SHarmonicRatios ratios = CalculateHarmonicRatios(x, a, b, c, d);
    
    return ValidateHarmonicRatios(ratios, PATTERN_GARTLEY_BULL);
}

//+------------------------------------------------------------------+
//| Detect Butterfly Pattern                                      |
//+------------------------------------------------------------------+
bool CAdvancedPatternRecognition::DetectButterfly(int startBar, int endBar)
{
    if(startBar - endBar < 20) // Minimum bars for Butterfly
        return false;
    
    // Similar to Gartley but with different ratios
    int range = startBar - endBar;
    int xBar = startBar;
    int aBar = startBar - range / 4;
    int bBar = startBar - range / 2;
    int cBar = startBar - 3 * range / 4;
    int dBar = endBar;
    
    double x = m_high[xBar];
    double a = m_low[aBar];
    double b = m_high[bBar];
    double c = m_low[cBar];
    double d = m_high[dBar];
    
    SHarmonicRatios ratios = CalculateHarmonicRatios(x, a, b, c, d);
    
    return ValidateHarmonicRatios(ratios, PATTERN_BUTTERFLY_BULL);
}

//+------------------------------------------------------------------+
//| Calculate Harmonic Ratios                                     |
//+------------------------------------------------------------------+
SHarmonicRatios CAdvancedPatternRecognition::CalculateHarmonicRatios(double x, double a, double b, double c, double d)
{
    SHarmonicRatios ratios;
    ZeroMemory(ratios);
    
    double xa = MathAbs(x - a);
    double ab = MathAbs(a - b);
    double bc = MathAbs(b - c);
    double cd = MathAbs(c - d);
    
    if(xa > 0 && ab > 0 && bc > 0)
    {
        ratios.xaRatio = ab / xa;
        ratios.abRatio = bc / ab;
        ratios.bcRatio = cd / bc;
        ratios.cdRatio = cd / xa;
        ratios.tolerance = m_config.fibonacciTolerance;
        ratios.isValid = true;
    }
    
    return ratios;
}

//+------------------------------------------------------------------+
//| Validate Harmonic Ratios                                      |
//+------------------------------------------------------------------+
bool CAdvancedPatternRecognition::ValidateHarmonicRatios(const SHarmonicRatios &ratios, ENUM_PATTERN_TYPE type)
{
    if(!ratios.isValid)
        return false;
    
    double tolerance = ratios.tolerance;
    
    switch(type)
    {
        case PATTERN_GARTLEY_BULL:
        case PATTERN_GARTLEY_BEAR:
            // Gartley ratios: AB=0.618 XA, BC=0.382-0.886 AB, CD=1.272-1.618 BC
            return (MathAbs(ratios.xaRatio - 0.618) <= tolerance &&
                    ratios.abRatio >= 0.382 - tolerance && ratios.abRatio <= 0.886 + tolerance &&
                    ratios.bcRatio >= 1.272 - tolerance && ratios.bcRatio <= 1.618 + tolerance);
        
        case PATTERN_BUTTERFLY_BULL:
        case PATTERN_BUTTERFLY_BEAR:
            // Butterfly ratios: AB=0.786 XA, BC=0.382-0.886 AB, CD=1.618-2.618 BC
            return (MathAbs(ratios.xaRatio - 0.786) <= tolerance &&
                    ratios.abRatio >= 0.382 - tolerance && ratios.abRatio <= 0.886 + tolerance &&
                    ratios.bcRatio >= 1.618 - tolerance && ratios.bcRatio <= 2.618 + tolerance);
        
        default:
            return false;
    }
}

//+------------------------------------------------------------------+
//| Helper Methods                                                 |
//+------------------------------------------------------------------+

void CAdvancedPatternRecognition::UpdateMarketData()
{
    // Copy market data for analysis
    CopyHigh(_Symbol, PERIOD_CURRENT, 0, m_dataSize, m_high);
    CopyLow(_Symbol, PERIOD_CURRENT, 0, m_dataSize, m_low);
    CopyOpen(_Symbol, PERIOD_CURRENT, 0, m_dataSize, m_open);
    CopyClose(_Symbol, PERIOD_CURRENT, 0, m_dataSize, m_close);
    CopyTickVolume(_Symbol, PERIOD_CURRENT, 0, m_dataSize, m_volume);
}

double CAdvancedPatternRecognition::GetBodySize(int bar)
{
    if(bar >= m_dataSize)
        return 0.0;
    
    return MathAbs(m_close[bar] - m_open[bar]);
}

double CAdvancedPatternRecognition::GetWickSize(int bar, bool upper)
{
    if(bar >= m_dataSize)
        return 0.0;
    
    if(upper)
        return m_high[bar] - MathMax(m_open[bar], m_close[bar]);
    else
        return MathMin(m_open[bar], m_close[bar]) - m_low[bar];
}

double CAdvancedPatternRecognition::GetCandleRange(int bar)
{
    if(bar >= m_dataSize)
        return 0.0;
    
    return m_high[bar] - m_low[bar];
}

bool CAdvancedPatternRecognition::IsBullishCandle(int bar)
{
    if(bar >= m_dataSize)
        return false;
    
    return m_close[bar] > m_open[bar];
}

bool CAdvancedPatternRecognition::IsBearishCandle(int bar)
{
    if(bar >= m_dataSize)
        return false;
    
    return m_close[bar] < m_open[bar];
}

double CAdvancedPatternRecognition::FindPivotHigh(int startBar, int endBar, int minBars = 2)
{
    double maxHigh = 0.0;
    
    for(int i = startBar; i >= endBar && i >= 0; i--)
    {
        if(i < m_dataSize && m_high[i] > maxHigh)
            maxHigh = m_high[i];
    }
    
    return maxHigh;
}

double CAdvancedPatternRecognition::FindPivotLow(int startBar, int endBar, int minBars = 2)
{
    double minLow = DBL_MAX;
    
    for(int i = startBar; i >= endBar && i >= 0; i--)
    {
        if(i < m_dataSize && m_low[i] < minLow)
            minLow = m_low[i];
    }
    
    return (minLow == DBL_MAX) ? 0.0 : minLow;
}

void CAdvancedPatternRecognition::AddPattern(const SPattern &pattern)
{
    if(ArraySize(m_patterns) >= m_maxPatterns)
    {
        // Remove oldest pattern
        for(int i = 0; i < ArraySize(m_patterns) - 1; i++)
        {
            m_patterns[i] = m_patterns[i + 1];
        }
        ArrayResize(m_patterns, ArraySize(m_patterns) - 1);
    }
    
    int newSize = ArraySize(m_patterns) + 1;
    ArrayResize(m_patterns, newSize);
    m_patterns[newSize - 1] = pattern;
    
    LogPatternDetection(pattern);
}

void CAdvancedPatternRecognition::LogPatternDetection(const SPattern &pattern)
{
    if(m_logger != NULL)
    {
        string patternName = EnumToString(pattern.type);
        m_logger.Info(StringFormat("Pattern detected: %s, Strength: %.2f, Signal: %s",
                                  patternName, pattern.strength,
                                  pattern.signal == SIGNAL_BUY ? "BUY" : 
                                  pattern.signal == SIGNAL_SELL ? "SELL" : "NONE"));
    }
}

#endif // ADVANCED_PATTERN_RECOGNITION_MQH
//+------------------------------------------------------------------+
//|                                MultiTimeframeAnalyzer.mqh      |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Multi-timeframe analysis for signal confirmation and validation |
//+------------------------------------------------------------------+

#ifndef MULTI_TIMEFRAME_ANALYZER_MQH
#define MULTI_TIMEFRAME_ANALYZER_MQH

#include "..\Data\MultiTimeframeData.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Multi-Timeframe Analyzer Class                                 |
//+------------------------------------------------------------------+
class CMultiTimeframeAnalyzer
{
private:
    CLogger*              m_logger;
    SMultiTimeframeConfig m_config;
    SMultiTimeframeSignal m_currentSignal;
    
    // Timeframe data
    ENUM_TIMEFRAMES      m_timeframes[6];
    datetime              m_lastUpdate[6];
    
    // Technical indicator handles
    int                   m_maFastHandles[6];
    int                   m_maSlowHandles[6];
    int                   m_rsiHandles[6];
    int                   m_atrHandles[6];
    int                   m_adxHandles[6];
    
public:
                         CMultiTimeframeAnalyzer(CLogger* logger);
                        ~CMultiTimeframeAnalyzer();
    
    bool                  Initialize();
    void                  UpdateAnalysis();
    
    // Analysis methods
    SMultiTimeframeSignal GetCurrentSignal();
    STimeframeAnalysis   AnalyzeTimeframe(ENUM_TIMEFRAMES timeframe);
    bool                  ValidateSignal(ENUM_SIGNAL_TYPE signal);
    
    // Consensus analysis
    double                CalculateTrendAlignment();
    double                CalculateMomentumAlignment();
    double                CalculateVolatilityScore();
    bool                  CheckMajorTrendConfirmation();
    
    // Signal strength calculation
    double                CalculateSignalStrength();
    double                CalculateConfidence();
    
    // Individual timeframe analysis
    ENUM_SIGNAL_TYPE     AnalyzeTrend(ENUM_TIMEFRAMES timeframe);
    double                CalculateMomentum(ENUM_TIMEFRAMES timeframe);
    double                CalculateVolatility(ENUM_TIMEFRAMES timeframe);
    void                  FindSupportResistance(ENUM_TIMEFRAMES timeframe, double &support, double &resistance);
    
    // Configuration
    void                  SetConfiguration(const SMultiTimeframeConfig &config);
    SMultiTimeframeConfig GetConfiguration() const { return m_config; }
    
    // Reporting
    string                GetAnalysisReport();
    string                GetTimeframeSummary();
    
private:
    void                  InitializeConfiguration();
    void                  InitializeTimeframes();
    void                  InitializeIndicators();
    bool                  CreateIndicatorHandles();
    void                  CleanupIndicators();
    
    // Helper methods
    int                   GetTimeframeIndex(ENUM_TIMEFRAMES timeframe);
    bool                  ShouldUpdateTimeframe(ENUM_TIMEFRAMES timeframe);
    void                  UpdateTimeframeData(int index);
    double                GetIndicatorValue(int handle, int shift = 0);
    
    // Analysis helpers
    double                CalculateWeightedSignal();
    bool                  IsTimeframeValid(int index);
    void                  LogTimeframeAnalysis(const STimeframeAnalysis &analysis);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CMultiTimeframeAnalyzer::CMultiTimeframeAnalyzer(CLogger* logger)
{
    m_logger = logger;
    
    // Initialize arrays
    for(int i = 0; i < 6; i++)
    {
        m_lastUpdate[i] = 0;
        m_maFastHandles[i] = INVALID_HANDLE;
        m_maSlowHandles[i] = INVALID_HANDLE;
        m_rsiHandles[i] = INVALID_HANDLE;
        m_atrHandles[i] = INVALID_HANDLE;
        m_adxHandles[i] = INVALID_HANDLE;
    }
    
    // Initialize signal structure
    ZeroMemory(m_currentSignal);
    
    InitializeConfiguration();
    InitializeTimeframes();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CMultiTimeframeAnalyzer::~CMultiTimeframeAnalyzer()
{
    CleanupIndicators();
}

//+------------------------------------------------------------------+
//| Initialize Analyzer                                            |
//+------------------------------------------------------------------+
bool CMultiTimeframeAnalyzer::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Multi-Timeframe Analyzer - Invalid logger");
        return false;
    }
    
    m_logger.Info("Initializing Multi-Timeframe Analyzer...");
    
    // Initialize indicators
    if(!CreateIndicatorHandles())
    {
        m_logger.Error("Failed to create indicator handles");
        return false;
    }
    
    // Reset signal data
    ZeroMemory(m_currentSignal);
    m_currentSignal.signalTime = TimeCurrent();
    
    m_logger.Info("Multi-Timeframe Analyzer initialized successfully");
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CMultiTimeframeAnalyzer::InitializeConfiguration()
{
    m_config.enableMultiTimeframe = true;
    
    // Timeframe weights (higher timeframes get more weight)
    m_config.weights.m1Weight = 0.05;
    m_config.weights.m5Weight = 0.10;
    m_config.weights.m15Weight = 0.15;
    m_config.weights.h1Weight = 0.25;
    m_config.weights.h4Weight = 0.30;
    m_config.weights.d1Weight = 0.15;
    
    m_config.weights.requireMajorTrendAlignment = true;
    m_config.weights.enableMinorTimeframes = true;
    m_config.weights.minimumConfidence = 0.6;
    m_config.weights.minimumConfirmingTimeframes = 3;
    
    // Technical indicator settings
    m_config.maFastPeriod = 14;
    m_config.maSlowPeriod = 28;
    m_config.rsiPeriod = 14;
    m_config.atrPeriod = 14;
    m_config.adxPeriod = 14;
    
    // Analysis settings
    m_config.enableTrendAnalysis = true;
    m_config.enableMomentumAnalysis = true;
    m_config.enableVolatilityAnalysis = true;
    m_config.enableSupportResistance = true;
    
    // Signal filtering
    m_config.trendAlignmentThreshold = 0.7;
    m_config.momentumThreshold = 0.6;
    m_config.volatilityThreshold = 0.5;
    
    // Update settings
    m_config.updateIntervalSeconds = 60; // Update every minute
    m_config.updateOnNewBar = true;
}

//+------------------------------------------------------------------+
//| Initialize Timeframes                                          |
//+------------------------------------------------------------------+
void CMultiTimeframeAnalyzer::InitializeTimeframes()
{
    m_timeframes[0] = PERIOD_M1;
    m_timeframes[1] = PERIOD_M5;
    m_timeframes[2] = PERIOD_M15;
    m_timeframes[3] = PERIOD_H1;
    m_timeframes[4] = PERIOD_H4;
    m_timeframes[5] = PERIOD_D1;
}

//+------------------------------------------------------------------+
//| Create Indicator Handles                                       |
//+------------------------------------------------------------------+
bool CMultiTimeframeAnalyzer::CreateIndicatorHandles()
{
    for(int i = 0; i < 6; i++)
    {
        ENUM_TIMEFRAMES tf = m_timeframes[i];
        
        // Moving averages
        m_maFastHandles[i] = iMA(_Symbol, tf, m_config.maFastPeriod, 0, MODE_EMA, PRICE_CLOSE);
        m_maSlowHandles[i] = iMA(_Symbol, tf, m_config.maSlowPeriod, 0, MODE_EMA, PRICE_CLOSE);
        
        // RSI
        m_rsiHandles[i] = iRSI(_Symbol, tf, m_config.rsiPeriod, PRICE_CLOSE);
        
        // ATR
        m_atrHandles[i] = iATR(_Symbol, tf, m_config.atrPeriod);
        
        // ADX
        m_adxHandles[i] = iADX(_Symbol, tf, m_config.adxPeriod);
        
        // Validate handles
        if(m_maFastHandles[i] == INVALID_HANDLE || m_maSlowHandles[i] == INVALID_HANDLE ||
           m_rsiHandles[i] == INVALID_HANDLE || m_atrHandles[i] == INVALID_HANDLE ||
           m_adxHandles[i] == INVALID_HANDLE)
        {
            m_logger.Error(StringFormat("Failed to create indicators for timeframe %s", 
                                       EnumToString(tf)));
            return false;
        }
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Update Analysis                                                |
//+------------------------------------------------------------------+
void CMultiTimeframeAnalyzer::UpdateAnalysis()
{
    if(!m_config.enableMultiTimeframe)
        return;
    
    // Update each timeframe
    for(int i = 0; i < 6; i++)
    {
        if(ShouldUpdateTimeframe(m_timeframes[i]))
        {
            UpdateTimeframeData(i);
            m_currentSignal.timeframes[i] = AnalyzeTimeframe(m_timeframes[i]);
        }
    }
    
    // Calculate consensus signal
    m_currentSignal.trendAlignment = CalculateTrendAlignment();
    m_currentSignal.momentumAlignment = CalculateMomentumAlignment();
    m_currentSignal.volatilityScore = CalculateVolatilityScore();
    m_currentSignal.majorTrendConfirmation = CheckMajorTrendConfirmation();
    
    // Calculate overall signal
    m_currentSignal.signalStrength = CalculateSignalStrength();
    m_currentSignal.confidence = CalculateConfidence();
    m_currentSignal.primarySignal = CalculateWeightedSignal() > 0 ? SIGNAL_BUY : SIGNAL_SELL;
    
    // Count confirming/conflicting timeframes
    m_currentSignal.confirmingTimeframes = 0;
    m_currentSignal.conflictingTimeframes = 0;
    
    for(int i = 0; i < 6; i++)
    {
        if(m_currentSignal.timeframes[i].isValid)
        {
            if(m_currentSignal.timeframes[i].trendDirection == m_currentSignal.primarySignal)
                m_currentSignal.confirmingTimeframes++;
            else
                m_currentSignal.conflictingTimeframes++;
        }
    }
    
    // Validate signal
    m_currentSignal.isValid = (m_currentSignal.confirmingTimeframes >= m_config.weights.minimumConfirmingTimeframes &&
                              m_currentSignal.confidence >= m_config.weights.minimumConfidence);
    
    m_currentSignal.signalTime = TimeCurrent();
    
    if(m_currentSignal.isValid)
    {
        m_logger.Debug(StringFormat("Multi-timeframe signal: %s, Strength: %.2f, Confidence: %.2f, Confirming: %d",
                                   m_currentSignal.primarySignal == SIGNAL_BUY ? "BUY" : "SELL",
                                   m_currentSignal.signalStrength,
                                   m_currentSignal.confidence,
                                   m_currentSignal.confirmingTimeframes));
    }
}

//+------------------------------------------------------------------+
//| Analyze Timeframe                                             |
//+------------------------------------------------------------------+
STimeframeAnalysis CMultiTimeframeAnalyzer::AnalyzeTimeframe(ENUM_TIMEFRAMES timeframe)
{
    STimeframeAnalysis analysis;
    ZeroMemory(analysis);
    
    analysis.timeframe = timeframe;
    analysis.lastUpdate = TimeCurrent();
    
    int index = GetTimeframeIndex(timeframe);
    if(index < 0)
    {
        analysis.isValid = false;
        return analysis;
    }
    
    // Get indicator values
    analysis.maFast = GetIndicatorValue(m_maFastHandles[index]);
    analysis.maSlow = GetIndicatorValue(m_maSlowHandles[index]);
    analysis.rsi = GetIndicatorValue(m_rsiHandles[index]);
    analysis.atr = GetIndicatorValue(m_atrHandles[index]);
    analysis.adx = GetIndicatorValue(m_adxHandles[index]);
    
    // Analyze trend
    analysis.trendDirection = AnalyzeTrend(timeframe);
    analysis.trendStrength = analysis.adx / 100.0; // Normalize ADX
    
    // Calculate momentum
    analysis.momentum = CalculateMomentum(timeframe);
    
    // Calculate volatility
    analysis.volatility = CalculateVolatility(timeframe);
    
    // Find support/resistance
    FindSupportResistance(timeframe, analysis.support, analysis.resistance);
    
    // Check for breakouts
    double currentPrice = SymbolInfoDouble(_Symbol, SYMBOL_BID);
    analysis.breakoutDetected = (currentPrice > analysis.resistance || currentPrice < analysis.support);
    
    analysis.isValid = (analysis.maFast > 0 && analysis.maSlow > 0 && analysis.rsi > 0);
    
    return analysis;
}

//+------------------------------------------------------------------+
//| Calculate Trend Alignment                                      |
//+------------------------------------------------------------------+
double CMultiTimeframeAnalyzer::CalculateTrendAlignment()
{
    int bullishCount = 0;
    int bearishCount = 0;
    int validCount = 0;
    
    for(int i = 0; i < 6; i++)
    {
        if(m_currentSignal.timeframes[i].isValid)
        {
            validCount++;
            if(m_currentSignal.timeframes[i].trendDirection == SIGNAL_BUY)
                bullishCount++;
            else if(m_currentSignal.timeframes[i].trendDirection == SIGNAL_SELL)
                bearishCount++;
        }
    }
    
    if(validCount == 0)
        return 0.0;
    
    // Return alignment score (-1 to 1)
    return (double)(bullishCount - bearishCount) / validCount;
}

//+------------------------------------------------------------------+
//| Calculate Signal Strength                                      |
//+------------------------------------------------------------------+
double CMultiTimeframeAnalyzer::CalculateSignalStrength()
{
    double weightedStrength = 0.0;
    double totalWeight = 0.0;
    
    double weights[6] = {
        m_config.weights.m1Weight,
        m_config.weights.m5Weight,
        m_config.weights.m15Weight,
        m_config.weights.h1Weight,
        m_config.weights.h4Weight,
        m_config.weights.d1Weight
    };
    
    for(int i = 0; i < 6; i++)
    {
        if(m_currentSignal.timeframes[i].isValid)
        {
            weightedStrength += m_currentSignal.timeframes[i].trendStrength * weights[i];
            totalWeight += weights[i];
        }
    }
    
    return (totalWeight > 0) ? weightedStrength / totalWeight : 0.0;
}

//+------------------------------------------------------------------+
//| Get Current Signal                                             |
//+------------------------------------------------------------------+
SMultiTimeframeSignal CMultiTimeframeAnalyzer::GetCurrentSignal()
{
    return m_currentSignal;
}

#endif // MULTI_TIMEFRAME_ANALYZER_MQH//+------------------------------------------------------------------+
//| Helper Methods Implementation                                   |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Analyze Trend                                                  |
//+------------------------------------------------------------------+
ENUM_SIGNAL_TYPE CMultiTimeframeAnalyzer::AnalyzeTrend(ENUM_TIMEFRAMES timeframe)
{
    int index = GetTimeframeIndex(timeframe);
    if(index < 0)
        return SIGNAL_NONE;
    
    double maFast = GetIndicatorValue(m_maFastHandles[index]);
    double maSlow = GetIndicatorValue(m_maSlowHandles[index]);
    
    if(maFast > maSlow)
        return SIGNAL_BUY;
    else if(maFast < maSlow)
        return SIGNAL_SELL;
    
    return SIGNAL_NONE;
}

//+------------------------------------------------------------------+
//| Calculate Momentum                                             |
//+------------------------------------------------------------------+
double CMultiTimeframeAnalyzer::CalculateMomentum(ENUM_TIMEFRAMES timeframe)
{
    int index = GetTimeframeIndex(timeframe);
    if(index < 0)
        return 0.0;
    
    double rsi = GetIndicatorValue(m_rsiHandles[index]);
    
    // Normalize RSI to momentum score (-1 to 1)
    return (rsi - 50.0) / 50.0;
}

//+------------------------------------------------------------------+
//| Calculate Volatility                                          |
//+------------------------------------------------------------------+
double CMultiTimeframeAnalyzer::CalculateVolatility(ENUM_TIMEFRAMES timeframe)
{
    int index = GetTimeframeIndex(timeframe);
    if(index < 0)
        return 0.0;
    
    double atr = GetIndicatorValue(m_atrHandles[index]);
    double currentPrice = SymbolInfoDouble(_Symbol, SYMBOL_BID);
    
    if(currentPrice > 0)
        return atr / currentPrice; // Normalized volatility
    
    return 0.0;
}

//+------------------------------------------------------------------+
//| Find Support and Resistance                                   |
//+------------------------------------------------------------------+
void CMultiTimeframeAnalyzer::FindSupportResistance(ENUM_TIMEFRAMES timeframe, double &support, double &resistance)
{
    // Simplified support/resistance calculation
    // In a real implementation, this would use pivot points, fractals, or other methods
    
    double high = iHigh(_Symbol, timeframe, 1);
    double low = iLow(_Symbol, timeframe, 1);
    double close = iClose(_Symbol, timeframe, 1);
    
    // Simple pivot point calculation
    double pivot = (high + low + close) / 3.0;
    double range = high - low;
    
    support = pivot - range * 0.618; // Fibonacci level
    resistance = pivot + range * 0.618;
}

//+------------------------------------------------------------------+
//| Calculate Momentum Alignment                                   |
//+------------------------------------------------------------------+
double CMultiTimeframeAnalyzer::CalculateMomentumAlignment()
{
    double totalMomentum = 0.0;
    int validCount = 0;
    
    for(int i = 0; i < 6; i++)
    {
        if(m_currentSignal.timeframes[i].isValid)
        {
            totalMomentum += m_currentSignal.timeframes[i].momentum;
            validCount++;
        }
    }
    
    return (validCount > 0) ? totalMomentum / validCount : 0.0;
}

//+------------------------------------------------------------------+
//| Calculate Volatility Score                                    |
//+------------------------------------------------------------------+
double CMultiTimeframeAnalyzer::CalculateVolatilityScore()
{
    double totalVolatility = 0.0;
    int validCount = 0;
    
    for(int i = 0; i < 6; i++)
    {
        if(m_currentSignal.timeframes[i].isValid)
        {
            totalVolatility += m_currentSignal.timeframes[i].volatility;
            validCount++;
        }
    }
    
    return (validCount > 0) ? totalVolatility / validCount : 0.0;
}

//+------------------------------------------------------------------+
//| Check Major Trend Confirmation                                |
//+------------------------------------------------------------------+
bool CMultiTimeframeAnalyzer::CheckMajorTrendConfirmation()
{
    // Check if H4 and D1 timeframes agree
    bool h4Valid = false, d1Valid = false;
    ENUM_SIGNAL_TYPE h4Trend = SIGNAL_NONE, d1Trend = SIGNAL_NONE;
    
    for(int i = 0; i < 6; i++)
    {
        if(m_currentSignal.timeframes[i].isValid)
        {
            if(m_currentSignal.timeframes[i].timeframe == PERIOD_H4)
            {
                h4Valid = true;
                h4Trend = m_currentSignal.timeframes[i].trendDirection;
            }
            else if(m_currentSignal.timeframes[i].timeframe == PERIOD_D1)
            {
                d1Valid = true;
                d1Trend = m_currentSignal.timeframes[i].trendDirection;
            }
        }
    }
    
    return (h4Valid && d1Valid && h4Trend == d1Trend && h4Trend != SIGNAL_NONE);
}

//+------------------------------------------------------------------+
//| Calculate Confidence                                           |
//+------------------------------------------------------------------+
double CMultiTimeframeAnalyzer::CalculateConfidence()
{
    double confidence = 0.0;
    
    // Base confidence on trend alignment
    double alignment = MathAbs(m_currentSignal.trendAlignment);
    confidence += alignment * 0.4; // 40% weight
    
    // Add momentum component
    double momentum = MathAbs(m_currentSignal.momentumAlignment);
    confidence += momentum * 0.3; // 30% weight
    
    // Add confirming timeframes component
    double confirmationRatio = (double)m_currentSignal.confirmingTimeframes / 
                              (m_currentSignal.confirmingTimeframes + m_currentSignal.conflictingTimeframes);
    confidence += confirmationRatio * 0.2; // 20% weight
    
    // Add major trend confirmation bonus
    if(m_currentSignal.majorTrendConfirmation)
        confidence += 0.1; // 10% bonus
    
    return MathMin(1.0, confidence);
}

//+------------------------------------------------------------------+
//| Calculate Weighted Signal                                      |
//+------------------------------------------------------------------+
double CMultiTimeframeAnalyzer::CalculateWeightedSignal()
{
    double weightedSignal = 0.0;
    double totalWeight = 0.0;
    
    double weights[6] = {
        m_config.weights.m1Weight,
        m_config.weights.m5Weight,
        m_config.weights.m15Weight,
        m_config.weights.h1Weight,
        m_config.weights.h4Weight,
        m_config.weights.d1Weight
    };
    
    for(int i = 0; i < 6; i++)
    {
        if(m_currentSignal.timeframes[i].isValid)
        {
            double signalValue = (m_currentSignal.timeframes[i].trendDirection == SIGNAL_BUY) ? 1.0 : -1.0;
            weightedSignal += signalValue * weights[i];
            totalWeight += weights[i];
        }
    }
    
    return (totalWeight > 0) ? weightedSignal / totalWeight : 0.0;
}

//+------------------------------------------------------------------+
//| Validate Signal                                               |
//+------------------------------------------------------------------+
bool CMultiTimeframeAnalyzer::ValidateSignal(ENUM_SIGNAL_TYPE signal)
{
    if(!m_currentSignal.isValid)
        return false;
    
    // Check if signal matches current analysis
    if(m_currentSignal.primarySignal != signal)
        return false;
    
    // Check confidence threshold
    if(m_currentSignal.confidence < m_config.weights.minimumConfidence)
        return false;
    
    // Check minimum confirming timeframes
    if(m_currentSignal.confirmingTimeframes < m_config.weights.minimumConfirmingTimeframes)
        return false;
    
    // Check major trend alignment if required
    if(m_config.weights.requireMajorTrendAlignment && !m_currentSignal.majorTrendConfirmation)
        return false;
    
    return true;
}

//+------------------------------------------------------------------+
//| Get Analysis Report                                           |
//+------------------------------------------------------------------+
string CMultiTimeframeAnalyzer::GetAnalysisReport()
{
    string report = "=== MULTI-TIMEFRAME ANALYSIS REPORT ===\n\n";
    
    report += StringFormat("Primary Signal: %s\n", 
                          m_currentSignal.primarySignal == SIGNAL_BUY ? "BUY" : 
                          m_currentSignal.primarySignal == SIGNAL_SELL ? "SELL" : "NONE");
    report += StringFormat("Signal Strength: %.2f\n", m_currentSignal.signalStrength);
    report += StringFormat("Confidence: %.2f\n", m_currentSignal.confidence);
    report += StringFormat("Trend Alignment: %.2f\n", m_currentSignal.trendAlignment);
    report += StringFormat("Momentum Alignment: %.2f\n", m_currentSignal.momentumAlignment);
    report += StringFormat("Volatility Score: %.3f\n", m_currentSignal.volatilityScore);
    report += StringFormat("Major Trend Confirmation: %s\n", m_currentSignal.majorTrendConfirmation ? "YES" : "NO");
    report += StringFormat("Confirming Timeframes: %d\n", m_currentSignal.confirmingTimeframes);
    report += StringFormat("Conflicting Timeframes: %d\n", m_currentSignal.conflictingTimeframes);
    report += StringFormat("Signal Valid: %s\n", m_currentSignal.isValid ? "YES" : "NO");
    report += StringFormat("Last Update: %s\n\n", TimeToString(m_currentSignal.signalTime));
    
    report += GetTimeframeSummary();
    
    return report;
}

//+------------------------------------------------------------------+
//| Get Timeframe Summary                                          |
//+------------------------------------------------------------------+
string CMultiTimeframeAnalyzer::GetTimeframeSummary()
{
    string summary = "TIMEFRAME BREAKDOWN:\n";
    
    string timeframeNames[6] = {"M1", "M5", "M15", "H1", "H4", "D1"};
    
    for(int i = 0; i < 6; i++)
    {
        if(m_currentSignal.timeframes[i].isValid)
        {
            summary += StringFormat("%s: %s | Strength: %.2f | Momentum: %.2f | Volatility: %.3f\n",
                                   timeframeNames[i],
                                   m_currentSignal.timeframes[i].trendDirection == SIGNAL_BUY ? "BUY" : 
                                   m_currentSignal.timeframes[i].trendDirection == SIGNAL_SELL ? "SELL" : "NONE",
                                   m_currentSignal.timeframes[i].trendStrength,
                                   m_currentSignal.timeframes[i].momentum,
                                   m_currentSignal.timeframes[i].volatility);
        }
        else
        {
            summary += StringFormat("%s: INVALID\n", timeframeNames[i]);
        }
    }
    
    return summary;
}

//+------------------------------------------------------------------+
//| Helper Methods                                                 |
//+------------------------------------------------------------------+

int CMultiTimeframeAnalyzer::GetTimeframeIndex(ENUM_TIMEFRAMES timeframe)
{
    for(int i = 0; i < 6; i++)
    {
        if(m_timeframes[i] == timeframe)
            return i;
    }
    return -1;
}

bool CMultiTimeframeAnalyzer::ShouldUpdateTimeframe(ENUM_TIMEFRAMES timeframe)
{
    int index = GetTimeframeIndex(timeframe);
    if(index < 0)
        return false;
    
    datetime currentTime = TimeCurrent();
    
    // Update based on interval or new bar
    if(m_config.updateOnNewBar)
    {
        datetime lastBarTime = iTime(_Symbol, timeframe, 0);
        return (lastBarTime > m_lastUpdate[index]);
    }
    else
    {
        return (currentTime - m_lastUpdate[index] >= m_config.updateIntervalSeconds);
    }
}

void CMultiTimeframeAnalyzer::UpdateTimeframeData(int index)
{
    m_lastUpdate[index] = TimeCurrent();
}

double CMultiTimeframeAnalyzer::GetIndicatorValue(int handle, int shift = 0)
{
    if(handle == INVALID_HANDLE)
        return 0.0;
    
    double buffer[1];
    if(CopyBuffer(handle, 0, shift, 1, buffer) <= 0)
        return 0.0;
    
    return buffer[0];
}

void CMultiTimeframeAnalyzer::CleanupIndicators()
{
    for(int i = 0; i < 6; i++)
    {
        if(m_maFastHandles[i] != INVALID_HANDLE)
            IndicatorRelease(m_maFastHandles[i]);
        if(m_maSlowHandles[i] != INVALID_HANDLE)
            IndicatorRelease(m_maSlowHandles[i]);
        if(m_rsiHandles[i] != INVALID_HANDLE)
            IndicatorRelease(m_rsiHandles[i]);
        if(m_atrHandles[i] != INVALID_HANDLE)
            IndicatorRelease(m_atrHandles[i]);
        if(m_adxHandles[i] != INVALID_HANDLE)
            IndicatorRelease(m_adxHandles[i]);
    }
}

void CMultiTimeframeAnalyzer::SetConfiguration(const SMultiTimeframeConfig &config)
{
    m_config = config;
    m_logger.Info("Multi-timeframe configuration updated");
}

#endif // MULTI_TIMEFRAME_ANALYZER_MQH
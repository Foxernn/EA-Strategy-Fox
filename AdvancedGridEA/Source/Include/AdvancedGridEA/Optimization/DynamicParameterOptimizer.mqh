//+------------------------------------------------------------------+
//|                           DynamicParameterOptimizer.mqh        |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Real-time parameter adjustment based on performance feedback   |
//+------------------------------------------------------------------+

#ifndef DYNAMIC_PARAMETER_OPTIMIZER_MQH
#define DYNAMIC_PARAMETER_OPTIMIZER_MQH

#include "..\Data\DynamicOptimizationData.mqh"
#include "..\Data\MarketRegimeData.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Dynamic Parameter Optimizer Class                              |
//+------------------------------------------------------------------+
class CDynamicParameterOptimizer
{
private:
    CLogger*              m_logger;
    SDynamicOptimizationConfig m_config;
    SOptimizationStatistics m_statistics;
    SPerformanceMetrics   m_currentMetrics;
    SMarketAdaptation     m_marketAdaptation;
    
    // Dynamic parameters
    SDynamicParameter     m_parameters[];
    SAdaptationRule       m_adaptationRules[];
    
    // Performance tracking
    double                m_performanceHistory[];
    datetime              m_performanceTimeHistory[];
    int                   m_performanceHistorySize;
    
    // Optimization state
    bool                  m_isOptimizing;
    datetime              m_lastOptimization;
    int                   m_adjustmentsToday;
    
public:
                         CDynamicParameterOptimizer(CLogger* logger);
                        ~CDynamicParameterOptimizer();
    
    bool                  Initialize();
    void                  UpdateOptimization();
    
    // Parameter management
    void                  AddParameter(const string &name, double current, double min, double max, 
                                     double step, bool isInteger = false);
    void                  SetParameterValue(const string &name, double value);
    double                GetParameterValue(const string &name);
    bool                  IsParameterOptimized(const string &name);
    
    // Optimization control
    bool                  StartOptimization();
    bool                  StopOptimization();
    void                  PauseOptimization();
    void                  ResumeOptimization();
    
    // Performance monitoring
    void                  UpdatePerformanceMetrics();
    void                  EvaluateParameterPerformance();
    bool                  ShouldOptimizeParameters();
    
    // Parameter adjustment
    void                  OptimizeParameters();
    void                  AdjustParameter(const string &name, ENUM_PARAMETER_ADJUSTMENT_TYPE type, double value = 0);
    void                  AdaptToMarketConditions();
    void                  AdaptToPerformance();
    
    // Adaptation rules
    void                  AddAdaptationRule(const string &paramName, const string &condition, 
                                          double threshold, ENUM_PARAMETER_ADJUSTMENT_TYPE adjustType, 
                                          double adjustValue);
    void                  ProcessAdaptationRules();
    bool                  EvaluateCondition(const string &condition, double threshold);
    
    // Market regime adaptation
    void                  SetMarketRegime(ENUM_MARKET_REGIME regime, double volatility, double trendStrength);
    void                  LoadRegimeParameters(ENUM_MARKET_REGIME regime);
    void                  SaveRegimeParameters(ENUM_MARKET_REGIME regime);
    
    // Safety controls
    bool                  CheckSafetyLimits();
    void                  ApplyEmergencyStop();
    void                  ResetToDefaults();
    
    // Statistics and reporting
    SOptimizationStatistics GetStatistics() const { return m_statistics; }
    SPerformanceMetrics   GetPerformanceMetrics() const { return m_currentMetrics; }
    string                GetOptimizationReport();
    string                GetParameterReport();
    
    // Configuration
    void                  SetConfiguration(const SDynamicOptimizationConfig &config);
    SDynamicOptimizationConfig GetConfiguration() const { return m_config; }
    
private:
    void                  InitializeConfiguration();
    void                  InitializeDefaultParameters();
    void                  InitializeAdaptationRules();
    
    // Performance calculation
    void                  CalculatePerformanceMetrics();
    double                CalculatePerformanceScore();
    double                CalculateParameterImpact(const string &name);
    
    // Parameter optimization algorithms
    void                  OptimizeByPerformance();
    void                  OptimizeByMarketRegime();
    void                  OptimizeByVolatility();
    void                  OptimizeByDrawdown();
    
    // Helper methods
    int                   FindParameterIndex(const string &name);
    void                  UpdateParameterHistory(int index, double performance);
    bool                  IsWithinAdjustmentLimits();
    void                  LogParameterChange(const string &name, double oldValue, double newValue, const string &reason);
    
    // Validation
    bool                  ValidateParameterValue(int index, double value);
    void                  ClampParameterValue(int index, double &value);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CDynamicParameterOptimizer::CDynamicParameterOptimizer(CLogger* logger)
{
    m_logger = logger;
    m_performanceHistorySize = 100;
    m_isOptimizing = false;
    m_lastOptimization = 0;
    m_adjustmentsToday = 0;
    
    // Initialize arrays
    ArrayResize(m_parameters, 0);
    ArrayResize(m_adaptationRules, 0);
    ArrayResize(m_performanceHistory, m_performanceHistorySize);
    ArrayResize(m_performanceTimeHistory, m_performanceHistorySize);
    
    // Initialize structures
    ZeroMemory(m_statistics);
    ZeroMemory(m_currentMetrics);
    ZeroMemory(m_marketAdaptation);
    
    InitializeConfiguration();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CDynamicParameterOptimizer::~CDynamicParameterOptimizer()
{
    ArrayFree(m_parameters);
    ArrayFree(m_adaptationRules);
    ArrayFree(m_performanceHistory);
    ArrayFree(m_performanceTimeHistory);
}

//+------------------------------------------------------------------+
//| Initialize Optimizer                                           |
//+------------------------------------------------------------------+
bool CDynamicParameterOptimizer::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Dynamic Parameter Optimizer - Invalid logger");
        return false;
    }
    
    m_logger.Info("Initializing Dynamic Parameter Optimizer...");
    
    // Initialize default parameters
    InitializeDefaultParameters();
    
    // Initialize adaptation rules
    InitializeAdaptationRules();
    
    // Reset statistics
    ZeroMemory(m_statistics);
    m_statistics.firstOptimization = TimeCurrent();
    m_statistics.lastUpdate = TimeCurrent();
    
    // Reset state
    m_isOptimizing = false;
    m_lastOptimization = 0;
    m_adjustmentsToday = 0;
    
    m_logger.Info(StringFormat("Dynamic Parameter Optimizer initialized - Strategy: %d, Parameters: %d",
                              m_config.strategy, ArraySize(m_parameters)));
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CDynamicParameterOptimizer::InitializeConfiguration()
{
    m_config.enableDynamicOptimization = true;
    m_config.strategy = DYNAMIC_OPT_HYBRID;
    
    // Performance monitoring
    m_config.performanceEvaluationPeriod = 24; // Hours
    m_config.performanceThreshold = 0.1; // 10% improvement threshold
    m_config.drawdownThreshold = 0.05; // 5% drawdown threshold
    m_config.minTradesForEvaluation = 5;
    
    // Adaptation settings
    m_config.adaptationSpeed = 0.5; // Moderate speed
    m_config.adaptationSensitivity = 0.3;
    m_config.enableAggressiveAdaptation = false;
    m_config.enableConservativeMode = true;
    
    // Parameter adjustment limits
    m_config.maxParameterChange = 0.2; // 20% max change
    m_config.maxAdjustmentsPerDay = 5;
    m_config.cooldownPeriod = 3600; // 1 hour
    
    // Market condition adaptation
    m_config.adaptToMarketRegime = true;
    m_config.adaptToVolatility = true;
    m_config.adaptToDrawdown = true;
    
    // Safety controls
    m_config.enableSafetyLimits = true;
    m_config.maxDrawdownLimit = 0.15; // 15% max drawdown
    m_config.minProfitFactorLimit = 0.8;
    m_config.enableEmergencyStop = true;
    
    // Logging and monitoring
    m_config.logParameterChanges = true;
    m_config.enablePerformanceTracking = true;
    m_config.generateOptimizationReports = true;
}

//+------------------------------------------------------------------+
//| Initialize Default Parameters                                  |
//+------------------------------------------------------------------+
void CDynamicParameterOptimizer::InitializeDefaultParameters()
{
    // Add key EA parameters for dynamic optimization
    AddParameter("GridSpacing", 50.0, 20.0, 200.0, 5.0, false);
    AddParameter("MartingaleMultiplier", 1.5, 1.1, 3.0, 0.1, false);
    AddParameter("MaxLevels", 10.0, 5.0, 20.0, 1.0, true);
    AddParameter("TakeProfit", 100.0, 50.0, 300.0, 10.0, false);
    AddParameter("StopLoss", 500.0, 200.0, 1000.0, 50.0, false);
    AddParameter("RiskPercent", 2.0, 0.5, 10.0, 0.5, false);
    AddParameter("MAFastPeriod", 14.0, 5.0, 50.0, 1.0, true);
    AddParameter("MASlowPeriod", 28.0, 10.0, 100.0, 1.0, true);
    
    m_logger.Info(StringFormat("Initialized %d parameters for dynamic optimization", ArraySize(m_parameters)));
}

//+------------------------------------------------------------------+
//| Initialize Adaptation Rules                                    |
//+------------------------------------------------------------------+
void CDynamicParameterOptimizer::InitializeAdaptationRules()
{
    // Performance-based rules
    AddAdaptationRule("GridSpacing", "drawdown_high", 0.1, PARAM_ADJUST_INCREASE, 1.2);
    AddAdaptationRule("GridSpacing", "profit_low", -0.05, PARAM_ADJUST_DECREASE, 0.9);
    AddAdaptationRule("MartingaleMultiplier", "drawdown_high", 0.08, PARAM_ADJUST_DECREASE, 0.95);
    AddAdaptationRule("MaxLevels", "drawdown_high", 0.12, PARAM_ADJUST_DECREASE, 0.8);
    AddAdaptationRule("RiskPercent", "profit_factor_low", 1.2, PARAM_ADJUST_DECREASE, 0.9);
    
    // Market regime rules
    AddAdaptationRule("GridSpacing", "volatile_market", 0.8, PARAM_ADJUST_INCREASE, 1.3);
    AddAdaptationRule("TakeProfit", "trending_market", 0.7, PARAM_ADJUST_INCREASE, 1.2);
    AddAdaptationRule("StopLoss", "ranging_market", 0.6, PARAM_ADJUST_DECREASE, 0.8);
    
    m_logger.Info(StringFormat("Initialized %d adaptation rules", ArraySize(m_adaptationRules)));
}

//+------------------------------------------------------------------+
//| Add Parameter                                                  |
//+------------------------------------------------------------------+
void CDynamicParameterOptimizer::AddParameter(const string &name, double current, double min, double max, 
                                             double step, bool isInteger = false)
{
    int newSize = ArraySize(m_parameters) + 1;
    ArrayResize(m_parameters, newSize);
    
    SDynamicParameter param;
    ZeroMemory(param);
    
    param.name = name;
    param.currentValue = current;
    param.defaultValue = current;
    param.minValue = min;
    param.maxValue = max;
    param.stepSize = step;
    param.isInteger = isInteger;
    param.bestValue = current;
    param.bestPerformance = 0.0;
    param.recentPerformance = 0.0;
    param.adjustmentCount = 0;
    param.lastAdjustment = 0;
    param.enableAdaptation = true;
    param.adaptationSensitivity = m_config.adaptationSensitivity;
    param.performanceThreshold = m_config.performanceThreshold;
    param.evaluationPeriod = m_config.performanceEvaluationPeriod;
    param.historyIndex = 0;
    param.historyFull = false;
    
    m_parameters[newSize - 1] = param;
    
    m_logger.Debug(StringFormat("Added dynamic parameter: %s [%.2f - %.2f]", name, min, max));
}

//+------------------------------------------------------------------+
//| Update Optimization                                            |
//+------------------------------------------------------------------+
void CDynamicParameterOptimizer::UpdateOptimization()
{
    if(!m_config.enableDynamicOptimization || !m_isOptimizing)
        return;
    
    // Update performance metrics
    UpdatePerformanceMetrics();
    
    // Check safety limits
    if(!CheckSafetyLimits())
    {
        m_logger.Warning("Safety limits exceeded - applying emergency controls");
        ApplyEmergencyStop();
        return;
    }
    
    // Evaluate if optimization should occur
    if(ShouldOptimizeParameters())
    {
        // Process adaptation rules
        ProcessAdaptationRules();
        
        // Optimize parameters based on strategy
        OptimizeParameters();
        
        // Update statistics
        m_statistics.lastOptimization = TimeCurrent();
        m_statistics.totalAdjustments++;
    }
    
    // Evaluate parameter performance
    EvaluateParameterPerformance();
}

//+------------------------------------------------------------------+
//| Should Optimize Parameters                                     |
//+------------------------------------------------------------------+
bool CDynamicParameterOptimizer::ShouldOptimizeParameters()
{
    datetime currentTime = TimeCurrent();
    
    // Check cooldown period
    if(currentTime - m_lastOptimization < m_config.cooldownPeriod)
        return false;
    
    // Check daily adjustment limit
    if(m_adjustmentsToday >= m_config.maxAdjustmentsPerDay)
        return false;
    
    // Check if enough time has passed for evaluation
    if(currentTime - m_statistics.lastOptimization < m_config.performanceEvaluationPeriod * 3600)
        return false;
    
    // Check if we have enough trades for evaluation
    if(m_currentMetrics.recentTrades < m_config.minTradesForEvaluation)
        return false;
    
    // Check if performance warrants optimization
    double performanceScore = CalculatePerformanceScore();
    return (performanceScore < m_config.performanceThreshold);
}

//+------------------------------------------------------------------+
//| Optimize Parameters                                            |
//+------------------------------------------------------------------+
void CDynamicParameterOptimizer::OptimizeParameters()
{
    switch(m_config.strategy)
    {
        case DYNAMIC_OPT_PERFORMANCE_BASED:
            OptimizeByPerformance();
            break;
            
        case DYNAMIC_OPT_MARKET_REGIME:
            OptimizeByMarketRegime();
            break;
            
        case DYNAMIC_OPT_VOLATILITY_ADAPTIVE:
            OptimizeByVolatility();
            break;
            
        case DYNAMIC_OPT_DRAWDOWN_CONTROL:
            OptimizeByDrawdown();
            break;
            
        case DYNAMIC_OPT_HYBRID:
            // Combine multiple strategies
            OptimizeByPerformance();
            AdaptToMarketConditions();
            break;
            
        default:
            OptimizeByPerformance();
            break;
    }
    
    m_lastOptimization = TimeCurrent();
    m_adjustmentsToday++;
}

//+------------------------------------------------------------------+
//| Optimize By Performance                                        |
//+------------------------------------------------------------------+
void CDynamicParameterOptimizer::OptimizeByPerformance()
{
    double currentPerformance = CalculatePerformanceScore();
    
    for(int i = 0; i < ArraySize(m_parameters); i++)
    {
        if(!m_parameters[i].enableAdaptation)
            continue;
        
        // Calculate parameter impact on performance
        double impact = CalculateParameterImpact(m_parameters[i].name);
        
        if(impact < -m_config.adaptationSensitivity)
        {
            // Parameter is hurting performance - adjust opposite direction
            if(m_parameters[i].currentValue > m_parameters[i].defaultValue)
            {
                AdjustParameter(m_parameters[i].name, PARAM_ADJUST_DECREASE);
            }
            else
            {
                AdjustParameter(m_parameters[i].name, PARAM_ADJUST_INCREASE);
            }
        }
        else if(impact > m_config.adaptationSensitivity)
        {
            // Parameter is helping performance - continue in same direction
            if(m_parameters[i].recentPerformance > m_parameters[i].bestPerformance)
            {
                // Continue current trend
                if(m_parameters[i].currentValue > m_parameters[i].defaultValue)
                {
                    AdjustParameter(m_parameters[i].name, PARAM_ADJUST_INCREASE);
                }
                else
                {
                    AdjustParameter(m_parameters[i].name, PARAM_ADJUST_DECREASE);
                }
            }
        }
    }
}

//+------------------------------------------------------------------+
//| Calculate Performance Score                                    |
//+------------------------------------------------------------------+
double CDynamicParameterOptimizer::CalculatePerformanceScore()
{
    if(!m_currentMetrics.isValid)
        return 0.0;
    
    double score = 0.0;
    
    // Profit component (40% weight)
    if(m_currentMetrics.recentProfit > 0)
        score += 0.4 * (m_currentMetrics.recentProfit / 1000.0); // Normalize
    
    // Win rate component (30% weight)
    score += 0.3 * (m_currentMetrics.recentWinRate / 100.0);
    
    // Drawdown penalty (30% weight)
    score -= 0.3 * (m_currentMetrics.recentDrawdown / 0.1); // Penalize drawdown
    
    return score;
}

//+------------------------------------------------------------------+
//| Helper Methods                                                 |
//+------------------------------------------------------------------+

int CDynamicParameterOptimizer::FindParameterIndex(const string &name)
{
    for(int i = 0; i < ArraySize(m_parameters); i++)
    {
        if(m_parameters[i].name == name)
            return i;
    }
    return -1;
}

void CDynamicParameterOptimizer::SetParameterValue(const string &name, double value)
{
    int index = FindParameterIndex(name);
    if(index >= 0)
    {
        ClampParameterValue(index, value);
        double oldValue = m_parameters[index].currentValue;
        m_parameters[index].currentValue = value;
        
        if(m_config.logParameterChanges)
        {
            LogParameterChange(name, oldValue, value, "Manual adjustment");
        }
    }
}

double CDynamicParameterOptimizer::GetParameterValue(const string &name)
{
    int index = FindParameterIndex(name);
    if(index >= 0)
        return m_parameters[index].currentValue;
    
    return 0.0;
}

void CDynamicParameterOptimizer::ClampParameterValue(int index, double &value)
{
    if(index < 0 || index >= ArraySize(m_parameters))
        return;
    
    value = MathMax(m_parameters[index].minValue, MathMin(m_parameters[index].maxValue, value));
    
    if(m_parameters[index].isInteger)
        value = MathRound(value);
}

bool CDynamicParameterOptimizer::CheckSafetyLimits()
{
    if(!m_config.enableSafetyLimits)
        return true;
    
    // Check drawdown limit
    if(m_currentMetrics.maxDrawdown > m_config.maxDrawdownLimit)
    {
        m_logger.Warning(StringFormat("Drawdown limit exceeded: %.2f%% > %.2f%%", 
                                     m_currentMetrics.maxDrawdown * 100, m_config.maxDrawdownLimit * 100));
        return false;
    }
    
    // Check profit factor limit
    if(m_currentMetrics.profitFactor < m_config.minProfitFactorLimit)
    {
        m_logger.Warning(StringFormat("Profit factor below limit: %.2f < %.2f", 
                                     m_currentMetrics.profitFactor, m_config.minProfitFactorLimit));
        return false;
    }
    
    return true;
}

void CDynamicParameterOptimizer::LogParameterChange(const string &name, double oldValue, double newValue, const string &reason)
{
    if(m_logger != NULL)
    {
        m_logger.Info(StringFormat("Parameter adjusted: %s %.3f -> %.3f (%s)", 
                                  name, oldValue, newValue, reason));
    }
}

#endif // DYNAMIC_PARAMETER_OPTIMIZER_MQH
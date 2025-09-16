//+------------------------------------------------------------------+
//|                              DynamicOptimizationData.mqh       |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Dynamic parameter optimization data structures and definitions  |
//+------------------------------------------------------------------+

#ifndef DYNAMIC_OPTIMIZATION_DATA_MQH
#define DYNAMIC_OPTIMIZATION_DATA_MQH

//+------------------------------------------------------------------+
//| Optimization Strategy Enumeration                              |
//+------------------------------------------------------------------+
enum ENUM_DYNAMIC_OPTIMIZATION_STRATEGY
{
    DYNAMIC_OPT_PERFORMANCE_BASED,   // Based on recent performance
    DYNAMIC_OPT_MARKET_REGIME,       // Based on market conditions
    DYNAMIC_OPT_VOLATILITY_ADAPTIVE, // Based on volatility changes
    DYNAMIC_OPT_DRAWDOWN_CONTROL,    // Based on drawdown levels
    DYNAMIC_OPT_HYBRID              // Combination of multiple factors
};

//+------------------------------------------------------------------+
//| Parameter Adjustment Type                                       |
//+------------------------------------------------------------------+
enum ENUM_PARAMETER_ADJUSTMENT_TYPE
{
    PARAM_ADJUST_NONE,
    PARAM_ADJUST_INCREASE,
    PARAM_ADJUST_DECREASE,
    PARAM_ADJUST_RESET_TO_DEFAULT,
    PARAM_ADJUST_CUSTOM_VALUE
};

//+------------------------------------------------------------------+
//| Dynamic Parameter Structure                                     |
//+------------------------------------------------------------------+
struct SDynamicParameter
{
    string                name;
    double                currentValue;
    double                defaultValue;
    double                minValue;
    double                maxValue;
    double                stepSize;
    bool                  isInteger;
    
    // Optimization tracking
    double                bestValue;
    double                bestPerformance;
    double                recentPerformance;
    int                   adjustmentCount;
    datetime              lastAdjustment;
    
    // Adaptation settings
    bool                  enableAdaptation;
    double                adaptationSensitivity;
    double                performanceThreshold;
    int                   evaluationPeriod;
    
    // Historical tracking
    double                valueHistory[50];
    double                performanceHistory[50];
    int                   historyIndex;
    bool                  historyFull;
};

//+------------------------------------------------------------------+
//| Performance Metrics Structure                                  |
//+------------------------------------------------------------------+
struct SPerformanceMetrics
{
    double                netProfit;
    double                winRate;
    double                profitFactor;
    double                maxDrawdown;
    double                sharpeRatio;
    double                calmarRatio;
    double                recoveryFactor;
    int                   totalTrades;
    
    // Recent performance
    double                recentProfit;
    double                recentWinRate;
    double                recentDrawdown;
    int                   recentTrades;
    
    // Performance trend
    double                profitTrend;
    double                winRateTrend;
    double                drawdownTrend;
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Market Condition Adaptation                                    |
//+------------------------------------------------------------------+
struct SMarketAdaptation
{
    ENUM_MARKET_REGIME   currentRegime;
    double                volatility;
    double                trendStrength;
    double                momentum;
    
    // Regime-specific parameters
    double                trendingParameters[10];
    double                rangingParameters[10];
    double                volatileParameters[10];
    
    // Adaptation rules
    bool                  adaptToRegime;
    bool                  adaptToVolatility;
    bool                  adaptToMomentum;
    double                adaptationSpeed;
};

//+------------------------------------------------------------------+
//| Dynamic Optimization Configuration                             |
//+------------------------------------------------------------------+
struct SDynamicOptimizationConfig
{
    bool                  enableDynamicOptimization;
    ENUM_DYNAMIC_OPTIMIZATION_STRATEGY strategy;
    
    // Performance monitoring
    int                   performanceEvaluationPeriod;
    double                performanceThreshold;
    double                drawdownThreshold;
    int                   minTradesForEvaluation;
    
    // Adaptation settings
    double                adaptationSpeed;
    double                adaptationSensitivity;
    bool                  enableAggressiveAdaptation;
    bool                  enableConservativeMode;
    
    // Parameter adjustment limits
    double                maxParameterChange;
    int                   maxAdjustmentsPerDay;
    int                   cooldownPeriod;
    
    // Market condition adaptation
    bool                  adaptToMarketRegime;
    bool                  adaptToVolatility;
    bool                  adaptToDrawdown;
    
    // Safety controls
    bool                  enableSafetyLimits;
    double                maxDrawdownLimit;
    double                minProfitFactorLimit;
    bool                  enableEmergencyStop;
    
    // Logging and monitoring
    bool                  logParameterChanges;
    bool                  enablePerformanceTracking;
    bool                  generateOptimizationReports;
};

//+------------------------------------------------------------------+
//| Optimization Statistics                                        |
//+------------------------------------------------------------------+
struct SOptimizationStatistics
{
    int                   totalAdjustments;
    int                   successfulAdjustments;
    int                   failedAdjustments;
    double                averageImprovement;
    double                bestImprovement;
    double                worstDeterioration;
    
    // Parameter-specific stats
    int                   parametersOptimized;
    int                   parametersImproved;
    int                   parametersDeteriored;
    
    // Time-based stats
    datetime              firstOptimization;
    datetime              lastOptimization;
    int                   optimizationDays;
    double                optimizationsPerDay;
    
    // Performance impact
    double                performanceBeforeOptimization;
    double                performanceAfterOptimization;
    double                totalPerformanceGain;
    
    datetime              lastUpdate;
};

//+------------------------------------------------------------------+
//| Adaptation Rule Structure                                      |
//+------------------------------------------------------------------+
struct SAdaptationRule
{
    string                parameterName;
    string                condition;         // Performance condition
    double                threshold;
    ENUM_PARAMETER_ADJUSTMENT_TYPE adjustmentType;
    double                adjustmentValue;
    int                   priority;
    bool                  isActive;
    
    // Rule statistics
    int                   timesTriggered;
    int                   successfulApplications;
    double                averageImprovement;
    datetime              lastTriggered;
};

#endif // DYNAMIC_OPTIMIZATION_DATA_MQH
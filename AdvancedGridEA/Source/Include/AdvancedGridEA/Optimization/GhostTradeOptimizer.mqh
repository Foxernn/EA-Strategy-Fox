//+------------------------------------------------------------------+
//|                                   GhostTradeOptimizer.mqh      |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Parameter optimization system based on ghost trade performance  |
//+------------------------------------------------------------------+

#ifndef GHOST_TRADE_OPTIMIZER_MQH
#define GHOST_TRADE_OPTIMIZER_MQH

#include "..\Data\GhostTradeData.mqh"
#include "..\Core\GhostTradeEngine.mqh"
#include "..\Analytics\GhostTradeAnalytics.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Optimization Method Enumeration                                |
//+------------------------------------------------------------------+
enum ENUM_OPTIMIZATION_METHOD
{
    OPT_METHOD_GENETIC,          // Genetic Algorithm
    OPT_METHOD_GRID_SEARCH,      // Grid Search
    OPT_METHOD_RANDOM_SEARCH,    // Random Search
    OPT_METHOD_BAYESIAN,         // Bayesian Optimization
    OPT_METHOD_GRADIENT_DESCENT  // Gradient Descent
};

//+------------------------------------------------------------------+
//| Parameter Definition Structure                                  |
//+------------------------------------------------------------------+
struct SOptimizationParameter
{
    string                name;
    double                currentValue;
    double                minValue;
    double                maxValue;
    double                stepSize;
    bool                  isInteger;
    double                bestValue;
    double                impact;            // Impact on performance
};

//+------------------------------------------------------------------+
//| Optimization Result Structure                                  |
//+------------------------------------------------------------------+
struct SOptimizationResult
{
    double                fitnessScore;
    double                netProfit;
    double                winRate;
    double                profitFactor;
    double                maxDrawdown;
    double                sharpeRatio;
    int                   totalTrades;
    SOptimizationParameter parameters[];
    datetime              optimizationTime;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Optimization Configuration                                      |
//+------------------------------------------------------------------+
struct SOptimizationConfig
{
    ENUM_OPTIMIZATION_METHOD method;
    int                   maxIterations;
    int                   populationSize;
    double                mutationRate;
    double                crossoverRate;
    double                convergenceThreshold;
    int                   maxStagnantGenerations;
    bool                  enableElitism;
    bool                  enableAdaptiveMutation;
    int                   evaluationPeriod;    // Days
};

//+------------------------------------------------------------------+
//| Ghost Trade Optimizer Class                                    |
//+------------------------------------------------------------------+
class CGhostTradeOptimizer
{
private:
    CLogger*              m_logger;
    CGhostTradeEngine*    m_ghostEngine;
    CGhostTradeAnalytics* m_analytics;
    SOptimizationConfig   m_config;
    
    // Optimization state
    SOptimizationParameter m_parameters[];
    SOptimizationResult   m_bestResult;
    SOptimizationResult   m_currentGeneration[];
    int                   m_currentIteration;
    int                   m_stagnantGenerations;
    bool                  m_isOptimizing;
    
public:
                         CGhostTradeOptimizer(CLogger* logger, CGhostTradeEngine* ghostEngine, 
                                            CGhostTradeAnalytics* analytics);
                        ~CGhostTradeOptimizer();
    
    bool                  Initialize();
    void                  UpdateOptimization();
    
    // Optimization control
    bool                  StartOptimization();
    bool                  StopOptimization();
    bool                  IsOptimizing() const { return m_isOptimizing; }
    
    // Parameter management
    void                  AddParameter(const string &name, double current, double min, double max, 
                                     double step, bool isInteger = false);
    void                  SetParameterValue(const string &name, double value);
    double                GetParameterValue(const string &name);
    
    // Optimization methods
    void                  RunGeneticAlgorithm();
    void                  RunGridSearch();
    void                  RunRandomSearch();
    
    // Evaluation
    SOptimizationResult   EvaluateParameters(const SOptimizationParameter &params[]);
    double                CalculateFitnessScore(const SOptimizationResult &result);
    
    // Genetic Algorithm operations
    void                  InitializePopulation();
    void                  SelectParents(int &parent1, int &parent2);
    void                  Crossover(const SOptimizationParameter &parent1[], 
                                   const SOptimizationParameter &parent2[], 
                                   SOptimizationParameter &offspring[]);
    void                  Mutate(SOptimizationParameter &params[]);
    
    // Results and reporting
    SOptimizationResult   GetBestResult() const { return m_bestResult; }
    string                GetOptimizationReport();
    string                GetParameterSummary();
    
    // Configuration
    void                  SetConfiguration(const SOptimizationConfig &config);
    SOptimizationConfig   GetConfiguration() const { return m_config; }
    
private:
    void                  InitializeConfiguration();
    void                  InitializeParameters();
    bool                  ValidateParameterSet(const SOptimizationParameter &params[]);
    void                  ApplyParametersToSystem(const SOptimizationParameter &params[]);
    void                  RestoreOriginalParameters();
    int                   FindParameterIndex(const string &name);
    void                  UpdateBestResult(const SOptimizationResult &result);
    bool                  HasConverged();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CGhostTradeOptimizer::CGhostTradeOptimizer(CLogger* logger, CGhostTradeEngine* ghostEngine, 
                                         CGhostTradeAnalytics* analytics)
{
    m_logger = logger;
    m_ghostEngine = ghostEngine;
    m_analytics = analytics;
    
    // Initialize state
    m_currentIteration = 0;
    m_stagnantGenerations = 0;
    m_isOptimizing = false;
    
    // Initialize arrays
    ArrayResize(m_parameters, 0);
    ArrayResize(m_currentGeneration, 0);
    
    // Initialize best result
    ZeroMemory(m_bestResult);
    m_bestResult.fitnessScore = -1000000.0; // Very low initial score
    
    InitializeConfiguration();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CGhostTradeOptimizer::~CGhostTradeOptimizer()
{
    ArrayFree(m_parameters);
    ArrayFree(m_currentGeneration);
}

//+------------------------------------------------------------------+
//| Initialize Optimizer                                           |
//+------------------------------------------------------------------+
bool CGhostTradeOptimizer::Initialize()
{
    if(m_logger == NULL || m_ghostEngine == NULL)
    {
        Print("ERROR: Ghost Trade Optimizer - Invalid dependencies");
        return false;
    }
    
    m_logger.Info("Initializing Ghost Trade Optimizer...");
    
    // Initialize default parameters for optimization
    InitializeParameters();
    
    // Reset optimization state
    m_currentIteration = 0;
    m_stagnantGenerations = 0;
    m_isOptimizing = false;
    
    m_logger.Info(StringFormat("Ghost Trade Optimizer initialized - Method: %d, Max Iterations: %d",
                              m_config.method, m_config.maxIterations));
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CGhostTradeOptimizer::InitializeConfiguration()
{
    m_config.method = OPT_METHOD_GENETIC;
    m_config.maxIterations = 50;
    m_config.populationSize = 20;
    m_config.mutationRate = 0.1;
    m_config.crossoverRate = 0.8;
    m_config.convergenceThreshold = 0.001;
    m_config.maxStagnantGenerations = 10;
    m_config.enableElitism = true;
    m_config.enableAdaptiveMutation = true;
    m_config.evaluationPeriod = 7; // 7 days
}

//+------------------------------------------------------------------+
//| Initialize Parameters                                          |
//+------------------------------------------------------------------+
void CGhostTradeOptimizer::InitializeParameters()
{
    // Add key parameters for optimization
    AddParameter("GridSpacing", 50.0, 20.0, 200.0, 10.0, false);
    AddParameter("MartingaleMultiplier", 1.5, 1.1, 3.0, 0.1, false);
    AddParameter("MaxLevels", 10.0, 5.0, 20.0, 1.0, true);
    AddParameter("TakeProfitPips", 100.0, 50.0, 300.0, 10.0, false);
    AddParameter("StopLossPips", 500.0, 200.0, 1000.0, 50.0, false);
    AddParameter("MAFastPeriod", 14.0, 5.0, 50.0, 1.0, true);
    AddParameter("MASlowPeriod", 28.0, 10.0, 100.0, 1.0, true);
    AddParameter("RiskPercent", 2.0, 0.5, 10.0, 0.5, false);
    
    m_logger.Info(StringFormat("Initialized %d parameters for optimization", ArraySize(m_parameters)));
}

//+------------------------------------------------------------------+
//| Add Parameter                                                  |
//+------------------------------------------------------------------+
void CGhostTradeOptimizer::AddParameter(const string &name, double current, double min, double max, 
                                       double step, bool isInteger = false)
{
    int newSize = ArraySize(m_parameters) + 1;
    ArrayResize(m_parameters, newSize);
    
    SOptimizationParameter param;
    param.name = name;
    param.currentValue = current;
    param.minValue = min;
    param.maxValue = max;
    param.stepSize = step;
    param.isInteger = isInteger;
    param.bestValue = current;
    param.impact = 0.0;
    
    m_parameters[newSize - 1] = param;
    
    m_logger.Debug(StringFormat("Added optimization parameter: %s [%.2f - %.2f]", name, min, max));
}

//+------------------------------------------------------------------+
//| Evaluate Parameters                                            |
//+------------------------------------------------------------------+
SOptimizationResult CGhostTradeOptimizer::EvaluateParameters(const SOptimizationParameter &params[])
{
    SOptimizationResult result;
    ZeroMemory(result);
    result.optimizationTime = TimeCurrent();
    
    // Apply parameters to system (simulation)
    ApplyParametersToSystem(params);
    
    // Run ghost trading simulation for evaluation period
    // This is a simplified evaluation - real implementation would be more complex
    
    if(m_ghostEngine != NULL)
    {
        SGhostTradeStats stats = m_ghostEngine.GetStatistics();
        
        result.netProfit = stats.netProfit;
        result.winRate = stats.winRate;
        result.profitFactor = stats.profitFactor;
        result.totalTrades = stats.totalTrades;
        result.maxDrawdown = stats.maxDrawdown;
        
        // Calculate fitness score
        result.fitnessScore = CalculateFitnessScore(result);
        result.isValid = (result.totalTrades >= 5); // Minimum trades for valid result
        
        // Copy parameters
        ArrayResize(result.parameters, ArraySize(params));
        for(int i = 0; i < ArraySize(params); i++)
        {
            result.parameters[i] = params[i];
        }
    }
    
    return result;
}

//+------------------------------------------------------------------+
//| Calculate Fitness Score                                        |
//+------------------------------------------------------------------+
double CGhostTradeOptimizer::CalculateFitnessScore(const SOptimizationResult &result)
{
    // Multi-objective fitness function
    double fitness = 0.0;
    
    // Profit component (40% weight)
    if(result.netProfit > 0)
    {
        fitness += result.netProfit * 0.4;
    }
    else
    {
        fitness += result.netProfit * 0.8; // Penalize losses more
    }
    
    // Win rate component (20% weight)
    fitness += (result.winRate - 50.0) * 10.0 * 0.2; // Bonus/penalty for win rate above/below 50%
    
    // Profit factor component (20% weight)
    if(result.profitFactor > 1.0)
    {
        fitness += (result.profitFactor - 1.0) * 1000.0 * 0.2;
    }
    else
    {
        fitness -= (1.0 - result.profitFactor) * 2000.0 * 0.2; // Heavy penalty for PF < 1
    }
    
    // Drawdown penalty (20% weight)
    if(result.maxDrawdown > 0)
    {
        fitness -= result.maxDrawdown * 0.2;
    }
    
    // Trade count bonus (minimum activity required)
    if(result.totalTrades < 10)
    {
        fitness -= (10 - result.totalTrades) * 50.0; // Penalty for too few trades
    }
    
    return fitness;
}

//+------------------------------------------------------------------+
//| Get Optimization Report                                        |
//+------------------------------------------------------------------+
string CGhostTradeOptimizer::GetOptimizationReport()
{
    string report = "=== GHOST TRADE OPTIMIZATION REPORT ===\n\n";
    
    report += StringFormat("Optimization Status: %s\n", m_isOptimizing ? "RUNNING" : "STOPPED");
    report += StringFormat("Current Iteration: %d / %d\n", m_currentIteration, m_config.maxIterations);
    report += StringFormat("Method: %d\n", m_config.method);
    report += StringFormat("Population Size: %d\n", m_config.populationSize);
    report += "\n";
    
    if(m_bestResult.isValid)
    {
        report += "BEST RESULT FOUND:\n";
        report += StringFormat("Fitness Score: %.2f\n", m_bestResult.fitnessScore);
        report += StringFormat("Net Profit: %.2f\n", m_bestResult.netProfit);
        report += StringFormat("Win Rate: %.1f%%\n", m_bestResult.winRate);
        report += StringFormat("Profit Factor: %.2f\n", m_bestResult.profitFactor);
        report += StringFormat("Max Drawdown: %.2f\n", m_bestResult.maxDrawdown);
        report += StringFormat("Total Trades: %d\n", m_bestResult.totalTrades);
        report += StringFormat("Optimization Time: %s\n", TimeToString(m_bestResult.optimizationTime));
        report += "\n";
        
        report += "OPTIMIZED PARAMETERS:\n";
        for(int i = 0; i < ArraySize(m_bestResult.parameters); i++)
        {
            report += StringFormat("%s: %.2f\n", m_bestResult.parameters[i].name, m_bestResult.parameters[i].bestValue);
        }
    }
    else
    {
        report += "No valid optimization result found yet.\n";
    }
    
    return report;
}

//+------------------------------------------------------------------+
//| Simple helper methods for basic optimization                   |
//+------------------------------------------------------------------+

void CGhostTradeOptimizer::ApplyParametersToSystem(const SOptimizationParameter &params[])
{
    // This would apply parameters to the actual trading system
    // For now, just log the application
    m_logger.Debug("Applying parameter set for evaluation");
}

void CGhostTradeOptimizer::UpdateBestResult(const SOptimizationResult &result)
{
    m_bestResult = result;
    m_logger.Info(StringFormat("New best result found - Fitness: %.2f, Profit: %.2f", 
                              result.fitnessScore, result.netProfit));
}

bool CGhostTradeOptimizer::HasConverged()
{
    return (m_stagnantGenerations >= m_config.maxStagnantGenerations);
}

int CGhostTradeOptimizer::FindParameterIndex(const string &name)
{
    for(int i = 0; i < ArraySize(m_parameters); i++)
    {
        if(m_parameters[i].name == name)
            return i;
    }
    return -1;
}

#endif // GHOST_TRADE_OPTIMIZER_MQH
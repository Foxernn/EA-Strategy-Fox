//+------------------------------------------------------------------+
//|                            RiskAdjustedOptimizer.mqh           |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Risk-adjusted portfolio optimization with mean-variance and Black-Litterman |
//+------------------------------------------------------------------+

#ifndef RISK_ADJUSTED_OPTIMIZER_MQH
#define RISK_ADJUSTED_OPTIMIZER_MQH

#include "..\Data\OptimizationData.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Risk-Adjusted Optimizer Class                                  |
//+------------------------------------------------------------------+
class CRiskAdjustedOptimizer
{
private:
    CLogger*              m_logger;
    SPortfolioOptimizationConfig m_config;
    SOptimizationStatistics m_statistics;
    
    // Current optimization result
    SPortfolioOptimizationResult m_currentOptimization;
    
    // Market data
    double                m_returns[20][252];   // Asset returns matrix
    double                m_covariance[20][20]; // Covariance matrix
    double                m_expectedReturns[20]; // Expected returns
    string                m_assetNames[20];     // Asset names
    int                   m_assetCount;         // Number of assets
    
    // Black-Litterman views
    SMarketView          m_marketViews[];
    int                   m_viewCount;
    
    // Optimization cache
    double                m_cachedWeights[20];
    datetime              m_lastOptimization;
    
public:
                         CRiskAdjustedOptimizer(CLogger* logger);
                        ~CRiskAdjustedOptimizer();
    
    bool                  Initialize();
    void                  UpdateOptimization();
    
    // Main optimization methods
    SPortfolioOptimizationResult OptimizePortfolio();
    SPortfolioOptimizationResult OptimizePortfolio(ENUM_OPTIMIZATION_METHOD method);
    
    // Mean-variance optimization
    SPortfolioOptimizationResult MeanVarianceOptimization();
    SPortfolioOptimizationResult MinimumVarianceOptimization();
    SPortfolioOptimizationResult MaximumSharpeOptimization();
    SPortfolioOptimizationResult TargetReturnOptimization(double targetReturn);
    SPortfolioOptimizationResult TargetVolatilityOptimization(double targetVolatility);
    
    // Black-Litterman optimization
    SPortfolioOptimizationResult BlackLittermanOptimization();
    void                  CalculateBlackLittermanReturns(double blReturns[], double blCovariance[][20]);
    void                  IncorporateMarketViews();
    void                  CalculateImpliedReturns(double impliedReturns[]);
    
    // Risk parity optimization
    SPortfolioOptimizationResult RiskParityOptimization();
    void                  OptimizeRiskContributions(double weights[]);
    double                CalculateRiskContribution(const double weights[], int assetIndex);
    double                CalculatePortfolioRisk(const double weights[]);
    
    // Robust optimization
    SPortfolioOptimizationResult RobustOptimization();
    void                  GenerateUncertaintyScenarios(double scenarios[][20], int scenarioCount);
    double                CalculateWorstCaseReturn(const double weights[], const double scenarios[][20], int scenarioCount);
    
    // CVaR optimization
    SPortfolioOptimizationResult CVaROptimization(double confidenceLevel);
    double                CalculatePortfolioCVaR(const double weights[], double confidenceLevel);
    
    // Constraint handling
    bool                  SatisfiesConstraints(const double weights[]);
    void                  ApplyConstraints(double weights[]);
    double                CalculateConstraintPenalty(const double weights[]);
    void                  ProjectToFeasibleSet(double weights[]);
    
    // Optimization algorithms
    void                  GradientDescentOptimization(double weights[], double (*objectiveFunction)(const double[], void*), void* data);
    void                  QuadraticProgramming(const double Q[][20], const double c[], const double A[][20], 
                                             const double b[], double weights[]);
    void                  SequentialQuadraticProgramming(double weights[]);
    
    // Market data management
    void                  UpdateMarketData();
    void                  CalculateExpectedReturns();
    void                  CalculateCovarianceMatrix();
    void                  EstimateReturnsWithShrinkage();
    void                  EstimateCovarianceWithShrinkage();
    
    // Black-Litterman views management
    void                  AddMarketView(const SMarketView &view);
    void                  RemoveMarketView(const string &viewName);
    void                  UpdateMarketView(const string &viewName, double expectedReturn, double confidence);
    SMarketView*          GetMarketView(const string &viewName);
    
    // Portfolio analysis
    double                CalculateExpectedReturn(const double weights[]);
    double                CalculatePortfolioVolatility(const double weights[]);
    double                CalculateSharpeRatio(const double weights[], double riskFreeRate);
    double                CalculateDiversificationRatio(const double weights[]);
    double                CalculateConcentrationRisk(const double weights[]);
    
    // Risk metrics
    double                CalculatePortfolioVaR(const double weights[], double confidenceLevel);
    double                CalculatePortfolioMaxDrawdown(const double weights[]);
    double                CalculateDownsideDeviation(const double weights[], double targetReturn);
    
    // Optimization validation
    bool                  ValidateOptimizationResult(const SPortfolioOptimizationResult &result);
    double                CalculateOptimizationStability(const double weights1[], const double weights2[]);
    void                  BacktestOptimization(const SPortfolioOptimizationResult &result);
    
    // Utility methods
    void                  NormalizeWeights(double weights[]);
    double                CalculatePortfolioTurnover(const double oldWeights[], const double newWeights[]);
    void                  ApplyTransactionCosts(double weights[], const double oldWeights[]);
    
    // Getters
    SPortfolioOptimizationResult GetCurrentOptimization() const { return m_currentOptimization; }
    SOptimizationStatistics GetStatistics() const { return m_statistics; }
    int                   GetAssetCount() const { return m_assetCount; }
    
    // Configuration
    void                  SetConfiguration(const SPortfolioOptimizationConfig &config);
    SPortfolioOptimizationConfig GetConfiguration() const { return m_config; }
    
    // Reporting
    string                GetOptimizationReport();
    string                GetMeanVarianceReport();
    string                GetBlackLittermanReport();
    string                GetRiskParityReport();
    
private:
    void                  InitializeConfiguration();
    void                  InitializeMarketData();
    void                  UpdateStatistics();
    
    // Mathematical utilities
    void                  MatrixMultiply(const double A[][20], const double B[][20], double C[][20], int n);
    void                  MatrixInverse(const double A[][20], double invA[][20], int n);
    void                  MatrixTranspose(const double A[][20], double AT[][20], int rows, int cols);
    double                MatrixDeterminant(const double A[][20], int n);
    void                  CholeskyDecomposition(const double A[][20], double L[][20], int n);
    
    // Optimization helpers
    double                ObjectiveFunctionMeanVariance(const double weights[], void* data);
    double                ObjectiveFunctionRiskParity(const double weights[], void* data);
    void                  CalculateGradient(const double weights[], double gradient[], 
                                          double (*objectiveFunction)(const double[], void*), void* data);
    
    // Constraint helpers
    bool                  CheckWeightConstraints(const double weights[]);
    bool                  CheckRiskConstraints(const double weights[]);
    bool                  CheckReturnConstraints(const double weights[]);
    bool                  CheckSectorConstraints(const double weights[]);
    
    // Validation helpers
    bool                  ValidateInputData();
    bool                  ValidateConfiguration();
    void                  LogOptimizationResult(const SPortfolioOptimizationResult &result);
    
    // Performance helpers
    void                  CacheOptimizationResult(const SPortfolioOptimizationResult &result);
    bool                  ShouldReoptimize();
    double                CalculateOptimizationQuality(const SPortfolioOptimizationResult &result);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CRiskAdjustedOptimizer::CRiskAdjustedOptimizer(CLogger* logger)
{
    m_logger = logger;
    m_assetCount = 0;
    m_viewCount = 0;
    m_lastOptimization = 0;
    
    // Initialize arrays
    ArrayResize(m_marketViews, 0);
    
    // Initialize structures
    ZeroMemory(m_statistics);
    ZeroMemory(m_currentOptimization);
    
    InitializeConfiguration();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CRiskAdjustedOptimizer::~CRiskAdjustedOptimizer()
{
    ArrayFree(m_marketViews);
}

//+------------------------------------------------------------------+
//| Initialize Optimizer                                           |
//+------------------------------------------------------------------+
bool CRiskAdjustedOptimizer::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Risk-Adjusted Optimizer - Invalid logger");
        return false;
    }
    
    m_logger.Info("Initializing Risk-Adjusted Optimizer...");
    
    // Initialize market data
    InitializeMarketData();
    
    // Validate configuration
    if(!ValidateConfiguration())
    {
        m_logger.Error("Invalid optimization configuration");
        return false;
    }
    
    // Perform initial optimization
    if(m_config.enableOptimization)
    {
        m_currentOptimization = OptimizePortfolio();
    }
    
    // Reset statistics
    ZeroMemory(m_statistics);
    m_statistics.firstOptimization = TimeCurrent();
    
    m_logger.Info(StringFormat("Risk-Adjusted Optimizer initialized - Primary method: %s, Assets: %d",
                              EnumToString(m_config.primaryMethod), m_assetCount));
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CRiskAdjustedOptimizer::InitializeConfiguration()
{
    m_config.enableOptimization = true;
    
    // Primary method
    m_config.primaryMethod = OPT_MEAN_VARIANCE;
    m_config.fallbackMethod = OPT_MINIMUM_VARIANCE;
    
    // Mean-variance configuration
    m_config.meanVarianceConfig.returnEstimationPeriod = 60;  // 60 days
    m_config.meanVarianceConfig.riskEstimationPeriod = 60;    // 60 days
    m_config.meanVarianceConfig.useExponentialWeighting = true;
    m_config.meanVarianceConfig.exponentialDecay = 0.94;     // EWMA decay
    m_config.meanVarianceConfig.useShrinkage = true;
    m_config.meanVarianceConfig.shrinkageIntensity = 0.2;    // 20% shrinkage
    m_config.meanVarianceConfig.riskAversion = 3.0;          // Moderate risk aversion
    m_config.meanVarianceConfig.maxWeight = 0.3;             // 30% max weight
    m_config.meanVarianceConfig.minWeight = 0.0;             // 0% min weight
    
    // Black-Litterman configuration
    m_config.blackLittermanConfig.riskAversion = 3.0;
    m_config.blackLittermanConfig.riskFreeRate = 0.02;       // 2% risk-free rate
    m_config.blackLittermanConfig.tau = 0.025;               // Scaling factor
    m_config.blackLittermanConfig.useMarketPrior = true;
    m_config.blackLittermanConfig.estimationPeriod = 252;    // 1 year
    m_config.blackLittermanConfig.useRobustEstimation = true;
    
    // Risk parity configuration
    m_config.riskParityConfig.equalRiskContribution = true;
    m_config.riskParityConfig.tolerance = 1e-6;              // Convergence tolerance
    m_config.riskParityConfig.maxIterations = 1000;
    m_config.riskParityConfig.learningRate = 0.01;
    m_config.riskParityConfig.useVolatilityRisk = true;
    m_config.riskParityConfig.maxWeight = 0.5;               // 50% max weight
    m_config.riskParityConfig.minWeight = 0.01;              // 1% min weight
    
    // Global optimization settings
    m_config.convergenceTolerance = 1e-6;
    m_config.maxIterations = 1000;
    m_config.stepSize = 0.01;
    m_config.useGradientDescent = true;
    m_config.useQuadraticProgramming = false;
    
    // Constraints
    m_config.constraints.sumWeightsMin = 0.95;               // 95% minimum investment
    m_config.constraints.sumWeightsMax = 1.0;                // 100% maximum investment
    m_config.constraints.maxVolatility = 0.25;               // 25% max volatility
    m_config.constraints.maxConcentration = 0.4;             // 40% max concentration
    m_config.constraints.maxTurnover = 0.5;                  // 50% max turnover
    m_config.constraints.maxLeverage = 1.0;                  // No leverage
    m_config.enforceConstraints = true;
    m_config.penaltyMultiplier = 100.0;
    
    // Robustness settings
    m_config.enableRobustOptimization = false;
    m_config.uncertaintyLevel = 0.1;                         // 10% uncertainty
    m_config.robustnessScenarios = 100;
    
    // Rebalancing
    m_config.rebalanceFrequency = 24;                        // Daily
    m_config.rebalanceThreshold = 0.05;                      // 5% threshold
    m_config.enableAutoRebalancing = true;
    
    // Performance settings
    m_config.enableCaching = true;
    m_config.useApproximations = false;
    m_config.maxCalculationTime = 30000;                     // 30 seconds
    
    // Update frequency
    m_config.updateFrequencyMinutes = 60;                    // 1 hour
    m_config.updateOnMarketClose = true;
    m_config.updateOnVolatilityChange = true;
}

//+------------------------------------------------------------------+
//| Update Optimization                                            |
//+------------------------------------------------------------------+
void CRiskAdjustedOptimizer::UpdateOptimization()
{
    if(!m_config.enableOptimization)
        return;
    
    static datetime lastUpdate = 0;
    datetime currentTime = TimeCurrent();
    
    // Check update frequency
    if(currentTime - lastUpdate < m_config.updateFrequencyMinutes * 60)
        return;
    
    // Check if reoptimization is needed
    if(!ShouldReoptimize())
        return;
    
    datetime startTime = TimeCurrent();
    
    try
    {
        // Update market data
        UpdateMarketData();
        
        // Perform optimization
        SPortfolioOptimizationResult newOptimization = OptimizePortfolio();
        
        if(newOptimization.isValid)
        {
            // Validate result
            if(ValidateOptimizationResult(newOptimization))
            {
                m_currentOptimization = newOptimization;
                CacheOptimizationResult(newOptimization);
                
                m_statistics.totalOptimizations++;
                m_statistics.successfulOptimizations++;
                
                LogOptimizationResult(newOptimization);
            }
            else
            {
                m_logger.Warning("Optimization result failed validation");
                m_statistics.failedOptimizations++;
            }
        }
        else
        {
            m_logger.Error("Optimization failed to converge");
            m_statistics.failedOptimizations++;
            m_statistics.convergenceFailures++;
        }
        
        // Update statistics
        double optimizationTime = TimeCurrent() - startTime;
        m_statistics.averageOptimizationTime = (m_statistics.averageOptimizationTime * (m_statistics.totalOptimizations - 1) + optimizationTime) / m_statistics.totalOptimizations;
        
        if(optimizationTime > m_statistics.maxOptimizationTime)
            m_statistics.maxOptimizationTime = optimizationTime;
        
        UpdateStatistics();
        
        lastUpdate = currentTime;
        
        m_logger.Debug(StringFormat("Portfolio optimization updated in %.2f seconds - Method: %s, Sharpe: %.4f", 
                                   optimizationTime, EnumToString(m_currentOptimization.method), m_currentOptimization.sharpeRatio));
    }
    catch(...)
    {
        m_logger.Error("Exception in portfolio optimization");
        m_statistics.failedOptimizations++;
    }
}

//+------------------------------------------------------------------+
//| Optimize Portfolio                                             |
//+------------------------------------------------------------------+
SPortfolioOptimizationResult CRiskAdjustedOptimizer::OptimizePortfolio()
{
    return OptimizePortfolio(m_config.primaryMethod);
}

//+------------------------------------------------------------------+
//| Optimize Portfolio with Specific Method                       |
//+------------------------------------------------------------------+
SPortfolioOptimizationResult CRiskAdjustedOptimizer::OptimizePortfolio(ENUM_OPTIMIZATION_METHOD method)
{
    SPortfolioOptimizationResult result;
    ZeroMemory(result);
    
    result.method = method;
    result.optimizationTime = TimeCurrent();
    
    try
    {
        switch(method)
        {
            case OPT_MEAN_VARIANCE:
                result = MeanVarianceOptimization();
                m_statistics.meanVarianceRuns++;
                break;
                
            case OPT_BLACK_LITTERMAN:
                result = BlackLittermanOptimization();
                m_statistics.blackLittermanRuns++;
                break;
                
            case OPT_RISK_PARITY:
                result = RiskParityOptimization();
                m_statistics.riskParityRuns++;
                break;
                
            case OPT_MINIMUM_VARIANCE:
                result = MinimumVarianceOptimization();
                m_statistics.minVarianceRuns++;
                break;
                
            case OPT_MAXIMUM_SHARPE:
                result = MaximumSharpeOptimization();
                m_statistics.maxSharpeRuns++;
                break;
                
            case OPT_CVaR_OPTIMIZATION:
                result = CVaROptimization(0.95);
                break;
                
            case OPT_ROBUST_OPTIMIZATION:
                result = RobustOptimization();
                break;
                
            default:
                // Fallback to minimum variance
                result = MinimumVarianceOptimization();
                result.method = OPT_MINIMUM_VARIANCE;
                break;
        }
        
        // Apply constraints if enabled
        if(m_config.enforceConstraints)
        {
            ApplyConstraints(result.optimalWeights);
            result.constraintsSatisfied = SatisfiesConstraints(result.optimalWeights);
        }
        
        // Calculate portfolio metrics
        result.expectedReturn = CalculateExpectedReturn(result.optimalWeights);
        result.portfolioVolatility = CalculatePortfolioVolatility(result.optimalWeights);
        result.sharpeRatio = CalculateSharpeRatio(result.optimalWeights, m_config.blackLittermanConfig.riskFreeRate);
        result.diversificationRatio = CalculateDiversificationRatio(result.optimalWeights);
        result.concentrationRisk = CalculateConcentrationRisk(result.optimalWeights);
        result.portfolioVaR = CalculatePortfolioVaR(result.optimalWeights, 0.95);
        result.portfolioCVaR = CalculatePortfolioCVaR(result.optimalWeights, 0.95);
        
        // Copy asset information
        result.assetCount = m_assetCount;
        for(int i = 0; i < m_assetCount; i++)
        {
            result.assetNames[i] = m_assetNames[i];
        }
        
        result.isValid = true;
    }
    catch(...)
    {
        m_logger.Error(StringFormat("Exception in %s optimization", EnumToString(method)));
        result.isValid = false;
    }
    
    return result;
}

//+------------------------------------------------------------------+
//| Mean-Variance Optimization                                    |
//+------------------------------------------------------------------+
SPortfolioOptimizationResult CRiskAdjustedOptimizer::MeanVarianceOptimization()
{
    SPortfolioOptimizationResult result;
    ZeroMemory(result);
    
    if(!ValidateInputData())
    {
        result.isValid = false;
        return result;
    }
    
    // Initialize weights with equal allocation
    for(int i = 0; i < m_assetCount; i++)
    {
        result.optimalWeights[i] = 1.0 / m_assetCount;
    }
    
    // Use gradient descent optimization
    if(m_config.useGradientDescent)
    {
        GradientDescentOptimization(result.optimalWeights, ObjectiveFunctionMeanVariance, &m_config.meanVarianceConfig.riskAversion);
    }
    
    // Normalize weights
    NormalizeWeights(result.optimalWeights);
    
    result.method = OPT_MEAN_VARIANCE;
    result.converged = true; // Simplified
    result.iterations = 100; // Simplified
    result.isValid = true;
    
    return result;
}

//+------------------------------------------------------------------+
//| Black-Litterman Optimization                                  |
//+------------------------------------------------------------------+
SPortfolioOptimizationResult CRiskAdjustedOptimizer::BlackLittermanOptimization()
{
    SPortfolioOptimizationResult result;
    ZeroMemory(result);
    
    // Calculate Black-Litterman expected returns and covariance
    double blReturns[20];
    double blCovariance[20][20];
    
    CalculateBlackLittermanReturns(blReturns, blCovariance);
    
    // Solve for optimal weights using Black-Litterman inputs
    // This would use the Black-Litterman formula: w = (tau * Sigma)^-1 * mu
    // Simplified implementation
    
    for(int i = 0; i < m_assetCount; i++)
    {
        result.optimalWeights[i] = blReturns[i] / m_config.blackLittermanConfig.riskAversion;
    }
    
    // Normalize weights
    NormalizeWeights(result.optimalWeights);
    
    result.method = OPT_BLACK_LITTERMAN;
    result.converged = true;
    result.isValid = true;
    
    return result;
}

//+------------------------------------------------------------------+
//| Risk Parity Optimization                                      |
//+------------------------------------------------------------------+
SPortfolioOptimizationResult CRiskAdjustedOptimizer::RiskParityOptimization()
{
    SPortfolioOptimizationResult result;
    ZeroMemory(result);
    
    // Initialize with equal weights
    for(int i = 0; i < m_assetCount; i++)
    {
        result.optimalWeights[i] = 1.0 / m_assetCount;
    }
    
    // Optimize for equal risk contributions
    OptimizeRiskContributions(result.optimalWeights);
    
    result.method = OPT_RISK_PARITY;
    result.converged = true;
    result.isValid = true;
    
    return result;
}

//+------------------------------------------------------------------+
//| Helper Methods                                                 |
//+------------------------------------------------------------------+

void CRiskAdjustedOptimizer::UpdateMarketData()
{
    // Update expected returns
    CalculateExpectedReturns();
    
    // Update covariance matrix
    CalculateCovarianceMatrix();
    
    // Apply shrinkage if enabled
    if(m_config.meanVarianceConfig.useShrinkage)
    {
        EstimateReturnsWithShrinkage();
        EstimateCovarianceWithShrinkage();
    }
}

void CRiskAdjustedOptimizer::CalculateExpectedReturns()
{
    // Simplified expected return calculation
    for(int i = 0; i < m_assetCount; i++)
    {
        double sum = 0.0;
        int period = m_config.meanVarianceConfig.returnEstimationPeriod;
        
        for(int j = 0; j < period && j < 252; j++)
        {
            sum += m_returns[i][j];
        }
        
        m_expectedReturns[i] = sum / period;
    }
}

void CRiskAdjustedOptimizer::CalculateCovarianceMatrix()
{
    int period = m_config.meanVarianceConfig.riskEstimationPeriod;
    
    for(int i = 0; i < m_assetCount; i++)
    {
        for(int j = 0; j < m_assetCount; j++)
        {
            double covariance = 0.0;
            double meanI = m_expectedReturns[i];
            double meanJ = m_expectedReturns[j];
            
            for(int k = 0; k < period && k < 252; k++)
            {
                covariance += (m_returns[i][k] - meanI) * (m_returns[j][k] - meanJ);
            }
            
            m_covariance[i][j] = covariance / (period - 1);
        }
    }
}

double CRiskAdjustedOptimizer::CalculateExpectedReturn(const double weights[])
{
    double expectedReturn = 0.0;
    
    for(int i = 0; i < m_assetCount; i++)
    {
        expectedReturn += weights[i] * m_expectedReturns[i];
    }
    
    return expectedReturn;
}

double CRiskAdjustedOptimizer::CalculatePortfolioVolatility(const double weights[])
{
    double variance = 0.0;
    
    for(int i = 0; i < m_assetCount; i++)
    {
        for(int j = 0; j < m_assetCount; j++)
        {
            variance += weights[i] * weights[j] * m_covariance[i][j];
        }
    }
    
    return MathSqrt(variance);
}

double CRiskAdjustedOptimizer::CalculateSharpeRatio(const double weights[], double riskFreeRate)
{
    double expectedReturn = CalculateExpectedReturn(weights);
    double volatility = CalculatePortfolioVolatility(weights);
    
    if(volatility == 0.0)
        return 0.0;
    
    return (expectedReturn - riskFreeRate) / volatility;
}

void CRiskAdjustedOptimizer::NormalizeWeights(double weights[])
{
    double sum = 0.0;
    
    // Calculate sum
    for(int i = 0; i < m_assetCount; i++)
    {
        sum += weights[i];
    }
    
    // Normalize
    if(sum > 0)
    {
        for(int i = 0; i < m_assetCount; i++)
        {
            weights[i] /= sum;
        }
    }
}

bool CRiskAdjustedOptimizer::ValidateInputData()
{
    return (m_assetCount > 0 && m_assetCount <= 20);
}

bool CRiskAdjustedOptimizer::ValidateConfiguration()
{
    return (m_config.convergenceTolerance > 0 && 
            m_config.maxIterations > 0 &&
            m_config.meanVarianceConfig.riskAversion > 0);
}

void CRiskAdjustedOptimizer::LogOptimizationResult(const SPortfolioOptimizationResult &result)
{
    if(m_logger != NULL && result.isValid)
    {
        m_logger.Info(StringFormat("Portfolio optimized: %s | Return: %.4f | Vol: %.4f | Sharpe: %.4f | Assets: %d",
                                  EnumToString(result.method),
                                  result.expectedReturn,
                                  result.portfolioVolatility,
                                  result.sharpeRatio,
                                  result.assetCount));
    }
}

void CRiskAdjustedOptimizer::UpdateStatistics()
{
    m_statistics.lastUpdate = TimeCurrent();
    
    if(m_currentOptimization.isValid)
    {
        // Update average metrics
        if(m_statistics.successfulOptimizations == 1)
        {
            m_statistics.averageSharpeRatio = m_currentOptimization.sharpeRatio;
            m_statistics.averageVolatility = m_currentOptimization.portfolioVolatility;
            m_statistics.bestSharpeRatio = m_currentOptimization.sharpeRatio;
            m_statistics.worstSharpeRatio = m_currentOptimization.sharpeRatio;
        }
        else
        {
            m_statistics.averageSharpeRatio = (m_statistics.averageSharpeRatio * (m_statistics.successfulOptimizations - 1) + m_currentOptimization.sharpeRatio) / m_statistics.successfulOptimizations;
            m_statistics.averageVolatility = (m_statistics.averageVolatility * (m_statistics.successfulOptimizations - 1) + m_currentOptimization.portfolioVolatility) / m_statistics.successfulOptimizations;
            
            if(m_currentOptimization.sharpeRatio > m_statistics.bestSharpeRatio)
                m_statistics.bestSharpeRatio = m_currentOptimization.sharpeRatio;
            
            if(m_currentOptimization.sharpeRatio < m_statistics.worstSharpeRatio)
                m_statistics.worstSharpeRatio = m_currentOptimization.sharpeRatio;
        }
    }
}

void CRiskAdjustedOptimizer::SetConfiguration(const SPortfolioOptimizationConfig &config)
{
    m_config = config;
    if(m_logger != NULL)
        m_logger.Info("Risk-adjusted optimization configuration updated");
}

#endif // RISK_ADJUSTED_OPTIMIZER_MQH
//+------------------------------------------------------------------+
//|                                   OptimizationData.mqh         |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Risk-adjusted portfolio optimization data structures            |
//+------------------------------------------------------------------+

#ifndef OPTIMIZATION_DATA_MQH
#define OPTIMIZATION_DATA_MQH

//+------------------------------------------------------------------+
//| Optimization Method Enumeration                                |
//+------------------------------------------------------------------+
enum ENUM_OPTIMIZATION_METHOD
{
    OPT_MEAN_VARIANCE,          // Mean-variance optimization
    OPT_BLACK_LITTERMAN,        // Black-Litterman model
    OPT_RISK_PARITY,            // Risk parity optimization
    OPT_MINIMUM_VARIANCE,       // Minimum variance portfolio
    OPT_MAXIMUM_SHARPE,         // Maximum Sharpe ratio
    OPT_MAXIMUM_RETURN,         // Maximum return
    OPT_CVaR_OPTIMIZATION,      // Conditional VaR optimization
    OPT_ROBUST_OPTIMIZATION,    // Robust optimization
    OPT_KELLY_OPTIMIZATION,     // Kelly criterion optimization
    OPT_HIERARCHICAL_RISK_PARITY // Hierarchical risk parity
};

//+------------------------------------------------------------------+
//| Portfolio Optimization Result                                  |
//+------------------------------------------------------------------+
struct SPortfolioOptimizationResult
{
    // Optimal weights
    double                optimalWeights[20];   // Optimal asset weights
    string                assetNames[20];       // Asset names
    int                   assetCount;           // Number of assets
    
    // Portfolio metrics
    double                expectedReturn;       // Expected portfolio return
    double                portfolioVolatility;  // Portfolio volatility
    double                sharpeRatio;          // Sharpe ratio
    double                sortinoRatio;         // Sortino ratio
    double                calmarRatio;          // Calmar ratio
    double                maxDrawdown;          // Expected maximum drawdown
    
    // Risk metrics
    double                portfolioVaR;         // Portfolio VaR
    double                portfolioCVaR;        // Portfolio CVaR
    double                diversificationRatio; // Diversification ratio
    double                concentrationRisk;    // Concentration risk
    
    // Optimization details
    ENUM_OPTIMIZATION_METHOD method;            // Optimization method used
    double                objectiveValue;      // Objective function value
    int                   iterations;          // Number of iterations
    double                convergenceError;    // Convergence error
    bool                  converged;           // Convergence achieved
    
    // Constraints satisfaction
    bool                  constraintsSatisfied; // All constraints satisfied
    double                constraintViolation; // Constraint violation measure
    
    // Confidence and robustness
    double                confidenceLevel;     // Confidence in optimization
    double                robustnessScore;     // Robustness score
    double                stabilityMeasure;    // Stability measure
    
    datetime              optimizationTime;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Mean-Variance Optimization Configuration                       |
//+------------------------------------------------------------------+
struct SMeanVarianceConfig
{
    // Return estimation
    int                   returnEstimationPeriod; // Period for return estimation
    bool                  useExponentialWeighting; // Use exponential weighting
    double                exponentialDecay;      // Decay factor for weighting
    
    // Risk estimation
    int                   riskEstimationPeriod;  // Period for risk estimation
    bool                  useShrinkage;          // Use shrinkage estimator
    double                shrinkageIntensity;    // Shrinkage intensity
    
    // Optimization parameters
    double                riskAversion;          // Risk aversion parameter
    double                targetReturn;          // Target return (if applicable)
    double                targetVolatility;      // Target volatility (if applicable)
    
    // Constraints
    double                maxWeight;             // Maximum weight per asset
    double                minWeight;             // Minimum weight per asset
    double                maxTotalWeight;        // Maximum total weight
    double                minTotalWeight;        // Minimum total weight
    
    // Sector constraints
    double                maxSectorWeight[10];   // Maximum sector weights
    string                sectorNames[10];       // Sector names
    int                   sectorCount;           // Number of sectors
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Black-Litterman Configuration                                  |
//+------------------------------------------------------------------+
struct SBlackLittermanConfig
{
    // Market equilibrium
    double                marketCapWeights[20]; // Market cap weights
    double                riskAversion;         // Market risk aversion
    double                riskFreeRate;         // Risk-free rate
    
    // Views specification
    double                viewMatrix[10][20];   // View matrix P
    double                viewReturns[10];      // View returns Q
    double                viewUncertainty[10][10]; // View uncertainty Omega
    int                   viewCount;            // Number of views
    
    // Confidence parameters
    double                tau;                  // Scaling factor for uncertainty
    double                viewConfidence[10];   // Confidence in each view
    bool                  useIdzorekMethod;     // Use Idzorek method for confidence
    
    // Prior parameters
    bool                  useMarketPrior;       // Use market equilibrium as prior
    double                priorReturns[20];     // Prior expected returns
    double                priorCovariance[20][20]; // Prior covariance matrix
    
    // Estimation parameters
    int                   estimationPeriod;     // Historical estimation period
    bool                  useRobustEstimation;  // Use robust estimation
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Risk Parity Configuration                                      |
//+------------------------------------------------------------------+
struct SRiskParityConfig
{
    // Risk contribution targets
    double                targetRiskContributions[20]; // Target risk contributions
    bool                  equalRiskContribution; // Equal risk contribution
    
    // Optimization parameters
    double                tolerance;            // Convergence tolerance
    int                   maxIterations;        // Maximum iterations
    double                learningRate;         // Learning rate
    
    // Risk measure
    bool                  useVolatilityRisk;    // Use volatility as risk measure
    bool                  useVaRRisk;           // Use VaR as risk measure
    bool                  useCVaRRisk;          // Use CVaR as risk measure
    
    // Constraints
    double                maxWeight;            // Maximum weight per asset
    double                minWeight;            // Minimum weight per asset
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Optimization Constraints                                       |
//+------------------------------------------------------------------+
struct SOptimizationConstraints
{
    // Weight constraints
    double                minWeights[20];       // Minimum weights
    double                maxWeights[20];       // Maximum weights
    double                sumWeightsMin;        // Minimum sum of weights
    double                sumWeightsMax;        // Maximum sum of weights
    
    // Risk constraints
    double                maxVolatility;        // Maximum portfolio volatility
    double                maxVaR;               // Maximum VaR
    double                maxCVaR;              // Maximum CVaR
    double                maxDrawdown;          // Maximum drawdown
    
    // Return constraints
    double                minReturn;            // Minimum expected return
    double                maxReturn;            // Maximum expected return
    
    // Concentration constraints
    double                maxConcentration;     // Maximum concentration
    int                   maxAssets;            // Maximum number of assets
    int                   minAssets;            // Minimum number of assets
    
    // Sector constraints
    double                maxSectorWeights[10]; // Maximum sector weights
    double                minSectorWeights[10]; // Minimum sector weights
    string                sectorMappings[20];   // Asset to sector mapping
    
    // Turnover constraints
    double                maxTurnover;          // Maximum turnover
    double                transactionCosts[20]; // Transaction costs per asset
    
    // Leverage constraints
    double                maxLeverage;          // Maximum leverage
    double                maxGrossExposure;     // Maximum gross exposure
    double                maxNetExposure;       // Maximum net exposure
    
    bool                  isActive;
    datetime              lastUpdate;
};

//+------------------------------------------------------------------+
//| Optimization Statistics                                        |
//+------------------------------------------------------------------+
struct SOptimizationStatistics
{
    // Optimization runs
    int                   totalOptimizations;
    int                   successfulOptimizations;
    int                   failedOptimizations;
    int                   convergenceFailures;
    
    // Method usage
    int                   meanVarianceRuns;
    int                   blackLittermanRuns;
    int                   riskParityRuns;
    int                   minVarianceRuns;
    int                   maxSharpeRuns;
    
    // Performance metrics
    double                averageOptimizationTime;
    double                maxOptimizationTime;
    double                averageIterations;
    double                maxIterations;
    
    // Quality metrics
    double                averageSharpeRatio;
    double                bestSharpeRatio;
    double                worstSharpeRatio;
    double                averageVolatility;
    
    // Constraint violations
    int                   constraintViolations;
    double                averageViolation;
    double                maxViolation;
    
    // Stability metrics
    double                averageStability;
    double                averageTurnover;
    double                maxTurnover;
    
    datetime              lastUpdate;
    datetime              firstOptimization;
};

//+------------------------------------------------------------------+
//| Portfolio Optimization Configuration                           |
//+------------------------------------------------------------------+
struct SPortfolioOptimizationConfig
{
    bool                  enableOptimization;
    
    // Primary method
    ENUM_OPTIMIZATION_METHOD primaryMethod;
    ENUM_OPTIMIZATION_METHOD fallbackMethod;
    
    // Method configurations
    SMeanVarianceConfig   meanVarianceConfig;
    SBlackLittermanConfig blackLittermanConfig;
    SRiskParityConfig     riskParityConfig;
    
    // Global optimization settings
    double                convergenceTolerance;
    int                   maxIterations;
    double                stepSize;
    bool                  useGradientDescent;
    bool                  useQuadraticProgramming;
    
    // Constraints
    SOptimizationConstraints constraints;
    bool                  enforceConstraints;
    double                penaltyMultiplier;
    
    // Robustness settings
    bool                  enableRobustOptimization;
    double                uncertaintyLevel;
    int                   robustnessScenarios;
    
    // Rebalancing
    int                   rebalanceFrequency;   // Hours
    double                rebalanceThreshold;   // Minimum change to trigger rebalance
    bool                  enableAutoRebalancing;
    
    // Performance settings
    bool                  enableCaching;
    bool                  useApproximations;
    int                   maxCalculationTime;   // Milliseconds
    
    // Update frequency
    int                   updateFrequencyMinutes;
    bool                  updateOnMarketClose;
    bool                  updateOnVolatilityChange;
};

//+------------------------------------------------------------------+
//| Market View Structure (for Black-Litterman)                   |
//+------------------------------------------------------------------+
struct SMarketView
{
    string                viewName;
    string                description;
    
    // View specification
    string                assets[5];            // Assets in the view
    double                weights[5];           // Weights in the view
    int                   assetCount;           // Number of assets
    
    // View parameters
    double                expectedReturn;       // Expected return from view
    double                confidence;           // Confidence in view (0-1)
    double                uncertainty;          // Uncertainty in view
    
    // View type
    bool                  isAbsoluteView;       // Absolute vs relative view
    bool                  isActiveView;         // View is currently active
    
    // Time parameters
    datetime              viewStart;            // View start time
    datetime              viewEnd;              // View end time
    int                   viewHorizon;          // View horizon (days)
    
    // Performance tracking
    double                actualReturn;         // Actual return achieved
    double                viewError;            // View prediction error
    bool                  wasCorrect;           // View was correct
    
    datetime              lastUpdate;
    bool                  isValid;
};

#endif // OPTIMIZATION_DATA_MQH
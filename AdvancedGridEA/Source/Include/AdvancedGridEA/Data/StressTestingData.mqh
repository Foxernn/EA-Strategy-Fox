//+------------------------------------------------------------------+
//|                                  StressTestingData.mqh         |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Stress testing data structures and definitions                  |
//+------------------------------------------------------------------+

#ifndef STRESS_TESTING_DATA_MQH
#define STRESS_TESTING_DATA_MQH

//+------------------------------------------------------------------+
//| Stress Test Type Enumeration                                   |
//+------------------------------------------------------------------+
enum ENUM_STRESS_TEST_TYPE
{
    STRESS_HISTORICAL,          // Historical scenario replay
    STRESS_HYPOTHETICAL,        // Hypothetical scenario
    STRESS_MONTE_CARLO,         // Monte Carlo simulation
    STRESS_SENSITIVITY,         // Sensitivity analysis
    STRESS_EXTREME_VALUE,       // Extreme value analysis
    STRESS_CORRELATION_BREAKDOWN, // Correlation breakdown
    STRESS_LIQUIDITY_CRISIS,    // Liquidity crisis scenario
    STRESS_VOLATILITY_SHOCK,    // Volatility shock
    STRESS_TAIL_RISK,           // Tail risk scenario
    STRESS_REGIME_CHANGE        // Market regime change
};

//+------------------------------------------------------------------+
//| Stress Test Scenario                                           |
//+------------------------------------------------------------------+
struct SStressTestScenario
{
    string                scenarioId;           // Unique scenario identifier
    string                scenarioName;         // Scenario name
    string                description;          // Scenario description
    ENUM_STRESS_TEST_TYPE scenarioType;         // Type of stress test
    
    // Market shocks
    double                equityShock;          // Equity market shock (%)
    double                bondShock;            // Bond market shock (%)
    double                currencyShock;        // Currency shock (%)
    double                commodityShock;       // Commodity shock (%)
    double                volatilityShock;      // Volatility shock (%)
    double                interestRateShock;    // Interest rate shock (%)
    
    // Correlation changes
    double                correlationShock;     // Correlation shock
    double                newCorrelationMatrix[20][20]; // New correlation matrix
    bool                  useNewCorrelations;   // Use new correlations
    
    // Liquidity shocks
    double                liquidityShock;       // Liquidity shock (%)
    double                bidAskSpreadShock;    // Bid-ask spread shock
    double                marketImpactShock;    // Market impact shock
    
    // Time parameters
    int                   shockDuration;        // Shock duration (days)
    bool                  isInstantaneous;      // Instantaneous shock
    bool                  isGradual;            // Gradual shock
    
    // Probability and severity
    double                probability;          // Scenario probability
    double                severity;             // Severity (1-10 scale)
    double                confidence;           // Confidence in scenario
    
    // Historical reference
    bool                  isHistorical;         // Based on historical event
    datetime              historicalDate;       // Historical event date
    string                historicalEvent;      // Historical event name
    
    datetime              lastRun;
    bool                  isActive;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Stress Test Result                                             |
//+------------------------------------------------------------------+
struct SStressTestResult
{
    string                scenarioId;           // Scenario identifier
    string                scenarioName;         // Scenario name
    datetime              testDate;             // Test execution date
    
    // Portfolio impact
    double                portfolioLoss;        // Total portfolio loss
    double                portfolioLossPercent; // Portfolio loss percentage
    double                maxPortfolioLoss;     // Maximum portfolio loss
    double                portfolioVaR;         // Portfolio VaR under stress
    double                portfolioCVaR;        // Portfolio CVaR under stress
    
    // Position-level impacts
    double                positionLosses[20];   // Individual position losses
    string                positionSymbols[20];  // Position symbols
    int                   positionCount;        // Number of positions
    
    // Risk metrics under stress
    double                stressedVolatility;   // Volatility under stress
    double                stressedCorrelation;  // Average correlation under stress
    double                stressedSharpe;       // Sharpe ratio under stress
    double                stressedMaxDrawdown;  // Max drawdown under stress
    
    // Liquidity impact
    double                liquidityLoss;        // Loss due to liquidity
    double                executionCost;        // Execution cost under stress
    double                timeToLiquidate;      // Time to liquidate (hours)
    
    // Recovery analysis
    double                recoveryTime;         // Expected recovery time
    double                recoveryProbability;  // Recovery probability
    double                permanentLoss;        // Permanent loss estimate
    
    // Confidence intervals
    double                lossConfidenceInterval[2]; // [lower, upper] bounds
    double                confidenceLevel;      // Confidence level
    
    // Scenario-specific metrics
    double                worstCaseScenario;    // Worst case outcome
    double                bestCaseScenario;     // Best case outcome
    double                expectedScenario;     // Expected outcome
    
    bool                  breachedLimits;       // Risk limits breached
    string                limitsBreach;         // Description of breaches
    
    datetime              calculationTime;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Monte Carlo Configuration                                      |
//+------------------------------------------------------------------+
struct SMonteCarloConfig
{
    // Simulation parameters
    int                   numSimulations;       // Number of simulations
    int                   timeHorizon;          // Time horizon (days)
    int                   numSteps;             // Number of time steps
    double                timeStep;             // Time step size
    
    // Random number generation
    int                   randomSeed;           // Random seed
    bool                  useAntithetic;        // Use antithetic variates
    bool                  useControlVariates;   // Use control variates
    bool                  useImportanceSampling; // Use importance sampling
    
    // Distribution assumptions
    bool                  useNormalDistribution; // Use normal distribution
    bool                  useStudentT;          // Use Student's t-distribution
    bool                  useSkewedDistribution; // Use skewed distribution
    double                degreesOfFreedom;     // Degrees of freedom for t-dist
    double                skewness;             // Skewness parameter
    double                kurtosis;             // Kurtosis parameter
    
    // Correlation modeling
    bool                  useConstantCorrelation; // Use constant correlation
    bool                  useDynamicCorrelation; // Use dynamic correlation
    bool                  useRegimeCorrelation; // Use regime-dependent correlation
    
    // Volatility modeling
    bool                  useConstantVolatility; // Use constant volatility
    bool                  useGARCHVolatility;   // Use GARCH volatility
    bool                  useStochasticVolatility; // Use stochastic volatility
    
    // Jump processes
    bool                  enableJumps;          // Enable jump processes
    double                jumpIntensity;        // Jump intensity (lambda)
    double                jumpMean;             // Jump mean
    double                jumpVolatility;       // Jump volatility
    
    // Convergence criteria
    double                convergenceTolerance; // Convergence tolerance
    int                   minSimulations;       // Minimum simulations
    int                   maxSimulations;       // Maximum simulations
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Sensitivity Analysis Configuration                             |
//+------------------------------------------------------------------+
struct SSensitivityAnalysisConfig
{
    // Parameters to analyze
    string                parameters[10];       // Parameter names
    double                baseValues[10];       // Base parameter values
    double                shockSizes[10];       // Shock sizes for each parameter
    int                   parameterCount;       // Number of parameters
    
    // Shock types
    bool                  useAbsoluteShocks;    // Use absolute shocks
    bool                  useRelativeShocks;    // Use relative shocks
    bool                  useBidirectionalShocks; // Test both directions
    
    // Analysis scope
    bool                  analyzeFirstOrder;    // First-order effects
    bool                  analyzeSecondOrder;   // Second-order effects
    bool                  analyzeCrossEffects;  // Cross-parameter effects
    
    // Output metrics
    string                outputMetrics[5];     // Metrics to analyze
    int                   outputMetricCount;    // Number of output metrics
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Stress Testing Configuration                                   |
//+------------------------------------------------------------------+
struct SStressTestingConfig
{
    bool                  enableStressTesting;
    
    // Test frequency
    int                   testFrequencyHours;   // Test frequency
    bool                  testOnMarketClose;    // Test at market close
    bool                  testOnVolatilitySpike; // Test on volatility spike
    bool                  testOnNewsEvents;     // Test on news events
    
    // Scenario management
    bool                  enableHistoricalScenarios; // Enable historical scenarios
    bool                  enableHypotheticalScenarios; // Enable hypothetical scenarios
    bool                  enableMonteCarloTests; // Enable Monte Carlo tests
    bool                  enableSensitivityAnalysis; // Enable sensitivity analysis
    
    // Monte Carlo settings
    SMonteCarloConfig    monteCarloConfig;
    
    // Sensitivity analysis settings
    SSensitivityAnalysisConfig sensitivityConfig;
    
    // Risk limits for stress tests
    double                maxAcceptableLoss;    // Maximum acceptable loss
    double                maxVaRIncrease;       // Maximum VaR increase
    double                maxVolatilityIncrease; // Maximum volatility increase
    
    // Reporting settings
    bool                  generateDetailedReports; // Generate detailed reports
    bool                  alertOnLimitBreach;   // Alert on limit breach
    bool                  autoHedgeOnStress;    // Auto-hedge on stress
    
    // Performance settings
    bool                  enableParallelProcessing; // Enable parallel processing
    int                   maxCalculationTime;   // Maximum calculation time (seconds)
    bool                  useApproximations;    // Use approximations for speed
    
    // Historical data settings
    int                   historicalDataPeriod; // Historical data period (days)
    bool                  useRollingWindow;     // Use rolling window
    int                   rollingWindowSize;    // Rolling window size
};

//+------------------------------------------------------------------+
//| Stress Testing Statistics                                      |
//+------------------------------------------------------------------+
struct SStressTestingStatistics
{
    // Test execution statistics
    int                   totalTests;           // Total tests run
    int                   successfulTests;      // Successful tests
    int                   failedTests;          // Failed tests
    
    // Test type breakdown
    int                   historicalTests;      // Historical scenario tests
    int                   hypotheticalTests;    // Hypothetical scenario tests
    int                   monteCarloTests;      // Monte Carlo tests
    int                   sensitivityTests;     // Sensitivity analysis tests
    
    // Performance statistics
    double                averageTestTime;      // Average test time
    double                maxTestTime;          // Maximum test time
    double                totalTestTime;        // Total test time
    
    // Result statistics
    double                averageLoss;          // Average loss across tests
    double                maxLoss;              // Maximum loss observed
    double                worstCaseScenario;    // Worst case scenario loss
    double                averageRecoveryTime;  // Average recovery time
    
    // Limit breaches
    int                   limitBreaches;        // Number of limit breaches
    int                   severeBreaches;       // Severe limit breaches
    datetime              lastBreach;           // Last limit breach
    
    // Accuracy metrics
    double                forecastAccuracy;     // Forecast accuracy
    double                scenarioRealism;      // Scenario realism score
    
    datetime              lastUpdate;
    datetime              firstTest;
};

//+------------------------------------------------------------------+
//| Historical Crisis Scenario                                     |
//+------------------------------------------------------------------+
struct SHistoricalCrisisScenario
{
    string                crisisName;           // Crisis name
    string                description;          // Crisis description
    datetime              startDate;            // Crisis start date
    datetime              endDate;              // Crisis end date
    int                   duration;             // Crisis duration (days)
    
    // Market impacts
    double                equityDrop;           // Equity market drop (%)
    double                bondImpact;           // Bond market impact (%)
    double                currencyVolatility;   // Currency volatility increase
    double                commodityImpact;      // Commodity impact (%)
    
    // Volatility changes
    double                volatilityIncrease;   // Volatility increase factor
    double                correlationIncrease;  // Correlation increase
    
    // Liquidity impact
    double                liquidityDrop;        // Liquidity drop (%)
    double                spreadIncrease;       // Spread increase factor
    
    // Recovery characteristics
    double                recoveryTime;         // Recovery time (days)
    double                overshootFactor;      // Recovery overshoot factor
    
    // Severity metrics
    double                severityScore;        // Severity score (1-10)
    double                systemicRisk;         // Systemic risk level
    
    bool                  isActive;             // Available for testing
    datetime              lastUsed;             // Last used in test
};

#endif // STRESS_TESTING_DATA_MQH
//+------------------------------------------------------------------+
//|                                   PortfolioRiskData.mqh        |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Portfolio risk management data structures and definitions       |
//+------------------------------------------------------------------+

#ifndef PORTFOLIO_RISK_DATA_MQH
#define PORTFOLIO_RISK_DATA_MQH

//+------------------------------------------------------------------+
//| Risk Measurement Method Enumeration                            |
//+------------------------------------------------------------------+
enum ENUM_RISK_MEASUREMENT_METHOD
{
    RISK_VAR_HISTORICAL,        // Historical Value at Risk
    RISK_VAR_PARAMETRIC,        // Parametric VaR (normal distribution)
    RISK_VAR_MONTE_CARLO,       // Monte Carlo VaR
    RISK_CVAR_EXPECTED_SHORTFALL, // Conditional VaR / Expected Shortfall
    RISK_MAXIMUM_DRAWDOWN,      // Maximum Drawdown
    RISK_VOLATILITY_BASED,      // Volatility-based risk
    RISK_BETA_ADJUSTED,         // Beta-adjusted risk
    RISK_CORRELATION_ADJUSTED   // Correlation-adjusted risk
};

//+------------------------------------------------------------------+
//| Portfolio Risk Metrics                                         |
//+------------------------------------------------------------------+
struct SPortfolioRiskMetrics
{
    // Value at Risk metrics
    double                var95_1day;          // 1-day VaR at 95% confidence
    double                var99_1day;          // 1-day VaR at 99% confidence
    double                var95_10day;         // 10-day VaR at 95% confidence
    double                var99_10day;         // 10-day VaR at 99% confidence
    
    // Conditional VaR (Expected Shortfall)
    double                cvar95;              // CVaR at 95% confidence
    double                cvar99;              // CVaR at 99% confidence
    double                expectedShortfall;   // Expected shortfall
    
    // Volatility metrics
    double                portfolioVolatility; // Portfolio volatility
    double                annualizedVolatility; // Annualized volatility
    double                realizedVolatility;  // Realized volatility
    double                impliedVolatility;   // Implied volatility (if available)
    
    // Drawdown metrics
    double                currentDrawdown;     // Current drawdown
    double                maxDrawdown;         // Maximum drawdown
    double                averageDrawdown;     // Average drawdown
    double                drawdownDuration;    // Current drawdown duration
    
    // Correlation and diversification
    double                averageCorrelation;  // Average pairwise correlation
    double                maxCorrelation;      // Maximum correlation
    double                diversificationRatio; // Diversification ratio
    double                concentrationRisk;   // Concentration risk measure
    
    // Risk-adjusted metrics
    double                sharpeRatio;         // Sharpe ratio
    double                sortinoRatio;        // Sortino ratio
    double                calmarRatio;         // Calmar ratio
    double                informationRatio;    // Information ratio
    
    // Tail risk metrics
    double                skewness;            // Return skewness
    double                kurtosis;            // Return kurtosis
    double                tailRatio;           // Tail ratio
    double                gainPainRatio;       // Gain-to-pain ratio
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Position Risk Analysis                                         |
//+------------------------------------------------------------------+
struct SPositionRiskAnalysis
{
    string                symbol;
    double                positionSize;        // Position size in lots
    double                positionValue;       // Position value in account currency
    double                weight;              // Portfolio weight
    
    // Individual position risk
    double                positionVaR;         // Position VaR
    double                positionVolatility;  // Position volatility
    double                positionBeta;        // Position beta
    double                positionDrawdown;    // Position drawdown
    
    // Risk contribution
    double                marginalVaR;         // Marginal VaR contribution
    double                componentVaR;        // Component VaR
    double                riskContribution;    // Risk contribution percentage
    double                diversificationBenefit; // Diversification benefit
    
    // Correlation analysis
    double                correlationToPortfolio; // Correlation to portfolio
    double                averageCorrelation;  // Average correlation to other positions
    double                maxCorrelation;      // Maximum correlation to any position
    
    // Stress test results
    double                stressTestLoss[10];  // Stress test scenario losses
    string                stressTestNames[10]; // Stress test scenario names
    int                   stressTestCount;
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Risk Limit Structure                                           |
//+------------------------------------------------------------------+
struct SRiskLimits
{
    // VaR limits
    double                maxVaR95_1day;       // Maximum 1-day VaR at 95%
    double                maxVaR99_1day;       // Maximum 1-day VaR at 99%
    double                maxVaR95_10day;      // Maximum 10-day VaR at 95%
    
    // Volatility limits
    double                maxPortfolioVolatility; // Maximum portfolio volatility
    double                maxPositionVolatility; // Maximum individual position volatility
    
    // Drawdown limits
    double                maxDrawdown;         // Maximum allowed drawdown
    double                drawdownStopLevel;   // Drawdown level to stop trading
    double                maxDrawdownDuration; // Maximum drawdown duration (days)
    
    // Concentration limits
    double                maxPositionWeight;   // Maximum position weight
    double                maxSectorWeight;     // Maximum sector weight
    double                maxCorrelation;      // Maximum correlation between positions
    
    // Leverage limits
    double                maxLeverage;         // Maximum leverage ratio
    double                maxGrossExposure;    // Maximum gross exposure
    double                maxNetExposure;      // Maximum net exposure
    
    // Risk-adjusted limits
    double                minSharpeRatio;      // Minimum Sharpe ratio
    double                maxCalmarRatio;      // Maximum Calmar ratio threshold
    
    datetime              lastUpdate;
    bool                  isActive;
};

//+------------------------------------------------------------------+
//| Stress Test Scenario                                           |
//+------------------------------------------------------------------+
struct SStressTestScenario
{
    string                scenarioName;
    string                description;
    
    // Market shocks
    double                equityShock;         // Equity market shock (%)
    double                bondShock;           // Bond market shock (%)
    double                currencyShock;       // Currency shock (%)
    double                volatilityShock;     // Volatility shock (%)
    double                correlationShock;    // Correlation shock
    
    // Specific instrument shocks
    double                instrumentShocks[20]; // Individual instrument shocks
    string                instrumentNames[20];
    int                   instrumentCount;
    
    // Scenario parameters
    double                probability;         // Scenario probability
    double                severity;            // Scenario severity (1-10)
    bool                  isHistorical;        // Based on historical event
    datetime              historicalDate;      // Historical event date
    
    // Results
    double                portfolioLoss;       // Total portfolio loss
    double                worstPositionLoss;   // Worst individual position loss
    double                correlationImpact;   // Impact of correlation changes
    
    datetime              lastRun;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Correlation Matrix                                             |
//+------------------------------------------------------------------+
struct SCorrelationMatrix
{
    // Correlation data
    double                correlations[20][20]; // Correlation matrix
    string                assetNames[20];      // Asset names
    int                   assetCount;          // Number of assets
    
    // Correlation statistics
    double                averageCorrelation;  // Average correlation
    double                maxCorrelation;      // Maximum correlation
    double                minCorrelation;      // Minimum correlation
    double                medianCorrelation;   // Median correlation
    
    // Eigenvalue analysis
    double                eigenvalues[20];     // Eigenvalues
    double                eigenvectors[20][20]; // Eigenvectors
    double                principalComponents[20]; // Principal components
    
    // Risk decomposition
    double                systematicRisk;      // Systematic risk component
    double                specificRisk;        // Specific risk component
    double                diversificationRatio; // Diversification ratio
    
    // Time-varying correlations
    double                rollingCorrelations[20][20][252]; // Rolling correlations
    int                   rollingPeriod;       // Rolling window size
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Risk Attribution Analysis                                      |
//+------------------------------------------------------------------+
struct SRiskAttribution
{
    // Total risk decomposition
    double                totalRisk;           // Total portfolio risk
    double                systematicRisk;      // Systematic risk
    double                specificRisk;        // Specific (idiosyncratic) risk
    double                interactionRisk;     // Interaction effects
    
    // Factor risk attribution
    double                marketRisk;          // Market factor risk
    double                sizeRisk;            // Size factor risk
    double                valueRisk;           // Value factor risk
    double                momentumRisk;        // Momentum factor risk
    double                qualityRisk;         // Quality factor risk
    double                volatilityRisk;      // Volatility factor risk
    
    // Currency risk attribution
    double                currencyRisk[8];     // Currency risk by currency
    string                currencyNames[8];    // Currency names
    int                   currencyCount;
    
    // Sector risk attribution
    double                sectorRisk[10];      // Sector risk attribution
    string                sectorNames[10];     // Sector names
    int                   sectorCount;
    
    // Time-based attribution
    double                intraday Risk;       // Intraday risk
    double                overnightRisk;       // Overnight risk
    double                weekendRisk;         // Weekend risk
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Portfolio Risk Configuration                                   |
//+------------------------------------------------------------------+
struct SPortfolioRiskConfig
{
    bool                  enableRiskManagement;
    
    // Risk measurement settings
    ENUM_RISK_MEASUREMENT_METHOD primaryMethod;
    double                confidenceLevels[5]; // VaR confidence levels
    int                   confidenceLevelCount;
    int                   varHorizonDays;      // VaR time horizon
    
    // Historical data settings
    int                   historicalPeriod;    // Historical data period (days)
    bool                  useRollingWindow;    // Use rolling window
    int                   rollingWindowSize;   // Rolling window size
    
    // Monte Carlo settings
    int                   monteCarloSimulations; // Number of MC simulations
    int                   randomSeed;          // Random seed for reproducibility
    bool                  useAntithetic;       // Use antithetic variates
    
    // Correlation settings
    bool                  enableCorrelationAnalysis;
    int                   correlationPeriod;   // Correlation calculation period
    bool                  useRollingCorrelation; // Use rolling correlations
    double                correlationThreshold; // Correlation warning threshold
    
    // Stress testing
    bool                  enableStressTesting;
    int                   stressTestFrequency; // Stress test frequency (hours)
    bool                  includeHistoricalScenarios;
    bool                  includeHypotheticalScenarios;
    
    // Risk limits
    SRiskLimits          riskLimits;
    bool                  enforceRiskLimits;
    bool                  autoReducePositions; // Auto-reduce when limits breached
    
    // Update frequency
    int                   updateFrequencyMinutes;
    bool                  updateOnTrade;
    bool                  updateOnNewBar;
    bool                  updateOnMarketClose;
    
    // Performance settings
    bool                  enableCaching;
    bool                  useApproximations;
    int                   maxCalculationTime;  // Maximum calculation time (ms)
};

//+------------------------------------------------------------------+
//| Risk Management Statistics                                     |
//+------------------------------------------------------------------+
struct SRiskManagementStatistics
{
    // Calculation statistics
    int                   totalCalculations;
    int                   successfulCalculations;
    int                   failedCalculations;
    double                averageCalculationTime;
    double                maxCalculationTime;
    
    // Risk limit breaches
    int                   varLimitBreaches;
    int                   drawdownLimitBreaches;
    int                   correlationLimitBreaches;
    int                   concentrationLimitBreaches;
    
    // Stress test statistics
    int                   stressTestsRun;
    int                   stressTestFailures;
    double                worstStressTestLoss;
    string                worstStressTestScenario;
    
    // Risk accuracy
    double                varAccuracy;         // VaR prediction accuracy
    double                correlationAccuracy; // Correlation prediction accuracy
    int                   backtestExceptions;  // VaR backtest exceptions
    
    // Performance impact
    double                riskAdjustedReturn;
    double                riskReductionBenefit;
    double                diversificationBenefit;
    
    datetime              lastUpdate;
    datetime              firstCalculation;
};

#endif // PORTFOLIO_RISK_DATA_MQH
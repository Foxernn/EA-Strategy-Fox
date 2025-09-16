//+------------------------------------------------------------------+
//|                                  PositionSizingData.mqh        |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Advanced position sizing data structures and definitions        |
//+------------------------------------------------------------------+

#ifndef POSITION_SIZING_DATA_MQH
#define POSITION_SIZING_DATA_MQH

//+------------------------------------------------------------------+
//| Position Sizing Method Enumeration                             |
//+------------------------------------------------------------------+
enum ENUM_POSITION_SIZING_METHOD
{
    SIZING_FIXED_LOT,           // Fixed lot size
    SIZING_FIXED_PERCENT,       // Fixed percentage of equity
    SIZING_VOLATILITY_BASED,    // Based on market volatility
    SIZING_KELLY_CRITERION,     // Kelly Criterion optimal sizing
    SIZING_RISK_PARITY,         // Risk parity allocation
    SIZING_SHARPE_OPTIMAL,      // Sharpe ratio optimization
    SIZING_VAR_BASED,           // Value at Risk based
    SIZING_DRAWDOWN_ADJUSTED,   // Drawdown-adjusted sizing
    SIZING_MOMENTUM_BASED,      // Momentum-based allocation
    SIZING_MEAN_REVERSION       // Mean reversion sizing
};

//+------------------------------------------------------------------+
//| Risk Model Type                                                |
//+------------------------------------------------------------------+
enum ENUM_RISK_MODEL_TYPE
{
    RISK_MODEL_HISTORICAL,      // Historical volatility
    RISK_MODEL_EWMA,           // Exponentially weighted moving average
    RISK_MODEL_GARCH,          // GARCH volatility model
    RISK_MODEL_REALIZED,       // Realized volatility
    RISK_MODEL_IMPLIED,        // Implied volatility (if available)
    RISK_MODEL_HYBRID          // Hybrid model combining multiple approaches
};

//+------------------------------------------------------------------+
//| Kelly Criterion Configuration                                  |
//+------------------------------------------------------------------+
struct SKellyCriterionConfig
{
    // Basic Kelly parameters
    double                winRate;              // Historical win rate
    double                averageWin;           // Average winning trade
    double                averageLoss;          // Average losing trade
    double                kellyFraction;        // Calculated Kelly fraction
    
    // Kelly modifications
    double                fractionalKelly;      // Fractional Kelly (e.g., 0.25 * Kelly)
    double                maxKellyFraction;     // Maximum allowed Kelly fraction
    double                minKellyFraction;     // Minimum Kelly fraction
    
    // Lookback periods
    int                   lookbackTrades;       // Number of trades for calculation
    int                   lookbackDays;         // Number of days for calculation
    bool                  useRollingWindow;     // Use rolling window calculation
    
    // Risk adjustments
    double                confidenceLevel;      // Confidence level for calculations
    bool                  adjustForDrawdown;    // Adjust for current drawdown
    bool                  adjustForVolatility;  // Adjust for market volatility
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Volatility-Based Sizing Configuration                          |
//+------------------------------------------------------------------+
struct SVolatilityBasedConfig
{
    // Volatility calculation
    ENUM_RISK_MODEL_TYPE volatilityModel;
    int                   volatilityPeriod;     // Period for volatility calculation
    double                targetVolatility;     // Target portfolio volatility
    double                maxVolatility;        // Maximum allowed volatility
    
    // Volatility adjustments
    double                volatilityMultiplier; // Multiplier for volatility
    bool                  useRealizedVol;       // Use realized volatility
    bool                  useImpliedVol;        // Use implied volatility
    
    // Scaling parameters
    double                baseAllocation;       // Base allocation percentage
    double                maxAllocation;        // Maximum allocation
    double                minAllocation;        // Minimum allocation
    
    // EWMA parameters
    double                ewmaLambda;           // EWMA decay factor
    double                ewmaVolatility;       // Current EWMA volatility
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Risk Parity Configuration                                      |
//+------------------------------------------------------------------+
struct SRiskParityConfig
{
    // Risk contribution targets
    double                targetRiskContribution[10]; // Target risk for each asset
    double                actualRiskContribution[10]; // Actual risk contribution
    string                assetNames[10];
    int                   assetCount;
    
    // Optimization parameters
    double                tolerance;            // Convergence tolerance
    int                   maxIterations;        // Maximum optimization iterations
    double                learningRate;         // Learning rate for optimization
    
    // Constraints
    double                maxWeight;            // Maximum weight per asset
    double                minWeight;            // Minimum weight per asset
    double                maxTotalRisk;         // Maximum total portfolio risk
    
    // Rebalancing
    double                rebalanceThreshold;   // Threshold for rebalancing
    int                   rebalanceFrequency;   // Rebalancing frequency (days)
    datetime              lastRebalance;
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Position Sizing Result                                         |
//+------------------------------------------------------------------+
struct SPositionSizingResult
{
    // Calculated sizes
    double                recommendedLotSize;   // Final recommended lot size
    double                maxLotSize;           // Maximum allowed lot size
    double                minLotSize;           // Minimum lot size
    
    // Risk metrics
    double                estimatedRisk;        // Estimated position risk
    double                riskPercentage;       // Risk as percentage of equity
    double                expectedReturn;       // Expected return
    double                sharpeRatio;          // Expected Sharpe ratio
    
    // Method-specific results
    double                kellyFraction;        // Kelly Criterion result
    double                volatilityAdjustment; // Volatility adjustment factor
    double                riskParityWeight;     // Risk parity weight
    
    // Confidence and validation
    double                confidenceLevel;      // Confidence in sizing
    bool                  isWithinLimits;       // Within risk limits
    bool                  isRecommended;        // Recommended for execution
    
    // Metadata
    ENUM_POSITION_SIZING_METHOD method;
    string                reasoning;            // Explanation of sizing decision
    datetime              calculationTime;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Position Sizing Statistics                                     |
//+------------------------------------------------------------------+
struct SPositionSizingStatistics
{
    // Usage statistics
    int                   totalCalculations;
    int                   successfulCalculations;
    int                   failedCalculations;
    
    // Method usage
    int                   kellyUsage;
    int                   volatilityUsage;
    int                   riskParityUsage;
    int                   fixedUsage;
    
    // Performance metrics
    double                averageCalculationTime;
    double                maxCalculationTime;
    double                averageLotSize;
    double                maxLotSize;
    double                minLotSize;
    
    // Risk metrics
    double                averageRisk;
    double                maxRisk;
    double                totalRiskTaken;
    
    // Accuracy metrics
    double                sizingAccuracy;       // How accurate sizing has been
    double                riskPredictionAccuracy;
    
    datetime              lastUpdate;
    datetime              firstCalculation;
};

//+------------------------------------------------------------------+
//| Advanced Position Sizing Configuration                         |
//+------------------------------------------------------------------+
struct SAdvancedPositionSizingConfig
{
    bool                  enableAdvancedSizing;
    
    // Primary method
    ENUM_POSITION_SIZING_METHOD primaryMethod;
    ENUM_POSITION_SIZING_METHOD fallbackMethod;
    
    // Method configurations
    SKellyCriterionConfig kellyConfig;
    SVolatilityBasedConfig volatilityConfig;
    SRiskParityConfig     riskParityConfig;
    
    // Global constraints
    double                maxRiskPerTrade;      // Maximum risk per trade (%)
    double                maxTotalRisk;         // Maximum total portfolio risk (%)
    double                maxLeverageRatio;     // Maximum leverage ratio
    
    // Dynamic adjustments
    bool                  adjustForDrawdown;    // Reduce size during drawdown
    bool                  adjustForVolatility;  // Adjust for market volatility
    bool                  adjustForCorrelation; // Adjust for position correlation
    
    // Risk management
    double                stopLossMultiplier;   // Stop loss as multiple of ATR
    double                takeProfitMultiplier; // Take profit as multiple of ATR
    bool                  useTrailingStops;     // Use trailing stops
    
    // Update frequency
    int                   updateFrequencyMinutes;
    bool                  updateOnTrade;
    bool                  updateOnNewBar;
    
    // Performance settings
    bool                  enableCaching;
    bool                  enableOptimization;
    int                   optimizationPeriod;   // Days for optimization
};

//+------------------------------------------------------------------+
//| Historical Performance Data for Sizing                         |
//+------------------------------------------------------------------+
struct SHistoricalSizingData
{
    // Trade history
    double                tradeReturns[500];
    double                tradeSizes[500];
    double                tradeRisks[500];
    datetime              tradeDates[500];
    int                   tradeCount;
    
    // Performance by sizing method
    double                kellyPerformance[100];
    double                volatilityPerformance[100];
    double                fixedPerformance[100];
    datetime              performanceDates[100];
    int                   performanceCount;
    
    // Risk metrics history
    double                dailyReturns[252];
    double                dailyVolatility[252];
    double                dailyRisk[252];
    datetime              dailyDates[252];
    int                   dailyCount;
    
    // Correlation data
    double                correlationMatrix[10][10];
    string                correlationAssets[10];
    int                   correlationCount;
    
    datetime              lastUpdate;
    bool                  isValid;
};

#endif // POSITION_SIZING_DATA_MQH
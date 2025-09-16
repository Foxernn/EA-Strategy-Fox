//+------------------------------------------------------------------+
//|                                  AdvancedMetricsData.mqh       |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Advanced performance metrics data structures and definitions    |
//+------------------------------------------------------------------+

#ifndef ADVANCED_METRICS_DATA_MQH
#define ADVANCED_METRICS_DATA_MQH

//+------------------------------------------------------------------+
//| Risk-Adjusted Return Metrics                                   |
//+------------------------------------------------------------------+
struct SRiskAdjustedMetrics
{
    // Sharpe Ratio variants
    double                sharpeRatio;
    double                modifiedSharpeRatio;
    double                adjustedSharpeRatio;
    
    // Sortino Ratio variants
    double                sortinoRatio;
    double                upSidePotentialRatio;
    double                downsideDeviationRatio;
    
    // Calmar and Sterling Ratios
    double                calmarRatio;
    double                sterlingRatio;
    double                burkeRatio;
    
    // Information Ratios
    double                informationRatio;
    double                treynorRatio;
    double                jensenAlpha;
    
    // Risk-free rate used
    double                riskFreeRate;
    datetime              calculationDate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Drawdown Analysis Metrics                                      |
//+------------------------------------------------------------------+
struct SDrawdownMetrics
{
    // Maximum drawdown analysis
    double                maxDrawdown;
    double                maxDrawdownPercent;
    datetime              maxDrawdownStart;
    datetime              maxDrawdownEnd;
    int                   maxDrawdownDuration;
    
    // Average drawdown metrics
    double                averageDrawdown;
    double                averageDrawdownDuration;
    int                   drawdownCount;
    
    // Recovery analysis
    double                averageRecoveryTime;
    double                maxRecoveryTime;
    double                recoveryFactor;
    
    // Underwater curve analysis
    double                underwaterTime;
    double                underwaterPercent;
    double                painIndex;
    
    // Ulcer Index and related
    double                ulcerIndex;
    double                martinRatio;
    double                lakeRatio;
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Return Distribution Metrics                                    |
//+------------------------------------------------------------------+
struct SReturnDistributionMetrics
{
    // Basic statistics
    double                meanReturn;
    double                medianReturn;
    double                standardDeviation;
    double                variance;
    
    // Higher moments
    double                skewness;
    double                kurtosis;
    double                excessKurtosis;
    
    // Percentiles
    double                percentile5;
    double                percentile25;
    double                percentile75;
    double                percentile95;
    
    // Value at Risk
    double                var95;
    double                var99;
    double                conditionalVar95;
    double                conditionalVar99;
    
    // Tail risk measures
    double                tailRatio;
    double                gainPainRatio;
    double                expectedShortfall;
    
    // Distribution tests
    double                jarqueBeraStatistic;
    double                normalityPValue;
    bool                  isNormallyDistributed;
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Trade Quality Metrics                                         |
//+------------------------------------------------------------------+
struct STradeQualityMetrics
{
    // Win/Loss analysis
    double                winRate;
    double                lossRate;
    double                winLossRatio;
    double                averageWin;
    double                averageLoss;
    double                largestWin;
    double                largestLoss;
    
    // Consecutive analysis
    int                   maxConsecutiveWins;
    int                   maxConsecutiveLosses;
    double                averageWinStreak;
    double                averageLossStreak;
    
    // Profit factor variants
    double                profitFactor;
    double                modifiedProfitFactor;
    double                robustProfitFactor;
    
    // Trade efficiency
    double                tradeEfficiency;
    double                opportunityRatio;
    double                expectancy;
    double                expectancyPerTrade;
    
    // Time-based metrics
    double                averageTradeTime;
    double                averageWinTime;
    double                averageLossTime;
    double                timeInMarket;
    
    // System quality
    double                systemQualityNumber;
    double                kRatio;
    double                zScore;
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Benchmark Comparison Metrics                                   |
//+------------------------------------------------------------------+
struct SBenchmarkMetrics
{
    string                benchmarkName;
    
    // Relative performance
    double                alpha;
    double                beta;
    double                correlation;
    double                trackingError;
    double                informationRatio;
    
    // Outperformance analysis
    double                outperformanceRatio;
    double                upCaptureRatio;
    double                downCaptureRatio;
    double                captureRatio;
    
    // Risk-adjusted comparison
    double                relativeSharpe;
    double                relativeSortino;
    double                relativeCalmar;
    
    // Benchmark data
    double                benchmarkReturns[252]; // 1 year daily
    datetime              benchmarkDates[252];
    int                   benchmarkDataCount;
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Advanced Metrics Configuration                                 |
//+------------------------------------------------------------------+
struct SAdvancedMetricsConfig
{
    bool                  enableAdvancedMetrics;
    
    // Calculation settings
    int                   calculationPeriod;    // Days
    int                   rollingWindowSize;
    bool                  useRollingCalculation;
    double                riskFreeRate;         // Annual %
    
    // Return calculation
    bool                  useLogReturns;
    bool                  annualizeReturns;
    int                   tradingDaysPerYear;
    
    // Risk metrics settings
    double                varConfidenceLevel;
    bool                  calculateTailRisk;
    bool                  performDistributionTests;
    
    // Benchmark settings
    bool                  enableBenchmarkComparison;
    string                benchmarkSymbol;
    bool                  downloadBenchmarkData;
    
    // Update frequency
    int                   updateFrequencyMinutes;
    bool                  updateOnTrade;
    bool                  updateOnNewBar;
    
    // Performance settings
    bool                  enableCaching;
    bool                  useApproximations;
    int                   maxCalculationTime;   // Milliseconds
};

//+------------------------------------------------------------------+
//| Metrics Calculation Status                                     |
//+------------------------------------------------------------------+
struct SMetricsCalculationStatus
{
    bool                  isCalculating;
    datetime              calculationStart;
    datetime              lastCalculation;
    double                calculationTime;
    
    // Calculation results
    bool                  riskAdjustedComplete;
    bool                  drawdownComplete;
    bool                  distributionComplete;
    bool                  tradeQualityComplete;
    bool                  benchmarkComplete;
    
    // Error tracking
    int                   calculationErrors;
    string                lastError;
    datetime              lastErrorTime;
    
    // Performance tracking
    double                averageCalculationTime;
    double                maxCalculationTime;
    int                   totalCalculations;
};

//+------------------------------------------------------------------+
//| Historical Performance Data                                    |
//+------------------------------------------------------------------+
struct SHistoricalPerformanceData
{
    // Daily data arrays
    double                dailyReturns[1000];
    double                dailyEquity[1000];
    double                dailyDrawdown[1000];
    datetime              dailyDates[1000];
    int                   dailyDataCount;
    
    // Monthly aggregates
    double                monthlyReturns[36];   // 3 years
    double                monthlyVolatility[36];
    double                monthlyDrawdown[36];
    datetime              monthlyDates[36];
    int                   monthlyDataCount;
    
    // Trade-level data
    double                tradeReturns[500];
    double                tradeDurations[500];
    datetime              tradeDates[500];
    int                   tradeDataCount;
    
    // Data management
    datetime              dataStartDate;
    datetime              dataEndDate;
    bool                  isDataComplete;
    datetime              lastUpdate;
};

#endif // ADVANCED_METRICS_DATA_MQH
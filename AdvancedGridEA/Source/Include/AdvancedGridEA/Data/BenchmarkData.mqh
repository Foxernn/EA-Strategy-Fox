//+------------------------------------------------------------------+
//|                                       BenchmarkData.mqh        |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Benchmark comparison data structures and definitions            |
//+------------------------------------------------------------------+

#ifndef BENCHMARK_DATA_MQH
#define BENCHMARK_DATA_MQH

//+------------------------------------------------------------------+
//| Benchmark Type Enumeration                                     |
//+------------------------------------------------------------------+
enum ENUM_BENCHMARK_TYPE
{
    BENCHMARK_MARKET_INDEX,     // Market indices (S&P 500, FTSE, etc.)
    BENCHMARK_CURRENCY_INDEX,   // Currency indices (DXY, etc.)
    BENCHMARK_BOND_INDEX,       // Bond indices
    BENCHMARK_COMMODITY_INDEX,  // Commodity indices
    BENCHMARK_CUSTOM_PORTFOLIO, // Custom portfolio
    BENCHMARK_RISK_FREE_RATE,   // Risk-free rate (Treasury bills)
    BENCHMARK_PEER_STRATEGY     // Other trading strategies
};

//+------------------------------------------------------------------+
//| Benchmark Data Structure                                       |
//+------------------------------------------------------------------+
struct SBenchmarkData
{
    string                benchmarkName;
    string                benchmarkSymbol;
    ENUM_BENCHMARK_TYPE  benchmarkType;
    string                description;
    
    // Price data
    double                prices[1000];
    datetime              dates[1000];
    int                   dataCount;
    
    // Return data
    double                returns[1000];
    double                cumulativeReturns[1000];
    int                   returnCount;
    
    // Performance metrics
    double                totalReturn;
    double                annualizedReturn;
    double                volatility;
    double                sharpeRatio;
    double                maxDrawdown;
    double                calmarRatio;
    
    // Data management
    datetime              dataStartDate;
    datetime              dataEndDate;
    datetime              lastUpdate;
    bool                  isValid;
    bool                  isActive;
};

//+------------------------------------------------------------------+
//| Relative Performance Analysis                                  |
//+------------------------------------------------------------------+
struct SRelativePerformanceAnalysis
{
    string                strategyName;
    string                benchmarkName;
    
    // Performance comparison
    double                strategyReturn;
    double                benchmarkReturn;
    double                excessReturn;
    double                relativeReturn;
    
    // Risk-adjusted comparison
    double                strategyVolatility;
    double                benchmarkVolatility;
    double                trackingError;
    double                informationRatio;
    
    // Regression analysis
    double                alpha;
    double                beta;
    double                correlation;
    double                rSquared;
    
    // Capture ratios
    double                upCaptureRatio;
    double                downCaptureRatio;
    double                captureRatio;
    
    // Outperformance analysis
    double                outperformanceRatio;
    int                   outperformancePeriods;
    int                   underperformancePeriods;
    int                   totalPeriods;
    
    // Rolling analysis
    double                rollingAlpha[252];
    double                rollingBeta[252];
    double                rollingCorrelation[252];
    int                   rollingDataCount;
    
    datetime              analysisDate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Benchmark Comparison Configuration                             |
//+------------------------------------------------------------------+
struct SBenchmarkComparisonConfig
{
    bool                  enableBenchmarkComparison;
    
    // Benchmark settings
    string                primaryBenchmark;
    string                secondaryBenchmarks[5];
    int                   benchmarkCount;
    bool                  autoUpdateBenchmarks;
    
    // Analysis settings
    int                   analysisHistoryDays;
    int                   rollingWindowDays;
    bool                  useRollingAnalysis;
    double                riskFreeRate;
    
    // Data source settings
    bool                  downloadBenchmarkData;
    string                dataProvider;
    int                   updateFrequencyMinutes;
    
    // Comparison metrics
    bool                  calculateAlphaBeta;
    bool                  calculateCaptureRatios;
    bool                  calculateTrackingError;
    bool                  calculateInformationRatio;
    
    // Reporting settings
    bool                  generateComparisonReports;
    bool                  enableRealTimeComparison;
    bool                  showRelativeCharts;
    
    // Performance settings
    bool                  enableCaching;
    int                   maxBenchmarkHistory;
    bool                  compressOldData;
};

//+------------------------------------------------------------------+
//| Performance Attribution Analysis                               |
//+------------------------------------------------------------------+
struct SPerformanceAttribution
{
    // Return attribution
    double                totalReturn;
    double                benchmarkReturn;
    double                activeReturn;
    
    // Risk attribution
    double                totalRisk;
    double                systematicRisk;
    double                specificRisk;
    double                activeRisk;
    
    // Factor attribution
    double                marketFactor;
    double                sizeFactor;
    double                valueFactor;
    double                momentumFactor;
    double                qualityFactor;
    double                volatilityFactor;
    
    // Sector/Currency attribution
    double                currencyAttribution[8]; // Major currencies
    string                currencyNames[8];
    int                   currencyCount;
    
    // Time-based attribution
    double                monthlyAttribution[12];
    double                quarterlyAttribution[4];
    double                yearlyAttribution[5];
    
    datetime              attributionDate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Benchmark Statistics                                           |
//+------------------------------------------------------------------+
struct SBenchmarkStatistics
{
    // Data statistics
    int                   totalBenchmarks;
    int                   activeBenchmarks;
    int                   validBenchmarks;
    
    // Update statistics
    int                   totalUpdates;
    int                   successfulUpdates;
    int                   failedUpdates;
    double                averageUpdateTime;
    
    // Analysis statistics
    int                   comparisonsPerformed;
    int                   attributionAnalyses;
    double                averageAnalysisTime;
    
    // Data quality
    double                dataCompleteness;
    double                dataAccuracy;
    int                   missingDataPoints;
    
    datetime              lastUpdate;
    datetime              firstComparison;
};

//+------------------------------------------------------------------+
//| Benchmark Alert Structure                                      |
//+------------------------------------------------------------------+
struct SBenchmarkAlert
{
    string                alertType;
    string                benchmarkName;
    string                message;
    double                threshold;
    double                currentValue;
    datetime              alertTime;
    bool                  isActive;
    int                   priority;
};

//+------------------------------------------------------------------+
//| Rolling Performance Window                                     |
//+------------------------------------------------------------------+
struct SRollingPerformanceWindow
{
    int                   windowSizeDays;
    
    // Rolling returns
    double                strategyReturns[252];
    double                benchmarkReturns[252];
    double                excessReturns[252];
    
    // Rolling metrics
    double                rollingVolatility[252];
    double                rollingSharpe[252];
    double                rollingAlpha[252];
    double                rollingBeta[252];
    
    // Rolling ratios
    double                rollingInformationRatio[252];
    double                rollingTrackingError[252];
    double                rollingCorrelation[252];
    
    datetime              windowDates[252];
    int                   windowCount;
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Benchmark Ranking System                                      |
//+------------------------------------------------------------------+
struct SBenchmarkRanking
{
    // Performance ranking
    string                benchmarkNames[20];
    double                performanceScores[20];
    int                   performanceRanks[20];
    
    // Risk-adjusted ranking
    double                riskAdjustedScores[20];
    int                   riskAdjustedRanks[20];
    
    // Consistency ranking
    double                consistencyScores[20];
    int                   consistencyRanks[20];
    
    // Overall ranking
    double                overallScores[20];
    int                   overallRanks[20];
    
    int                   benchmarkCount;
    datetime              rankingDate;
    bool                  isValid;
};

#endif // BENCHMARK_DATA_MQH
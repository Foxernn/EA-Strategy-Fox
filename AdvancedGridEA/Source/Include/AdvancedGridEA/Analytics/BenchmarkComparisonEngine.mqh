//+------------------------------------------------------------------+
//|                            BenchmarkComparisonEngine.mqh       |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Benchmark comparison and relative performance analysis engine  |
//+------------------------------------------------------------------+

#ifndef BENCHMARK_COMPARISON_ENGINE_MQH
#define BENCHMARK_COMPARISON_ENGINE_MQH

#include "..\Data\BenchmarkData.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Benchmark Comparison Engine Class                              |
//+------------------------------------------------------------------+
class CBenchmarkComparisonEngine
{
private:
    CLogger*              m_logger;
    SBenchmarkComparisonConfig m_config;
    SBenchmarkStatistics  m_statistics;
    
    // Benchmark data
    SBenchmarkData        m_benchmarks[];
    int                   m_benchmarkCount;
    
    // Analysis results
    SRelativePerformanceAnalysis m_performanceAnalysis[];
    SPerformanceAttribution m_attribution;
    SRollingPerformanceWindow m_rollingWindow;
    SBenchmarkRanking     m_ranking;
    
    // Strategy data
    double                m_strategyReturns[1000];
    double                m_strategyEquity[1000];
    datetime              m_strategyDates[1000];
    int                   m_strategyDataCount;
    
    // Alerts
    SBenchmarkAlert       m_alerts[];
    int                   m_alertCount;
    
public:
                         CBenchmarkComparisonEngine(CLogger* logger);
                        ~CBenchmarkComparisonEngine();
    
    bool                  Initialize();
    void                  UpdateComparison();
    
    // Benchmark management
    bool                  AddBenchmark(const string &name, const string &symbol, ENUM_BENCHMARK_TYPE type);
    bool                  RemoveBenchmark(const string &name);
    void                  UpdateBenchmarkData();
    bool                  LoadBenchmarkData(const string &symbol, SBenchmarkData &benchmark);
    
    // Performance comparison
    void                  PerformAllComparisons();
    SRelativePerformanceAnalysis CompareWithBenchmark(const string &benchmarkName);
    void                  CalculateAlphaBeta(SRelativePerformanceAnalysis &analysis, 
                                           const double &strategyReturns[], const double &benchmarkReturns[], int count);
    void                  CalculateCaptureRatios(SRelativePerformanceAnalysis &analysis,
                                               const double &strategyReturns[], const double &benchmarkReturns[], int count);
    
    // Attribution analysis
    void                  PerformAttributionAnalysis();
    void                  CalculateReturnAttribution();
    void                  CalculateRiskAttribution();
    void                  CalculateFactorAttribution();
    
    // Rolling analysis
    void                  UpdateRollingAnalysis();
    void                  CalculateRollingMetrics(int windowSize);
    void                  CalculateRollingAlphaBeta(int windowSize);
    
    // Statistical calculations
    double                CalculateTrackingError(const double &strategyReturns[], const double &benchmarkReturns[], int count);
    double                CalculateInformationRatio(const double &excessReturns[], int count);
    double                CalculateCorrelation(const double &x[], const double &y[], int count);
    double                CalculateBeta(const double &strategyReturns[], const double &benchmarkReturns[], int count);
    double                CalculateAlpha(double strategyReturn, double benchmarkReturn, double beta, double riskFreeRate);
    
    // Ranking and scoring
    void                  UpdateBenchmarkRanking();
    double                CalculatePerformanceScore(const SBenchmarkData &benchmark);
    double                CalculateRiskAdjustedScore(const SBenchmarkData &benchmark);
    double                CalculateConsistencyScore(const SBenchmarkData &benchmark);
    
    // Strategy data management
    void                  UpdateStrategyData();
    void                  AddStrategyDataPoint(datetime time, double equity);
    void                  CalculateStrategyReturns();
    
    // Alert management
    void                  CheckBenchmarkAlerts();
    void                  AddAlert(const string &type, const string &benchmark, const string &message, 
                                 double threshold, double currentValue, int priority);
    void                  ProcessAlert(const SBenchmarkAlert &alert);
    
    // Getters
    SBenchmarkData*       GetBenchmark(const string &name);
    SRelativePerformanceAnalysis* GetPerformanceAnalysis(const string &benchmarkName);
    SBenchmarkStatistics GetStatistics() const { return m_statistics; }
    SPerformanceAttribution GetAttribution() const { return m_attribution; }
    SBenchmarkRanking     GetRanking() const { return m_ranking; }
    
    // Configuration
    void                  SetConfiguration(const SBenchmarkComparisonConfig &config);
    SBenchmarkComparisonConfig GetConfiguration() const { return m_config; }
    
    // Reporting
    string                GetComparisonReport();
    string                GetAttributionReport();
    string                GetRankingReport();
    string                GetRelativePerformanceReport(const string &benchmarkName);
    bool                  ExportComparisonToCSV(const string &filename);
    
private:
    void                  InitializeConfiguration();
    void                  InitializeDefaultBenchmarks();
    void                  UpdateStatistics();
    
    // Data processing
    void                  ProcessBenchmarkData(SBenchmarkData &benchmark);
    void                  CalculateBenchmarkMetrics(SBenchmarkData &benchmark);
    void                  SynchronizeDataPeriods();
    
    // Helper methods
    int                   FindBenchmarkIndex(const string &name);
    int                   FindAnalysisIndex(const string &benchmarkName);
    bool                  ValidateDataForComparison(const SBenchmarkData &benchmark);
    void                  LogComparisonResult(const string &benchmarkName, const SRelativePerformanceAnalysis &analysis);
    
    // Mathematical utilities
    double                CalculateStandardDeviation(const double &data[], int count);
    double                CalculateDownsideDeviation(const double &data[], int count, double threshold);
    double                CalculatePercentile(const double &data[], int count, double percentile);
    void                  LinearRegression(const double &x[], const double &y[], int count, double &slope, double &intercept, double &rSquared);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CBenchmarkComparisonEngine::CBenchmarkComparisonEngine(CLogger* logger)
{
    m_logger = logger;
    m_benchmarkCount = 0;
    m_strategyDataCount = 0;
    m_alertCount = 0;
    
    // Initialize arrays
    ArrayResize(m_benchmarks, 0);
    ArrayResize(m_performanceAnalysis, 0);
    ArrayResize(m_alerts, 0);
    
    // Initialize structures
    ZeroMemory(m_statistics);
    ZeroMemory(m_attribution);
    ZeroMemory(m_rollingWindow);
    ZeroMemory(m_ranking);
    
    InitializeConfiguration();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CBenchmarkComparisonEngine::~CBenchmarkComparisonEngine()
{
    ArrayFree(m_benchmarks);
    ArrayFree(m_performanceAnalysis);
    ArrayFree(m_alerts);
}

//+------------------------------------------------------------------+
//| Initialize Engine                                              |
//+------------------------------------------------------------------+
bool CBenchmarkComparisonEngine::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Benchmark Comparison Engine - Invalid logger");
        return false;
    }
    
    m_logger.Info("Initializing Benchmark Comparison Engine...");
    
    // Initialize default benchmarks
    InitializeDefaultBenchmarks();
    
    // Update strategy data
    UpdateStrategyData();
    
    // Perform initial comparison if enabled
    if(m_config.enableBenchmarkComparison)
    {
        UpdateBenchmarkData();
        PerformAllComparisons();
    }
    
    // Reset statistics
    ZeroMemory(m_statistics);
    m_statistics.firstComparison = TimeCurrent();
    m_statistics.lastUpdate = TimeCurrent();
    
    m_logger.Info(StringFormat("Benchmark Comparison Engine initialized - Benchmarks: %d, Enabled: %s",
                              m_benchmarkCount, m_config.enableBenchmarkComparison ? "YES" : "NO"));
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CBenchmarkComparisonEngine::InitializeConfiguration()
{
    m_config.enableBenchmarkComparison = true;
    
    // Benchmark settings
    m_config.primaryBenchmark = "SPY"; // S&P 500 ETF
    m_config.secondaryBenchmarks[0] = "DXY"; // Dollar Index
    m_config.secondaryBenchmarks[1] = "VIX"; // Volatility Index
    m_config.secondaryBenchmarks[2] = "GLD"; // Gold ETF
    m_config.benchmarkCount = 4;
    m_config.autoUpdateBenchmarks = true;
    
    // Analysis settings
    m_config.analysisHistoryDays = 252; // 1 year
    m_config.rollingWindowDays = 30;    // 30 days
    m_config.useRollingAnalysis = true;
    m_config.riskFreeRate = 0.02; // 2% annual
    
    // Data source settings
    m_config.downloadBenchmarkData = false; // Disabled by default
    m_config.dataProvider = "Yahoo";
    m_config.updateFrequencyMinutes = 1440; // Daily
    
    // Comparison metrics
    m_config.calculateAlphaBeta = true;
    m_config.calculateCaptureRatios = true;
    m_config.calculateTrackingError = true;
    m_config.calculateInformationRatio = true;
    
    // Reporting settings
    m_config.generateComparisonReports = true;
    m_config.enableRealTimeComparison = false;
    m_config.showRelativeCharts = true;
    
    // Performance settings
    m_config.enableCaching = true;
    m_config.maxBenchmarkHistory = 1000;
    m_config.compressOldData = true;
}

//+------------------------------------------------------------------+
//| Initialize Default Benchmarks                                  |
//+------------------------------------------------------------------+
void CBenchmarkComparisonEngine::InitializeDefaultBenchmarks()
{
    // Add primary benchmark
    AddBenchmark("S&P 500", m_config.primaryBenchmark, BENCHMARK_MARKET_INDEX);
    
    // Add secondary benchmarks
    for(int i = 0; i < m_config.benchmarkCount - 1; i++)
    {
        if(m_config.secondaryBenchmarks[i] != "")
        {
            string name = m_config.secondaryBenchmarks[i];
            ENUM_BENCHMARK_TYPE type = BENCHMARK_MARKET_INDEX;
            
            if(name == "DXY") type = BENCHMARK_CURRENCY_INDEX;
            else if(name == "VIX") type = BENCHMARK_MARKET_INDEX;
            else if(name == "GLD") type = BENCHMARK_COMMODITY_INDEX;
            
            AddBenchmark(name, name, type);
        }
    }
    
    m_logger.Info(StringFormat("Initialized %d default benchmarks", m_benchmarkCount));
}

//+------------------------------------------------------------------+
//| Update Comparison                                              |
//+------------------------------------------------------------------+
void CBenchmarkComparisonEngine::UpdateComparison()
{
    if(!m_config.enableBenchmarkComparison)
        return;
    
    static datetime lastUpdate = 0;
    datetime currentTime = TimeCurrent();
    
    // Check update frequency
    if(currentTime - lastUpdate < m_config.updateFrequencyMinutes * 60)
        return;
    
    // Update strategy data
    UpdateStrategyData();
    
    // Update benchmark data
    if(m_config.autoUpdateBenchmarks)
        UpdateBenchmarkData();
    
    // Perform comparisons
    PerformAllComparisons();
    
    // Update rolling analysis
    if(m_config.useRollingAnalysis)
        UpdateRollingAnalysis();
    
    // Perform attribution analysis
    PerformAttributionAnalysis();
    
    // Update ranking
    UpdateBenchmarkRanking();
    
    // Check alerts
    CheckBenchmarkAlerts();
    
    // Update statistics
    UpdateStatistics();
    
    lastUpdate = currentTime;
    
    m_logger.Debug("Benchmark comparison updated");
}

//+------------------------------------------------------------------+
//| Add Benchmark                                                  |
//+------------------------------------------------------------------+
bool CBenchmarkComparisonEngine::AddBenchmark(const string &name, const string &symbol, ENUM_BENCHMARK_TYPE type)
{
    // Check if benchmark already exists
    if(FindBenchmarkIndex(name) >= 0)
    {
        m_logger.Warning(StringFormat("Benchmark already exists: %s", name));
        return false;
    }
    
    // Add new benchmark
    int newSize = ArraySize(m_benchmarks) + 1;
    ArrayResize(m_benchmarks, newSize);
    
    SBenchmarkData benchmark;
    ZeroMemory(benchmark);
    
    benchmark.benchmarkName = name;
    benchmark.benchmarkSymbol = symbol;
    benchmark.benchmarkType = type;
    benchmark.description = "Benchmark: " + name;
    benchmark.dataCount = 0;
    benchmark.returnCount = 0;
    benchmark.isValid = false;
    benchmark.isActive = true;
    benchmark.lastUpdate = 0;
    
    m_benchmarks[newSize - 1] = benchmark;
    m_benchmarkCount++;
    
    // Add corresponding performance analysis
    ArrayResize(m_performanceAnalysis, newSize);
    ZeroMemory(m_performanceAnalysis[newSize - 1]);
    m_performanceAnalysis[newSize - 1].benchmarkName = name;
    
    m_logger.Info(StringFormat("Added benchmark: %s (%s)", name, symbol));
    
    return true;
}

//+------------------------------------------------------------------+
//| Perform All Comparisons                                       |
//+------------------------------------------------------------------+
void CBenchmarkComparisonEngine::PerformAllComparisons()
{
    for(int i = 0; i < m_benchmarkCount; i++)
    {
        if(m_benchmarks[i].isActive && m_benchmarks[i].isValid)
        {
            SRelativePerformanceAnalysis analysis = CompareWithBenchmark(m_benchmarks[i].benchmarkName);
            
            // Update analysis array
            int analysisIndex = FindAnalysisIndex(m_benchmarks[i].benchmarkName);
            if(analysisIndex >= 0)
            {
                m_performanceAnalysis[analysisIndex] = analysis;
                LogComparisonResult(m_benchmarks[i].benchmarkName, analysis);
            }
        }
    }
    
    m_statistics.comparisonsPerformed++;
}

//+------------------------------------------------------------------+
//| Compare With Benchmark                                         |
//+------------------------------------------------------------------+
SRelativePerformanceAnalysis CBenchmarkComparisonEngine::CompareWithBenchmark(const string &benchmarkName)
{
    SRelativePerformanceAnalysis analysis;
    ZeroMemory(analysis);
    
    analysis.strategyName = "Advanced Grid EA";
    analysis.benchmarkName = benchmarkName;
    analysis.analysisDate = TimeCurrent();
    
    // Find benchmark
    int benchmarkIndex = FindBenchmarkIndex(benchmarkName);
    if(benchmarkIndex < 0 || !ValidateDataForComparison(m_benchmarks[benchmarkIndex]))
    {
        analysis.isValid = false;
        return analysis;
    }
    
    SBenchmarkData benchmark = m_benchmarks[benchmarkIndex];
    
    // Synchronize data periods
    int minCount = MathMin(m_strategyDataCount, benchmark.returnCount);
    if(minCount < 30) // Minimum 30 data points
    {
        analysis.isValid = false;
        return analysis;
    }
    
    // Calculate basic performance metrics
    analysis.strategyReturn = (m_strategyEquity[0] / m_strategyEquity[minCount-1]) - 1.0;
    analysis.benchmarkReturn = benchmark.totalReturn;
    analysis.excessReturn = analysis.strategyReturn - analysis.benchmarkReturn;
    analysis.relativeReturn = analysis.excessReturn;
    
    // Calculate volatilities
    analysis.strategyVolatility = CalculateStandardDeviation(m_strategyReturns, minCount);
    analysis.benchmarkVolatility = benchmark.volatility;
    
    // Calculate tracking error
    analysis.trackingError = CalculateTrackingError(m_strategyReturns, benchmark.returns, minCount);
    
    // Calculate information ratio
    if(analysis.trackingError > 0)
        analysis.informationRatio = analysis.excessReturn / analysis.trackingError;
    
    // Calculate alpha and beta
    if(m_config.calculateAlphaBeta)
        CalculateAlphaBeta(analysis, m_strategyReturns, benchmark.returns, minCount);
    
    // Calculate capture ratios
    if(m_config.calculateCaptureRatios)
        CalculateCaptureRatios(analysis, m_strategyReturns, benchmark.returns, minCount);
    
    // Calculate correlation
    analysis.correlation = CalculateCorrelation(m_strategyReturns, benchmark.returns, minCount);
    
    analysis.isValid = true;
    
    return analysis;
}

//+------------------------------------------------------------------+
//| Calculate Alpha and Beta                                       |
//+------------------------------------------------------------------+
void CBenchmarkComparisonEngine::CalculateAlphaBeta(SRelativePerformanceAnalysis &analysis, 
                                                   const double &strategyReturns[], const double &benchmarkReturns[], int count)
{
    double slope, intercept, rSquared;
    LinearRegression(benchmarkReturns, strategyReturns, count, slope, intercept, rSquared);
    
    analysis.beta = slope;
    analysis.rSquared = rSquared;
    
    // Calculate alpha (annualized)
    double annualizedIntercept = intercept * 252; // Assuming daily returns
    double riskFreeRate = m_config.riskFreeRate;
    analysis.alpha = annualizedIntercept - riskFreeRate * (1.0 - analysis.beta);
}

//+------------------------------------------------------------------+
//| Calculate Tracking Error                                      |
//+------------------------------------------------------------------+
double CBenchmarkComparisonEngine::CalculateTrackingError(const double &strategyReturns[], const double &benchmarkReturns[], int count)
{
    if(count < 2)
        return 0.0;
    
    // Calculate excess returns
    double excessReturns[1000];
    for(int i = 0; i < count && i < 1000; i++)
    {
        excessReturns[i] = strategyReturns[i] - benchmarkReturns[i];
    }
    
    // Calculate standard deviation of excess returns
    return CalculateStandardDeviation(excessReturns, count);
}

//+------------------------------------------------------------------+
//| Update Strategy Data                                           |
//+------------------------------------------------------------------+
void CBenchmarkComparisonEngine::UpdateStrategyData()
{
    // Get current equity
    double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);
    datetime currentTime = TimeCurrent();
    
    // Add data point
    AddStrategyDataPoint(currentTime, currentEquity);
    
    // Calculate returns
    CalculateStrategyReturns();
}

//+------------------------------------------------------------------+
//| Add Strategy Data Point                                        |
//+------------------------------------------------------------------+
void CBenchmarkComparisonEngine::AddStrategyDataPoint(datetime time, double equity)
{
    if(m_strategyDataCount >= 1000)
    {
        // Shift data left
        for(int i = 0; i < 999; i++)
        {
            m_strategyEquity[i] = m_strategyEquity[i + 1];
            m_strategyDates[i] = m_strategyDates[i + 1];
            if(i < 998)
                m_strategyReturns[i] = m_strategyReturns[i + 1];
        }
        m_strategyDataCount = 999;
    }
    
    m_strategyEquity[m_strategyDataCount] = equity;
    m_strategyDates[m_strategyDataCount] = time;
    m_strategyDataCount++;
}

//+------------------------------------------------------------------+
//| Calculate Strategy Returns                                     |
//+------------------------------------------------------------------+
void CBenchmarkComparisonEngine::CalculateStrategyReturns()
{
    for(int i = 1; i < m_strategyDataCount; i++)
    {
        if(m_strategyEquity[i-1] > 0)
        {
            m_strategyReturns[i-1] = (m_strategyEquity[i] - m_strategyEquity[i-1]) / m_strategyEquity[i-1];
        }
        else
        {
            m_strategyReturns[i-1] = 0.0;
        }
    }
}

//+------------------------------------------------------------------+
//| Helper Methods                                                 |
//+------------------------------------------------------------------+

int CBenchmarkComparisonEngine::FindBenchmarkIndex(const string &name)
{
    for(int i = 0; i < m_benchmarkCount; i++)
    {
        if(m_benchmarks[i].benchmarkName == name)
            return i;
    }
    return -1;
}

int CBenchmarkComparisonEngine::FindAnalysisIndex(const string &benchmarkName)
{
    for(int i = 0; i < ArraySize(m_performanceAnalysis); i++)
    {
        if(m_performanceAnalysis[i].benchmarkName == benchmarkName)
            return i;
    }
    return -1;
}

bool CBenchmarkComparisonEngine::ValidateDataForComparison(const SBenchmarkData &benchmark)
{
    return (benchmark.isValid && benchmark.isActive && 
            benchmark.returnCount >= 30 && m_strategyDataCount >= 30);
}

double CBenchmarkComparisonEngine::CalculateStandardDeviation(const double &data[], int count)
{
    if(count < 2)
        return 0.0;
    
    double sum = 0.0;
    for(int i = 0; i < count; i++)
        sum += data[i];
    
    double mean = sum / count;
    double sumSquaredDiff = 0.0;
    
    for(int i = 0; i < count; i++)
    {
        double diff = data[i] - mean;
        sumSquaredDiff += diff * diff;
    }
    
    return MathSqrt(sumSquaredDiff / (count - 1));
}

double CBenchmarkComparisonEngine::CalculateCorrelation(const double &x[], const double &y[], int count)
{
    if(count < 2)
        return 0.0;
    
    double sumX = 0.0, sumY = 0.0, sumXY = 0.0, sumX2 = 0.0, sumY2 = 0.0;
    
    for(int i = 0; i < count; i++)
    {
        sumX += x[i];
        sumY += y[i];
        sumXY += x[i] * y[i];
        sumX2 += x[i] * x[i];
        sumY2 += y[i] * y[i];
    }
    
    double n = count;
    double numerator = n * sumXY - sumX * sumY;
    double denominator = MathSqrt((n * sumX2 - sumX * sumX) * (n * sumY2 - sumY * sumY));
    
    if(denominator == 0.0)
        return 0.0;
    
    return numerator / denominator;
}

void CBenchmarkComparisonEngine::LinearRegression(const double &x[], const double &y[], int count, double &slope, double &intercept, double &rSquared)
{
    if(count < 2)
    {
        slope = 0.0;
        intercept = 0.0;
        rSquared = 0.0;
        return;
    }
    
    double sumX = 0.0, sumY = 0.0, sumXY = 0.0, sumX2 = 0.0, sumY2 = 0.0;
    
    for(int i = 0; i < count; i++)
    {
        sumX += x[i];
        sumY += y[i];
        sumXY += x[i] * y[i];
        sumX2 += x[i] * x[i];
        sumY2 += y[i] * y[i];
    }
    
    double n = count;
    double denominator = n * sumX2 - sumX * sumX;
    
    if(denominator == 0.0)
    {
        slope = 0.0;
        intercept = 0.0;
        rSquared = 0.0;
        return;
    }
    
    slope = (n * sumXY - sumX * sumY) / denominator;
    intercept = (sumY - slope * sumX) / n;
    
    // Calculate R-squared
    double yMean = sumY / n;
    double ssTotal = 0.0, ssRes = 0.0;
    
    for(int i = 0; i < count; i++)
    {
        double yPred = slope * x[i] + intercept;
        ssTotal += (y[i] - yMean) * (y[i] - yMean);
        ssRes += (y[i] - yPred) * (y[i] - yPred);
    }
    
    rSquared = (ssTotal > 0) ? 1.0 - ssRes / ssTotal : 0.0;
}

void CBenchmarkComparisonEngine::LogComparisonResult(const string &benchmarkName, const SRelativePerformanceAnalysis &analysis)
{
    if(m_logger != NULL && analysis.isValid)
    {
        m_logger.Info(StringFormat("Benchmark comparison: %s | Alpha: %.4f | Beta: %.2f | Correlation: %.2f | Excess Return: %.2f%%",
                                  benchmarkName, analysis.alpha, analysis.beta, analysis.correlation, analysis.excessReturn * 100));
    }
}

void CBenchmarkComparisonEngine::UpdateStatistics()
{
    m_statistics.lastUpdate = TimeCurrent();
    m_statistics.totalBenchmarks = m_benchmarkCount;
    
    int activeCount = 0, validCount = 0;
    for(int i = 0; i < m_benchmarkCount; i++)
    {
        if(m_benchmarks[i].isActive) activeCount++;
        if(m_benchmarks[i].isValid) validCount++;
    }
    
    m_statistics.activeBenchmarks = activeCount;
    m_statistics.validBenchmarks = validCount;
    
    if(m_benchmarkCount > 0)
        m_statistics.dataCompleteness = (double)validCount / m_benchmarkCount * 100.0;
}

void CBenchmarkComparisonEngine::SetConfiguration(const SBenchmarkComparisonConfig &config)
{
    m_config = config;
    if(m_logger != NULL)
        m_logger.Info("Benchmark comparison configuration updated");
}

#endif // BENCHMARK_COMPARISON_ENGINE_MQH
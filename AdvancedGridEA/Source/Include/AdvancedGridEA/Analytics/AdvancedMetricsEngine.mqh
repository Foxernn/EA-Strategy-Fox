//+------------------------------------------------------------------+
//|                                AdvancedMetricsEngine.mqh       |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Advanced performance metrics calculation engine                |
//+------------------------------------------------------------------+

#ifndef ADVANCED_METRICS_ENGINE_MQH
#define ADVANCED_METRICS_ENGINE_MQH

#include "..\Data\AdvancedMetricsData.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Advanced Metrics Engine Class                                  |
//+------------------------------------------------------------------+
class CAdvancedMetricsEngine
{
private:
    CLogger*              m_logger;
    SAdvancedMetricsConfig m_config;
    SMetricsCalculationStatus m_status;
    SHistoricalPerformanceData m_historicalData;
    
    // Calculated metrics
    SRiskAdjustedMetrics  m_riskAdjustedMetrics;
    SDrawdownMetrics      m_drawdownMetrics;
    SReturnDistributionMetrics m_distributionMetrics;
    STradeQualityMetrics  m_tradeQualityMetrics;
    SBenchmarkMetrics     m_benchmarkMetrics;
    
    // Calculation cache
    double                m_cachedReturns[1000];
    int                   m_cachedReturnsCount;
    datetime              m_lastCacheUpdate;
    
public:
                         CAdvancedMetricsEngine(CLogger* logger);
                        ~CAdvancedMetricsEngine();
    
    bool                  Initialize();
    void                  UpdateMetrics();
    
    // Main calculation methods
    void                  CalculateAllMetrics();
    void                  CalculateRiskAdjustedMetrics();
    void                  CalculateDrawdownMetrics();
    void                  CalculateDistributionMetrics();
    void                  CalculateTradeQualityMetrics();
    void                  CalculateBenchmarkMetrics();
    
    // Risk-adjusted return calculations
    double                CalculateSharpeRatio(const double &returns[], int count, double riskFreeRate = 0.0);
    double                CalculateModifiedSharpeRatio(const double &returns[], int count, double riskFreeRate = 0.0);
    double                CalculateSortinoRatio(const double &returns[], int count, double targetReturn = 0.0);
    double                CalculateCalmarRatio(double annualReturn, double maxDrawdown);
    double                CalculateSterlingRatio(double annualReturn, double averageDrawdown);
    double                CalculateInformationRatio(const double &returns[], const double &benchmark[], int count);
    
    // Drawdown analysis
    void                  AnalyzeDrawdowns(const double &equity[], int count);
    double                CalculateUlcerIndex(const double &equity[], int count);
    double                CalculatePainIndex(const double &drawdowns[], int count);
    double                CalculateRecoveryFactor(double totalReturn, double maxDrawdown);
    
    // Distribution analysis
    void                  AnalyzeReturnDistribution(const double &returns[], int count);
    double                CalculateSkewness(const double &returns[], int count);
    double                CalculateKurtosis(const double &returns[], int count);
    double                CalculateVaR(const double &returns[], int count, double confidenceLevel);
    double                CalculateConditionalVaR(const double &returns[], int count, double confidenceLevel);
    
    // Trade quality analysis
    void                  AnalyzeTradeQuality();
    double                CalculateExpectancy(double winRate, double avgWin, double avgLoss);
    double                CalculateSystemQualityNumber(const double &returns[], int count);
    double                CalculateKRatio(const double &equity[], int count);
    
    // Statistical utilities
    double                CalculatePercentile(const double &data[], int count, double percentile);
    double                CalculateStandardDeviation(const double &data[], int count);
    double                CalculateCorrelation(const double &x[], const double &y[], int count);
    void                  SortArray(double &array[], int count);
    
    // Data management
    void                  UpdateHistoricalData();
    void                  CollectDailyData();
    void                  CollectTradeData();
    void                  CacheReturns();
    
    // Getters
    SRiskAdjustedMetrics  GetRiskAdjustedMetrics() const { return m_riskAdjustedMetrics; }
    SDrawdownMetrics      GetDrawdownMetrics() const { return m_drawdownMetrics; }
    SReturnDistributionMetrics GetDistributionMetrics() const { return m_distributionMetrics; }
    STradeQualityMetrics  GetTradeQualityMetrics() const { return m_tradeQualityMetrics; }
    SBenchmarkMetrics     GetBenchmarkMetrics() const { return m_benchmarkMetrics; }
    SMetricsCalculationStatus GetCalculationStatus() const { return m_status; }
    
    // Configuration
    void                  SetConfiguration(const SAdvancedMetricsConfig &config);
    SAdvancedMetricsConfig GetConfiguration() const { return m_config; }
    
    // Reporting
    string                GetAdvancedMetricsReport();
    string                GetRiskAdjustedReport();
    string                GetDrawdownReport();
    string                GetDistributionReport();
    
private:
    void                  InitializeConfiguration();
    void                  InitializeHistoricalData();
    void                  ResetCalculationStatus();
    
    // Calculation helpers
    bool                  ValidateDataForCalculation(int requiredCount);
    void                  StartCalculation();
    void                  EndCalculation(bool success);
    void                  LogCalculationError(const string &error);
    
    // Mathematical utilities
    double                CalculateMean(const double &data[], int count);
    double                CalculateVariance(const double &data[], int count);
    double                CalculateDownsideDeviation(const double &returns[], int count, double targetReturn);
    double                CalculateAnnualizedReturn(double totalReturn, int days);
    double                CalculateAnnualizedVolatility(double dailyVolatility);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CAdvancedMetricsEngine::CAdvancedMetricsEngine(CLogger* logger)
{
    m_logger = logger;
    m_cachedReturnsCount = 0;
    m_lastCacheUpdate = 0;
    
    // Initialize structures
    ZeroMemory(m_status);
    ZeroMemory(m_historicalData);
    ZeroMemory(m_riskAdjustedMetrics);
    ZeroMemory(m_drawdownMetrics);
    ZeroMemory(m_distributionMetrics);
    ZeroMemory(m_tradeQualityMetrics);
    ZeroMemory(m_benchmarkMetrics);
    
    InitializeConfiguration();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CAdvancedMetricsEngine::~CAdvancedMetricsEngine()
{
    // Cleanup if needed
}

//+------------------------------------------------------------------+
//| Initialize Engine                                              |
//+------------------------------------------------------------------+
bool CAdvancedMetricsEngine::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Advanced Metrics Engine - Invalid logger");
        return false;
    }
    
    m_logger.Info("Initializing Advanced Metrics Engine...");
    
    // Initialize historical data
    InitializeHistoricalData();
    
    // Reset calculation status
    ResetCalculationStatus();
    
    // Collect initial data
    UpdateHistoricalData();
    
    m_logger.Info(StringFormat("Advanced Metrics Engine initialized - Period: %d days, Risk-free rate: %.2f%%",
                              m_config.calculationPeriod, m_config.riskFreeRate * 100));
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CAdvancedMetricsEngine::InitializeConfiguration()
{
    m_config.enableAdvancedMetrics = true;
    
    // Calculation settings
    m_config.calculationPeriod = 252; // 1 year
    m_config.rollingWindowSize = 30;  // 30 days
    m_config.useRollingCalculation = true;
    m_config.riskFreeRate = 0.02; // 2% annual
    
    // Return calculation
    m_config.useLogReturns = true;
    m_config.annualizeReturns = true;
    m_config.tradingDaysPerYear = 252;
    
    // Risk metrics settings
    m_config.varConfidenceLevel = 0.95; // 95% VaR
    m_config.calculateTailRisk = true;
    m_config.performDistributionTests = true;
    
    // Benchmark settings
    m_config.enableBenchmarkComparison = false; // Disabled by default
    m_config.benchmarkSymbol = "SPY";
    m_config.downloadBenchmarkData = false;
    
    // Update frequency
    m_config.updateFrequencyMinutes = 60; // 1 hour
    m_config.updateOnTrade = true;
    m_config.updateOnNewBar = true;
    
    // Performance settings
    m_config.enableCaching = true;
    m_config.useApproximations = false;
    m_config.maxCalculationTime = 5000; // 5 seconds
}

//+------------------------------------------------------------------+
//| Update Metrics                                                |
//+------------------------------------------------------------------+
void CAdvancedMetricsEngine::UpdateMetrics()
{
    if(!m_config.enableAdvancedMetrics)
        return;
    
    static datetime lastUpdate = 0;
    datetime currentTime = TimeCurrent();
    
    // Check update frequency
    if(currentTime - lastUpdate < m_config.updateFrequencyMinutes * 60)
        return;
    
    // Update historical data
    UpdateHistoricalData();
    
    // Calculate all metrics
    CalculateAllMetrics();
    
    lastUpdate = currentTime;
    
    m_logger.Debug("Advanced metrics updated");
}

//+------------------------------------------------------------------+
//| Calculate All Metrics                                         |
//+------------------------------------------------------------------+
void CAdvancedMetricsEngine::CalculateAllMetrics()
{
    StartCalculation();
    
    try
    {
        // Calculate each metric group
        CalculateRiskAdjustedMetrics();
        CalculateDrawdownMetrics();
        CalculateDistributionMetrics();
        CalculateTradeQualityMetrics();
        
        if(m_config.enableBenchmarkComparison)
            CalculateBenchmarkMetrics();
        
        EndCalculation(true);
    }
    catch(...)
    {
        LogCalculationError("Exception during metrics calculation");
        EndCalculation(false);
    }
}

//+------------------------------------------------------------------+
//| Calculate Risk-Adjusted Metrics                               |
//+------------------------------------------------------------------+
void CAdvancedMetricsEngine::CalculateRiskAdjustedMetrics()
{
    if(!ValidateDataForCalculation(30)) // Minimum 30 data points
        return;
    
    // Cache returns for calculations
    CacheReturns();
    
    // Calculate Sharpe ratios
    m_riskAdjustedMetrics.sharpeRatio = CalculateSharpeRatio(m_cachedReturns, m_cachedReturnsCount, m_config.riskFreeRate);
    m_riskAdjustedMetrics.modifiedSharpeRatio = CalculateModifiedSharpeRatio(m_cachedReturns, m_cachedReturnsCount, m_config.riskFreeRate);
    
    // Calculate Sortino ratio
    m_riskAdjustedMetrics.sortinoRatio = CalculateSortinoRatio(m_cachedReturns, m_cachedReturnsCount, 0.0);
    
    // Calculate Calmar and Sterling ratios
    double annualReturn = CalculateAnnualizedReturn(m_historicalData.dailyEquity[0] / m_historicalData.dailyEquity[m_historicalData.dailyDataCount-1] - 1.0, 
                                                   m_historicalData.dailyDataCount);
    m_riskAdjustedMetrics.calmarRatio = CalculateCalmarRatio(annualReturn, m_drawdownMetrics.maxDrawdown);
    m_riskAdjustedMetrics.sterlingRatio = CalculateSterlingRatio(annualReturn, m_drawdownMetrics.averageDrawdown);
    
    m_riskAdjustedMetrics.riskFreeRate = m_config.riskFreeRate;
    m_riskAdjustedMetrics.calculationDate = TimeCurrent();
    m_riskAdjustedMetrics.isValid = true;
    
    m_status.riskAdjustedComplete = true;
}

//+------------------------------------------------------------------+
//| Calculate Sharpe Ratio                                        |
//+------------------------------------------------------------------+
double CAdvancedMetricsEngine::CalculateSharpeRatio(const double &returns[], int count, double riskFreeRate = 0.0)
{
    if(count < 2)
        return 0.0;
    
    double meanReturn = CalculateMean(returns, count);
    double stdDev = CalculateStandardDeviation(returns, count);
    
    if(stdDev == 0.0)
        return 0.0;
    
    // Annualize if needed
    if(m_config.annualizeReturns)
    {
        meanReturn *= m_config.tradingDaysPerYear;
        stdDev *= MathSqrt(m_config.tradingDaysPerYear);
    }
    
    return (meanReturn - riskFreeRate) / stdDev;
}

//+------------------------------------------------------------------+
//| Calculate Sortino Ratio                                       |
//+------------------------------------------------------------------+
double CAdvancedMetricsEngine::CalculateSortinoRatio(const double &returns[], int count, double targetReturn = 0.0)
{
    if(count < 2)
        return 0.0;
    
    double meanReturn = CalculateMean(returns, count);
    double downsideDeviation = CalculateDownsideDeviation(returns, count, targetReturn);
    
    if(downsideDeviation == 0.0)
        return 0.0;
    
    // Annualize if needed
    if(m_config.annualizeReturns)
    {
        meanReturn *= m_config.tradingDaysPerYear;
        downsideDeviation *= MathSqrt(m_config.tradingDaysPerYear);
    }
    
    return (meanReturn - targetReturn) / downsideDeviation;
}

//+------------------------------------------------------------------+
//| Calculate Calmar Ratio                                        |
//+------------------------------------------------------------------+
double CAdvancedMetricsEngine::CalculateCalmarRatio(double annualReturn, double maxDrawdown)
{
    if(maxDrawdown == 0.0)
        return 0.0;
    
    return annualReturn / maxDrawdown;
}

//+------------------------------------------------------------------+
//| Calculate Drawdown Metrics                                    |
//+------------------------------------------------------------------+
void CAdvancedMetricsEngine::CalculateDrawdownMetrics()
{
    if(m_historicalData.dailyDataCount < 2)
        return;
    
    // Analyze drawdowns using equity curve
    AnalyzeDrawdowns(m_historicalData.dailyEquity, m_historicalData.dailyDataCount);
    
    // Calculate Ulcer Index
    m_drawdownMetrics.ulcerIndex = CalculateUlcerIndex(m_historicalData.dailyEquity, m_historicalData.dailyDataCount);
    
    // Calculate Pain Index
    m_drawdownMetrics.painIndex = CalculatePainIndex(m_historicalData.dailyDrawdown, m_historicalData.dailyDataCount);
    
    // Calculate Recovery Factor
    double totalReturn = m_historicalData.dailyEquity[0] / m_historicalData.dailyEquity[m_historicalData.dailyDataCount-1] - 1.0;
    m_drawdownMetrics.recoveryFactor = CalculateRecoveryFactor(totalReturn, m_drawdownMetrics.maxDrawdown);
    
    m_drawdownMetrics.lastUpdate = TimeCurrent();
    m_drawdownMetrics.isValid = true;
    
    m_status.drawdownComplete = true;
}

//+------------------------------------------------------------------+
//| Analyze Drawdowns                                             |
//+------------------------------------------------------------------+
void CAdvancedMetricsEngine::AnalyzeDrawdowns(const double &equity[], int count)
{
    if(count < 2)
        return;
    
    double peak = equity[count-1]; // Start from oldest data
    double maxDD = 0.0;
    int maxDDStart = 0, maxDDEnd = 0;
    int currentDDStart = 0;
    bool inDrawdown = false;
    
    double totalDD = 0.0;
    int ddCount = 0;
    
    for(int i = count-2; i >= 0; i--) // Move forward in time
    {
        if(equity[i] > peak)
        {
            // New peak
            if(inDrawdown)
            {
                // End of drawdown
                inDrawdown = false;
                ddCount++;
            }
            peak = equity[i];
        }
        else
        {
            // In drawdown
            if(!inDrawdown)
            {
                inDrawdown = true;
                currentDDStart = i;
            }
            
            double currentDD = (peak - equity[i]) / peak;
            totalDD += currentDD;
            
            if(currentDD > maxDD)
            {
                maxDD = currentDD;
                maxDDStart = currentDDStart;
                maxDDEnd = i;
            }
        }
    }
    
    m_drawdownMetrics.maxDrawdown = maxDD;
    m_drawdownMetrics.maxDrawdownPercent = maxDD * 100.0;
    m_drawdownMetrics.drawdownCount = ddCount;
    
    if(ddCount > 0)
        m_drawdownMetrics.averageDrawdown = totalDD / ddCount;
    else
        m_drawdownMetrics.averageDrawdown = 0.0;
    
    // Set drawdown dates (simplified)
    if(maxDDStart < count && maxDDEnd < count)
    {
        m_drawdownMetrics.maxDrawdownStart = m_historicalData.dailyDates[maxDDStart];
        m_drawdownMetrics.maxDrawdownEnd = m_historicalData.dailyDates[maxDDEnd];
        m_drawdownMetrics.maxDrawdownDuration = maxDDStart - maxDDEnd; // Days
    }
}

//+------------------------------------------------------------------+
//| Helper Methods                                                 |
//+------------------------------------------------------------------+

void CAdvancedMetricsEngine::UpdateHistoricalData()
{
    CollectDailyData();
    CollectTradeData();
    
    m_historicalData.lastUpdate = TimeCurrent();
    m_historicalData.isDataComplete = (m_historicalData.dailyDataCount >= 30);
}

void CAdvancedMetricsEngine::CollectDailyData()
{
    // Collect current equity point
    double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);
    datetime currentTime = TimeCurrent();
    
    // Add to daily data (simplified - would need proper daily aggregation)
    if(m_historicalData.dailyDataCount < 1000)
    {
        m_historicalData.dailyEquity[m_historicalData.dailyDataCount] = currentEquity;
        m_historicalData.dailyDates[m_historicalData.dailyDataCount] = currentTime;
        
        // Calculate daily return
        if(m_historicalData.dailyDataCount > 0)
        {
            double prevEquity = m_historicalData.dailyEquity[m_historicalData.dailyDataCount - 1];
            if(prevEquity > 0)
            {
                double dailyReturn = (currentEquity - prevEquity) / prevEquity;
                if(m_config.useLogReturns)
                    dailyReturn = MathLog(currentEquity / prevEquity);
                
                m_historicalData.dailyReturns[m_historicalData.dailyDataCount - 1] = dailyReturn;
            }
        }
        
        m_historicalData.dailyDataCount++;
    }
    else
    {
        // Shift data left and add new point
        for(int i = 0; i < 999; i++)
        {
            m_historicalData.dailyEquity[i] = m_historicalData.dailyEquity[i + 1];
            m_historicalData.dailyDates[i] = m_historicalData.dailyDates[i + 1];
            m_historicalData.dailyReturns[i] = m_historicalData.dailyReturns[i + 1];
        }
        
        m_historicalData.dailyEquity[999] = currentEquity;
        m_historicalData.dailyDates[999] = currentTime;
        
        // Calculate return
        double prevEquity = m_historicalData.dailyEquity[998];
        if(prevEquity > 0)
        {
            double dailyReturn = (currentEquity - prevEquity) / prevEquity;
            if(m_config.useLogReturns)
                dailyReturn = MathLog(currentEquity / prevEquity);
            
            m_historicalData.dailyReturns[998] = dailyReturn;
        }
    }
}

void CAdvancedMetricsEngine::CacheReturns()
{
    m_cachedReturnsCount = MathMin(m_historicalData.dailyDataCount - 1, 1000);
    
    for(int i = 0; i < m_cachedReturnsCount; i++)
    {
        m_cachedReturns[i] = m_historicalData.dailyReturns[i];
    }
    
    m_lastCacheUpdate = TimeCurrent();
}

double CAdvancedMetricsEngine::CalculateMean(const double &data[], int count)
{
    if(count <= 0)
        return 0.0;
    
    double sum = 0.0;
    for(int i = 0; i < count; i++)
    {
        sum += data[i];
    }
    
    return sum / count;
}

double CAdvancedMetricsEngine::CalculateStandardDeviation(const double &data[], int count)
{
    if(count <= 1)
        return 0.0;
    
    double mean = CalculateMean(data, count);
    double sumSquaredDiff = 0.0;
    
    for(int i = 0; i < count; i++)
    {
        double diff = data[i] - mean;
        sumSquaredDiff += diff * diff;
    }
    
    return MathSqrt(sumSquaredDiff / (count - 1));
}

double CAdvancedMetricsEngine::CalculateDownsideDeviation(const double &returns[], int count, double targetReturn)
{
    if(count <= 1)
        return 0.0;
    
    double sumSquaredDownside = 0.0;
    int downsideCount = 0;
    
    for(int i = 0; i < count; i++)
    {
        if(returns[i] < targetReturn)
        {
            double diff = returns[i] - targetReturn;
            sumSquaredDownside += diff * diff;
            downsideCount++;
        }
    }
    
    if(downsideCount == 0)
        return 0.0;
    
    return MathSqrt(sumSquaredDownside / downsideCount);
}

bool CAdvancedMetricsEngine::ValidateDataForCalculation(int requiredCount)
{
    return (m_historicalData.dailyDataCount >= requiredCount && m_historicalData.isDataComplete);
}

void CAdvancedMetricsEngine::StartCalculation()
{
    m_status.isCalculating = true;
    m_status.calculationStart = TimeCurrent();
    m_status.riskAdjustedComplete = false;
    m_status.drawdownComplete = false;
    m_status.distributionComplete = false;
    m_status.tradeQualityComplete = false;
    m_status.benchmarkComplete = false;
}

void CAdvancedMetricsEngine::EndCalculation(bool success)
{
    m_status.isCalculating = false;
    m_status.lastCalculation = TimeCurrent();
    m_status.calculationTime = m_status.lastCalculation - m_status.calculationStart;
    
    if(success)
    {
        m_status.totalCalculations++;
        
        // Update average calculation time
        if(m_status.totalCalculations == 1)
            m_status.averageCalculationTime = m_status.calculationTime;
        else
            m_status.averageCalculationTime = (m_status.averageCalculationTime * (m_status.totalCalculations - 1) + m_status.calculationTime) / m_status.totalCalculations;
        
        // Update max calculation time
        if(m_status.calculationTime > m_status.maxCalculationTime)
            m_status.maxCalculationTime = m_status.calculationTime;
    }
    else
    {
        m_status.calculationErrors++;
    }
}

void CAdvancedMetricsEngine::SetConfiguration(const SAdvancedMetricsConfig &config)
{
    m_config = config;
    if(m_logger != NULL)
        m_logger.Info("Advanced metrics configuration updated");
}

#endif // ADVANCED_METRICS_ENGINE_MQH
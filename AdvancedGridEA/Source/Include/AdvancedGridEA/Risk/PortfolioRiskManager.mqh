//+------------------------------------------------------------------+
//|                               PortfolioRiskManager.mqh         |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Comprehensive portfolio risk management with VaR and stress testing |
//+------------------------------------------------------------------+

#ifndef PORTFOLIO_RISK_MANAGER_MQH
#define PORTFOLIO_RISK_MANAGER_MQH

#include "..\Data\PortfolioRiskData.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Portfolio Risk Manager Class                                   |
//+------------------------------------------------------------------+
class CPortfolioRiskManager
{
private:
    CLogger*              m_logger;
    SPortfolioRiskConfig  m_config;
    SRiskManagementStatistics m_statistics;
    
    // Risk metrics and analysis
    SPortfolioRiskMetrics m_currentRisk;
    SPositionRiskAnalysis m_positionRisks[];
    SCorrelationMatrix    m_correlationMatrix;
    SRiskAttribution      m_riskAttribution;
    
    // Stress testing
    SStressTestScenario   m_stressScenarios[];
    int                   m_scenarioCount;
    
    // Historical data for risk calculations
    double                m_portfolioReturns[1000];
    double                m_positionReturns[20][1000]; // Up to 20 positions
    datetime              m_returnDates[1000];
    int                   m_returnCount;
    
    // Risk limits and alerts
    SRiskLimits          m_riskLimits;
    bool                  m_riskLimitBreached;
    
public:
                         CPortfolioRiskManager(CLogger* logger);
                        ~CPortfolioRiskManager();
    
    bool                  Initialize();
    void                  UpdateRiskAnalysis();
    
    // Main risk calculation methods
    void                  CalculatePortfolioRisk();
    void                  CalculateVaR();
    void                  CalculateConditionalVaR();
    void                  CalculateVolatilityMetrics();
    void                  CalculateDrawdownMetrics();
    
    // VaR calculation methods
    double                CalculateHistoricalVaR(double confidenceLevel, int horizon);
    double                CalculateParametricVaR(double confidenceLevel, int horizon);
    double                CalculateMonteCarloVaR(double confidenceLevel, int horizon, int simulations);
    double                CalculateExpectedShortfall(double confidenceLevel);
    
    // Correlation analysis
    void                  UpdateCorrelationMatrix();
    void                  CalculateCorrelationMatrix();
    void                  AnalyzeCorrelationRisk();
    double                CalculateCorrelation(const double x[], const double y[], int count);
    void                  PerformEigenvalueDecomposition();
    
    // Position risk analysis
    void                  AnalyzePositionRisks();
    SPositionRiskAnalysis CalculatePositionRisk(const string &symbol);
    double                CalculateMarginalVaR(const string &symbol);
    double                CalculateComponentVaR(const string &symbol);
    double                CalculateRiskContribution(const string &symbol);
    
    // Stress testing
    void                  RunStressTests();
    void                  CreateStressScenarios();
    double                RunStressScenario(const SStressTestScenario &scenario);
    void                  AddHistoricalScenario(const string &name, datetime eventDate, 
                                              double equityShock, double bondShock, double currencyShock);
    void                  AddHypotheticalScenario(const string &name, double equityShock, 
                                                double bondShock, double currencyShock, double volatilityShock);
    
    // Risk attribution
    void                  PerformRiskAttribution();
    void                  CalculateFactorRiskAttribution();
    void                  CalculateCurrencyRiskAttribution();
    void                  CalculateSectorRiskAttribution();
    
    // Risk limit monitoring
    void                  CheckRiskLimits();
    bool                  IsVaRLimitBreached();
    bool                  IsDrawdownLimitBreached();
    bool                  IsCorrelationLimitBreached();
    bool                  IsConcentrationLimitBreached();
    void                  HandleRiskLimitBreach(const string &limitType, double currentValue, double limitValue);
    
    // Portfolio optimization for risk
    void                  OptimizePortfolioRisk();
    void                  RebalanceForRiskReduction();
    double                CalculateOptimalWeight(const string &symbol);
    void                  ReduceHighRiskPositions();
    
    // Data management
    void                  UpdateHistoricalData();
    void                  CollectPortfolioReturns();
    void                  CollectPositionReturns();
    void                  ValidateDataQuality();
    
    // Monte Carlo simulation
    void                  RunMonteCarloSimulation(int simulations, double results[]);
    void                  GenerateRandomReturns(double returns[], int count);
    void                  ApplyCorrelationStructure(double returns[][20], int count, int assets);
    
    // Mathematical utilities
    double                CalculatePortfolioVolatility();
    double                CalculateStandardDeviation(const double data[], int count);
    double                CalculateSkewness(const double data[], int count);
    double                CalculateKurtosis(const double data[], int count);
    double                CalculatePercentile(const double data[], int count, double percentile);
    void                  SortArray(double array[], int count);
    
    // Getters
    SPortfolioRiskMetrics GetCurrentRisk() const { return m_currentRisk; }
    SCorrelationMatrix    GetCorrelationMatrix() const { return m_correlationMatrix; }
    SRiskAttribution      GetRiskAttribution() const { return m_riskAttribution; }
    SRiskManagementStatistics GetStatistics() const { return m_statistics; }
    
    // Configuration
    void                  SetConfiguration(const SPortfolioRiskConfig &config);
    void                  SetRiskLimits(const SRiskLimits &limits);
    SPortfolioRiskConfig  GetConfiguration() const { return m_config; }
    
    // Reporting
    string                GetRiskReport();
    string                GetVaRReport();
    string                GetStressTestReport();
    string                GetCorrelationReport();
    string                GetRiskAttributionReport();
    
private:
    void                  InitializeConfiguration();
    void                  InitializeStressScenarios();
    void                  InitializeRiskLimits();
    void                  UpdateStatistics();
    
    // Risk calculation helpers
    void                  PrepareDataForCalculation();
    bool                  ValidateRiskInputs();
    void                  CacheCalculationResults();
    
    // Correlation helpers
    void                  CalculatePairwiseCorrelations();
    void                  UpdateRollingCorrelations();
    void                  DetectCorrelationBreakdown();
    
    // Stress testing helpers
    void                  ApplyMarketShock(const SStressTestScenario &scenario, double portfolioValue[]);
    double                CalculateScenarioLoss(const double baseValues[], const double shockedValues[], int count);
    
    // Utility methods
    int                   GetPositionCount();
    string                GetPositionSymbol(int index);
    double                GetPositionWeight(const string &symbol);
    double                GetPositionValue(const string &symbol);
    void                  LogRiskAlert(const string &alertType, const string &message);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CPortfolioRiskManager::CPortfolioRiskManager(CLogger* logger)
{
    m_logger = logger;
    m_scenarioCount = 0;
    m_returnCount = 0;
    m_riskLimitBreached = false;
    
    // Initialize arrays
    ArrayResize(m_positionRisks, 0);
    ArrayResize(m_stressScenarios, 0);
    
    // Initialize structures
    ZeroMemory(m_statistics);
    ZeroMemory(m_currentRisk);
    ZeroMemory(m_correlationMatrix);
    ZeroMemory(m_riskAttribution);
    ZeroMemory(m_riskLimits);
    
    InitializeConfiguration();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CPortfolioRiskManager::~CPortfolioRiskManager()
{
    ArrayFree(m_positionRisks);
    ArrayFree(m_stressScenarios);
}

//+------------------------------------------------------------------+
//| Initialize Risk Manager                                        |
//+------------------------------------------------------------------+
bool CPortfolioRiskManager::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Portfolio Risk Manager - Invalid logger");
        return false;
    }
    
    m_logger.Info("Initializing Portfolio Risk Manager...");
    
    // Initialize risk limits
    InitializeRiskLimits();
    
    // Initialize stress scenarios
    InitializeStressScenarios();
    
    // Collect initial historical data
    UpdateHistoricalData();
    
    // Perform initial risk calculation
    if(m_config.enableRiskManagement)
    {
        CalculatePortfolioRisk();
    }
    
    // Reset statistics
    ZeroMemory(m_statistics);
    m_statistics.firstCalculation = TimeCurrent();
    
    m_logger.Info(StringFormat("Portfolio Risk Manager initialized - Method: %s, VaR Horizon: %d days",
                              EnumToString(m_config.primaryMethod), m_config.varHorizonDays));
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CPortfolioRiskManager::InitializeConfiguration()
{
    m_config.enableRiskManagement = true;
    
    // Risk measurement settings
    m_config.primaryMethod = RISK_VAR_HISTORICAL;
    m_config.confidenceLevels[0] = 0.95; // 95% VaR
    m_config.confidenceLevels[1] = 0.99; // 99% VaR
    m_config.confidenceLevelCount = 2;
    m_config.varHorizonDays = 1; // 1-day VaR
    
    // Historical data settings
    m_config.historicalPeriod = 252; // 1 year
    m_config.useRollingWindow = true;
    m_config.rollingWindowSize = 60; // 60 days
    
    // Monte Carlo settings
    m_config.monteCarloSimulations = 10000;
    m_config.randomSeed = 12345;
    m_config.useAntithetic = true;
    
    // Correlation settings
    m_config.enableCorrelationAnalysis = true;
    m_config.correlationPeriod = 60; // 60 days
    m_config.useRollingCorrelation = true;
    m_config.correlationThreshold = 0.8; // 80% correlation warning
    
    // Stress testing
    m_config.enableStressTesting = true;
    m_config.stressTestFrequency = 24; // Daily
    m_config.includeHistoricalScenarios = true;
    m_config.includeHypotheticalScenarios = true;
    
    // Risk limits
    m_config.enforceRiskLimits = true;
    m_config.autoReducePositions = false; // Manual intervention required
    
    // Update frequency
    m_config.updateFrequencyMinutes = 60; // 1 hour
    m_config.updateOnTrade = true;
    m_config.updateOnNewBar = true;
    m_config.updateOnMarketClose = true;
    
    // Performance settings
    m_config.enableCaching = true;
    m_config.useApproximations = false;
    m_config.maxCalculationTime = 10000; // 10 seconds
}

//+------------------------------------------------------------------+
//| Initialize Risk Limits                                         |
//+------------------------------------------------------------------+
void CPortfolioRiskManager::InitializeRiskLimits()
{
    // VaR limits
    m_riskLimits.maxVaR95_1day = 0.02;    // 2% daily VaR at 95%
    m_riskLimits.maxVaR99_1day = 0.03;    // 3% daily VaR at 99%
    m_riskLimits.maxVaR95_10day = 0.06;   // 6% 10-day VaR at 95%
    
    // Volatility limits
    m_riskLimits.maxPortfolioVolatility = 0.20; // 20% annual volatility
    m_riskLimits.maxPositionVolatility = 0.30;  // 30% position volatility
    
    // Drawdown limits
    m_riskLimits.maxDrawdown = 0.10;      // 10% maximum drawdown
    m_riskLimits.drawdownStopLevel = 0.15; // 15% stop trading level
    m_riskLimits.maxDrawdownDuration = 30; // 30 days max duration
    
    // Concentration limits
    m_riskLimits.maxPositionWeight = 0.20; // 20% max position weight
    m_riskLimits.maxSectorWeight = 0.30;   // 30% max sector weight
    m_riskLimits.maxCorrelation = 0.80;    // 80% max correlation
    
    // Leverage limits
    m_riskLimits.maxLeverage = 3.0;        // 3:1 max leverage
    m_riskLimits.maxGrossExposure = 2.0;   // 200% gross exposure
    m_riskLimits.maxNetExposure = 1.0;     // 100% net exposure
    
    // Risk-adjusted limits
    m_riskLimits.minSharpeRatio = 0.5;     // Minimum Sharpe ratio
    m_riskLimits.maxCalmarRatio = 2.0;     // Maximum Calmar ratio
    
    m_riskLimits.lastUpdate = TimeCurrent();
    m_riskLimits.isActive = true;
}

//+------------------------------------------------------------------+
//| Update Risk Analysis                                           |
//+------------------------------------------------------------------+
void CPortfolioRiskManager::UpdateRiskAnalysis()
{
    if(!m_config.enableRiskManagement)
        return;
    
    static datetime lastUpdate = 0;
    datetime currentTime = TimeCurrent();
    
    // Check update frequency
    if(currentTime - lastUpdate < m_config.updateFrequencyMinutes * 60)
        return;
    
    datetime startTime = TimeCurrent();
    
    try
    {
        // Update historical data
        UpdateHistoricalData();
        
        // Calculate portfolio risk metrics
        CalculatePortfolioRisk();
        
        // Analyze position risks
        AnalyzePositionRisks();
        
        // Update correlation analysis
        if(m_config.enableCorrelationAnalysis)
            UpdateCorrelationMatrix();
        
        // Perform risk attribution
        PerformRiskAttribution();
        
        // Run stress tests
        if(m_config.enableStressTesting)
            RunStressTests();
        
        // Check risk limits
        if(m_config.enforceRiskLimits)
            CheckRiskLimits();
        
        // Update statistics
        UpdateStatistics();
        
        m_statistics.totalCalculations++;
        m_statistics.successfulCalculations++;
        
        double calculationTime = TimeCurrent() - startTime;
        m_statistics.averageCalculationTime = (m_statistics.averageCalculationTime * (m_statistics.totalCalculations - 1) + calculationTime) / m_statistics.totalCalculations;
        
        if(calculationTime > m_statistics.maxCalculationTime)
            m_statistics.maxCalculationTime = calculationTime;
        
        lastUpdate = currentTime;
        
        m_logger.Debug(StringFormat("Portfolio risk analysis updated in %.2f seconds", calculationTime));
    }
    catch(...)
    {
        m_logger.Error("Exception in portfolio risk analysis");
        m_statistics.failedCalculations++;
    }
}

//+------------------------------------------------------------------+
//| Calculate Portfolio Risk                                       |
//+------------------------------------------------------------------+
void CPortfolioRiskManager::CalculatePortfolioRisk()
{
    if(!ValidateRiskInputs())
        return;
    
    // Calculate VaR metrics
    CalculateVaR();
    
    // Calculate Conditional VaR
    CalculateConditionalVaR();
    
    // Calculate volatility metrics
    CalculateVolatilityMetrics();
    
    // Calculate drawdown metrics
    CalculateDrawdownMetrics();
    
    // Calculate risk-adjusted metrics
    m_currentRisk.sharpeRatio = CalculateStandardDeviation(m_portfolioReturns, m_returnCount);
    if(m_currentRisk.portfolioVolatility > 0)
    {
        double meanReturn = 0.0;
        for(int i = 0; i < m_returnCount; i++)
            meanReturn += m_portfolioReturns[i];
        meanReturn /= m_returnCount;
        
        m_currentRisk.sharpeRatio = (meanReturn * 252 - 0.02) / (m_currentRisk.portfolioVolatility); // Assuming 2% risk-free rate
    }
    
    m_currentRisk.lastUpdate = TimeCurrent();
    m_currentRisk.isValid = true;
}

//+------------------------------------------------------------------+
//| Calculate VaR                                                  |
//+------------------------------------------------------------------+
void CPortfolioRiskManager::CalculateVaR()
{
    // Calculate VaR using primary method
    switch(m_config.primaryMethod)
    {
        case RISK_VAR_HISTORICAL:
            m_currentRisk.var95_1day = CalculateHistoricalVaR(0.95, 1);
            m_currentRisk.var99_1day = CalculateHistoricalVaR(0.99, 1);
            m_currentRisk.var95_10day = CalculateHistoricalVaR(0.95, 10);
            m_currentRisk.var99_10day = CalculateHistoricalVaR(0.99, 10);
            break;
            
        case RISK_VAR_PARAMETRIC:
            m_currentRisk.var95_1day = CalculateParametricVaR(0.95, 1);
            m_currentRisk.var99_1day = CalculateParametricVaR(0.99, 1);
            m_currentRisk.var95_10day = CalculateParametricVaR(0.95, 10);
            m_currentRisk.var99_10day = CalculateParametricVaR(0.99, 10);
            break;
            
        case RISK_VAR_MONTE_CARLO:
            m_currentRisk.var95_1day = CalculateMonteCarloVaR(0.95, 1, m_config.monteCarloSimulations);
            m_currentRisk.var99_1day = CalculateMonteCarloVaR(0.99, 1, m_config.monteCarloSimulations);
            m_currentRisk.var95_10day = CalculateMonteCarloVaR(0.95, 10, m_config.monteCarloSimulations);
            m_currentRisk.var99_10day = CalculateMonteCarloVaR(0.99, 10, m_config.monteCarloSimulations);
            break;
    }
}

//+------------------------------------------------------------------+
//| Calculate Historical VaR                                       |
//+------------------------------------------------------------------+
double CPortfolioRiskManager::CalculateHistoricalVaR(double confidenceLevel, int horizon)
{
    if(m_returnCount < 30) // Minimum data requirement
        return 0.0;
    
    // Create a copy of returns for sorting
    double sortedReturns[1000];
    for(int i = 0; i < m_returnCount; i++)
        sortedReturns[i] = m_portfolioReturns[i];
    
    // Sort returns in ascending order
    SortArray(sortedReturns, m_returnCount);
    
    // Calculate percentile index
    double percentile = 1.0 - confidenceLevel;
    int index = (int)(percentile * m_returnCount);
    index = MathMax(0, MathMin(index, m_returnCount - 1));
    
    // Get VaR value (negative of the percentile)
    double var = -sortedReturns[index];
    
    // Scale for horizon if greater than 1 day
    if(horizon > 1)
        var *= MathSqrt(horizon);
    
    return var;
}

//+------------------------------------------------------------------+
//| Calculate Parametric VaR                                      |
//+------------------------------------------------------------------+
double CPortfolioRiskManager::CalculateParametricVaR(double confidenceLevel, int horizon)
{
    if(m_returnCount < 30)
        return 0.0;
    
    // Calculate mean and standard deviation
    double meanReturn = 0.0;
    for(int i = 0; i < m_returnCount; i++)
        meanReturn += m_portfolioReturns[i];
    meanReturn /= m_returnCount;
    
    double volatility = CalculateStandardDeviation(m_portfolioReturns, m_returnCount);
    
    // Get z-score for confidence level
    double zScore = 0.0;
    if(confidenceLevel == 0.95)
        zScore = 1.645;
    else if(confidenceLevel == 0.99)
        zScore = 2.326;
    else
        zScore = 1.96; // Default to 97.5%
    
    // Calculate VaR
    double var = -(meanReturn - zScore * volatility);
    
    // Scale for horizon
    if(horizon > 1)
        var *= MathSqrt(horizon);
    
    return var;
}

//+------------------------------------------------------------------+
//| Calculate Standard Deviation                                  |
//+------------------------------------------------------------------+
double CPortfolioRiskManager::CalculateStandardDeviation(const double data[], int count)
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

//+------------------------------------------------------------------+
//| Sort Array                                                     |
//+------------------------------------------------------------------+
void CPortfolioRiskManager::SortArray(double array[], int count)
{
    // Simple bubble sort for small arrays
    for(int i = 0; i < count - 1; i++)
    {
        for(int j = 0; j < count - i - 1; j++)
        {
            if(array[j] > array[j + 1])
            {
                double temp = array[j];
                array[j] = array[j + 1];
                array[j + 1] = temp;
            }
        }
    }
}

//+------------------------------------------------------------------+
//| Check Risk Limits                                             |
//+------------------------------------------------------------------+
void CPortfolioRiskManager::CheckRiskLimits()
{
    bool limitBreached = false;
    
    // Check VaR limits
    if(IsVaRLimitBreached())
    {
        HandleRiskLimitBreach("VaR", m_currentRisk.var95_1day, m_riskLimits.maxVaR95_1day);
        limitBreached = true;
        m_statistics.varLimitBreaches++;
    }
    
    // Check drawdown limits
    if(IsDrawdownLimitBreached())
    {
        HandleRiskLimitBreach("Drawdown", m_currentRisk.currentDrawdown, m_riskLimits.maxDrawdown);
        limitBreached = true;
        m_statistics.drawdownLimitBreaches++;
    }
    
    // Check correlation limits
    if(IsCorrelationLimitBreached())
    {
        HandleRiskLimitBreach("Correlation", m_currentRisk.maxCorrelation, m_riskLimits.maxCorrelation);
        limitBreached = true;
        m_statistics.correlationLimitBreaches++;
    }
    
    // Check concentration limits
    if(IsConcentrationLimitBreached())
    {
        HandleRiskLimitBreach("Concentration", 0.0, m_riskLimits.maxPositionWeight);
        limitBreached = true;
        m_statistics.concentrationLimitBreaches++;
    }
    
    m_riskLimitBreached = limitBreached;
}

//+------------------------------------------------------------------+
//| Check if VaR Limit is Breached                                |
//+------------------------------------------------------------------+
bool CPortfolioRiskManager::IsVaRLimitBreached()
{
    return (m_currentRisk.var95_1day > m_riskLimits.maxVaR95_1day ||
            m_currentRisk.var99_1day > m_riskLimits.maxVaR99_1day ||
            m_currentRisk.var95_10day > m_riskLimits.maxVaR95_10day);
}

//+------------------------------------------------------------------+
//| Handle Risk Limit Breach                                      |
//+------------------------------------------------------------------+
void CPortfolioRiskManager::HandleRiskLimitBreach(const string &limitType, double currentValue, double limitValue)
{
    string alertMessage = StringFormat("RISK LIMIT BREACH: %s - Current: %.4f, Limit: %.4f", 
                                      limitType, currentValue, limitValue);
    
    LogRiskAlert("LIMIT_BREACH", alertMessage);
    
    if(m_config.autoReducePositions)
    {
        ReduceHighRiskPositions();
        m_logger.Warning("Auto-reducing positions due to risk limit breach");
    }
}

//+------------------------------------------------------------------+
//| Log Risk Alert                                                |
//+------------------------------------------------------------------+
void CPortfolioRiskManager::LogRiskAlert(const string &alertType, const string &message)
{
    if(m_logger != NULL)
    {
        m_logger.Warning(StringFormat("[%s] %s", alertType, message));
    }
}

//+------------------------------------------------------------------+
//| Update Statistics                                             |
//+------------------------------------------------------------------+
void CPortfolioRiskManager::UpdateStatistics()
{
    m_statistics.lastUpdate = TimeCurrent();
    
    // Calculate risk-adjusted return
    if(m_currentRisk.portfolioVolatility > 0)
    {
        double totalReturn = AccountInfoDouble(ACCOUNT_EQUITY) / AccountInfoDouble(ACCOUNT_BALANCE) - 1.0;
        m_statistics.riskAdjustedReturn = totalReturn / m_currentRisk.portfolioVolatility;
    }
}

//+------------------------------------------------------------------+
//| Set Configuration                                             |
//+------------------------------------------------------------------+
void CPortfolioRiskManager::SetConfiguration(const SPortfolioRiskConfig &config)
{
    m_config = config;
    if(m_logger != NULL)
        m_logger.Info("Portfolio risk management configuration updated");
}

//+------------------------------------------------------------------+
//| Set Risk Limits                                               |
//+------------------------------------------------------------------+
void CPortfolioRiskManager::SetRiskLimits(const SRiskLimits &limits)
{
    m_riskLimits = limits;
    if(m_logger != NULL)
        m_logger.Info("Risk limits updated");
}

#endif // PORTFOLIO_RISK_MANAGER_MQH
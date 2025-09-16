//+------------------------------------------------------------------+
//|                               StressTestingEngine.mqh          |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Comprehensive stress testing with scenario analysis and Monte Carlo |
//+------------------------------------------------------------------+

#ifndef STRESS_TESTING_ENGINE_MQH
#define STRESS_TESTING_ENGINE_MQH

#include "..\Data\StressTestingData.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Stress Testing Engine Class                                    |
//+------------------------------------------------------------------+
class CStressTestingEngine
{
private:
    CLogger*              m_logger;
    SStressTestingConfig  m_config;
    SStressTestingStatistics m_statistics;
    
    // Stress test scenarios
    SStressTestScenario   m_scenarios[];
    int                   m_scenarioCount;
    
    // Historical crisis scenarios
    SHistoricalCrisisScenario m_crisisScenarios[];
    int                   m_crisisCount;
    
    // Test results
    SStressTestResult     m_testResults[];
    int                   m_resultCount;
    
    // Portfolio data for testing
    double                m_portfolioWeights[20];
    double                m_assetReturns[20][252];
    double                m_correlationMatrix[20][20];
    string                m_assetNames[20];
    int                   m_assetCount;
    
    // Monte Carlo simulation data
    double                m_simulationResults[10000];
    int                   m_simulationCount;
    
public:
                         CStressTestingEngine(CLogger* logger);
                        ~CStressTestingEngine();
    
    bool                  Initialize();
    void                  UpdateStressTesting();
    
    // Main stress testing methods
    void                  RunAllStressTests();
    SStressTestResult     RunStressTest(const string &scenarioId);
    SStressTestResult     RunHistoricalScenario(const string &crisisName);
    SStressTestResult     RunHypotheticalScenario(const SStressTestScenario &scenario);
    SStressTestResult     RunMonteCarloStressTest();
    SStressTestResult     RunSensitivityAnalysis();
    
    // Scenario management
    void                  CreateStressScenarios();
    void                  AddStressScenario(const SStressTestScenario &scenario);
    void                  RemoveStressScenario(const string &scenarioId);
    SStressTestScenario*  GetStressScenario(const string &scenarioId);
    void                  UpdateScenarioProbabilities();
    
    // Historical crisis scenarios
    void                  LoadHistoricalCrises();
    void                  AddHistoricalCrisis(const SHistoricalCrisisScenario &crisis);
    SHistoricalCrisisScenario* GetHistoricalCrisis(const string &crisisName);
    
    // Monte Carlo simulation
    void                  RunMonteCarloSimulation(int numSimulations, double results[]);
    void                  GenerateRandomScenarios(double scenarios[][20], int numScenarios);
    void                  ApplyCorrelationStructure(double scenarios[][20], int numScenarios);
    void                  CalculateMonteCarloStatistics(const double results[], int count, 
                                                       double &mean, double &stdDev, double &var95, double &var99);
    
    // Sensitivity analysis
    void                  PerformSensitivityAnalysis();
    double                CalculateParameterSensitivity(const string &parameter, double shockSize);
    void                  AnalyzeFirstOrderEffects();
    void                  AnalyzeSecondOrderEffects();
    void                  AnalyzeCrossParameterEffects();
    
    // Scenario application
    SStressTestResult     ApplyScenarioToPortfolio(const SStressTestScenario &scenario);
    void                  ApplyMarketShocks(const SStressTestScenario &scenario, double shockedReturns[]);
    void                  ApplyCorrelationShocks(const SStressTestScenario &scenario, double newCorrelations[][20]);
    void                  ApplyVolatilityShocks(const SStressTestScenario &scenario, double shockedVolatilities[]);
    void                  ApplyLiquidityShocks(const SStressTestScenario &scenario, double &liquidityImpact);
    
    // Portfolio impact calculation
    double                CalculatePortfolioLoss(const double shockedReturns[], const double weights[]);
    double                CalculateStressedVaR(const double shockedReturns[], double confidenceLevel);
    double                CalculateStressedVolatility(const double shockedReturns[], const double newCorrelations[][20]);
    double                CalculateRecoveryTime(const SStressTestScenario &scenario, double portfolioLoss);
    
    // Risk limit monitoring
    void                  CheckStressTestLimits(const SStressTestResult &result);
    bool                  IsLimitBreached(const SStressTestResult &result);
    void                  HandleLimitBreach(const SStressTestResult &result);
    void                  TriggerEmergencyActions(const SStressTestResult &result);
    
    // Extreme value analysis
    void                  PerformExtremeValueAnalysis();
    double                CalculateExtremeVaR(double confidenceLevel);
    double                EstimateTailIndex();
    void                  FitGeneralizedParetoDistribution(double threshold, double &shape, double &scale);
    
    // Correlation breakdown analysis
    void                  AnalyzeCorrelationBreakdown();
    SStressTestResult     SimulateCorrelationCrisis();
    double                CalculateCorrelationStress(double stressFactor);
    
    // Liquidity stress testing
    SStressTestResult     RunLiquidityStressTest();
    double                CalculateLiquidationTime(double portfolioSize, double marketImpact);
    double                CalculateExecutionCost(double portfolioSize, double bidAskSpread, double marketImpact);
    
    // Backtesting and validation
    void                  BacktestStressScenarios();
    double                ValidateScenarioAccuracy(const string &scenarioId);
    void                  CalibrateScenarioProbabilities();
    
    // Portfolio data management
    void                  UpdatePortfolioData();
    void                  LoadHistoricalReturns();
    void                  CalculateCorrelationMatrix();
    void                  EstimateVolatilities();
    
    // Getters
    SStressTestingStatistics GetStatistics() const { return m_statistics; }
    int                   GetScenarioCount() const { return m_scenarioCount; }
    int                   GetResultCount() const { return m_resultCount; }
    SStressTestResult*    GetTestResult(int index);
    
    // Configuration
    void                  SetConfiguration(const SStressTestingConfig &config);
    SStressTestingConfig  GetConfiguration() const { return m_config; }
    
    // Reporting
    string                GetStressTestReport();
    string                GetMonteCarloReport();
    string                GetSensitivityReport();
    string                GetScenarioReport(const string &scenarioId);
    bool                  ExportResultsToCSV(const string &filename);
    
private:
    void                  InitializeConfiguration();
    void                  InitializeHistoricalCrises();
    void                  UpdateStatistics();
    
    // Mathematical utilities
    double                GenerateNormalRandom();
    double                GenerateStudentTRandom(double degreesOfFreedom);
    void                  GenerateMultivariateNormal(double random[], const double correlations[][20], int count);
    double                CalculatePercentile(const double data[], int count, double percentile);
    void                  SortArray(double array[], int count);
    
    // Scenario creation helpers
    void                  CreateHistoricalScenarios();
    void                  CreateHypotheticalScenarios();
    void                  CreateTailRiskScenarios();
    void                  CreateRegimeChangeScenarios();
    
    // Calculation helpers
    double                CalculatePortfolioReturn(const double returns[], const double weights[]);
    double                CalculatePortfolioVolatility(const double weights[], const double correlations[][20], 
                                                      const double volatilities[]);
    void                  DecomposePortfolioRisk(const double weights[], double riskContributions[]);
    
    // Validation helpers
    bool                  ValidateScenario(const SStressTestScenario &scenario);
    bool                  ValidatePortfolioData();
    void                  LogStressTestResult(const SStressTestResult &result);
    
    // Utility methods
    string                GenerateScenarioId();
    int                   FindScenarioIndex(const string &scenarioId);
    int                   FindCrisisIndex(const string &crisisName);
    void                  AddTestResult(const SStressTestResult &result);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CStressTestingEngine::CStressTestingEngine(CLogger* logger)
{
    m_logger = logger;
    m_scenarioCount = 0;
    m_crisisCount = 0;
    m_resultCount = 0;
    m_assetCount = 0;
    m_simulationCount = 0;
    
    // Initialize arrays
    ArrayResize(m_scenarios, 0);
    ArrayResize(m_crisisScenarios, 0);
    ArrayResize(m_testResults, 0);
    
    // Initialize structures
    ZeroMemory(m_statistics);
    
    InitializeConfiguration();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CStressTestingEngine::~CStressTestingEngine()
{
    ArrayFree(m_scenarios);
    ArrayFree(m_crisisScenarios);
    ArrayFree(m_testResults);
}

//+------------------------------------------------------------------+
//| Initialize Engine                                              |
//+------------------------------------------------------------------+
bool CStressTestingEngine::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Stress Testing Engine - Invalid logger");
        return false;
    }
    
    m_logger.Info("Initializing Stress Testing Engine...");
    
    // Load historical crisis scenarios
    LoadHistoricalCrises();
    
    // Create stress test scenarios
    CreateStressScenarios();
    
    // Update portfolio data
    UpdatePortfolioData();
    
    // Validate portfolio data
    if(!ValidatePortfolioData())
    {
        m_logger.Warning("Portfolio data validation failed - some tests may be limited");
    }
    
    // Run initial stress tests if enabled
    if(m_config.enableStressTesting)
    {
        RunAllStressTests();
    }
    
    // Reset statistics
    ZeroMemory(m_statistics);
    m_statistics.firstTest = TimeCurrent();
    
    m_logger.Info(StringFormat("Stress Testing Engine initialized - Scenarios: %d, Historical crises: %d",
                              m_scenarioCount, m_crisisCount));
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CStressTestingEngine::InitializeConfiguration()
{
    m_config.enableStressTesting = true;
    
    // Test frequency
    m_config.testFrequencyHours = 24;           // Daily stress tests
    m_config.testOnMarketClose = true;
    m_config.testOnVolatilitySpike = true;
    m_config.testOnNewsEvents = false;          // Disabled by default
    
    // Scenario management
    m_config.enableHistoricalScenarios = true;
    m_config.enableHypotheticalScenarios = true;
    m_config.enableMonteCarloTests = true;
    m_config.enableSensitivityAnalysis = true;
    
    // Monte Carlo settings
    m_config.monteCarloConfig.numSimulations = 10000;
    m_config.monteCarloConfig.timeHorizon = 10;  // 10 days
    m_config.monteCarloConfig.numSteps = 10;
    m_config.monteCarloConfig.timeStep = 1.0;    // 1 day
    m_config.monteCarloConfig.randomSeed = 12345;
    m_config.monteCarloConfig.useAntithetic = true;
    m_config.monteCarloConfig.useNormalDistribution = true;
    m_config.monteCarloConfig.useConstantCorrelation = false;
    m_config.monteCarloConfig.useDynamicCorrelation = true;
    m_config.monteCarloConfig.useConstantVolatility = false;
    m_config.monteCarloConfig.useGARCHVolatility = true;
    m_config.monteCarloConfig.enableJumps = true;
    m_config.monteCarloConfig.jumpIntensity = 0.1;  // 10% chance per day
    m_config.monteCarloConfig.jumpMean = -0.05;     // -5% average jump
    m_config.monteCarloConfig.jumpVolatility = 0.1; // 10% jump volatility
    
    // Sensitivity analysis settings
    m_config.sensitivityConfig.parameterCount = 5;
    m_config.sensitivityConfig.parameters[0] = "Volatility";
    m_config.sensitivityConfig.parameters[1] = "Correlation";
    m_config.sensitivityConfig.parameters[2] = "Interest_Rate";
    m_config.sensitivityConfig.parameters[3] = "Liquidity";
    m_config.sensitivityConfig.parameters[4] = "Market_Impact";
    m_config.sensitivityConfig.shockSizes[0] = 0.5;  // 50% volatility shock
    m_config.sensitivityConfig.shockSizes[1] = 0.3;  // 30% correlation shock
    m_config.sensitivityConfig.shockSizes[2] = 0.02; // 2% interest rate shock
    m_config.sensitivityConfig.shockSizes[3] = 0.5;  // 50% liquidity shock
    m_config.sensitivityConfig.shockSizes[4] = 0.3;  // 30% market impact shock
    m_config.sensitivityConfig.useRelativeShocks = true;
    m_config.sensitivityConfig.useBidirectionalShocks = true;
    m_config.sensitivityConfig.analyzeFirstOrder = true;
    m_config.sensitivityConfig.analyzeSecondOrder = true;
    m_config.sensitivityConfig.analyzeCrossEffects = true;
    
    // Risk limits
    m_config.maxAcceptableLoss = 0.10;           // 10% maximum acceptable loss
    m_config.maxVaRIncrease = 2.0;               // 200% VaR increase limit
    m_config.maxVolatilityIncrease = 3.0;        // 300% volatility increase limit
    
    // Reporting settings
    m_config.generateDetailedReports = true;
    m_config.alertOnLimitBreach = true;
    m_config.autoHedgeOnStress = false;          // Manual intervention required
    
    // Performance settings
    m_config.enableParallelProcessing = false;  // Disabled for simplicity
    m_config.maxCalculationTime = 60;           // 60 seconds max
    m_config.useApproximations = false;
    
    // Historical data settings
    m_config.historicalDataPeriod = 252;        // 1 year
    m_config.useRollingWindow = true;
    m_config.rollingWindowSize = 60;            // 60 days
}

//+------------------------------------------------------------------+
//| Load Historical Crises                                        |
//+------------------------------------------------------------------+
void CStressTestingEngine::LoadHistoricalCrises()
{
    // 2008 Financial Crisis
    SHistoricalCrisisScenario crisis2008;
    ZeroMemory(crisis2008);
    crisis2008.crisisName = "Financial_Crisis_2008";
    crisis2008.description = "Global Financial Crisis of 2008";
    crisis2008.startDate = StringToTime("2008.09.15");
    crisis2008.endDate = StringToTime("2009.03.09");
    crisis2008.duration = 176;
    crisis2008.equityDrop = -0.57;              // 57% drop
    crisis2008.bondImpact = 0.20;               // 20% gain in treasuries
    crisis2008.currencyVolatility = 2.5;        // 250% increase
    crisis2008.commodityImpact = -0.35;         // 35% drop
    crisis2008.volatilityIncrease = 4.0;        // 400% increase
    crisis2008.correlationIncrease = 0.3;       // 30% increase
    crisis2008.liquidityDrop = -0.8;            // 80% liquidity drop
    crisis2008.spreadIncrease = 5.0;            // 500% spread increase
    crisis2008.recoveryTime = 1825;             // 5 years
    crisis2008.severityScore = 10.0;            // Maximum severity
    crisis2008.systemicRisk = 0.95;             // 95% systemic risk
    crisis2008.isActive = true;
    AddHistoricalCrisis(crisis2008);
    
    // COVID-19 Crisis
    SHistoricalCrisisScenario crisisCovid;
    ZeroMemory(crisisCovid);
    crisisCovid.crisisName = "COVID_19_Crisis_2020";
    crisisCovid.description = "COVID-19 Pandemic Market Crisis";
    crisisCovid.startDate = StringToTime("2020.02.20");
    crisisCovid.endDate = StringToTime("2020.03.23");
    crisisCovid.duration = 32;
    crisisCovid.equityDrop = -0.34;             // 34% drop
    crisisCovid.bondImpact = 0.15;              // 15% gain in treasuries
    crisisCovid.currencyVolatility = 2.0;       // 200% increase
    crisisCovid.commodityImpact = -0.65;        // 65% oil drop
    crisisCovid.volatilityIncrease = 6.0;       // 600% increase
    crisisCovid.correlationIncrease = 0.4;      // 40% increase
    crisisCovid.liquidityDrop = -0.6;           // 60% liquidity drop
    crisisCovid.spreadIncrease = 3.0;           // 300% spread increase
    crisisCovid.recoveryTime = 150;             // 5 months
    crisisCovid.severityScore = 8.5;            // High severity
    crisisCovid.systemicRisk = 0.8;             // 80% systemic risk
    crisisCovid.isActive = true;
    AddHistoricalCrisis(crisisCovid);
    
    // Dot-com Bubble
    SHistoricalCrisisScenario crisisDotCom;
    ZeroMemory(crisisDotCom);
    crisisDotCom.crisisName = "Dot_Com_Bubble_2000";
    crisisDotCom.description = "Dot-com Bubble Burst";
    crisisDotCom.startDate = StringToTime("2000.03.10");
    crisisDotCom.endDate = StringToTime("2002.10.09");
    crisisDotCom.duration = 943;
    crisisDotCom.equityDrop = -0.78;            // 78% NASDAQ drop
    crisisDotCom.bondImpact = 0.25;             // 25% gain in bonds
    crisisDotCom.currencyVolatility = 1.5;      // 150% increase
    crisisDotCom.commodityImpact = -0.15;       // 15% drop
    crisisDotCom.volatilityIncrease = 2.5;      // 250% increase
    crisisDotCom.correlationIncrease = 0.2;     // 20% increase
    crisisDotCom.liquidityDrop = -0.4;          // 40% liquidity drop
    crisisDotCom.spreadIncrease = 2.0;          // 200% spread increase
    crisisDotCom.recoveryTime = 2555;           // 7 years
    crisisDotCom.severityScore = 7.5;           // High severity
    crisisDotCom.systemicRisk = 0.6;            // 60% systemic risk
    crisisDotCom.isActive = true;
    AddHistoricalCrisis(crisisDotCom);
    
    m_logger.Info(StringFormat("Loaded %d historical crisis scenarios", m_crisisCount));
}

//+------------------------------------------------------------------+
//| Update Stress Testing                                         |
//+------------------------------------------------------------------+
void CStressTestingEngine::UpdateStressTesting()
{
    if(!m_config.enableStressTesting)
        return;
    
    static datetime lastTest = 0;
    datetime currentTime = TimeCurrent();
    
    // Check test frequency
    if(currentTime - lastTest < m_config.testFrequencyHours * 3600)
        return;
    
    datetime startTime = TimeCurrent();
    
    try
    {
        // Update portfolio data
        UpdatePortfolioData();
        
        // Run stress tests
        RunAllStressTests();
        
        // Update statistics
        UpdateStatistics();
        
        double testTime = TimeCurrent() - startTime;
        m_statistics.totalTestTime += testTime;
        m_statistics.averageTestTime = m_statistics.totalTestTime / m_statistics.totalTests;
        
        if(testTime > m_statistics.maxTestTime)
            m_statistics.maxTestTime = testTime;
        
        lastTest = currentTime;
        
        m_logger.Debug(StringFormat("Stress testing completed in %.2f seconds - Tests run: %d", 
                                   testTime, m_scenarioCount));
    }
    catch(...)
    {
        m_logger.Error("Exception in stress testing update");
        m_statistics.failedTests++;
    }
}

//+------------------------------------------------------------------+
//| Run All Stress Tests                                          |
//+------------------------------------------------------------------+
void CStressTestingEngine::RunAllStressTests()
{
    // Run historical scenarios
    if(m_config.enableHistoricalScenarios)
    {
        for(int i = 0; i < m_crisisCount; i++)
        {
            if(m_crisisScenarios[i].isActive)
            {
                SStressTestResult result = RunHistoricalScenario(m_crisisScenarios[i].crisisName);
                if(result.isValid)
                {
                    AddTestResult(result);
                    CheckStressTestLimits(result);
                }
            }
        }
    }
    
    // Run hypothetical scenarios
    if(m_config.enableHypotheticalScenarios)
    {
        for(int i = 0; i < m_scenarioCount; i++)
        {
            if(m_scenarios[i].isActive && m_scenarios[i].scenarioType == STRESS_HYPOTHETICAL)
            {
                SStressTestResult result = RunHypotheticalScenario(m_scenarios[i]);
                if(result.isValid)
                {
                    AddTestResult(result);
                    CheckStressTestLimits(result);
                }
            }
        }
    }
    
    // Run Monte Carlo stress test
    if(m_config.enableMonteCarloTests)
    {
        SStressTestResult result = RunMonteCarloStressTest();
        if(result.isValid)
        {
            AddTestResult(result);
            CheckStressTestLimits(result);
        }
    }
    
    // Run sensitivity analysis
    if(m_config.enableSensitivityAnalysis)
    {
        SStressTestResult result = RunSensitivityAnalysis();
        if(result.isValid)
        {
            AddTestResult(result);
        }
    }
    
    m_statistics.totalTests++;
    m_statistics.successfulTests++;
}

//+------------------------------------------------------------------+
//| Run Historical Scenario                                       |
//+------------------------------------------------------------------+
SStressTestResult CStressTestingEngine::RunHistoricalScenario(const string &crisisName)
{
    SStressTestResult result;
    ZeroMemory(result);
    
    // Find historical crisis
    SHistoricalCrisisScenario* crisis = GetHistoricalCrisis(crisisName);
    if(crisis == NULL)
    {
        result.isValid = false;
        return result;
    }
    
    // Convert historical crisis to stress scenario
    SStressTestScenario scenario;
    ZeroMemory(scenario);
    scenario.scenarioName = crisis.crisisName;
    scenario.description = crisis.description;
    scenario.scenarioType = STRESS_HISTORICAL;
    scenario.equityShock = crisis.equityDrop;
    scenario.bondShock = crisis.bondImpact;
    scenario.currencyShock = crisis.currencyVolatility - 1.0;
    scenario.commodityShock = crisis.commodityImpact;
    scenario.volatilityShock = crisis.volatilityIncrease - 1.0;
    scenario.correlationShock = crisis.correlationIncrease;
    scenario.liquidityShock = crisis.liquidityDrop;
    scenario.shockDuration = crisis.duration;
    scenario.probability = 0.01; // 1% annual probability
    scenario.severity = crisis.severityScore;
    scenario.isHistorical = true;
    scenario.historicalDate = crisis.startDate;
    scenario.historicalEvent = crisis.crisisName;
    scenario.isValid = true;
    
    // Apply scenario to portfolio
    result = ApplyScenarioToPortfolio(scenario);
    result.scenarioName = crisisName;
    result.testDate = TimeCurrent();
    
    // Calculate recovery metrics
    result.recoveryTime = crisis.recoveryTime;
    result.recoveryProbability = 0.95; // 95% recovery probability
    
    m_statistics.historicalTests++;
    
    LogStressTestResult(result);
    
    return result;
}

//+------------------------------------------------------------------+
//| Run Monte Carlo Stress Test                                   |
//+------------------------------------------------------------------+
SStressTestResult CStressTestingEngine::RunMonteCarloStressTest()
{
    SStressTestResult result;
    ZeroMemory(result);
    
    result.scenarioName = "Monte_Carlo_Stress_Test";
    result.testDate = TimeCurrent();
    
    // Run Monte Carlo simulation
    RunMonteCarloSimulation(m_config.monteCarloConfig.numSimulations, m_simulationResults);
    
    // Calculate statistics
    double mean, stdDev, var95, var99;
    CalculateMonteCarloStatistics(m_simulationResults, m_config.monteCarloConfig.numSimulations, 
                                 mean, stdDev, var95, var99);
    
    // Set result values
    result.portfolioLoss = -var95;               // 95% VaR as portfolio loss
    result.portfolioLossPercent = result.portfolioLoss * 100.0;
    result.maxPortfolioLoss = -var99;            // 99% VaR as max loss
    result.portfolioVaR = var95;
    result.portfolioCVaR = var99;
    
    // Calculate confidence intervals
    result.lossConfidenceInterval[0] = mean - 2 * stdDev;
    result.lossConfidenceInterval[1] = mean + 2 * stdDev;
    result.confidenceLevel = 0.95;
    
    // Set scenario outcomes
    result.worstCaseScenario = m_simulationResults[0];  // Assuming sorted
    result.bestCaseScenario = m_simulationResults[m_config.monteCarloConfig.numSimulations - 1];
    result.expectedScenario = mean;
    
    result.isValid = true;
    
    m_statistics.monteCarloTests++;
    
    return result;
}

//+------------------------------------------------------------------+
//| Helper Methods                                                 |
//+------------------------------------------------------------------+

void CStressTestingEngine::AddHistoricalCrisis(const SHistoricalCrisisScenario &crisis)
{
    int newSize = ArraySize(m_crisisScenarios) + 1;
    ArrayResize(m_crisisScenarios, newSize);
    m_crisisScenarios[newSize - 1] = crisis;
    m_crisisCount++;
}

SHistoricalCrisisScenario* CStressTestingEngine::GetHistoricalCrisis(const string &crisisName)
{
    for(int i = 0; i < m_crisisCount; i++)
    {
        if(m_crisisScenarios[i].crisisName == crisisName)
            return &m_crisisScenarios[i];
    }
    return NULL;
}

void CStressTestingEngine::AddTestResult(const SStressTestResult &result)
{
    int newSize = ArraySize(m_testResults) + 1;
    ArrayResize(m_testResults, newSize);
    m_testResults[newSize - 1] = result;
    m_resultCount++;
}

void CStressTestingEngine::RunMonteCarloSimulation(int numSimulations, double results[])
{
    // Simplified Monte Carlo simulation
    for(int i = 0; i < numSimulations; i++)
    {
        // Generate random portfolio return
        double randomReturn = GenerateNormalRandom() * 0.02; // 2% daily volatility
        
        // Add jump component if enabled
        if(m_config.monteCarloConfig.enableJumps)
        {
            double jumpProb = m_config.monteCarloConfig.jumpIntensity / 252.0; // Daily probability
            if(MathRand() / 32767.0 < jumpProb)
            {
                double jumpSize = m_config.monteCarloConfig.jumpMean + 
                                 GenerateNormalRandom() * m_config.monteCarloConfig.jumpVolatility;
                randomReturn += jumpSize;
            }
        }
        
        results[i] = randomReturn;
    }
    
    // Sort results for percentile calculation
    SortArray(results, numSimulations);
}

void CStressTestingEngine::CalculateMonteCarloStatistics(const double results[], int count, 
                                                        double &mean, double &stdDev, double &var95, double &var99)
{
    // Calculate mean
    mean = 0.0;
    for(int i = 0; i < count; i++)
    {
        mean += results[i];
    }
    mean /= count;
    
    // Calculate standard deviation
    double variance = 0.0;
    for(int i = 0; i < count; i++)
    {
        double diff = results[i] - mean;
        variance += diff * diff;
    }
    variance /= (count - 1);
    stdDev = MathSqrt(variance);
    
    // Calculate VaR (assuming results are sorted)
    var95 = CalculatePercentile(results, count, 0.05);  // 5th percentile
    var99 = CalculatePercentile(results, count, 0.01);  // 1st percentile
}

double CStressTestingEngine::GenerateNormalRandom()
{
    // Box-Muller transformation for normal random numbers
    static bool hasSpare = false;
    static double spare;
    
    if(hasSpare)
    {
        hasSpare = false;
        return spare;
    }
    
    hasSpare = true;
    double u = MathRand() / 32767.0;
    double v = MathRand() / 32767.0;
    double mag = MathSqrt(-2.0 * MathLog(u));
    spare = mag * MathCos(2.0 * M_PI * v);
    return mag * MathSin(2.0 * M_PI * v);
}

double CStressTestingEngine::CalculatePercentile(const double data[], int count, double percentile)
{
    if(count == 0)
        return 0.0;
    
    double index = percentile * (count - 1);
    int lowerIndex = (int)MathFloor(index);
    int upperIndex = (int)MathCeil(index);
    
    if(lowerIndex == upperIndex)
        return data[lowerIndex];
    
    double weight = index - lowerIndex;
    return data[lowerIndex] * (1.0 - weight) + data[upperIndex] * weight;
}

void CStressTestingEngine::SortArray(double array[], int count)
{
    // Simple bubble sort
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

void CStressTestingEngine::CheckStressTestLimits(const SStressTestResult &result)
{
    bool limitBreached = false;
    
    // Check maximum acceptable loss
    if(MathAbs(result.portfolioLoss) > m_config.maxAcceptableLoss)
    {
        limitBreached = true;
        m_statistics.limitBreaches++;
        
        if(MathAbs(result.portfolioLoss) > m_config.maxAcceptableLoss * 1.5)
            m_statistics.severeBreaches++;
    }
    
    if(limitBreached)
    {
        HandleLimitBreach(result);
        m_statistics.lastBreach = TimeCurrent();
    }
}

void CStressTestingEngine::HandleLimitBreach(const SStressTestResult &result)
{
    string alertMessage = StringFormat("STRESS TEST LIMIT BREACH: %s - Loss: %.2f%% (Limit: %.2f%%)",
                                      result.scenarioName,
                                      result.portfolioLossPercent,
                                      m_config.maxAcceptableLoss * 100.0);
    
    if(m_logger != NULL)
        m_logger.Warning(alertMessage);
    
    if(m_config.autoHedgeOnStress)
    {
        TriggerEmergencyActions(result);
    }
}

void CStressTestingEngine::LogStressTestResult(const SStressTestResult &result)
{
    if(m_logger != NULL && result.isValid)
    {
        m_logger.Info(StringFormat("Stress test completed: %s | Loss: %.2f%% | VaR: %.4f | Recovery: %.0f days",
                                  result.scenarioName,
                                  result.portfolioLossPercent,
                                  result.portfolioVaR,
                                  result.recoveryTime));
    }
}

void CStressTestingEngine::UpdateStatistics()
{
    m_statistics.lastUpdate = TimeCurrent();
    
    // Calculate average loss across all results
    if(m_resultCount > 0)
    {
        double totalLoss = 0.0;
        double maxLoss = 0.0;
        double totalRecoveryTime = 0.0;
        
        for(int i = 0; i < m_resultCount; i++)
        {
            double loss = MathAbs(m_testResults[i].portfolioLoss);
            totalLoss += loss;
            
            if(loss > maxLoss)
                maxLoss = loss;
            
            totalRecoveryTime += m_testResults[i].recoveryTime;
        }
        
        m_statistics.averageLoss = totalLoss / m_resultCount;
        m_statistics.maxLoss = maxLoss;
        m_statistics.worstCaseScenario = maxLoss;
        m_statistics.averageRecoveryTime = totalRecoveryTime / m_resultCount;
    }
}

void CStressTestingEngine::SetConfiguration(const SStressTestingConfig &config)
{
    m_config = config;
    if(m_logger != NULL)
        m_logger.Info("Stress testing configuration updated");
}

#endif // STRESS_TESTING_ENGINE_MQH
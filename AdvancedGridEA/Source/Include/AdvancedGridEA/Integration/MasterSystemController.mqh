//+------------------------------------------------------------------+
//|                           MasterSystemController.mqh           |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Master system controller for coordinating all Phase 3 components |
//+------------------------------------------------------------------+

#ifndef MASTER_SYSTEM_CONTROLLER_MQH
#define MASTER_SYSTEM_CONTROLLER_MQH

#include "..\Data\SystemIntegrationData.mqh"
#include "..\Utils\Logger.mqh"

// Include all Phase 3 components
#include "..\Ghost\GhostTradingEngine.mqh"
#include "..\Analytics\MultiTimeframeAnalysis.mqh"
#include "..\Analytics\PatternRecognitionEngine.mqh"
#include "..\Analytics\MarketRegimeDetector.mqh"
#include "..\Analytics\DynamicParameterOptimizer.mqh"
#include "..\Analytics\CorrelationBasedFilter.mqh"
#include "..\Analytics\RealTimePerformanceDashboard.mqh"
#include "..\Analytics\AdvancedMetricsEngine.mqh"
#include "..\Analytics\TradeAnalysisEngine.mqh"
#include "..\Analytics\PerformanceVisualizationEngine.mqh"
#include "..\Analytics\BenchmarkComparisonEngine.mqh"
#include "..\Risk\AdvancedPositionSizing.mqh"
#include "..\Risk\PortfolioRiskManager.mqh"
#include "..\Risk\DynamicHedgingEngine.mqh"
#include "..\Risk\RiskAdjustedOptimizer.mqh"
#include "..\Risk\StressTestingEngine.mqh"

//+------------------------------------------------------------------+
//| Master System Controller Class                                 |
//+------------------------------------------------------------------+
class CMasterSystemController
{
private:
    CLogger*              m_logger;
    SMasterSystemConfig   m_config;
    SSystemIntegrationStatistics m_statistics;
    SSystemPerformanceMetrics m_performanceMetrics;
    
    // Component registry
    SSystemComponentInfo  m_components[20];
    int                   m_componentCount;
    
    // Message queue
    SSystemMessage        m_messageQueue[1000];
    int                   m_messageCount;
    int                   m_messageHead;
    int                   m_messageTail;
    
    // Orchestration rules
    SOrchestrationRule    m_orchestrationRules[50];
    int                   m_ruleCount;
    
    // Phase 3 component instances
    CGhostTradingEngine*  m_ghostTrading;
    CMultiTimeframeAnalysis* m_multiTimeframe;
    CPatternRecognitionEngine* m_patternRecognition;
    CMarketRegimeDetector* m_marketRegime;
    CDynamicParameterOptimizer* m_parameterOptimizer;
    CCorrelationBasedFilter* m_correlationFilter;
    CRealTimePerformanceDashboard* m_dashboard;
    CAdvancedMetricsEngine* m_metricsEngine;
    CTradeAnalysisEngine* m_tradeAnalysis;
    CPerformanceVisualizationEngine* m_visualization;
    CBenchmarkComparisonEngine* m_benchmarkComparison;
    CAdvancedPositionSizing* m_positionSizing;
    CPortfolioRiskManager* m_portfolioRisk;
    CDynamicHedgingEngine* m_dynamicHedging;
    CRiskAdjustedOptimizer* m_riskOptimizer;
    CStressTestingEngine* m_stressTesting;
    
    // System state
    bool                  m_isInitialized;
    bool                  m_isRunning;
    bool                  m_isShuttingDown;
    datetime              m_systemStartTime;
    
public:
                         CMasterSystemController(CLogger* logger);
                        ~CMasterSystemController();
    
    bool                  Initialize();
    void                  Start();
    void                  Stop();
    void                  Update();
    void                  Shutdown();
    
    // Component management
    bool                  InitializeAllComponents();
    bool                  StartAllComponents();
    void                  StopAllComponents();
    bool                  RestartComponent(ENUM_SYSTEM_COMPONENT component);
    void                  UpdateComponentStatus();
    
    // Individual component initialization
    bool                  InitializeGhostTrading();
    bool                  InitializeMultiTimeframe();
    bool                  InitializePatternRecognition();
    bool                  InitializeMarketRegime();
    bool                  InitializeParameterOptimizer();
    bool                  InitializeCorrelationFilter();
    bool                  InitializeDashboard();
    bool                  InitializeMetricsEngine();
    bool                  InitializeTradeAnalysis();
    bool                  InitializeVisualization();
    bool                  InitializeBenchmarkComparison();
    bool                  InitializePositionSizing();
    bool                  InitializePortfolioRisk();
    bool                  InitializeDynamicHedging();
    bool                  InitializeRiskOptimizer();
    bool                  InitializeStressTesting();
    
    // Component coordination
    void                  CoordinateComponents();
    void                  SynchronizeComponentData();
    void                  ValidateComponentDependencies();
    void                  HandleComponentFailure(ENUM_SYSTEM_COMPONENT component);
    
    // Message processing
    void                  ProcessMessages();
    bool                  SendMessage(const SSystemMessage &message);
    bool                  BroadcastMessage(const SSystemMessage &message);
    void                  HandleMessage(const SSystemMessage &message);
    string                GenerateMessageId();
    
    // Orchestration
    void                  ProcessOrchestrationRules();
    void                  AddOrchestrationRule(const SOrchestrationRule &rule);
    void                  ExecuteRule(const SOrchestrationRule &rule);
    bool                  EvaluateRuleCondition(const SOrchestrationRule &rule);
    
    // Health monitoring
    void                  MonitorSystemHealth();
    void                  CheckComponentHealth();
    void                  UpdatePerformanceMetrics();
    void                  HandleHealthIssues();
    
    // Error handling and recovery
    void                  HandleSystemError(const string &errorMessage, ENUM_SYSTEM_COMPONENT component);
    void                  AttemptErrorRecovery(ENUM_SYSTEM_COMPONENT component);
    void                  EnterEmergencyMode();
    void                  ExitEmergencyMode();
    
    // System optimization
    void                  OptimizeSystemPerformance();
    void                  BalanceComponentLoad();
    void                  ManageSystemResources();
    
    // Component registry management
    void                  RegisterComponent(ENUM_SYSTEM_COMPONENT type, const string &name, const string &version);
    SSystemComponentInfo* GetComponentInfo(ENUM_SYSTEM_COMPONENT component);
    void                  UpdateComponentInfo(ENUM_SYSTEM_COMPONENT component, ENUM_COMPONENT_STATUS status, const string &message);
    
    // Data flow coordination
    void                  CoordinateDataFlow();
    void                  UpdateGhostTradingData();
    void                  UpdateAnalyticsData();
    void                  UpdateRiskManagementData();
    void                  UpdatePerformanceData();
    
    // System status and reporting
    bool                  IsSystemHealthy();
    double                GetSystemHealthScore();
    string                GetSystemStatusReport();
    string                GetComponentStatusReport();
    string                GetPerformanceReport();
    
    // Getters
    SSystemIntegrationStatistics GetStatistics() const { return m_statistics; }
    SSystemPerformanceMetrics GetPerformanceMetrics() const { return m_performanceMetrics; }
    bool                  IsInitialized() const { return m_isInitialized; }
    bool                  IsRunning() const { return m_isRunning; }
    
    // Configuration
    void                  SetConfiguration(const SMasterSystemConfig &config);
    SMasterSystemConfig   GetConfiguration() const { return m_config; }
    
private:
    void                  InitializeConfiguration();
    void                  InitializeComponentRegistry();
    void                  InitializeOrchestrationRules();
    void                  UpdateStatistics();
    
    // Component lifecycle helpers
    bool                  CheckComponentDependencies(ENUM_SYSTEM_COMPONENT component);
    void                  SetComponentStatus(ENUM_SYSTEM_COMPONENT component, ENUM_COMPONENT_STATUS status, const string &message);
    bool                  IsComponentHealthy(ENUM_SYSTEM_COMPONENT component);
    
    // Message queue helpers
    bool                  EnqueueMessage(const SSystemMessage &message);
    bool                  DequeueMessage(SSystemMessage &message);
    bool                  IsMessageQueueFull();
    bool                  IsMessageQueueEmpty();
    
    // Utility methods
    int                   FindComponentIndex(ENUM_SYSTEM_COMPONENT component);
    string                ComponentTypeToString(ENUM_SYSTEM_COMPONENT component);
    string                ComponentStatusToString(ENUM_COMPONENT_STATUS status);
    void                  LogSystemEvent(const string &event, const string &details);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CMasterSystemController::CMasterSystemController(CLogger* logger)
{
    m_logger = logger;
    m_componentCount = 0;
    m_messageCount = 0;
    m_messageHead = 0;
    m_messageTail = 0;
    m_ruleCount = 0;
    
    // Initialize component pointers
    m_ghostTrading = NULL;
    m_multiTimeframe = NULL;
    m_patternRecognition = NULL;
    m_marketRegime = NULL;
    m_parameterOptimizer = NULL;
    m_correlationFilter = NULL;
    m_dashboard = NULL;
    m_metricsEngine = NULL;
    m_tradeAnalysis = NULL;
    m_visualization = NULL;
    m_benchmarkComparison = NULL;
    m_positionSizing = NULL;
    m_portfolioRisk = NULL;
    m_dynamicHedging = NULL;
    m_riskOptimizer = NULL;
    m_stressTesting = NULL;
    
    // Initialize system state
    m_isInitialized = false;
    m_isRunning = false;
    m_isShuttingDown = false;
    m_systemStartTime = 0;
    
    // Initialize structures
    ZeroMemory(m_statistics);
    ZeroMemory(m_performanceMetrics);
    
    InitializeConfiguration();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CMasterSystemController::~CMasterSystemController()
{
    Shutdown();
}

//+------------------------------------------------------------------+
//| Initialize System                                              |
//+------------------------------------------------------------------+
bool CMasterSystemController::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Master System Controller - Invalid logger");
        return false;
    }
    
    m_logger.Info("Initializing Master System Controller...");
    
    // Initialize component registry
    InitializeComponentRegistry();
    
    // Initialize orchestration rules
    InitializeOrchestrationRules();
    
    // Initialize all components
    if(!InitializeAllComponents())
    {
        m_logger.Error("Failed to initialize all components");
        return false;
    }
    
    // Validate component dependencies
    ValidateComponentDependencies();
    
    // Reset statistics
    ZeroMemory(m_statistics);
    m_statistics.systemStartTime = TimeCurrent();
    
    m_isInitialized = true;
    m_systemStartTime = TimeCurrent();
    
    m_logger.Info(StringFormat("Master System Controller initialized - Components: %d, Rules: %d",
                              m_componentCount, m_ruleCount));
    
    LogSystemEvent("SYSTEM_INITIALIZED", "Master System Controller successfully initialized");
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CMasterSystemController::InitializeConfiguration()
{
    m_config.enableSystemController = true;
    
    // Component management
    m_config.autoStartComponents = true;
    m_config.autoRestartOnFailure = true;
    m_config.maxRestartAttempts = 3;
    m_config.restartDelay = 5.0; // 5 seconds
    
    // Health monitoring
    m_config.enableHealthMonitoring = true;
    m_config.healthCheckInterval = 30; // 30 seconds
    m_config.healthThreshold = 70.0; // 70% health threshold
    m_config.enableAutoRecovery = true;
    
    // Message processing
    m_config.messageQueueSize = 1000;
    m_config.messageProcessingThreads = 2;
    m_config.messageTimeout = 10.0; // 10 seconds
    m_config.enableMessageLogging = true;
    
    // Performance monitoring
    m_config.enablePerformanceMonitoring = true;
    m_config.performanceUpdateInterval = 60; // 1 minute
    m_config.enableResourceMonitoring = true;
    
    // Orchestration
    m_config.enableOrchestration = true;
    m_config.maxConcurrentRules = 10;
    m_config.enableRuleLogging = true;
    
    // Error handling
    m_config.enableErrorRecovery = true;
    m_config.maxErrorsBeforeShutdown = 10;
    m_config.enableEmergencyMode = true;
    
    // Logging and debugging
    m_config.enableDebugMode = false;
    m_config.enableVerboseLogging = false;
    m_config.logLevel = "INFO";
    
    m_config.lastUpdate = TimeCurrent();
    m_config.isValid = true;
}

//+------------------------------------------------------------------+
//| Initialize All Components                                      |
//+------------------------------------------------------------------+
bool CMasterSystemController::InitializeAllComponents()
{
    bool allSuccess = true;
    
    // Initialize components in dependency order
    if(!InitializeGhostTrading()) allSuccess = false;
    if(!InitializeMultiTimeframe()) allSuccess = false;
    if(!InitializePatternRecognition()) allSuccess = false;
    if(!InitializeMarketRegime()) allSuccess = false;
    if(!InitializeParameterOptimizer()) allSuccess = false;
    if(!InitializeCorrelationFilter()) allSuccess = false;
    if(!InitializeDashboard()) allSuccess = false;
    if(!InitializeMetricsEngine()) allSuccess = false;
    if(!InitializeTradeAnalysis()) allSuccess = false;
    if(!InitializeVisualization()) allSuccess = false;
    if(!InitializeBenchmarkComparison()) allSuccess = false;
    if(!InitializePositionSizing()) allSuccess = false;
    if(!InitializePortfolioRisk()) allSuccess = false;
    if(!InitializeDynamicHedging()) allSuccess = false;
    if(!InitializeRiskOptimizer()) allSuccess = false;
    if(!InitializeStressTesting()) allSuccess = false;
    
    if(allSuccess)
    {
        m_logger.Info("All components initialized successfully");
        m_statistics.componentsInitialized = m_componentCount;
    }
    else
    {
        m_logger.Warning("Some components failed to initialize");
    }
    
    return allSuccess;
}

//+------------------------------------------------------------------+
//| Initialize Ghost Trading                                       |
//+------------------------------------------------------------------+
bool CMasterSystemController::InitializeGhostTrading()
{
    try
    {
        SetComponentStatus(COMPONENT_GHOST_TRADING, STATUS_INITIALIZING, "Initializing Ghost Trading Engine");
        
        m_ghostTrading = new CGhostTradingEngine(m_logger);
        if(m_ghostTrading == NULL)
        {
            SetComponentStatus(COMPONENT_GHOST_TRADING, STATUS_ERROR, "Failed to create Ghost Trading Engine");
            return false;
        }
        
        if(!m_ghostTrading.Initialize())
        {
            SetComponentStatus(COMPONENT_GHOST_TRADING, STATUS_ERROR, "Ghost Trading Engine initialization failed");
            delete m_ghostTrading;
            m_ghostTrading = NULL;
            return false;
        }
        
        RegisterComponent(COMPONENT_GHOST_TRADING, "Ghost Trading Engine", "1.0.0");
        SetComponentStatus(COMPONENT_GHOST_TRADING, STATUS_READY, "Ghost Trading Engine ready");
        
        return true;
    }
    catch(...)
    {
        SetComponentStatus(COMPONENT_GHOST_TRADING, STATUS_ERROR, "Exception during Ghost Trading initialization");
        return false;
    }
}

//+------------------------------------------------------------------+
//| Start System                                                   |
//+------------------------------------------------------------------+
void CMasterSystemController::Start()
{
    if(!m_isInitialized)
    {
        m_logger.Error("Cannot start system - not initialized");
        return;
    }
    
    m_logger.Info("Starting Master System Controller...");
    
    // Start all components
    StartAllComponents();
    
    m_isRunning = true;
    
    LogSystemEvent("SYSTEM_STARTED", "Master System Controller started successfully");
}

//+------------------------------------------------------------------+
//| Update System                                                  |
//+------------------------------------------------------------------+
void CMasterSystemController::Update()
{
    if(!m_isRunning)
        return;
    
    static datetime lastUpdate = 0;
    datetime currentTime = TimeCurrent();
    
    // Update every second
    if(currentTime - lastUpdate < 1)
        return;
    
    try
    {
        // Process messages
        ProcessMessages();
        
        // Monitor system health
        if(m_config.enableHealthMonitoring)
            MonitorSystemHealth();
        
        // Process orchestration rules
        if(m_config.enableOrchestration)
            ProcessOrchestrationRules();
        
        // Coordinate components
        CoordinateComponents();
        
        // Update performance metrics
        if(m_config.enablePerformanceMonitoring)
            UpdatePerformanceMetrics();
        
        // Update statistics
        UpdateStatistics();
        
        lastUpdate = currentTime;
    }
    catch(...)
    {
        m_logger.Error("Exception in Master System Controller update");
        HandleSystemError("Update exception", COMPONENT_MAIN_TRADING_ENGINE);
    }
}

//+------------------------------------------------------------------+
//| Helper Methods                                                 |
//+------------------------------------------------------------------+

void CMasterSystemController::RegisterComponent(ENUM_SYSTEM_COMPONENT type, const string &name, const string &version)
{
    if(m_componentCount >= 20)
        return;
    
    SSystemComponentInfo component;
    ZeroMemory(component);
    
    component.componentType = type;
    component.componentName = name;
    component.componentVersion = version;
    component.status = STATUS_UNINITIALIZED;
    component.isEnabled = true;
    component.isRequired = true;
    component.priority = 5;
    component.startTime = TimeCurrent();
    component.lastUpdate = TimeCurrent();
    component.isValid = true;
    
    m_components[m_componentCount] = component;
    m_componentCount++;
}

void CMasterSystemController::SetComponentStatus(ENUM_SYSTEM_COMPONENT component, ENUM_COMPONENT_STATUS status, const string &message)
{
    int index = FindComponentIndex(component);
    if(index >= 0)
    {
        m_components[index].status = status;
        m_components[index].statusMessage = message;
        m_components[index].lastStatusChange = TimeCurrent();
        m_components[index].lastUpdate = TimeCurrent();
        
        if(m_config.enableVerboseLogging)
        {
            m_logger.Debug(StringFormat("Component %s status: %s - %s",
                                       ComponentTypeToString(component),
                                       ComponentStatusToString(status),
                                       message));
        }
    }
}

int CMasterSystemController::FindComponentIndex(ENUM_SYSTEM_COMPONENT component)
{
    for(int i = 0; i < m_componentCount; i++)
    {
        if(m_components[i].componentType == component)
            return i;
    }
    return -1;
}

string CMasterSystemController::ComponentTypeToString(ENUM_SYSTEM_COMPONENT component)
{
    switch(component)
    {
        case COMPONENT_GHOST_TRADING: return "Ghost Trading";
        case COMPONENT_MULTI_TIMEFRAME: return "Multi-Timeframe";
        case COMPONENT_PATTERN_RECOGNITION: return "Pattern Recognition";
        case COMPONENT_MARKET_REGIME: return "Market Regime";
        case COMPONENT_PARAMETER_OPTIMIZATION: return "Parameter Optimization";
        case COMPONENT_CORRELATION_FILTER: return "Correlation Filter";
        case COMPONENT_PERFORMANCE_DASHBOARD: return "Performance Dashboard";
        case COMPONENT_ADVANCED_METRICS: return "Advanced Metrics";
        case COMPONENT_TRADE_ANALYSIS: return "Trade Analysis";
        case COMPONENT_PERFORMANCE_VISUALIZATION: return "Performance Visualization";
        case COMPONENT_BENCHMARK_COMPARISON: return "Benchmark Comparison";
        case COMPONENT_POSITION_SIZING: return "Position Sizing";
        case COMPONENT_PORTFOLIO_RISK: return "Portfolio Risk";
        case COMPONENT_DYNAMIC_HEDGING: return "Dynamic Hedging";
        case COMPONENT_RISK_OPTIMIZATION: return "Risk Optimization";
        case COMPONENT_STRESS_TESTING: return "Stress Testing";
        default: return "Unknown";
    }
}

string CMasterSystemController::ComponentStatusToString(ENUM_COMPONENT_STATUS status)
{
    switch(status)
    {
        case STATUS_UNINITIALIZED: return "Uninitialized";
        case STATUS_INITIALIZING: return "Initializing";
        case STATUS_READY: return "Ready";
        case STATUS_RUNNING: return "Running";
        case STATUS_PAUSED: return "Paused";
        case STATUS_ERROR: return "Error";
        case STATUS_STOPPING: return "Stopping";
        case STATUS_STOPPED: return "Stopped";
        case STATUS_MAINTENANCE: return "Maintenance";
        case STATUS_DEGRADED: return "Degraded";
        default: return "Unknown";
    }
}

void CMasterSystemController::LogSystemEvent(const string &event, const string &details)
{
    if(m_logger != NULL)
    {
        m_logger.Info(StringFormat("[SYSTEM] %s: %s", event, details));
    }
}

void CMasterSystemController::UpdateStatistics()
{
    m_statistics.lastUpdate = TimeCurrent();
    m_statistics.totalUptime = (TimeCurrent() - m_statistics.systemStartTime) / 3600.0; // Hours
    
    // Count healthy components
    int healthyCount = 0;
    for(int i = 0; i < m_componentCount; i++)
    {
        if(m_components[i].status == STATUS_READY || m_components[i].status == STATUS_RUNNING)
            healthyCount++;
    }
    
    m_performanceMetrics.activeComponents = m_componentCount;
    m_performanceMetrics.healthyComponents = healthyCount;
    m_performanceMetrics.systemUptime = m_statistics.totalUptime;
    m_performanceMetrics.lastUpdate = TimeCurrent();
    m_performanceMetrics.isValid = true;
}

void CMasterSystemController::SetConfiguration(const SMasterSystemConfig &config)
{
    m_config = config;
    if(m_logger != NULL)
        m_logger.Info("Master System Controller configuration updated");
}

#endif // MASTER_SYSTEM_CONTROLLER_MQH
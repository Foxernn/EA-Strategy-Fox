//+------------------------------------------------------------------+
//|                             SystemHealthMonitor.mqh            |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Component status monitoring with performance metrics and diagnostics |
//+------------------------------------------------------------------+

#ifndef SYSTEM_HEALTH_MONITOR_MQH
#define SYSTEM_HEALTH_MONITOR_MQH

#include "..\Data\HealthMonitoringData.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| System Health Monitor Class                                   |
//+------------------------------------------------------------------+
class CSystemHealthMonitor
{
private:
    CLogger*              m_logger;
    SHealthMonitoringConfig m_config;
    SHealthMonitoringStatistics m_statistics;
    SSystemHealthSummary m_healthSummary;
    
    // Component health tracking
    SComponentHealthStatus m_componentHealth[50];
    int                   m_componentCount;
    
    // Health checks
    SHealthCheck         m_healthChecks[200];
    int                   m_healthCheckCount;
    
    // Active alerts
    SHealthAlert         m_activeAlerts[500];
    int                   m_activeAlertCount;
    
    // Health check results history
    SHealthCheckResult   m_checkResults[1000];
    int                   m_resultCount;
    int                   m_resultHead;
    
    // Monitoring state
    bool                  m_isMonitoring;
    datetime              m_lastMonitoringCycle;
    datetime              m_monitoringStartTime;
    
public:
                         CSystemHealthMonitor(CLogger* logger);
                        ~CSystemHealthMonitor();
    
    bool                  Initialize();
    void                  Update();
    void                  Shutdown();
    
    // Component registration and monitoring
    bool                  RegisterComponent(const string &componentName, const string &componentId);
    bool                  UnregisterComponent(const string &componentName);
    void                  UpdateComponentStatus(const string &componentName, bool isOnline, bool isResponding);
    void                  UpdateComponentMetrics(const string &componentName, double cpuUsage, double memoryUsage, 
                                               double responseTime, int errorCount);
    
    // Health check management
    string                CreateHealthCheck(const string &checkName, ENUM_HEALTH_CHECK_TYPE checkType,
                                          const string &targetComponent, int intervalSeconds);
    bool                  EnableHealthCheck(const string &checkId, bool enable = true);
    bool                  ConfigureHealthCheck(const string &checkId, double warningThreshold, double criticalThreshold);
    bool                  RemoveHealthCheck(const string &checkId);
    void                  RunHealthCheck(const string &checkId);
    void                  RunAllHealthChecks();
    
    // Specific health checks
    SHealthCheckResult   CheckComponentStatus(const string &componentName);
    SHealthCheckResult   CheckPerformanceMetrics(const string &componentName);
    SHealthCheckResult   CheckResourceUtilization(const string &componentName);
    SHealthCheckResult   CheckErrorRates(const string &componentName);
    SHealthCheckResult   CheckConnectivity(const string &componentName);
    SHealthCheckResult   CheckDataIntegrity(const string &componentName);
    
    // Alert management
    string                CreateAlert(const string &alertName, ENUM_ALERT_SEVERITY severity,
                                    const string &sourceComponent, const string &message);
    bool                  AcknowledgeAlert(const string &alertId, const string &acknowledgedBy);
    bool                  ResolveAlert(const string &alertId);
    void                  EscalateAlert(const string &alertId);
    void                  ProcessAlerts();
    void                  CleanupResolvedAlerts();
    
    // Health assessment
    void                  AssessSystemHealth();
    void                  AssessComponentHealth(const string &componentName);
    ENUM_HEALTH_STATUS   CalculateHealthStatus(double healthScore);
    double                CalculateHealthScore(const string &componentName);
    void                  UpdateHealthSummary();
    
    // Monitoring operations
    void                  StartMonitoring();
    void                  StopMonitoring();
    void                  PerformMonitoringCycle();
    void                  PerformQuickHealthCheck();
    void                  PerformDeepHealthCheck();
    
    // Trend analysis
    void                  AnalyzeHealthTrends();
    void                  AnalyzePerformanceTrends();
    bool                  DetectHealthDegradation(const string &componentName);
    bool                  DetectPerformanceIssues(const string &componentName);
    void                  PredictHealthIssues();
    
    // Recovery and remediation
    void                  AttemptAutoRecovery(const string &componentName);
    bool                  RestartComponent(const string &componentName);
    void                  IsolateUnhealthyComponent(const string &componentName);
    void                  NotifyAdministrators(const string &message, ENUM_ALERT_SEVERITY severity);
    
    // Reporting and diagnostics
    string                GenerateHealthReport();
    string                GenerateComponentReport(const string &componentName);
    string                GenerateAlertReport();
    string                GeneratePerformanceReport();
    string                GetSystemHealthSummary();
    void                  ExportHealthData(const string &filePath);
    
    // Dashboard and visualization
    void                  UpdateHealthDashboard();
    string                GetHealthDashboardData();
    string                GetComponentStatusData();
    string                GetAlertStatusData();
    string                GetPerformanceMetricsData();
    
    // Configuration and thresholds
    void                  SetHealthThresholds(const string &componentName, double cpuThreshold, 
                                            double memoryThreshold, double errorRateThreshold);
    void                  SetGlobalThresholds(double healthWarning, double healthCritical);
    void                  ConfigureAlertSettings(bool enableAlerts, int cooldownMinutes, int maxAlertsPerHour);
    void                  ConfigureRecoverySettings(bool enableAutoRecovery, int recoveryAttempts);
    
    // Data management
    void                  ArchiveOldData(int retentionDays = 30);
    void                  CleanupHealthData();
    void                  BackupHealthData();
    void                  RestoreHealthData(const string &backupPath);
    
    // Getters
    SHealthMonitoringStatistics GetStatistics() const { return m_statistics; }
    SSystemHealthSummary GetHealthSummary() const { return m_healthSummary; }
    int                   GetComponentCount() const { return m_componentCount; }
    int                   GetActiveAlertCount() const { return m_activeAlertCount; }
    bool                  IsMonitoring() const { return m_isMonitoring; }
    
    // Configuration
    void                  SetConfiguration(const SHealthMonitoringConfig &config);
    SHealthMonitoringConfig GetConfiguration() const { return m_config; }
    
private:
    void                  InitializeConfiguration();
    void                  InitializeDefaultHealthChecks();
    void                  UpdateStatistics();
    
    // Component management helpers
    int                   FindComponentIndex(const string &componentName);
    SComponentHealthStatus* GetComponentHealth(const string &componentName);
    void                  InitializeComponentHealth(const string &componentName, const string &componentId);
    
    // Health check helpers
    int                   FindHealthCheckIndex(const string &checkId);
    SHealthCheck*        GetHealthCheck(const string &checkId);
    bool                  IsHealthCheckDue(const SHealthCheck &check);
    void                  ScheduleNextHealthCheck(SHealthCheck &check);
    void                  RecordHealthCheckResult(const SHealthCheckResult &result);
    
    // Alert management helpers
    int                   FindAlertIndex(const string &alertId);
    SHealthAlert*        GetAlert(const string &alertId);
    bool                  ShouldCreateAlert(const string &sourceComponent, ENUM_ALERT_SEVERITY severity);
    void                  SendAlertNotification(const SHealthAlert &alert);
    bool                  IsAlertCooldownActive(const string &sourceComponent);
    
    // Health calculation helpers
    double                CalculateComponentAvailability(const string &componentName);
    double                CalculateComponentPerformanceScore(const string &componentName);
    double                CalculateComponentErrorScore(const string &componentName);
    double                WeightedHealthScore(double availability, double performance, double errorScore);
    
    // Threshold evaluation
    bool                  IsThresholdExceeded(double value, double threshold, bool higherIsBetter = false);
    ENUM_ALERT_SEVERITY  DetermineAlertSeverity(double value, double warningThreshold, double criticalThreshold);
    
    // Utility methods
    string                GenerateCheckId();
    string                GenerateAlertId();
    datetime              GetCurrentTimestamp();
    string                HealthStatusToString(ENUM_HEALTH_STATUS status);
    string                AlertSeverityToString(ENUM_ALERT_SEVERITY severity);
    void                  LogHealthEvent(const string &event, const string &details);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CSystemHealthMonitor::CSystemHealthMonitor(CLogger* logger)
{
    m_logger = logger;
    m_componentCount = 0;
    m_healthCheckCount = 0;
    m_activeAlertCount = 0;
    m_resultCount = 0;
    m_resultHead = 0;
    m_isMonitoring = false;
    m_lastMonitoringCycle = 0;
    m_monitoringStartTime = 0;
    
    // Initialize structures
    ZeroMemory(m_statistics);
    ZeroMemory(m_healthSummary);
    
    InitializeConfiguration();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CSystemHealthMonitor::~CSystemHealthMonitor()
{
    Shutdown();
}

//+------------------------------------------------------------------+
//| Initialize Health Monitor                                      |
//+------------------------------------------------------------------+
bool CSystemHealthMonitor::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: System Health Monitor - Invalid logger");
        return false;
    }
    
    m_logger.Info("Initializing System Health Monitor...");
    
    // Initialize default health checks
    InitializeDefaultHealthChecks();
    
    // Reset statistics
    ZeroMemory(m_statistics);
    m_statistics.monitoringStartTime = TimeCurrent();
    
    // Initialize health summary
    ZeroMemory(m_healthSummary);
    m_healthSummary.overallHealth = HEALTH_UNKNOWN;
    m_healthSummary.lastUpdate = TimeCurrent();
    m_healthSummary.isValid = true;
    
    m_monitoringStartTime = TimeCurrent();
    
    m_logger.Info(StringFormat("System Health Monitor initialized - Components: %d, Checks: %d",
                              m_componentCount, m_healthCheckCount));
    
    LogHealthEvent("MONITOR_INITIALIZED", "Health monitoring system ready for operation");
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CSystemHealthMonitor::InitializeConfiguration()
{
    m_config.enableHealthMonitoring = true;
    m_config.defaultCheckInterval = 60; // 1 minute
    m_config.quickCheckInterval = 30; // 30 seconds
    m_config.deepCheckInterval = 300; // 5 minutes
    m_config.healthWarningThreshold = 70.0; // 70%
    m_config.healthCriticalThreshold = 50.0; // 50%
    m_config.cpuWarningThreshold = 80.0; // 80%
    m_config.cpuCriticalThreshold = 95.0; // 95%
    m_config.memoryWarningThreshold = 80.0; // 80%
    m_config.memoryCriticalThreshold = 95.0; // 95%
    m_config.responseTimeWarningThreshold = 1000.0; // 1 second
    m_config.responseTimeCriticalThreshold = 5000.0; // 5 seconds
    m_config.errorRateWarningThreshold = 5.0; // 5%
    m_config.errorRateCriticalThreshold = 10.0; // 10%
    m_config.enableAlerts = true;
    m_config.enableEmailAlerts = false;
    m_config.enableSmsAlerts = false;
    m_config.enableLogAlerts = true;
    m_config.alertCooldownMinutes = 15;
    m_config.maxAlertsPerHour = 20;
    m_config.enableEscalation = true;
    m_config.escalationDelayMinutes = 30;
    m_config.maxEscalationLevels = 3;
    m_config.enableAutoRecovery = true;
    m_config.recoveryAttempts = 3;
    m_config.recoveryDelay = 30.0; // 30 seconds
    m_config.healthDataRetentionDays = 30;
    m_config.alertRetentionDays = 90;
    m_config.enableDataArchiving = true;
    m_config.enablePerformanceMonitoring = true;
    m_config.enableResourceMonitoring = true;
    m_config.enableTrendAnalysis = true;
    m_config.enableHealthReports = true;
    m_config.reportGenerationInterval = 24; // 24 hours
    m_config.enableDashboard = true;
    m_config.lastUpdate = TimeCurrent();
    m_config.isValid = true;
}

//+------------------------------------------------------------------+
//| Register Component                                             |
//+------------------------------------------------------------------+
bool CSystemHealthMonitor::RegisterComponent(const string &componentName, const string &componentId)
{
    if(m_componentCount >= 50)
    {
        m_logger.Error("Maximum components reached for health monitoring");
        return false;
    }
    
    // Check if component already exists
    if(FindComponentIndex(componentName) >= 0)
    {
        m_logger.Warning("Component already registered: " + componentName);
        return false;
    }
    
    InitializeComponentHealth(componentName, componentId);
    
    m_statistics.componentsMonitored++;
    
    LogHealthEvent("COMPONENT_REGISTERED", 
                  StringFormat("Component: %s, ID: %s", componentName, componentId));
    
    return true;
}

//+------------------------------------------------------------------+
//| Update Component Status                                        |
//+------------------------------------------------------------------+
void CSystemHealthMonitor::UpdateComponentStatus(const string &componentName, bool isOnline, bool isResponding)
{
    SComponentHealthStatus* health = GetComponentHealth(componentName);
    if(health == NULL)
        return;
    
    health.isOnline = isOnline;
    health.isResponding = isResponding;
    health.isOperational = isOnline && isResponding;
    health.lastHeartbeat = GetCurrentTimestamp();
    health.lastUpdate = health.lastHeartbeat;
    
    // Update uptime
    if(isOnline)
    {
        health.uptime = (GetCurrentTimestamp() - m_monitoringStartTime) / 3600.0; // Hours
    }
    
    // Assess component health
    AssessComponentHealth(componentName);
    
    LogHealthEvent("COMPONENT_STATUS_UPDATED", 
                  StringFormat("Component: %s, Online: %s, Responding: %s", 
                             componentName, isOnline ? "Yes" : "No", isResponding ? "Yes" : "No"));
}

//+------------------------------------------------------------------+
//| Update Component Metrics                                       |
//+------------------------------------------------------------------+
void CSystemHealthMonitor::UpdateComponentMetrics(const string &componentName, double cpuUsage, double memoryUsage, 
                                                 double responseTime, int errorCount)
{
    SComponentHealthStatus* health = GetComponentHealth(componentName);
    if(health == NULL)
        return;
    
    health.cpuUsage = cpuUsage;
    health.memoryUsage = memoryUsage;
    health.responseTime = responseTime;
    health.errorCount = errorCount;
    health.lastUpdate = GetCurrentTimestamp();
    
    // Check thresholds and create alerts if necessary
    if(cpuUsage > health.cpuThreshold)
    {
        CreateAlert("High CPU Usage", SEVERITY_WARNING, componentName,
                   StringFormat("CPU usage: %.1f%% (threshold: %.1f%%)", cpuUsage, health.cpuThreshold));
    }
    
    if(memoryUsage > health.memoryThreshold)
    {
        CreateAlert("High Memory Usage", SEVERITY_WARNING, componentName,
                   StringFormat("Memory usage: %.1f MB (threshold: %.1f MB)", memoryUsage, health.memoryThreshold));
    }
    
    if(responseTime > health.responseTimeThreshold)
    {
        CreateAlert("High Response Time", SEVERITY_WARNING, componentName,
                   StringFormat("Response time: %.1f ms (threshold: %.1f ms)", responseTime, health.responseTimeThreshold));
    }
    
    // Assess component health
    AssessComponentHealth(componentName);
}

//+------------------------------------------------------------------+
//| Create Health Check                                           |
//+------------------------------------------------------------------+
string CSystemHealthMonitor::CreateHealthCheck(const string &checkName, ENUM_HEALTH_CHECK_TYPE checkType,
                                              const string &targetComponent, int intervalSeconds)
{
    if(m_healthCheckCount >= 200)
    {
        m_logger.Error("Maximum health checks reached");
        return "";
    }
    
    SHealthCheck check;
    ZeroMemory(check);
    
    check.checkId = GenerateCheckId();
    check.checkName = checkName;
    check.description = "Health check: " + checkName;
    check.checkType = checkType;
    check.targetComponent = targetComponent;
    check.isEnabled = true;
    check.intervalSeconds = intervalSeconds;
    check.timeoutSeconds = 30.0;
    check.retryCount = 2;
    check.retryDelay = 5.0;
    check.warningThreshold = 80.0;
    check.criticalThreshold = 95.0;
    check.thresholdUnit = "%";
    check.lastStatus = HEALTH_UNKNOWN;
    check.nextCheckTime = GetCurrentTimestamp() + intervalSeconds;
    check.createdTime = GetCurrentTimestamp();
    check.isValid = true;
    
    m_healthChecks[m_healthCheckCount] = check;
    m_healthCheckCount++;
    
    LogHealthEvent("HEALTH_CHECK_CREATED", 
                  StringFormat("Name: %s, Type: %d, Component: %s, ID: %s", 
                             checkName, checkType, targetComponent, check.checkId));
    
    return check.checkId;
}

//+------------------------------------------------------------------+
//| Run Health Check                                              |
//+------------------------------------------------------------------+
void CSystemHealthMonitor::RunHealthCheck(const string &checkId)
{
    SHealthCheck* check = GetHealthCheck(checkId);
    if(check == NULL || !check.isEnabled)
        return;
    
    datetime startTime = GetCurrentTimestamp();
    SHealthCheckResult result;
    ZeroMemory(result);
    
    result.checkId = checkId;
    result.componentName = check.targetComponent;
    result.checkTime = startTime;
    result.warningThreshold = check.warningThreshold;
    result.criticalThreshold = check.criticalThreshold;
    
    // Perform specific health check based on type
    switch(check.checkType)
    {
        case CHECK_COMPONENT_STATUS:
            result = CheckComponentStatus(check.targetComponent);
            break;
        case CHECK_PERFORMANCE_METRICS:
            result = CheckPerformanceMetrics(check.targetComponent);
            break;
        case CHECK_RESOURCE_UTILIZATION:
            result = CheckResourceUtilization(check.targetComponent);
            break;
        case CHECK_ERROR_RATES:
            result = CheckErrorRates(check.targetComponent);
            break;
        case CHECK_CONNECTIVITY:
            result = CheckConnectivity(check.targetComponent);
            break;
        case CHECK_DATA_INTEGRITY:
            result = CheckDataIntegrity(check.targetComponent);
            break;
        default:
            result.status = HEALTH_UNKNOWN;
            result.message = "Unknown check type";
            break;
    }
    
    result.responseTime = (GetCurrentTimestamp() - startTime) * 1000.0; // ms
    result.isValid = true;
    
    // Update check statistics
    check.lastCheckTime = startTime;
    check.lastStatus = result.status;
    check.lastValue = result.value;
    check.lastResult = result.message;
    check.totalChecks++;
    
    if(result.status == HEALTH_EXCELLENT || result.status == HEALTH_GOOD)
        check.successfulChecks++;
    else
        check.failedChecks++;
    
    check.averageResponseTime = (check.averageResponseTime * (check.totalChecks - 1) + result.responseTime) / check.totalChecks;
    
    // Schedule next check
    ScheduleNextHealthCheck(*check);
    
    // Record result
    RecordHealthCheckResult(result);
    
    // Create alert if threshold exceeded
    if(result.thresholdExceeded)
    {
        ENUM_ALERT_SEVERITY severity = DetermineAlertSeverity(result.value, result.warningThreshold, result.criticalThreshold);
        CreateAlert(check.checkName + " Failed", severity, check.targetComponent, result.message);
    }
    
    m_statistics.totalChecksPerformed++;
    if(result.status == HEALTH_EXCELLENT || result.status == HEALTH_GOOD)
        m_statistics.successfulChecks++;
    else
        m_statistics.failedChecks++;
    
    LogHealthEvent("HEALTH_CHECK_COMPLETED", 
                  StringFormat("Check: %s, Status: %s, Value: %.2f", 
                             checkId, HealthStatusToString(result.status), result.value));
}

//+------------------------------------------------------------------+
//| Check Component Status                                         |
//+------------------------------------------------------------------+
SHealthCheckResult CSystemHealthMonitor::CheckComponentStatus(const string &componentName)
{
    SHealthCheckResult result;
    ZeroMemory(result);
    
    result.componentName = componentName;
    result.checkTime = GetCurrentTimestamp();
    
    SComponentHealthStatus* health = GetComponentHealth(componentName);
    if(health == NULL)
    {
        result.status = HEALTH_UNKNOWN;
        result.value = 0.0;
        result.message = "Component not found";
        result.isValid = true;
        return result;
    }
    
    // Calculate status score based on online/responding status
    double statusScore = 0.0;
    if(health.isOnline) statusScore += 50.0;
    if(health.isResponding) statusScore += 50.0;
    
    result.value = statusScore;
    result.unit = "%";
    result.status = CalculateHealthStatus(statusScore);
    
    if(statusScore >= 90.0)
        result.message = "Component fully operational";
    else if(statusScore >= 50.0)
        result.message = "Component partially operational";
    else
        result.message = "Component not operational";
    
    result.thresholdExceeded = (statusScore < 70.0);
    result.isValid = true;
    
    return result;
}

//+------------------------------------------------------------------+
//| Helper Methods                                                 |
//+------------------------------------------------------------------+

int CSystemHealthMonitor::FindComponentIndex(const string &componentName)
{
    for(int i = 0; i < m_componentCount; i++)
    {
        if(m_componentHealth[i].componentName == componentName)
            return i;
    }
    return -1;
}

SComponentHealthStatus* CSystemHealthMonitor::GetComponentHealth(const string &componentName)
{
    int index = FindComponentIndex(componentName);
    if(index >= 0)
        return &m_componentHealth[index];
    return NULL;
}

void CSystemHealthMonitor::InitializeComponentHealth(const string &componentName, const string &componentId)
{
    if(m_componentCount >= 50)
        return;
    
    SComponentHealthStatus health;
    ZeroMemory(health);
    
    health.componentName = componentName;
    health.componentId = componentId;
    health.healthStatus = HEALTH_UNKNOWN;
    health.healthScore = 0.0;
    health.isOnline = false;
    health.isResponding = false;
    health.isOperational = false;
    health.cpuThreshold = m_config.cpuWarningThreshold;
    health.memoryThreshold = m_config.memoryWarningThreshold;
    health.errorRateThreshold = m_config.errorRateWarningThreshold;
    health.responseTimeThreshold = m_config.responseTimeWarningThreshold;
    health.lastUpdate = GetCurrentTimestamp();
    health.isValid = true;
    
    m_componentHealth[m_componentCount] = health;
    m_componentCount++;
}

int CSystemHealthMonitor::FindHealthCheckIndex(const string &checkId)
{
    for(int i = 0; i < m_healthCheckCount; i++)
    {
        if(m_healthChecks[i].checkId == checkId)
            return i;
    }
    return -1;
}

SHealthCheck* CSystemHealthMonitor::GetHealthCheck(const string &checkId)
{
    int index = FindHealthCheckIndex(checkId);
    if(index >= 0)
        return &m_healthChecks[index];
    return NULL;
}

void CSystemHealthMonitor::ScheduleNextHealthCheck(SHealthCheck &check)
{
    check.nextCheckTime = GetCurrentTimestamp() + check.intervalSeconds;
}

void CSystemHealthMonitor::RecordHealthCheckResult(const SHealthCheckResult &result)
{
    if(m_resultCount >= 1000)
    {
        // Circular buffer - overwrite oldest result
        m_resultHead = (m_resultHead + 1) % 1000;
    }
    else
    {
        m_resultCount++;
    }
    
    int index = (m_resultHead + m_resultCount - 1) % 1000;
    m_checkResults[index] = result;
}

ENUM_HEALTH_STATUS CSystemHealthMonitor::CalculateHealthStatus(double healthScore)
{
    if(healthScore >= 90.0) return HEALTH_EXCELLENT;
    else if(healthScore >= 70.0) return HEALTH_GOOD;
    else if(healthScore >= 50.0) return HEALTH_FAIR;
    else if(healthScore >= 30.0) return HEALTH_POOR;
    else if(healthScore >= 10.0) return HEALTH_CRITICAL;
    else return HEALTH_FAILING;
}

void CSystemHealthMonitor::AssessComponentHealth(const string &componentName)
{
    SComponentHealthStatus* health = GetComponentHealth(componentName);
    if(health == NULL)
        return;
    
    double healthScore = CalculateHealthScore(componentName);
    health.healthScore = healthScore;
    health.healthStatus = CalculateHealthStatus(healthScore);
    
    // Update dependencies status (simplified)
    health.dependenciesHealthy = true;
    health.unhealthyDependencies = 0;
}

double CSystemHealthMonitor::CalculateHealthScore(const string &componentName)
{
    SComponentHealthStatus* health = GetComponentHealth(componentName);
    if(health == NULL)
        return 0.0;
    
    double availabilityScore = health.isOperational ? 100.0 : 0.0;
    double performanceScore = CalculateComponentPerformanceScore(componentName);
    double errorScore = CalculateComponentErrorScore(componentName);
    
    return WeightedHealthScore(availabilityScore, performanceScore, errorScore);
}

double CSystemHealthMonitor::CalculateComponentPerformanceScore(const string &componentName)
{
    SComponentHealthStatus* health = GetComponentHealth(componentName);
    if(health == NULL)
        return 0.0;
    
    // Calculate performance score based on CPU, memory, and response time
    double cpuScore = MathMax(0.0, 100.0 - health.cpuUsage);
    double memoryScore = MathMax(0.0, 100.0 - (health.memoryUsage / health.memoryThreshold * 100.0));
    double responseScore = MathMax(0.0, 100.0 - (health.responseTime / health.responseTimeThreshold * 100.0));
    
    return (cpuScore + memoryScore + responseScore) / 3.0;
}

double CSystemHealthMonitor::CalculateComponentErrorScore(const string &componentName)
{
    SComponentHealthStatus* health = GetComponentHealth(componentName);
    if(health == NULL)
        return 0.0;
    
    // Calculate error score based on error rate
    return MathMax(0.0, 100.0 - health.errorRate);
}

double CSystemHealthMonitor::WeightedHealthScore(double availability, double performance, double errorScore)
{
    // Weighted average: availability 50%, performance 30%, errors 20%
    return (availability * 0.5 + performance * 0.3 + errorScore * 0.2);
}

string CSystemHealthMonitor::GenerateCheckId()
{
    static int checkCounter = 0;
    checkCounter++;
    return StringFormat("CHK_%d_%d", TimeCurrent(), checkCounter);
}

string CSystemHealthMonitor::GenerateAlertId()
{
    static int alertCounter = 0;
    alertCounter++;
    return StringFormat("ALT_%d_%d", TimeCurrent(), alertCounter);
}

datetime CSystemHealthMonitor::GetCurrentTimestamp()
{
    return TimeCurrent();
}

string CSystemHealthMonitor::HealthStatusToString(ENUM_HEALTH_STATUS status)
{
    switch(status)
    {
        case HEALTH_EXCELLENT: return "Excellent";
        case HEALTH_GOOD: return "Good";
        case HEALTH_FAIR: return "Fair";
        case HEALTH_POOR: return "Poor";
        case HEALTH_CRITICAL: return "Critical";
        case HEALTH_FAILING: return "Failing";
        default: return "Unknown";
    }
}

void CSystemHealthMonitor::LogHealthEvent(const string &event, const string &details)
{
    if(m_logger != NULL)
    {
        m_logger.Debug(StringFormat("[HEALTH] %s: %s", event, details));
    }
}

void CSystemHealthMonitor::UpdateStatistics()
{
    m_statistics.lastUpdate = GetCurrentTimestamp();
    m_statistics.componentsMonitored = m_componentCount;
    
    // Calculate average check time
    if(m_statistics.totalChecksPerformed > 0)
    {
        m_statistics.averageCheckTime = m_statistics.averageCheckTime; // Already calculated incrementally
    }
    
    m_statistics.isValid = true;
}

void CSystemHealthMonitor::SetConfiguration(const SHealthMonitoringConfig &config)
{
    m_config = config;
    if(m_logger != NULL)
        m_logger.Info("Health monitoring configuration updated");
}

#endif // SYSTEM_HEALTH_MONITOR_MQH
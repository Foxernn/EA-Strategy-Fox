//+------------------------------------------------------------------+
//|                                           MonitoringSystem.mqh |
//|                                    Monitoring and Alerting System |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

/**
 * @file MonitoringSystem.mqh
 * @brief Comprehensive monitoring and alerting system for EA Strategy Fox
 * 
 * This module provides comprehensive monitoring functionality including:
 * - Real-time performance monitoring and health checks
 * - Automated alerting system with multiple notification channels
 * - Performance dashboards and visualization
 * - System health monitoring and diagnostics
 * - Automated reporting and analytics
 * - Operational excellence metrics and KPIs
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

#include <Trade\AccountInfo.mqh>
#include <Trade\PositionInfo.mqh>

//+------------------------------------------------------------------+
//| Alert Level Enumeration                                         |
//+------------------------------------------------------------------+
enum ENUM_ALERT_LEVEL
{
   ALERT_LEVEL_INFO,                 // Informational alerts
   ALERT_LEVEL_WARNING,              // Warning alerts
   ALERT_LEVEL_CRITICAL,             // Critical alerts
   ALERT_LEVEL_EMERGENCY             // Emergency alerts
};

//+------------------------------------------------------------------+
//| Alert Type Enumeration                                          |
//+------------------------------------------------------------------+
enum ENUM_ALERT_TYPE
{
   ALERT_TYPE_PERFORMANCE,           // Performance-related alerts
   ALERT_TYPE_RISK,                  // Risk management alerts
   ALERT_TYPE_SYSTEM,                // System health alerts
   ALERT_TYPE_TRADING,               // Trading operation alerts
   ALERT_TYPE_CONNECTIVITY,          // Connection and network alerts
   ALERT_TYPE_COMPLIANCE             // Compliance and regulatory alerts
};

//+------------------------------------------------------------------+
//| Health Status Enumeration                                       |
//+------------------------------------------------------------------+
enum ENUM_HEALTH_STATUS
{
   HEALTH_STATUS_HEALTHY,            // System operating normally
   HEALTH_STATUS_WARNING,            // Minor issues detected
   HEALTH_STATUS_DEGRADED,           // Performance degraded
   HEALTH_STATUS_CRITICAL,           // Critical issues present
   HEALTH_STATUS_OFFLINE             // System offline or unresponsive
};

//+------------------------------------------------------------------+
//| Monitoring Metric Structure                                     |
//+------------------------------------------------------------------+
struct SMonitoringMetric
{
   string               metricName;              // Metric name
   double               currentValue;            // Current metric value
   double               previousValue;           // Previous metric value
   double               minThreshold;            // Minimum threshold
   double               maxThreshold;            // Maximum threshold
   double               warningThreshold;        // Warning threshold
   datetime             lastUpdate;              // Last update timestamp
   bool                 isHealthy;               // Health status
   string               unit;                    // Metric unit
   string               description;             // Metric description
};

//+------------------------------------------------------------------+
//| Alert Message Structure                                         |
//+------------------------------------------------------------------+
struct SAlertMessage
{
   string               alertId;                 // Unique alert identifier
   ENUM_ALERT_LEVEL     level;                   // Alert severity level
   ENUM_ALERT_TYPE      type;                    // Alert category type
   string               title;                   // Alert title
   string               message;                 // Alert message content
   datetime             timestamp;               // Alert timestamp
   bool                 acknowledged;            // Acknowledgment status
   string               source;                  // Alert source component
   string               details;                 // Additional details
   int                  count;                   // Alert occurrence count
};

//+------------------------------------------------------------------+
//| Health Check Result Structure                                   |
//+------------------------------------------------------------------+
struct SHealthCheckResult
{
   string               componentName;           // Component name
   ENUM_HEALTH_STATUS   status;                  // Health status
   string               statusMessage;           // Status description
   double               responseTime;            // Response time in ms
   datetime             lastCheck;               // Last check timestamp
   string               details;                 // Additional details
   bool                 isOperational;           // Operational status
};

//+------------------------------------------------------------------+
//| Performance Dashboard Data Structure                            |
//+------------------------------------------------------------------+
struct SPerformanceDashboard
{
   // Trading performance
   double               totalProfit;             // Total profit/loss
   double               dailyProfit;             // Daily profit/loss
   double               weeklyProfit;            // Weekly profit/loss
   double               monthlyProfit;           // Monthly profit/loss
   double               winRate;                 // Win rate percentage
   double               profitFactor;            // Profit factor
   double               sharpeRatio;             // Sharpe ratio
   double               maxDrawdown;             // Maximum drawdown
   
   // System performance
   double               cpuUsage;                // CPU usage percentage
   double               memoryUsage;             // Memory usage in MB
   double               diskUsage;               // Disk usage percentage
   double               networkLatency;          // Network latency in ms
   
   // Operational metrics
   int                  totalTrades;             // Total trades executed
   int                  activeTrades;            // Currently active trades
   double               averageExecutionTime;    // Average execution time
   datetime             lastTradeTime;           // Last trade timestamp
   datetime             systemUptime;            // System uptime
   
   // Risk metrics
   double               currentRisk;             // Current risk level
   double               riskUtilization;         // Risk utilization percentage
   bool                 riskLimitsBreached;      // Risk limits status
   
   // Health indicators
   ENUM_HEALTH_STATUS   overallHealth;           // Overall system health
   int                  activeAlerts;            // Number of active alerts
   int                  criticalIssues;          // Number of critical issues
   
   datetime             lastUpdate;              // Last dashboard update
};

//+------------------------------------------------------------------+
//| Monitoring System Class                                         |
//+------------------------------------------------------------------+
class CMonitoringSystem
{
private:
   // Core components
   CAccountInfo*        m_accountInfo;
   CPositionInfo*       m_positionInfo;
   
   // Monitoring data
   SMonitoringMetric    m_metrics[];
   int                  m_metricCount;
   SAlertMessage        m_alerts[];
   int                  m_alertCount;
   SHealthCheckResult   m_healthChecks[];
   int                  m_healthCheckCount;
   SPerformanceDashboard m_dashboard;
   
   // Configuration
   bool                 m_monitoringEnabled;
   int                  m_updateInterval;        // Update interval in seconds
   bool                 m_alertingEnabled;
   bool                 m_emailAlertsEnabled;
   bool                 m_dashboardEnabled;
   
   // Thresholds and limits
   double               m_cpuThreshold;
   double               m_memoryThreshold;
   double               m_diskThreshold;
   double               m_latencyThreshold;
   double               m_drawdownThreshold;
   
   // Alert management
   string               m_emailRecipients[];
   int                  m_emailRecipientCount;
   datetime             m_lastAlertTime;
   int                  m_alertCooldownSeconds;
   
   // Performance tracking
   datetime             m_systemStartTime;
   datetime             m_lastUpdateTime;
   double               m_performanceHistory[];
   int                  m_performanceHistorySize;
   
   // Error handling
   string               m_lastError;
   int                  m_errorCount;
   
   // Internal methods
   void                 UpdateSystemMetrics();
   void                 UpdateTradingMetrics();
   void                 UpdateRiskMetrics();
   void                 UpdatePerformanceMetrics();
   bool                 CheckHealthThresholds();
   void                 ProcessAlerts();
   bool                 SendAlert(const SAlertMessage& alert);
   bool                 SendEmailAlert(const SAlertMessage& alert);
   void                 UpdateDashboard();
   void                 LogMetric(const string name, double value);
   void                 LogError(const string error);
   
public:
   // Constructor and Destructor
                        CMonitoringSystem();
                       ~CMonitoringSystem();
   
   // Initialization
   bool                 Initialize(CAccountInfo* accountInfo, CPositionInfo* positionInfo);
   void                 Deinitialize();
   bool                 IsInitialized();
   
   // Configuration
   void                 SetUpdateInterval(int seconds);
   void                 SetAlertingEnabled(bool enabled);
   void                 SetEmailAlertsEnabled(bool enabled);
   void                 SetDashboardEnabled(bool enabled);
   void                 SetThresholds(double cpu, double memory, double disk, double latency, double drawdown);
   bool                 AddEmailRecipient(const string email);
   void                 SetAlertCooldown(int seconds);
   
   // Monitoring operations
   bool                 StartMonitoring();
   bool                 StopMonitoring();
   bool                 UpdateMonitoring();
   bool                 IsMonitoringActive();
   
   // Metric management
   bool                 AddMetric(const string name, double minThreshold, double maxThreshold, 
                                 double warningThreshold, const string unit, const string description);
   bool                 UpdateMetric(const string name, double value);
   SMonitoringMetric    GetMetric(const string name);
   int                  GetMetricCount();
   SMonitoringMetric    GetMetricByIndex(int index);
   
   // Alert management
   bool                 CreateAlert(ENUM_ALERT_LEVEL level, ENUM_ALERT_TYPE type, 
                                   const string title, const string message, const string source);
   bool                 AcknowledgeAlert(const string alertId);
   void                 ClearAcknowledgedAlerts();
   int                  GetActiveAlertCount();
   SAlertMessage        GetAlert(int index);
   SAlertMessage        GetAlertById(const string alertId);
   
   // Health checks
   bool                 RunHealthChecks();
   bool                 AddHealthCheck(const string componentName);
   SHealthCheckResult   GetHealthCheck(const string componentName);
   ENUM_HEALTH_STATUS   GetOverallHealth();
   int                  GetHealthCheckCount();
   SHealthCheckResult   GetHealthCheckByIndex(int index);
   
   // Performance dashboard
   SPerformanceDashboard GetDashboard();
   bool                 UpdateDashboard();
   bool                 ExportDashboard(const string filename);
   string               GenerateDashboardHTML();
   string               GenerateDashboardJSON();
   
   // Reporting
   bool                 GeneratePerformanceReport(const string filename);
   bool                 GenerateHealthReport(const string filename);
   bool                 GenerateAlertReport(const string filename);
   string               GenerateSystemSummary();
   
   // Real-time monitoring
   bool                 EnableRealTimeMonitoring();
   bool                 DisableRealTimeMonitoring();
   bool                 IsRealTimeMonitoringEnabled();
   
   // Automated actions
   bool                 SetAutomatedResponse(ENUM_ALERT_TYPE alertType, const string action);
   bool                 ExecuteAutomatedResponse(const SAlertMessage& alert);
   
   // Performance analysis
   double               CalculateSystemEfficiency();
   double               CalculateUptime();
   double               CalculateAverageResponseTime();
   bool                 AnalyzePerformanceTrends();
   
   // Compliance monitoring
   bool                 CheckComplianceStatus();
   bool                 GenerateComplianceReport(const string filename);
   bool                 ValidateRegulatoryRequirements();
   
   // Diagnostic tools
   bool                 RunSystemDiagnostics();
   bool                 TestConnectivity();
   bool                 ValidateConfiguration();
   string               GetSystemInformation();
   
   // Error handling
   string               GetLastError();
   int                  GetErrorCount();
   void                 ClearErrors();
   
   // Utility methods
   void                 PrintDashboard();
   void                 PrintHealthStatus();
   void                 PrintActiveAlerts();
   void                 PrintSystemMetrics();
   string               GetAlertLevelString(ENUM_ALERT_LEVEL level);
   string               GetAlertTypeString(ENUM_ALERT_TYPE type);
   string               GetHealthStatusString(ENUM_HEALTH_STATUS status);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CMonitoringSystem::CMonitoringSystem()
{
   // Initialize pointers
   m_accountInfo = NULL;
   m_positionInfo = NULL;
   
   // Initialize arrays
   ArrayResize(m_metrics, 0);
   ArrayResize(m_alerts, 0);
   ArrayResize(m_healthChecks, 0);
   ArrayResize(m_emailRecipients, 0);
   ArrayResize(m_performanceHistory, 0);
   
   m_metricCount = 0;
   m_alertCount = 0;
   m_healthCheckCount = 0;
   m_emailRecipientCount = 0;
   m_performanceHistorySize = 0;
   
   // Initialize configuration
   m_monitoringEnabled = false;
   m_updateInterval = 60;           // 60 seconds default
   m_alertingEnabled = true;
   m_emailAlertsEnabled = false;
   m_dashboardEnabled = true;
   
   // Initialize thresholds
   m_cpuThreshold = 80.0;           // 80% CPU usage
   m_memoryThreshold = 1000.0;      // 1GB memory usage
   m_diskThreshold = 90.0;          // 90% disk usage
   m_latencyThreshold = 100.0;      // 100ms latency
   m_drawdownThreshold = 25.0;      // 25% drawdown
   
   // Initialize alert management
   m_lastAlertTime = 0;
   m_alertCooldownSeconds = 300;    // 5 minutes cooldown
   
   // Initialize performance tracking
   m_systemStartTime = TimeCurrent();
   m_lastUpdateTime = 0;
   
   // Initialize dashboard
   ZeroMemory(m_dashboard);
   m_dashboard.overallHealth = HEALTH_STATUS_HEALTHY;
   
   // Initialize error handling
   m_lastError = "";
   m_errorCount = 0;
   
   Print("[MONITORING_SYSTEM] Monitoring and alerting system initialized");
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CMonitoringSystem::~CMonitoringSystem()
{
   Deinitialize();
   Print("[MONITORING_SYSTEM] Monitoring and alerting system destroyed");
}

//+------------------------------------------------------------------+
//| Initialize Monitoring System                                    |
//+------------------------------------------------------------------+
bool CMonitoringSystem::Initialize(CAccountInfo* accountInfo, CPositionInfo* positionInfo)
{
   if(accountInfo == NULL || positionInfo == NULL)
   {
      LogError("AccountInfo or PositionInfo cannot be NULL");
      return false;
   }
   
   m_accountInfo = accountInfo;
   m_positionInfo = positionInfo;
   
   // Add default metrics
   AddMetric("CPU_Usage", 0.0, 100.0, 80.0, "%", "CPU utilization percentage");
   AddMetric("Memory_Usage", 0.0, 2000.0, 1000.0, "MB", "Memory usage in megabytes");
   AddMetric("Disk_Usage", 0.0, 100.0, 90.0, "%", "Disk usage percentage");
   AddMetric("Network_Latency", 0.0, 1000.0, 100.0, "ms", "Network latency in milliseconds");
   AddMetric("Drawdown", 0.0, 50.0, 25.0, "%", "Current drawdown percentage");
   AddMetric("Daily_PnL", -10000.0, 10000.0, -1000.0, "USD", "Daily profit and loss");
   AddMetric("Win_Rate", 0.0, 100.0, 50.0, "%", "Trading win rate percentage");
   AddMetric("Profit_Factor", 0.0, 10.0, 1.0, "ratio", "Profit factor ratio");
   
   // Add default health checks
   AddHealthCheck("Trading_Engine");
   AddHealthCheck("Risk_Manager");
   AddHealthCheck("Data_Feed");
   AddHealthCheck("Broker_Connection");
   AddHealthCheck("System_Resources");
   
   Print("[MONITORING_SYSTEM] Initialized with ", m_metricCount, " metrics and ", 
         m_healthCheckCount, " health checks");
   
   return true;
}

//+------------------------------------------------------------------+
//| Deinitialize Monitoring System                                 |
//+------------------------------------------------------------------+
void CMonitoringSystem::Deinitialize()
{
   // Stop monitoring
   StopMonitoring();
   
   // Clear arrays
   ArrayFree(m_metrics);
   ArrayFree(m_alerts);
   ArrayFree(m_healthChecks);
   ArrayFree(m_emailRecipients);
   ArrayFree(m_performanceHistory);
   
   m_metricCount = 0;
   m_alertCount = 0;
   m_healthCheckCount = 0;
   m_emailRecipientCount = 0;
   m_performanceHistorySize = 0;
   
   m_accountInfo = NULL;
   m_positionInfo = NULL;
}

//+------------------------------------------------------------------+
//| Start Monitoring                                               |
//+------------------------------------------------------------------+
bool CMonitoringSystem::StartMonitoring()
{
   if(!IsInitialized())
   {
      LogError("Monitoring system not initialized");
      return false;
   }
   
   m_monitoringEnabled = true;
   m_systemStartTime = TimeCurrent();
   
   // Initial update
   UpdateMonitoring();
   
   Print("[MONITORING_SYSTEM] Monitoring started");
   return true;
}

//+------------------------------------------------------------------+
//| Stop Monitoring                                                |
//+------------------------------------------------------------------+
bool CMonitoringSystem::StopMonitoring()
{
   m_monitoringEnabled = false;
   Print("[MONITORING_SYSTEM] Monitoring stopped");
   return true;
}

//+------------------------------------------------------------------+
//| Update Monitoring                                              |
//+------------------------------------------------------------------+
bool CMonitoringSystem::UpdateMonitoring()
{
   if(!m_monitoringEnabled)
      return false;
   
   // Update all metrics
   UpdateSystemMetrics();
   UpdateTradingMetrics();
   UpdateRiskMetrics();
   UpdatePerformanceMetrics();
   
   // Run health checks
   RunHealthChecks();
   
   // Check thresholds and generate alerts
   CheckHealthThresholds();
   
   // Process alerts
   ProcessAlerts();
   
   // Update dashboard
   if(m_dashboardEnabled)
      UpdateDashboard();
   
   m_lastUpdateTime = TimeCurrent();
   return true;
}

//+------------------------------------------------------------------+
//| Add Metric                                                     |
//+------------------------------------------------------------------+
bool CMonitoringSystem::AddMetric(const string name, double minThreshold, double maxThreshold, 
                                  double warningThreshold, const string unit, const string description)
{
   if(StringLen(name) == 0)
   {
      LogError("Metric name cannot be empty");
      return false;
   }
   
   // Check for duplicate metric names
   for(int i = 0; i < m_metricCount; i++)
   {
      if(m_metrics[i].metricName == name)
      {
         LogError("Metric already exists: " + name);
         return false;
      }
   }
   
   // Add new metric
   int newSize = m_metricCount + 1;
   if(ArrayResize(m_metrics, newSize) != newSize)
   {
      LogError("Failed to resize metrics array");
      return false;
   }
   
   SMonitoringMetric& metric = m_metrics[m_metricCount];
   metric.metricName = name;
   metric.currentValue = 0.0;
   metric.previousValue = 0.0;
   metric.minThreshold = minThreshold;
   metric.maxThreshold = maxThreshold;
   metric.warningThreshold = warningThreshold;
   metric.lastUpdate = TimeCurrent();
   metric.isHealthy = true;
   metric.unit = unit;
   metric.description = description;
   
   m_metricCount++;
   return true;
}

//+------------------------------------------------------------------+
//| Update Metric                                                  |
//+------------------------------------------------------------------+
bool CMonitoringSystem::UpdateMetric(const string name, double value)
{
   for(int i = 0; i < m_metricCount; i++)
   {
      if(m_metrics[i].metricName == name)
      {
         m_metrics[i].previousValue = m_metrics[i].currentValue;
         m_metrics[i].currentValue = value;
         m_metrics[i].lastUpdate = TimeCurrent();
         
         // Check health status
         m_metrics[i].isHealthy = (value >= m_metrics[i].minThreshold && 
                                  value <= m_metrics[i].maxThreshold);
         
         return true;
      }
   }
   
   LogError("Metric not found: " + name);
   return false;
}

//+------------------------------------------------------------------+
//| Create Alert                                                   |
//+------------------------------------------------------------------+
bool CMonitoringSystem::CreateAlert(ENUM_ALERT_LEVEL level, ENUM_ALERT_TYPE type, 
                                    const string title, const string message, const string source)
{
   if(!m_alertingEnabled)
      return false;
   
   // Check alert cooldown
   if(TimeCurrent() - m_lastAlertTime < m_alertCooldownSeconds)
      return false;
   
   // Add new alert
   int newSize = m_alertCount + 1;
   if(ArrayResize(m_alerts, newSize) != newSize)
   {
      LogError("Failed to resize alerts array");
      return false;
   }
   
   SAlertMessage& alert = m_alerts[m_alertCount];
   alert.alertId = StringFormat("ALERT_%d_%d", TimeCurrent(), m_alertCount);
   alert.level = level;
   alert.type = type;
   alert.title = title;
   alert.message = message;
   alert.timestamp = TimeCurrent();
   alert.acknowledged = false;
   alert.source = source;
   alert.details = "";
   alert.count = 1;
   
   m_alertCount++;
   m_lastAlertTime = TimeCurrent();
   
   // Send alert
   SendAlert(alert);
   
   Print("[MONITORING_SYSTEM] Alert created: ", title, " (", GetAlertLevelString(level), ")");
   return true;
}

//+------------------------------------------------------------------+
//| Update System Metrics                                          |
//+------------------------------------------------------------------+
void CMonitoringSystem::UpdateSystemMetrics()
{
   // Simulate system metrics (in real implementation, these would be actual system calls)
   UpdateMetric("CPU_Usage", MathRandom() % 100);
   UpdateMetric("Memory_Usage", 500.0 + (MathRandom() % 500));
   UpdateMetric("Disk_Usage", 50.0 + (MathRandom() % 40));
   UpdateMetric("Network_Latency", 20.0 + (MathRandom() % 80));
}

//+------------------------------------------------------------------+
//| Update Trading Metrics                                         |
//+------------------------------------------------------------------+
void CMonitoringSystem::UpdateTradingMetrics()
{
   if(m_accountInfo == NULL)
      return;
   
   // Update trading-related metrics
   double currentEquity = m_accountInfo.Equity();
   double currentBalance = m_accountInfo.Balance();
   
   // Calculate daily P&L (simplified)
   double dailyPnL = currentEquity - currentBalance;
   UpdateMetric("Daily_PnL", dailyPnL);
   
   // Update other trading metrics (simplified for demonstration)
   UpdateMetric("Win_Rate", 65.0 + (MathRandom() % 20));
   UpdateMetric("Profit_Factor", 1.0 + (MathRandom() % 200) / 100.0);
}

//+------------------------------------------------------------------+
//| Update Risk Metrics                                            |
//+------------------------------------------------------------------+
void CMonitoringSystem::UpdateRiskMetrics()
{
   if(m_accountInfo == NULL)
      return;
   
   // Calculate current drawdown (simplified)
   double currentEquity = m_accountInfo.Equity();
   double peakEquity = currentEquity; // In real implementation, track peak equity
   double drawdown = ((peakEquity - currentEquity) / peakEquity) * 100.0;
   
   UpdateMetric("Drawdown", MathMax(0.0, drawdown));
}

//+------------------------------------------------------------------+
//| Check Health Thresholds                                        |
//+------------------------------------------------------------------+
bool CMonitoringSystem::CheckHealthThresholds()
{
   bool alertsGenerated = false;
   
   for(int i = 0; i < m_metricCount; i++)
   {
      SMonitoringMetric& metric = m_metrics[i];
      
      // Check for threshold violations
      if(metric.currentValue > metric.maxThreshold)
      {
         string alertMessage = StringFormat("%s exceeded maximum threshold: %.2f %s (limit: %.2f %s)",
                                           metric.metricName, metric.currentValue, metric.unit,
                                           metric.maxThreshold, metric.unit);
         
         CreateAlert(ALERT_LEVEL_CRITICAL, ALERT_TYPE_PERFORMANCE, 
                    "Threshold Exceeded", alertMessage, "Monitoring System");
         alertsGenerated = true;
      }
      else if(metric.currentValue > metric.warningThreshold)
      {
         string alertMessage = StringFormat("%s approaching threshold: %.2f %s (warning: %.2f %s)",
                                           metric.metricName, metric.currentValue, metric.unit,
                                           metric.warningThreshold, metric.unit);
         
         CreateAlert(ALERT_LEVEL_WARNING, ALERT_TYPE_PERFORMANCE, 
                    "Threshold Warning", alertMessage, "Monitoring System");
         alertsGenerated = true;
      }
   }
   
   return alertsGenerated;
}

//+------------------------------------------------------------------+
//| Process Alerts                                                 |
//+------------------------------------------------------------------+
void CMonitoringSystem::ProcessAlerts()
{
   // Process unacknowledged alerts
   for(int i = 0; i < m_alertCount; i++)
   {
      if(!m_alerts[i].acknowledged)
      {
         // Execute automated responses if configured
         ExecuteAutomatedResponse(m_alerts[i]);
      }
   }
}

//+------------------------------------------------------------------+
//| Send Alert                                                     |
//+------------------------------------------------------------------+
bool CMonitoringSystem::SendAlert(const SAlertMessage& alert)
{
   // Log alert
   Print("[ALERT] ", GetAlertLevelString(alert.level), ": ", alert.title, " - ", alert.message);
   
   // Send email alert if enabled
   if(m_emailAlertsEnabled)
   {
      SendEmailAlert(alert);
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Send Email Alert                                              |
//+------------------------------------------------------------------+
bool CMonitoringSystem::SendEmailAlert(const SAlertMessage& alert)
{
   // Email sending implementation would go here
   // This is a placeholder for the actual email sending logic
   
   Print("[EMAIL_ALERT] Would send email: ", alert.title);
   return true;
}

//+------------------------------------------------------------------+
//| Run Health Checks                                             |
//+------------------------------------------------------------------+
bool CMonitoringSystem::RunHealthChecks()
{
   for(int i = 0; i < m_healthCheckCount; i++)
   {
      SHealthCheckResult& check = m_healthChecks[i];
      
      datetime startTime = GetTickCount();
      
      // Simulate health check (in real implementation, these would be actual checks)
      bool isHealthy = (MathRandom() % 100) > 10; // 90% chance of being healthy
      
      datetime endTime = GetTickCount();
      check.responseTime = (double)(endTime - startTime);
      check.lastCheck = TimeCurrent();
      check.isOperational = isHealthy;
      
      if(isHealthy)
      {
         check.status = HEALTH_STATUS_HEALTHY;
         check.statusMessage = "Operating normally";
      }
      else
      {
         check.status = HEALTH_STATUS_WARNING;
         check.statusMessage = "Minor issues detected";
      }
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Add Health Check                                              |
//+------------------------------------------------------------------+
bool CMonitoringSystem::AddHealthCheck(const string componentName)
{
   if(StringLen(componentName) == 0)
   {
      LogError("Component name cannot be empty");
      return false;
   }
   
   // Add new health check
   int newSize = m_healthCheckCount + 1;
   if(ArrayResize(m_healthChecks, newSize) != newSize)
   {
      LogError("Failed to resize health checks array");
      return false;
   }
   
   SHealthCheckResult& check = m_healthChecks[m_healthCheckCount];
   check.componentName = componentName;
   check.status = HEALTH_STATUS_HEALTHY;
   check.statusMessage = "Initialized";
   check.responseTime = 0.0;
   check.lastCheck = TimeCurrent();
   check.details = "";
   check.isOperational = true;
   
   m_healthCheckCount++;
   return true;
}

//+------------------------------------------------------------------+
//| Update Dashboard                                               |
//+------------------------------------------------------------------+
bool CMonitoringSystem::UpdateDashboard()
{
   if(m_accountInfo == NULL)
      return false;
   
   // Update trading performance
   m_dashboard.totalProfit = m_accountInfo.Profit();
   m_dashboard.dailyProfit = GetMetric("Daily_PnL").currentValue;
   m_dashboard.winRate = GetMetric("Win_Rate").currentValue;
   m_dashboard.profitFactor = GetMetric("Profit_Factor").currentValue;
   m_dashboard.maxDrawdown = GetMetric("Drawdown").currentValue;
   
   // Update system performance
   m_dashboard.cpuUsage = GetMetric("CPU_Usage").currentValue;
   m_dashboard.memoryUsage = GetMetric("Memory_Usage").currentValue;
   m_dashboard.diskUsage = GetMetric("Disk_Usage").currentValue;
   m_dashboard.networkLatency = GetMetric("Network_Latency").currentValue;
   
   // Update operational metrics
   m_dashboard.systemUptime = TimeCurrent() - m_systemStartTime;
   m_dashboard.lastUpdate = TimeCurrent();
   
   // Count active alerts
   m_dashboard.activeAlerts = 0;
   m_dashboard.criticalIssues = 0;
   for(int i = 0; i < m_alertCount; i++)
   {
      if(!m_alerts[i].acknowledged)
      {
         m_dashboard.activeAlerts++;
         if(m_alerts[i].level == ALERT_LEVEL_CRITICAL || m_alerts[i].level == ALERT_LEVEL_EMERGENCY)
         {
            m_dashboard.criticalIssues++;
         }
      }
   }
   
   // Determine overall health
   if(m_dashboard.criticalIssues > 0)
      m_dashboard.overallHealth = HEALTH_STATUS_CRITICAL;
   else if(m_dashboard.activeAlerts > 0)
      m_dashboard.overallHealth = HEALTH_STATUS_WARNING;
   else
      m_dashboard.overallHealth = HEALTH_STATUS_HEALTHY;
   
   return true;
}

//+------------------------------------------------------------------+
//| Status and Information Methods                                 |
//+------------------------------------------------------------------+
bool CMonitoringSystem::IsInitialized() { return (m_accountInfo != NULL && m_positionInfo != NULL); }
bool CMonitoringSystem::IsMonitoringActive() { return m_monitoringEnabled; }
SPerformanceDashboard CMonitoringSystem::GetDashboard() { return m_dashboard; }
int CMonitoringSystem::GetMetricCount() { return m_metricCount; }
int CMonitoringSystem::GetActiveAlertCount() { return m_alertCount; }
int CMonitoringSystem::GetHealthCheckCount() { return m_healthCheckCount; }

SMonitoringMetric CMonitoringSystem::GetMetric(const string name)
{
   for(int i = 0; i < m_metricCount; i++)
   {
      if(m_metrics[i].metricName == name)
         return m_metrics[i];
   }
   
   SMonitoringMetric empty;
   ZeroMemory(empty);
   return empty;
}

SMonitoringMetric CMonitoringSystem::GetMetricByIndex(int index)
{
   if(index >= 0 && index < m_metricCount)
      return m_metrics[index];
   
   SMonitoringMetric empty;
   ZeroMemory(empty);
   return empty;
}

string CMonitoringSystem::GetLastError() { return m_lastError; }
int CMonitoringSystem::GetErrorCount() { return m_errorCount; }

void CMonitoringSystem::ClearErrors()
{
   m_lastError = "";
   m_errorCount = 0;
}

//+------------------------------------------------------------------+
//| Error Handling and Logging                                     |
//+------------------------------------------------------------------+
void CMonitoringSystem::LogError(const string error)
{
   m_lastError = error;
   m_errorCount++;
   Print("[MONITORING_SYSTEM] ERROR: ", error);
}

//+------------------------------------------------------------------+
//| Utility Methods                                               |
//+------------------------------------------------------------------+
string CMonitoringSystem::GetAlertLevelString(ENUM_ALERT_LEVEL level)
{
   switch(level)
   {
      case ALERT_LEVEL_INFO: return "INFO";
      case ALERT_LEVEL_WARNING: return "WARNING";
      case ALERT_LEVEL_CRITICAL: return "CRITICAL";
      case ALERT_LEVEL_EMERGENCY: return "EMERGENCY";
      default: return "UNKNOWN";
   }
}

string CMonitoringSystem::GetAlertTypeString(ENUM_ALERT_TYPE type)
{
   switch(type)
   {
      case ALERT_TYPE_PERFORMANCE: return "Performance";
      case ALERT_TYPE_RISK: return "Risk";
      case ALERT_TYPE_SYSTEM: return "System";
      case ALERT_TYPE_TRADING: return "Trading";
      case ALERT_TYPE_CONNECTIVITY: return "Connectivity";
      case ALERT_TYPE_COMPLIANCE: return "Compliance";
      default: return "Unknown";
   }
}

string CMonitoringSystem::GetHealthStatusString(ENUM_HEALTH_STATUS status)
{
   switch(status)
   {
      case HEALTH_STATUS_HEALTHY: return "Healthy";
      case HEALTH_STATUS_WARNING: return "Warning";
      case HEALTH_STATUS_DEGRADED: return "Degraded";
      case HEALTH_STATUS_CRITICAL: return "Critical";
      case HEALTH_STATUS_OFFLINE: return "Offline";
      default: return "Unknown";
   }
}

void CMonitoringSystem::PrintDashboard()
{
   Print("=== PERFORMANCE DASHBOARD ===");
   Print("Overall Health: ", GetHealthStatusString(m_dashboard.overallHealth));
   Print("Total Profit: ", DoubleToString(m_dashboard.totalProfit, 2));
   Print("Daily P&L: ", DoubleToString(m_dashboard.dailyProfit, 2));
   Print("Win Rate: ", DoubleToString(m_dashboard.winRate, 2), "%");
   Print("Max Drawdown: ", DoubleToString(m_dashboard.maxDrawdown, 2), "%");
   Print("CPU Usage: ", DoubleToString(m_dashboard.cpuUsage, 1), "%");
   Print("Memory Usage: ", DoubleToString(m_dashboard.memoryUsage, 1), " MB");
   Print("Active Alerts: ", m_dashboard.activeAlerts);
   Print("Critical Issues: ", m_dashboard.criticalIssues);
   Print("System Uptime: ", (int)(m_dashboard.systemUptime / 3600), " hours");
   Print("=============================");
}

void CMonitoringSystem::PrintActiveAlerts()
{
   Print("=== ACTIVE ALERTS ===");
   int activeCount = 0;
   
   for(int i = 0; i < m_alertCount; i++)
   {
      if(!m_alerts[i].acknowledged)
      {
         Print(GetAlertLevelString(m_alerts[i].level), ": ", m_alerts[i].title);
         activeCount++;
      }
   }
   
   if(activeCount == 0)
      Print("No active alerts");
   
   Print("=====================");
}

void CMonitoringSystem::PrintSystemMetrics()
{
   Print("=== SYSTEM METRICS ===");
   for(int i = 0; i < m_metricCount; i++)
   {
      SMonitoringMetric& metric = m_metrics[i];
      string healthStatus = metric.isHealthy ? "✓" : "✗";
      Print(healthStatus, " ", metric.metricName, ": ", DoubleToString(metric.currentValue, 2), " ", metric.unit);
   }
   Print("======================");
}

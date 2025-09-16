//+------------------------------------------------------------------+
//|                            HealthMonitoringData.mqh            |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| System health monitoring data structures and definitions        |
//+------------------------------------------------------------------+

#ifndef HEALTH_MONITORING_DATA_MQH
#define HEALTH_MONITORING_DATA_MQH

//+------------------------------------------------------------------+
//| Health Status Enumeration                                      |
//+------------------------------------------------------------------+
enum ENUM_HEALTH_STATUS
{
    HEALTH_EXCELLENT,               // Excellent health (90-100%)
    HEALTH_GOOD,                    // Good health (70-89%)
    HEALTH_FAIR,                    // Fair health (50-69%)
    HEALTH_POOR,                    // Poor health (30-49%)
    HEALTH_CRITICAL,                // Critical health (10-29%)
    HEALTH_FAILING,                 // Failing health (0-9%)
    HEALTH_UNKNOWN                  // Unknown health status
};

//+------------------------------------------------------------------+
//| Health Check Type Enumeration                                  |
//+------------------------------------------------------------------+
enum ENUM_HEALTH_CHECK_TYPE
{
    CHECK_COMPONENT_STATUS,         // Component status check
    CHECK_PERFORMANCE_METRICS,      // Performance metrics check
    CHECK_RESOURCE_UTILIZATION,     // Resource utilization check
    CHECK_ERROR_RATES,              // Error rate check
    CHECK_CONNECTIVITY,             // Connectivity check
    CHECK_DATA_INTEGRITY,           // Data integrity check
    CHECK_SECURITY,                 // Security check
    CHECK_CONFIGURATION,            // Configuration check
    CHECK_DEPENDENCIES,             // Dependency check
    CHECK_CUSTOM                    // Custom health check
};

//+------------------------------------------------------------------+
//| Alert Severity Enumeration                                     |
//+------------------------------------------------------------------+
enum ENUM_ALERT_SEVERITY
{
    SEVERITY_INFO,                  // Informational alert
    SEVERITY_WARNING,               // Warning alert
    SEVERITY_ERROR,                 // Error alert
    SEVERITY_CRITICAL,              // Critical alert
    SEVERITY_EMERGENCY              // Emergency alert
};

//+------------------------------------------------------------------+
//| Component Health Status                                        |
//+------------------------------------------------------------------+
struct SComponentHealthStatus
{
    string                componentName;        // Component name
    string                componentId;          // Component ID
    ENUM_HEALTH_STATUS   healthStatus;         // Overall health status
    double                healthScore;          // Health score (0-100)
    
    // Status details
    bool                  isOnline;             // Component online
    bool                  isResponding;         // Component responding
    bool                  isOperational;        // Component operational
    datetime              lastHeartbeat;        // Last heartbeat time
    double                responseTime;         // Response time (ms)
    
    // Performance metrics
    double                cpuUsage;             // CPU usage (%)
    double                memoryUsage;          // Memory usage (MB)
    double                diskUsage;            // Disk usage (MB)
    double                networkUsage;         // Network usage (KB/s)
    int                   threadCount;          // Active threads
    int                   connectionCount;      // Active connections
    
    // Error metrics
    int                   errorCount;           // Error count
    int                   warningCount;         // Warning count
    double                errorRate;            // Error rate (%)
    datetime              lastError;            // Last error time
    string                lastErrorMessage;     // Last error message
    
    // Availability metrics
    double                uptime;               // Uptime (hours)
    double                availability;         // Availability (%)
    int                   restartCount;         // Restart count
    datetime              lastRestart;          // Last restart time
    
    // Dependency status
    bool                  dependenciesHealthy;  // Dependencies healthy
    int                   unhealthyDependencies; // Unhealthy dependency count
    
    // Thresholds and limits
    double                cpuThreshold;         // CPU threshold (%)
    double                memoryThreshold;      // Memory threshold (MB)
    double                errorRateThreshold;   // Error rate threshold (%)
    double                responseTimeThreshold; // Response time threshold (ms)
    
    datetime              lastUpdate;           // Last update time
    bool                  isValid;              // Status validity
};

//+------------------------------------------------------------------+
//| Health Check Definition                                        |
//+------------------------------------------------------------------+
struct SHealthCheck
{
    string                checkId;              // Unique check ID
    string                checkName;            // Check name
    string                description;          // Check description
    ENUM_HEALTH_CHECK_TYPE checkType;          // Check type
    string                targetComponent;      // Target component
    
    // Check configuration
    bool                  isEnabled;            // Check enabled
    int                   intervalSeconds;      // Check interval
    double                timeoutSeconds;       // Check timeout
    int                   retryCount;           // Retry count on failure
    double                retryDelay;           // Retry delay (seconds)
    
    // Thresholds
    double                warningThreshold;     // Warning threshold
    double                criticalThreshold;    // Critical threshold
    string                thresholdUnit;        // Threshold unit
    
    // Check logic
    string                checkFunction;        // Check function name
    string                checkParameters;      // Check parameters
    string                expectedResult;       // Expected result
    string                validationRule;       // Validation rule
    
    // Status
    ENUM_HEALTH_STATUS   lastStatus;           // Last check status
    datetime              lastCheckTime;        // Last check time
    datetime              nextCheckTime;        // Next check time
    double                lastValue;            // Last measured value
    string                lastResult;           // Last check result
    
    // Statistics
    int                   totalChecks;          // Total checks performed
    int                   successfulChecks;     // Successful checks
    int                   failedChecks;         // Failed checks
    double                averageResponseTime;  // Average response time
    
    datetime              createdTime;          // Creation time
    bool                  isValid;              // Check validity
};

//+------------------------------------------------------------------+
//| Health Alert                                                   |
//+------------------------------------------------------------------+
struct SHealthAlert
{
    string                alertId;              // Unique alert ID
    string                alertName;            // Alert name
    string                description;          // Alert description
    ENUM_ALERT_SEVERITY  severity;             // Alert severity
    
    // Source information
    string                sourceComponent;      // Source component
    string                sourceCheck;          // Source health check
    string                metricName;           // Metric name
    double                currentValue;         // Current value
    double                thresholdValue;       // Threshold value
    
    // Alert details
    string                alertMessage;         // Alert message
    string                recommendedAction;    // Recommended action
    string                alertCategory;        // Alert category
    string                tags;                 // Alert tags
    
    // Timing
    datetime              alertTime;            // Alert time
    datetime              firstOccurrence;     // First occurrence
    datetime              lastOccurrence;      // Last occurrence
    int                   occurrenceCount;     // Occurrence count
    
    // Status
    bool                  isActive;             // Alert active
    bool                  isAcknowledged;       // Alert acknowledged
    datetime              acknowledgedTime;     // Acknowledgment time
    string                acknowledgedBy;       // Acknowledged by
    bool                  isResolved;           // Alert resolved
    datetime              resolvedTime;         // Resolution time
    
    // Escalation
    bool                  isEscalated;          // Alert escalated
    datetime              escalationTime;       // Escalation time
    int                   escalationLevel;      // Escalation level
    
    // Notification
    bool                  notificationSent;    // Notification sent
    datetime              notificationTime;    // Notification time
    string                notificationChannels; // Notification channels
    
    bool                  isValid;              // Alert validity
};

//+------------------------------------------------------------------+
//| System Health Summary                                          |
//+------------------------------------------------------------------+
struct SSystemHealthSummary
{
    ENUM_HEALTH_STATUS   overallHealth;        // Overall system health
    double                overallHealthScore;   // Overall health score (0-100)
    
    // Component summary
    int                   totalComponents;      // Total components
    int                   healthyComponents;    // Healthy components
    int                   unhealthyComponents;  // Unhealthy components
    int                   offlineComponents;    // Offline components
    
    // Health distribution
    int                   excellentComponents;  // Excellent health
    int                   goodComponents;       // Good health
    int                   fairComponents;       // Fair health
    int                   poorComponents;       // Poor health
    int                   criticalComponents;   // Critical health
    int                   failingComponents;    // Failing health
    
    // Alert summary
    int                   totalAlerts;          // Total alerts
    int                   activeAlerts;         // Active alerts
    int                   criticalAlerts;       // Critical alerts
    int                   warningAlerts;        // Warning alerts
    int                   infoAlerts;           // Info alerts
    
    // Performance summary
    double                averageCpuUsage;      // Average CPU usage
    double                averageMemoryUsage;   // Average memory usage
    double                averageResponseTime;  // Average response time
    double                systemUptime;         // System uptime (hours)
    double                systemAvailability;   // System availability (%)
    
    // Trend indicators
    bool                  healthImproving;      // Health improving
    bool                  healthDegrading;      // Health degrading
    double                healthTrend;          // Health trend (-1 to 1)
    
    datetime              lastUpdate;           // Last update time
    bool                  isValid;              // Summary validity
};

//+------------------------------------------------------------------+
//| Health Monitoring Configuration                                |
//+------------------------------------------------------------------+
struct SHealthMonitoringConfig
{
    bool                  enableHealthMonitoring; // Enable health monitoring
    
    // Check intervals
    int                   defaultCheckInterval; // Default check interval (seconds)
    int                   quickCheckInterval;   // Quick check interval (seconds)
    int                   deepCheckInterval;    // Deep check interval (seconds)
    
    // Thresholds
    double                healthWarningThreshold; // Health warning threshold (%)
    double                healthCriticalThreshold; // Health critical threshold (%)
    double                cpuWarningThreshold;  // CPU warning threshold (%)
    double                cpuCriticalThreshold; // CPU critical threshold (%)
    double                memoryWarningThreshold; // Memory warning threshold (%)
    double                memoryCriticalThreshold; // Memory critical threshold (%)
    double                responseTimeWarningThreshold; // Response time warning (ms)
    double                responseTimeCriticalThreshold; // Response time critical (ms)
    double                errorRateWarningThreshold; // Error rate warning (%)
    double                errorRateCriticalThreshold; // Error rate critical (%)
    
    // Alert settings
    bool                  enableAlerts;         // Enable alerts
    bool                  enableEmailAlerts;   // Enable email alerts
    bool                  enableSmsAlerts;      // Enable SMS alerts
    bool                  enableLogAlerts;      // Enable log alerts
    int                   alertCooldownMinutes; // Alert cooldown period
    int                   maxAlertsPerHour;     // Maximum alerts per hour
    
    // Escalation settings
    bool                  enableEscalation;     // Enable alert escalation
    int                   escalationDelayMinutes; // Escalation delay
    int                   maxEscalationLevels;  // Maximum escalation levels
    
    // Recovery settings
    bool                  enableAutoRecovery;   // Enable auto recovery
    int                   recoveryAttempts;     // Recovery attempts
    double                recoveryDelay;        // Recovery delay (seconds)
    
    // Data retention
    int                   healthDataRetentionDays; // Health data retention
    int                   alertRetentionDays;   // Alert retention
    bool                  enableDataArchiving;  // Enable data archiving
    
    // Performance settings
    bool                  enablePerformanceMonitoring; // Enable performance monitoring
    bool                  enableResourceMonitoring; // Enable resource monitoring
    bool                  enableTrendAnalysis;  // Enable trend analysis
    
    // Reporting settings
    bool                  enableHealthReports;  // Enable health reports
    int                   reportGenerationInterval; // Report interval (hours)
    bool                  enableDashboard;      // Enable health dashboard
    
    datetime              lastUpdate;           // Last update time
    bool                  isValid;              // Configuration validity
};

//+------------------------------------------------------------------+
//| Health Monitoring Statistics                                   |
//+------------------------------------------------------------------+
struct SHealthMonitoringStatistics
{
    // Check statistics
    int                   totalChecksPerformed; // Total checks performed
    int                   successfulChecks;     // Successful checks
    int                   failedChecks;         // Failed checks
    int                   timeoutChecks;        // Timeout checks
    double                averageCheckTime;     // Average check time (ms)
    
    // Alert statistics
    int                   totalAlertsGenerated; // Total alerts generated
    int                   criticalAlertsGenerated; // Critical alerts
    int                   warningAlertsGenerated; // Warning alerts
    int                   alertsResolved;       // Alerts resolved
    int                   alertsEscalated;      // Alerts escalated
    double                averageResolutionTime; // Average resolution time (hours)
    
    // Component statistics
    int                   componentsMonitored;  // Components monitored
    int                   healthyComponentsAvg; // Average healthy components
    double                systemUptimeTotal;    // Total system uptime (hours)
    double                systemAvailabilityAvg; // Average system availability (%)
    
    // Performance statistics
    double                peakCpuUsage;         // Peak CPU usage (%)
    double                peakMemoryUsage;      // Peak memory usage (MB)
    double                peakResponseTime;     // Peak response time (ms)
    int                   performanceIncidents; // Performance incidents
    
    // Recovery statistics
    int                   autoRecoveryAttempts; // Auto recovery attempts
    int                   successfulRecoveries; // Successful recoveries
    int                   failedRecoveries;     // Failed recoveries
    double                averageRecoveryTime;  // Average recovery time (minutes)
    
    // Trend statistics
    double                healthTrendLast24h;   // Health trend last 24h
    double                healthTrendLastWeek;  // Health trend last week
    double                performanceTrendLast24h; // Performance trend last 24h
    
    datetime              monitoringStartTime;  // Monitoring start time
    datetime              lastUpdate;           // Last update time
    bool                  isValid;              // Statistics validity
};

//+------------------------------------------------------------------+
//| Health Check Result                                           |
//+------------------------------------------------------------------+
struct SHealthCheckResult
{
    string                checkId;              // Check ID
    string                componentName;        // Component name
    ENUM_HEALTH_STATUS   status;               // Check status
    double                value;                // Measured value
    string                unit;                 // Value unit
    string                message;              // Result message
    
    // Timing
    datetime              checkTime;            // Check time
    double                responseTime;         // Response time (ms)
    
    // Comparison
    double                warningThreshold;     // Warning threshold
    double                criticalThreshold;    // Critical threshold
    bool                  thresholdExceeded;    // Threshold exceeded
    
    // Additional data
    string                additionalData;       // Additional data (JSON)
    string                recommendations;      // Recommendations
    
    bool                  isValid;              // Result validity
};

#endif // HEALTH_MONITORING_DATA_MQH
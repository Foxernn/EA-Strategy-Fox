//+------------------------------------------------------------------+
//|                              SystemIntegrationData.mqh         |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| System integration data structures and definitions              |
//+------------------------------------------------------------------+

#ifndef SYSTEM_INTEGRATION_DATA_MQH
#define SYSTEM_INTEGRATION_DATA_MQH

//+------------------------------------------------------------------+
//| System Component Enumeration                                   |
//+------------------------------------------------------------------+
enum ENUM_SYSTEM_COMPONENT
{
    COMPONENT_GHOST_TRADING,        // Ghost Trading System
    COMPONENT_MULTI_TIMEFRAME,      // Multi-Timeframe Analysis
    COMPONENT_PATTERN_RECOGNITION,  // Pattern Recognition
    COMPONENT_MARKET_REGIME,        // Market Regime Detection
    COMPONENT_PARAMETER_OPTIMIZATION, // Dynamic Parameter Optimization
    COMPONENT_CORRELATION_FILTER,   // Correlation-Based Filtering
    COMPONENT_PERFORMANCE_DASHBOARD, // Real-Time Dashboard
    COMPONENT_ADVANCED_METRICS,     // Advanced Metrics Engine
    COMPONENT_TRADE_ANALYSIS,       // Trade Analysis System
    COMPONENT_PERFORMANCE_VISUALIZATION, // Performance Visualization
    COMPONENT_BENCHMARK_COMPARISON, // Benchmark Comparison
    COMPONENT_POSITION_SIZING,      // Advanced Position Sizing
    COMPONENT_PORTFOLIO_RISK,       // Portfolio Risk Management
    COMPONENT_DYNAMIC_HEDGING,      // Dynamic Hedging System
    COMPONENT_RISK_OPTIMIZATION,    // Risk-Adjusted Optimization
    COMPONENT_STRESS_TESTING,       // Stress Testing Engine
    COMPONENT_MAIN_TRADING_ENGINE,  // Main Trading Engine
    COMPONENT_LOGGER,               // Logging System
    COMPONENT_CONFIG_MANAGER,       // Configuration Manager
    COMPONENT_EVENT_MANAGER         // Event Manager
};

//+------------------------------------------------------------------+
//| Component Status Enumeration                                   |
//+------------------------------------------------------------------+
enum ENUM_COMPONENT_STATUS
{
    STATUS_UNINITIALIZED,           // Component not initialized
    STATUS_INITIALIZING,            // Component initializing
    STATUS_READY,                   // Component ready for operation
    STATUS_RUNNING,                 // Component actively running
    STATUS_PAUSED,                  // Component paused
    STATUS_ERROR,                   // Component in error state
    STATUS_STOPPING,                // Component stopping
    STATUS_STOPPED,                 // Component stopped
    STATUS_MAINTENANCE,             // Component in maintenance mode
    STATUS_DEGRADED                 // Component running with degraded performance
};

//+------------------------------------------------------------------+
//| System Component Information                                   |
//+------------------------------------------------------------------+
struct SSystemComponentInfo
{
    ENUM_SYSTEM_COMPONENT componentType;    // Component type
    string                componentName;     // Component name
    string                componentVersion;  // Component version
    string                description;       // Component description
    
    // Status information
    ENUM_COMPONENT_STATUS status;           // Current status
    datetime              lastStatusChange; // Last status change time
    string                statusMessage;    // Status message
    
    // Performance metrics
    double                cpuUsage;         // CPU usage percentage
    double                memoryUsage;      // Memory usage (MB)
    int                   threadCount;      // Number of threads
    double                responseTime;     // Average response time (ms)
    
    // Health metrics
    bool                  isHealthy;        // Component health status
    double                healthScore;      // Health score (0-100)
    int                   errorCount;       // Error count
    int                   warningCount;     // Warning count
    
    // Dependency information
    ENUM_SYSTEM_COMPONENT dependencies[10]; // Component dependencies
    int                   dependencyCount;  // Number of dependencies
    bool                  dependenciesMet;  // All dependencies satisfied
    
    // Configuration
    bool                  isEnabled;        // Component enabled
    bool                  isRequired;       // Component required for system operation
    int                   priority;         // Component priority (1-10)
    
    // Statistics
    datetime              startTime;        // Component start time
    datetime              lastUpdate;       // Last update time
    int                   updateCount;      // Number of updates
    double                uptime;           // Component uptime (hours)
    
    bool                  isValid;          // Component info valid
};

//+------------------------------------------------------------------+
//| System Coordination Message                                    |
//+------------------------------------------------------------------+
struct SSystemMessage
{
    string                messageId;        // Unique message ID
    ENUM_SYSTEM_COMPONENT sourceComponent; // Source component
    ENUM_SYSTEM_COMPONENT targetComponent; // Target component
    string                messageType;      // Message type
    string                messageContent;   // Message content
    
    // Priority and routing
    int                   priority;         // Message priority (1-10)
    bool                  isBroadcast;      // Broadcast to all components
    bool                  requiresResponse; // Response required
    string                responseId;       // Response message ID
    
    // Timing
    datetime              timestamp;        // Message timestamp
    datetime              expiryTime;       // Message expiry time
    int                   retryCount;       // Retry count
    int                   maxRetries;       // Maximum retries
    
    // Status
    bool                  isProcessed;      // Message processed
    bool                  isDelivered;      // Message delivered
    string                processingResult; // Processing result
    
    bool                  isValid;          // Message valid
};

//+------------------------------------------------------------------+
//| System Orchestration Rule                                      |
//+------------------------------------------------------------------+
struct SOrchestrationRule
{
    string                ruleId;           // Unique rule ID
    string                ruleName;         // Rule name
    string                description;      // Rule description
    
    // Trigger conditions
    string                triggerEvent;     // Trigger event type
    ENUM_SYSTEM_COMPONENT triggerComponent; // Trigger component
    string                triggerCondition; // Trigger condition
    
    // Actions
    string                actionType;       // Action type
    ENUM_SYSTEM_COMPONENT targetComponents[10]; // Target components
    int                   targetCount;      // Number of targets
    string                actionParameters; // Action parameters
    
    // Execution settings
    bool                  isEnabled;        // Rule enabled
    int                   priority;         // Rule priority
    bool                  isRepeatable;     // Rule can repeat
    int                   maxExecutions;    // Maximum executions
    int                   executionCount;   // Current execution count
    
    // Timing
    datetime              lastExecution;    // Last execution time
    double                executionInterval; // Minimum interval between executions
    
    bool                  isValid;          // Rule valid
};

//+------------------------------------------------------------------+
//| System Performance Metrics                                     |
//+------------------------------------------------------------------+
struct SSystemPerformanceMetrics
{
    // Overall system metrics
    double                overallCpuUsage;  // Overall CPU usage
    double                overallMemoryUsage; // Overall memory usage
    double                systemResponseTime; // System response time
    double                systemThroughput;  // System throughput
    
    // Component metrics
    int                   activeComponents;  // Number of active components
    int                   healthyComponents; // Number of healthy components
    int                   errorComponents;   // Number of components with errors
    double                averageHealthScore; // Average health score
    
    // Message processing metrics
    int                   messagesProcessed; // Messages processed
    int                   messagesPending;   // Messages pending
    int                   messagesFailures;  // Message failures
    double                averageMessageTime; // Average message processing time
    
    // System stability
    double                systemUptime;     // System uptime (hours)
    int                   systemRestarts;   // Number of system restarts
    int                   componentFailures; // Component failures
    double                stabilityScore;   // System stability score
    
    // Resource utilization
    double                diskUsage;        // Disk usage (MB)
    double                networkUsage;     // Network usage (KB/s)
    int                   openConnections;  // Open connections
    int                   activeThreads;    // Active threads
    
    datetime              lastUpdate;       // Last update time
    bool                  isValid;          // Metrics valid
};

//+------------------------------------------------------------------+
//| Master System Configuration                                    |
//+------------------------------------------------------------------+
struct SMasterSystemConfig
{
    bool                  enableSystemController; // Enable master controller
    
    // Component management
    bool                  autoStartComponents;  // Auto-start components
    bool                  autoRestartOnFailure; // Auto-restart failed components
    int                   maxRestartAttempts;   // Maximum restart attempts
    double                restartDelay;         // Delay between restart attempts
    
    // Health monitoring
    bool                  enableHealthMonitoring; // Enable health monitoring
    int                   healthCheckInterval;  // Health check interval (seconds)
    double                healthThreshold;      // Health threshold for alerts
    bool                  enableAutoRecovery;   // Enable automatic recovery
    
    // Message processing
    int                   messageQueueSize;     // Message queue size
    int                   messageProcessingThreads; // Processing threads
    double                messageTimeout;       // Message timeout (seconds)
    bool                  enableMessageLogging; // Enable message logging
    
    // Performance monitoring
    bool                  enablePerformanceMonitoring; // Enable performance monitoring
    int                   performanceUpdateInterval; // Update interval (seconds)
    bool                  enableResourceMonitoring; // Enable resource monitoring
    
    // Orchestration
    bool                  enableOrchestration;  // Enable orchestration
    int                   maxConcurrentRules;   // Maximum concurrent rules
    bool                  enableRuleLogging;    // Enable rule logging
    
    // Error handling
    bool                  enableErrorRecovery;  // Enable error recovery
    int                   maxErrorsBeforeShutdown; // Max errors before shutdown
    bool                  enableEmergencyMode;  // Enable emergency mode
    
    // Logging and debugging
    bool                  enableDebugMode;      // Enable debug mode
    bool                  enableVerboseLogging; // Enable verbose logging
    string                logLevel;             // Log level
    
    datetime              lastUpdate;           // Last update time
    bool                  isValid;              // Configuration valid
};

//+------------------------------------------------------------------+
//| System Integration Statistics                                  |
//+------------------------------------------------------------------+
struct SSystemIntegrationStatistics
{
    // System lifecycle
    datetime              systemStartTime;     // System start time
    datetime              lastRestart;         // Last restart time
    int                   totalRestarts;       // Total restarts
    double                totalUptime;         // Total uptime (hours)
    
    // Component statistics
    int                   componentsInitialized; // Components initialized
    int                   componentFailures;    // Component failures
    int                   componentRecoveries;  // Component recoveries
    double                averageStartupTime;   // Average startup time
    
    // Message statistics
    int                   totalMessages;       // Total messages processed
    int                   successfulMessages;  // Successful messages
    int                   failedMessages;      // Failed messages
    double                averageMessageLatency; // Average message latency
    
    // Performance statistics
    double                peakCpuUsage;        // Peak CPU usage
    double                peakMemoryUsage;     // Peak memory usage
    double                averageResponseTime; // Average response time
    
    // Error statistics
    int                   totalErrors;         // Total errors
    int                   criticalErrors;      // Critical errors
    int                   warningsGenerated;   // Warnings generated
    int                   errorsRecovered;     // Errors recovered
    
    // Orchestration statistics
    int                   rulesExecuted;       // Rules executed
    int                   rulesSuccessful;     // Successful rule executions
    int                   rulesFailed;         // Failed rule executions
    
    datetime              lastUpdate;          // Last update time
    bool                  isValid;             // Statistics valid
};

#endif // SYSTEM_INTEGRATION_DATA_MQH
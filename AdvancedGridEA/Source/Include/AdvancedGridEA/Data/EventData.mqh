//+------------------------------------------------------------------+
//|                                    EventData.mqh               |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Event-driven architecture data structures and definitions       |
//+------------------------------------------------------------------+

#ifndef EVENT_DATA_MQH
#define EVENT_DATA_MQH

//+------------------------------------------------------------------+
//| Event Type Enumeration                                         |
//+------------------------------------------------------------------+
enum ENUM_EVENT_TYPE
{
    EVENT_SYSTEM_STARTUP,           // System startup event
    EVENT_SYSTEM_SHUTDOWN,          // System shutdown event
    EVENT_COMPONENT_STARTED,        // Component started
    EVENT_COMPONENT_STOPPED,        // Component stopped
    EVENT_COMPONENT_ERROR,          // Component error
    EVENT_CONFIGURATION_CHANGED,    // Configuration changed
    EVENT_MARKET_DATA_UPDATE,       // Market data update
    EVENT_TRADE_SIGNAL,             // Trading signal generated
    EVENT_TRADE_EXECUTED,           // Trade executed
    EVENT_TRADE_CLOSED,             // Trade closed
    EVENT_RISK_ALERT,               // Risk management alert
    EVENT_PERFORMANCE_UPDATE,       // Performance metrics update
    EVENT_GHOST_TRADE_COMPLETED,    // Ghost trade completed
    EVENT_PATTERN_DETECTED,         // Pattern detected
    EVENT_REGIME_CHANGE,            // Market regime change
    EVENT_OPTIMIZATION_COMPLETED,   // Optimization completed
    EVENT_STRESS_TEST_COMPLETED,    // Stress test completed
    EVENT_BACKUP_COMPLETED,         // Backup completed
    EVENT_SYNC_COMPLETED,           // Synchronization completed
    EVENT_HEALTH_CHECK,             // Health check event
    EVENT_CUSTOM                    // Custom event type
};

//+------------------------------------------------------------------+
//| Event Priority Enumeration                                     |
//+------------------------------------------------------------------+
enum ENUM_EVENT_PRIORITY
{
    PRIORITY_LOWEST = 1,            // Lowest priority
    PRIORITY_LOW = 3,               // Low priority
    PRIORITY_NORMAL = 5,            // Normal priority
    PRIORITY_HIGH = 7,              // High priority
    PRIORITY_HIGHEST = 9,           // Highest priority
    PRIORITY_CRITICAL = 10          // Critical priority
};

//+------------------------------------------------------------------+
//| Event Processing Status Enumeration                            |
//+------------------------------------------------------------------+
enum ENUM_EVENT_STATUS
{
    STATUS_PENDING,                 // Event pending processing
    STATUS_PROCESSING,              // Event being processed
    STATUS_COMPLETED,               // Event processing completed
    STATUS_FAILED,                  // Event processing failed
    STATUS_CANCELLED,               // Event processing cancelled
    STATUS_TIMEOUT,                 // Event processing timed out
    STATUS_RETRY                    // Event scheduled for retry
};

//+------------------------------------------------------------------+
//| System Event                                                   |
//+------------------------------------------------------------------+
struct SSystemEvent
{
    string                eventId;              // Unique event identifier
    ENUM_EVENT_TYPE      eventType;            // Event type
    string                eventName;            // Event name
    string                description;          // Event description
    ENUM_EVENT_PRIORITY  priority;             // Event priority
    
    // Source information
    string                sourceComponent;      // Source component
    string                sourceFunction;       // Source function
    string                sourceContext;        // Source context
    
    // Event data
    string                eventData;            // Event data (JSON format)
    string                metadata;             // Additional metadata
    string                tags;                 // Event tags
    
    // Timing information
    datetime              timestamp;            // Event timestamp
    datetime              scheduledTime;        // Scheduled execution time
    datetime              expiryTime;           // Event expiry time
    int                   timeToLive;           // Time to live (seconds)
    
    // Processing information
    ENUM_EVENT_STATUS    status;               // Processing status
    datetime              processingStartTime;  // Processing start time
    datetime              processingEndTime;    // Processing end time
    double                processingDuration;   // Processing duration (ms)
    
    // Retry and error handling
    int                   retryCount;           // Current retry count
    int                   maxRetries;           // Maximum retry attempts
    double                retryDelay;           // Retry delay (seconds)
    string                errorMessage;         // Error message if failed
    
    // Correlation and causation
    string                correlationId;        // Correlation ID
    string                causationId;          // Causation ID (parent event)
    string                childEvents[20];      // Child event IDs
    int                   childEventCount;      // Number of child events
    
    // Routing and delivery
    string                targetHandlers[10];   // Target event handlers
    int                   targetHandlerCount;   // Number of target handlers
    bool                  isBroadcast;          // Broadcast to all handlers
    
    // Acknowledgment
    bool                  requiresAck;          // Requires acknowledgment
    bool                  isAcknowledged;       // Event acknowledged
    datetime              ackTime;              // Acknowledgment time
    string                ackBy;                // Acknowledged by
    
    bool                  isValid;              // Event validity flag
};

//+------------------------------------------------------------------+
//| Event Handler Registration                                     |
//+------------------------------------------------------------------+
struct SEventHandler
{
    string                handlerId;            // Unique handler ID
    string                handlerName;          // Handler name
    string                componentName;        // Component name
    string                description;          // Handler description
    
    // Event filtering
    ENUM_EVENT_TYPE      eventTypes[20];       // Event types to handle
    int                   eventTypeCount;       // Number of event types
    string                eventPatterns[10];    // Event name patterns
    int                   eventPatternCount;    // Number of patterns
    ENUM_EVENT_PRIORITY  minPriority;          // Minimum priority to handle
    
    // Handler configuration
    bool                  isActive;             // Handler active
    bool                  isAsync;              // Asynchronous processing
    int                   maxConcurrentEvents;  // Max concurrent events
    int                   queueSize;            // Event queue size
    double                timeoutSeconds;       // Processing timeout
    
    // Callback information
    string                callbackFunction;     // Callback function name
    string                callbackParameters;   // Callback parameters
    
    // Performance settings
    bool                  enableBatching;       // Enable event batching
    int                   batchSize;            // Batch size
    double                batchTimeout;         // Batch timeout (seconds)
    
    // Error handling
    bool                  enableRetry;          // Enable retry on failure
    int                   maxRetries;           // Maximum retries
    double                retryDelay;           // Retry delay (seconds)
    string                errorHandler;         // Error handler function
    
    // Statistics
    int                   eventsProcessed;      // Events processed
    int                   eventsSuccessful;     // Successful events
    int                   eventsFailed;         // Failed events
    double                averageProcessingTime; // Average processing time
    datetime              lastEventTime;        // Last event time
    
    datetime              registrationTime;     // Registration time
    bool                  isValid;              // Handler validity
};

//+------------------------------------------------------------------+
//| Event Workflow Definition                                      |
//+------------------------------------------------------------------+
struct SEventWorkflow
{
    string                workflowId;           // Unique workflow ID
    string                workflowName;         // Workflow name
    string                description;          // Workflow description
    string                version;              // Workflow version
    
    // Trigger configuration
    ENUM_EVENT_TYPE      triggerEventType;     // Trigger event type
    string                triggerEventPattern;  // Trigger event pattern
    string                triggerCondition;     // Trigger condition
    
    // Workflow steps
    string                stepIds[50];          // Step IDs
    string                stepNames[50];        // Step names
    string                stepHandlers[50];     // Step handlers
    string                stepConditions[50];   // Step conditions
    int                   stepCount;            // Number of steps
    
    // Flow control
    bool                  isSequential;         // Sequential execution
    bool                  allowParallel;        // Allow parallel execution
    bool                  stopOnError;          // Stop on first error
    double                timeoutSeconds;       // Workflow timeout
    
    // Compensation and rollback
    bool                  enableCompensation;   // Enable compensation
    string                compensationSteps[50]; // Compensation steps
    int                   compensationStepCount; // Number of compensation steps
    
    // State management
    bool                  isStateful;           // Stateful workflow
    string                stateStorage;         // State storage location
    
    // Monitoring
    bool                  enableMonitoring;     // Enable monitoring
    bool                  enableLogging;        // Enable logging
    string                logLevel;             // Log level
    
    // Execution statistics
    int                   executionCount;       // Execution count
    int                   successfulExecutions; // Successful executions
    int                   failedExecutions;     // Failed executions
    double                averageExecutionTime; // Average execution time
    
    datetime              createdTime;          // Creation time
    datetime              lastModified;         // Last modification time
    bool                  isActive;             // Workflow active
    bool                  isValid;              // Workflow validity
};

//+------------------------------------------------------------------+
//| Event Aggregation Rule                                        |
//+------------------------------------------------------------------+
struct SEventAggregationRule
{
    string                ruleId;               // Unique rule ID
    string                ruleName;             // Rule name
    string                description;          // Rule description
    
    // Aggregation criteria
    ENUM_EVENT_TYPE      eventType;            // Event type to aggregate
    string                eventPattern;         // Event pattern
    string                groupByFields[10];    // Fields to group by
    int                   groupByFieldCount;    // Number of group fields
    
    // Time window
    int                   windowSizeSeconds;    // Time window size
    int                   slidingWindowSeconds; // Sliding window size
    bool                  isFixedWindow;        // Fixed time window
    
    // Aggregation functions
    string                aggregationFunctions[10]; // Aggregation functions
    int                   aggregationFunctionCount; // Number of functions
    
    // Trigger conditions
    int                   minEventCount;        // Minimum event count
    int                   maxEventCount;        // Maximum event count
    double                thresholdValue;       // Threshold value
    string                triggerCondition;     // Trigger condition
    
    // Output configuration
    string                outputEventType;      // Output event type
    string                outputEventName;      // Output event name
    string                outputTemplate;       // Output template
    
    // Rule state
    bool                  isActive;             // Rule active
    datetime              lastTriggered;        // Last triggered time
    int                   triggerCount;         // Trigger count
    
    datetime              createdTime;          // Creation time
    bool                  isValid;              // Rule validity
};

//+------------------------------------------------------------------+
//| Event Processing Statistics                                    |
//+------------------------------------------------------------------+
struct SEventProcessingStatistics
{
    // Event statistics
    int                   totalEvents;          // Total events processed
    int                   pendingEvents;        // Pending events
    int                   processingEvents;     // Currently processing
    int                   completedEvents;      // Completed events
    int                   failedEvents;         // Failed events
    int                   cancelledEvents;      // Cancelled events
    
    // Performance metrics
    double                averageProcessingTime; // Average processing time (ms)
    double                maxProcessingTime;    // Maximum processing time (ms)
    double                minProcessingTime;    // Minimum processing time (ms)
    double                throughput;           // Events per second
    double                peakThroughput;       // Peak throughput
    
    // Handler statistics
    int                   activeHandlers;       // Active handlers
    int                   totalHandlers;        // Total handlers
    int                   busyHandlers;         // Busy handlers
    
    // Workflow statistics
    int                   activeWorkflows;      // Active workflows
    int                   totalWorkflows;       // Total workflows
    int                   workflowExecutions;   // Workflow executions
    int                   workflowFailures;     // Workflow failures
    
    // Queue statistics
    int                   queueSize;            // Current queue size
    int                   maxQueueSize;         // Maximum queue size
    double                averageQueueTime;     // Average queue time (ms)
    
    // Error statistics
    int                   totalErrors;          // Total errors
    int                   timeoutErrors;        // Timeout errors
    int                   retryAttempts;        // Retry attempts
    int                   deadLetterEvents;     // Dead letter events
    
    // Resource utilization
    double                cpuUsage;             // CPU usage (%)
    double                memoryUsage;          // Memory usage (MB)
    int                   threadCount;          // Active threads
    
    datetime              lastUpdate;           // Last update time
    datetime              startTime;            // Statistics start time
    bool                  isValid;              // Statistics validity
};

//+------------------------------------------------------------------+
//| Event Architecture Configuration                               |
//+------------------------------------------------------------------+
struct SEventArchitectureConfig
{
    bool                  enableEventProcessing; // Enable event processing
    
    // Queue configuration
    int                   maxQueueSize;         // Maximum queue size
    int                   processingThreads;    // Number of processing threads
    bool                  enablePriorityQueue;  // Enable priority queue
    
    // Performance settings
    int                   batchSize;            // Event batch size
    double                batchTimeout;         // Batch timeout (seconds)
    bool                  enableAsyncProcessing; // Enable async processing
    int                   maxConcurrentEvents;  // Max concurrent events
    
    // Retry and error handling
    bool                  enableRetry;          // Enable retry mechanism
    int                   defaultMaxRetries;    // Default max retries
    double                defaultRetryDelay;    // Default retry delay
    bool                  enableDeadLetterQueue; // Enable dead letter queue
    
    // Workflow settings
    bool                  enableWorkflows;      // Enable workflows
    int                   maxWorkflowSteps;     // Maximum workflow steps
    double                workflowTimeout;      // Workflow timeout (seconds)
    bool                  enableWorkflowState;  // Enable workflow state
    
    // Aggregation settings
    bool                  enableAggregation;    // Enable event aggregation
    int                   maxAggregationRules;  // Maximum aggregation rules
    int                   defaultWindowSize;    // Default window size (seconds)
    
    // Monitoring and logging
    bool                  enableEventLogging;   // Enable event logging
    bool                  enablePerformanceMonitoring; // Enable performance monitoring
    string                logLevel;             // Log level
    bool                  enableEventTracing;   // Enable event tracing
    
    // Security settings
    bool                  enableEventValidation; // Enable event validation
    bool                  enableHandlerAuth;    // Enable handler authentication
    bool                  enableEventEncryption; // Enable event encryption
    
    datetime              lastUpdate;           // Last update time
    bool                  isValid;              // Configuration validity
};

#endif // EVENT_DATA_MQH
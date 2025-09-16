//+------------------------------------------------------------------+
//|                                CommunicationData.mqh           |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Component communication framework data structures               |
//+------------------------------------------------------------------+

#ifndef COMMUNICATION_DATA_MQH
#define COMMUNICATION_DATA_MQH

//+------------------------------------------------------------------+
//| Message Type Enumeration                                       |
//+------------------------------------------------------------------+
enum ENUM_MESSAGE_TYPE
{
    MSG_SYSTEM_COMMAND,             // System command message
    MSG_DATA_UPDATE,                // Data update notification
    MSG_STATUS_REPORT,              // Component status report
    MSG_ERROR_NOTIFICATION,         // Error notification
    MSG_PERFORMANCE_METRICS,        // Performance metrics
    MSG_CONFIGURATION_CHANGE,       // Configuration change
    MSG_TRADE_SIGNAL,               // Trading signal
    MSG_RISK_ALERT,                 // Risk management alert
    MSG_MARKET_DATA,                // Market data update
    MSG_ANALYSIS_RESULT,            // Analysis result
    MSG_OPTIMIZATION_REQUEST,       // Optimization request
    MSG_HEALTH_CHECK,               // Health check ping
    MSG_SHUTDOWN_REQUEST,           // Shutdown request
    MSG_RESTART_REQUEST,            // Restart request
    MSG_SYNCHRONIZATION             // Data synchronization
};

//+------------------------------------------------------------------+
//| Message Priority Enumeration                                   |
//+------------------------------------------------------------------+
enum ENUM_MESSAGE_PRIORITY
{
    PRIORITY_LOW = 1,               // Low priority
    PRIORITY_NORMAL = 5,            // Normal priority
    PRIORITY_HIGH = 8,              // High priority
    PRIORITY_CRITICAL = 10          // Critical priority
};

//+------------------------------------------------------------------+
//| Event Bus Message                                              |
//+------------------------------------------------------------------+
struct SEventBusMessage
{
    string                messageId;        // Unique message identifier
    ENUM_MESSAGE_TYPE    messageType;      // Message type
    ENUM_MESSAGE_PRIORITY priority;        // Message priority
    
    // Source and destination
    string                sourceComponent;  // Source component name
    string                targetComponent;  // Target component name
    bool                  isBroadcast;      // Broadcast to all components
    
    // Message content
    string                eventName;        // Event name
    string                payload;          // Message payload (JSON format)
    string                metadata;         // Additional metadata
    
    // Routing and delivery
    string                routingKey;       // Message routing key
    string                correlationId;    // Correlation ID for request/response
    string                replyTo;          // Reply-to address
    bool                  requiresAck;      // Requires acknowledgment
    
    // Timing and lifecycle
    datetime              timestamp;        // Message timestamp
    datetime              expiryTime;       // Message expiry time
    int                   timeToLive;       // Time to live (seconds)
    int                   retryCount;       // Current retry count
    int                   maxRetries;       // Maximum retry attempts
    
    // Processing status
    bool                  isProcessed;      // Message processed
    bool                  isDelivered;      // Message delivered
    bool                  isAcknowledged;   // Message acknowledged
    string                processingResult; // Processing result
    string                errorMessage;     // Error message if failed
    
    // Performance tracking
    datetime              createdTime;      // Message creation time
    datetime              sentTime;         // Message sent time
    datetime              receivedTime;     // Message received time
    datetime              processedTime;    // Message processed time
    
    bool                  isValid;          // Message validity flag
};

//+------------------------------------------------------------------+
//| Event Subscription                                             |
//+------------------------------------------------------------------+
struct SEventSubscription
{
    string                subscriptionId;   // Unique subscription ID
    string                subscriberName;   // Subscriber component name
    string                eventPattern;     // Event pattern to match
    ENUM_MESSAGE_TYPE    messageTypes[10]; // Message types to subscribe to
    int                   messageTypeCount; // Number of message types
    
    // Filtering
    string                filterExpression; // Filter expression
    bool                  enableFiltering;  // Enable message filtering
    
    // Delivery options
    bool                  guaranteedDelivery; // Guaranteed delivery
    bool                  inOrder;          // In-order delivery
    int                   maxQueueSize;     // Maximum queue size
    
    // Callback information
    string                callbackFunction; // Callback function name
    bool                  isActive;         // Subscription active
    
    // Statistics
    int                   messagesReceived; // Messages received
    int                   messagesProcessed; // Messages processed
    int                   messagesFailed;   // Messages failed
    datetime              lastMessage;      // Last message time
    
    datetime              createdTime;      // Subscription creation time
    bool                  isValid;          // Subscription validity
};

//+------------------------------------------------------------------+
//| Data Flow Configuration                                        |
//+------------------------------------------------------------------+
struct SDataFlowConfig
{
    string                flowName;         // Data flow name
    string                sourceComponent;  // Source component
    string                targetComponent;  // Target component
    string                dataType;         // Data type being transferred
    
    // Flow characteristics
    bool                  isRealTime;       // Real-time data flow
    bool                  isBidirectional;  // Bidirectional flow
    bool                  requiresTransformation; // Data transformation required
    string                transformationRule; // Transformation rule
    
    // Quality of service
    int                   maxLatency;       // Maximum latency (ms)
    double                minThroughput;    // Minimum throughput (msg/sec)
    bool                  guaranteedDelivery; // Guaranteed delivery
    bool                  exactlyOnce;      // Exactly-once delivery
    
    // Buffering and batching
    bool                  enableBuffering;  // Enable buffering
    int                   bufferSize;       // Buffer size
    bool                  enableBatching;   // Enable batching
    int                   batchSize;        // Batch size
    int                   batchTimeout;     // Batch timeout (ms)
    
    // Error handling
    bool                  enableRetry;      // Enable retry on failure
    int                   maxRetries;       // Maximum retries
    double                retryDelay;       // Retry delay (seconds)
    string                deadLetterQueue;  // Dead letter queue
    
    // Monitoring
    bool                  enableMonitoring; // Enable flow monitoring
    bool                  enableMetrics;    // Enable metrics collection
    
    datetime              lastUpdate;       // Last update time
    bool                  isActive;         // Flow active
    bool                  isValid;          // Configuration valid
};

//+------------------------------------------------------------------+
//| Communication Channel                                          |
//+------------------------------------------------------------------+
struct SCommunicationChannel
{
    string                channelId;        // Unique channel ID
    string                channelName;      // Channel name
    string                description;      // Channel description
    
    // Channel configuration
    string                channelType;      // Channel type (queue, topic, etc.)
    bool                  isPersistent;     // Persistent channel
    bool                  isDurable;        // Durable channel
    int                   maxCapacity;      // Maximum capacity
    
    // Participants
    string                publishers[20];   // Publisher components
    int                   publisherCount;   // Number of publishers
    string                subscribers[20];  // Subscriber components
    int                   subscriberCount;  // Number of subscribers
    
    // Message handling
    bool                  enableOrdering;   // Message ordering
    bool                  enableDeduplication; // Message deduplication
    bool                  enableCompression; // Message compression
    string                serializationFormat; // Serialization format
    
    // Security
    bool                  requiresAuthentication; // Authentication required
    bool                  enableEncryption; // Message encryption
    string                accessControlList; // Access control list
    
    // Performance settings
    int                   messageTimeout;   // Message timeout (ms)
    int                   connectionTimeout; // Connection timeout (ms)
    int                   heartbeatInterval; // Heartbeat interval (ms)
    
    // Statistics
    int                   totalMessages;    // Total messages processed
    int                   activeConnections; // Active connections
    double                averageLatency;   // Average message latency
    double                throughput;       // Messages per second
    
    datetime              createdTime;      // Channel creation time
    datetime              lastActivity;     // Last activity time
    bool                  isActive;         // Channel active
    bool                  isValid;          // Channel valid
};

//+------------------------------------------------------------------+
//| Message Router Configuration                                   |
//+------------------------------------------------------------------+
struct SMessageRouterConfig
{
    bool                  enableRouting;    // Enable message routing
    
    // Routing strategies
    string                defaultRoutingStrategy; // Default routing strategy
    bool                  enableLoadBalancing; // Enable load balancing
    string                loadBalancingAlgorithm; // Load balancing algorithm
    
    // Routing rules
    string                routingRules[50];  // Routing rules
    int                   routingRuleCount;  // Number of routing rules
    
    // Performance settings
    int                   routingThreads;    // Number of routing threads
    int                   maxConcurrentRoutes; // Maximum concurrent routes
    bool                  enableAsyncRouting; // Enable asynchronous routing
    
    // Failover and redundancy
    bool                  enableFailover;    // Enable failover
    string                backupRoutes[10];  // Backup routes
    int                   backupRouteCount;  // Number of backup routes
    
    // Monitoring and logging
    bool                  enableRouteLogging; // Enable route logging
    bool                  enableMetrics;     // Enable routing metrics
    
    datetime              lastUpdate;        // Last update time
    bool                  isValid;           // Configuration valid
};

//+------------------------------------------------------------------+
//| Communication Statistics                                       |
//+------------------------------------------------------------------+
struct SCommunicationStatistics
{
    // Message statistics
    int                   totalMessagesSent; // Total messages sent
    int                   totalMessagesReceived; // Total messages received
    int                   totalMessagesProcessed; // Total messages processed
    int                   totalMessagesFailed; // Total messages failed
    
    // Performance metrics
    double                averageLatency;    // Average message latency (ms)
    double                maxLatency;        // Maximum latency (ms)
    double                minLatency;        // Minimum latency (ms)
    double                throughput;        // Messages per second
    double                peakThroughput;    // Peak throughput
    
    // Channel statistics
    int                   activeChannels;    // Active channels
    int                   totalChannels;     // Total channels
    int                   activeSubscriptions; // Active subscriptions
    int                   totalSubscriptions; // Total subscriptions
    
    // Error statistics
    int                   connectionErrors;  // Connection errors
    int                   timeoutErrors;     // Timeout errors
    int                   routingErrors;     // Routing errors
    int                   serializationErrors; // Serialization errors
    
    // Resource utilization
    double                memoryUsage;       // Memory usage (MB)
    double                cpuUsage;          // CPU usage (%)
    int                   threadCount;       // Active threads
    int                   connectionCount;   // Active connections
    
    // Quality metrics
    double                deliveryRate;      // Message delivery rate (%)
    double                acknowledgmentRate; // Acknowledgment rate (%)
    double                duplicateRate;     // Duplicate message rate (%)
    
    datetime              lastUpdate;        // Last update time
    datetime              startTime;         // Statistics start time
    bool                  isValid;           // Statistics valid
};

#endif // COMMUNICATION_DATA_MQH
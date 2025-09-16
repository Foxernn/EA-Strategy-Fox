//+------------------------------------------------------------------+
//|                      ComponentCommunicationFramework.mqh       |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Inter-component messaging system with event buses and data flow |
//+------------------------------------------------------------------+

#ifndef COMPONENT_COMMUNICATION_FRAMEWORK_MQH
#define COMPONENT_COMMUNICATION_FRAMEWORK_MQH

#include "..\Data\CommunicationData.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Component Communication Framework Class                        |
//+------------------------------------------------------------------+
class CComponentCommunicationFramework
{
private:
    CLogger*              m_logger;
    SMessageRouterConfig  m_routerConfig;
    SCommunicationStatistics m_statistics;
    
    // Event bus and messaging
    SEventBusMessage      m_messageQueue[2000];
    int                   m_messageCount;
    int                   m_messageHead;
    int                   m_messageTail;
    
    // Subscriptions
    SEventSubscription    m_subscriptions[100];
    int                   m_subscriptionCount;
    
    // Communication channels
    SCommunicationChannel m_channels[50];
    int                   m_channelCount;
    
    // Data flows
    SDataFlowConfig      m_dataFlows[100];
    int                   m_dataFlowCount;
    
    // Message routing
    string                m_routingTable[1000][3]; // [pattern, component, priority]
    int                   m_routingEntryCount;
    
public:
                         CComponentCommunicationFramework(CLogger* logger);
                        ~CComponentCommunicationFramework();
    
    bool                  Initialize();
    void                  Update();
    void                  Shutdown();
    
    // Message publishing and subscription
    bool                  PublishMessage(const SEventBusMessage &message);
    bool                  PublishEvent(const string &eventName, const string &payload, 
                                     const string &sourceComponent, ENUM_MESSAGE_PRIORITY priority = PRIORITY_NORMAL);
    bool                  BroadcastMessage(const SEventBusMessage &message);
    string                Subscribe(const string &componentName, const string &eventPattern, 
                                  const string &callbackFunction);
    bool                  Unsubscribe(const string &subscriptionId);
    
    // Message processing
    void                  ProcessMessages();
    void                  ProcessMessage(const SEventBusMessage &message);
    void                  DeliverMessage(const SEventBusMessage &message, const string &targetComponent);
    void                  HandleMessageFailure(const SEventBusMessage &message, const string &error);
    
    // Channel management
    string                CreateChannel(const string &channelName, const string &channelType, 
                                      bool isPersistent = false, int maxCapacity = 1000);
    bool                  DeleteChannel(const string &channelId);
    bool                  JoinChannel(const string &channelId, const string &componentName, bool asPublisher = true);
    bool                  LeaveChannel(const string &channelId, const string &componentName);
    
    // Data flow management
    string                CreateDataFlow(const string &flowName, const string &sourceComponent, 
                                       const string &targetComponent, const string &dataType);
    bool                  ConfigureDataFlow(const string &flowName, const SDataFlowConfig &config);
    bool                  StartDataFlow(const string &flowName);
    bool                  StopDataFlow(const string &flowName);
    void                  ProcessDataFlows();
    
    // Message routing
    void                  AddRoutingRule(const string &pattern, const string &targetComponent, int priority = 5);
    void                  RemoveRoutingRule(const string &pattern);
    string                RouteMessage(const SEventBusMessage &message);
    void                  UpdateRoutingTable();
    
    // Request-response pattern
    string                SendRequest(const string &targetComponent, const string &requestType, 
                                    const string &payload, int timeoutMs = 5000);
    bool                  SendResponse(const string &correlationId, const string &response, 
                                     const string &targetComponent);
    
    // Event aggregation and filtering
    void                  ProcessEventAggregation();
    bool                  FilterMessage(const SEventBusMessage &message, const SEventSubscription &subscription);
    void                  AggregateEvents(const string &eventType, int windowSizeMs = 1000);
    
    // Quality of service
    void                  EnsureMessageDelivery(const SEventBusMessage &message);
    void                  HandleMessageTimeout(const SEventBusMessage &message);
    void                  RetryFailedMessage(const SEventBusMessage &message);
    void                  SendToDeadLetterQueue(const SEventBusMessage &message);
    
    // Performance optimization
    void                  OptimizeMessageRouting();
    void                  BalanceChannelLoad();
    void                  CompressMessages(bool enable = true);
    void                  EnableMessageBatching(bool enable = true, int batchSize = 10);
    
    // Monitoring and diagnostics
    void                  UpdateStatistics();
    void                  MonitorChannelHealth();
    void                  DiagnosePerformanceIssues();
    string                GetChannelStatus(const string &channelId);
    string                GetSubscriptionStatus(const string &subscriptionId);
    
    // Serialization and deserialization
    string                SerializeMessage(const SEventBusMessage &message);
    bool                  DeserializeMessage(const string &data, SEventBusMessage &message);
    string                SerializePayload(const string &data, const string &format = "JSON");
    string                DeserializePayload(const string &data, const string &format = "JSON");
    
    // Security and validation
    bool                  ValidateMessage(const SEventBusMessage &message);
    bool                  AuthenticateComponent(const string &componentName);
    bool                  AuthorizeAccess(const string &componentName, const string &resource);
    void                  EncryptMessage(SEventBusMessage &message);
    void                  DecryptMessage(SEventBusMessage &message);
    
    // Getters
    SCommunicationStatistics GetStatistics() const { return m_statistics; }
    int                   GetActiveChannelCount() const { return m_channelCount; }
    int                   GetActiveSubscriptionCount() const { return m_subscriptionCount; }
    int                   GetPendingMessageCount() const { return m_messageCount; }
    
    // Configuration
    void                  SetRouterConfiguration(const SMessageRouterConfig &config);
    SMessageRouterConfig  GetRouterConfiguration() const { return m_routerConfig; }
    
private:
    void                  InitializeConfiguration();
    void                  InitializeDefaultChannels();
    void                  InitializeRoutingTable();
    
    // Message queue management
    bool                  EnqueueMessage(const SEventBusMessage &message);
    bool                  DequeueMessage(SEventBusMessage &message);
    bool                  IsMessageQueueFull();
    bool                  IsMessageQueueEmpty();
    void                  PrioritizeMessageQueue();
    
    // Subscription management
    int                   FindSubscriptionIndex(const string &subscriptionId);
    bool                  MatchesSubscription(const SEventBusMessage &message, const SEventSubscription &subscription);
    void                  NotifySubscribers(const SEventBusMessage &message);
    
    // Channel management helpers
    int                   FindChannelIndex(const string &channelId);
    SCommunicationChannel* GetChannel(const string &channelId);
    void                  UpdateChannelStatistics(const string &channelId);
    
    // Data flow helpers
    int                   FindDataFlowIndex(const string &flowName);
    SDataFlowConfig*     GetDataFlow(const string &flowName);
    void                  ProcessDataFlowMessage(const SDataFlowConfig &flow, const SEventBusMessage &message);
    
    // Utility methods
    string                GenerateMessageId();
    string                GenerateSubscriptionId();
    string                GenerateChannelId();
    datetime              GetCurrentTimestamp();
    bool                  IsMessageExpired(const SEventBusMessage &message);
    void                  LogCommunicationEvent(const string &event, const string &details);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CComponentCommunicationFramework::CComponentCommunicationFramework(CLogger* logger)
{
    m_logger = logger;
    m_messageCount = 0;
    m_messageHead = 0;
    m_messageTail = 0;
    m_subscriptionCount = 0;
    m_channelCount = 0;
    m_dataFlowCount = 0;
    m_routingEntryCount = 0;
    
    // Initialize structures
    ZeroMemory(m_statistics);
    
    InitializeConfiguration();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CComponentCommunicationFramework::~CComponentCommunicationFramework()
{
    Shutdown();
}

//+------------------------------------------------------------------+
//| Initialize Framework                                           |
//+------------------------------------------------------------------+
bool CComponentCommunicationFramework::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Component Communication Framework - Invalid logger");
        return false;
    }
    
    m_logger.Info("Initializing Component Communication Framework...");
    
    // Initialize default channels
    InitializeDefaultChannels();
    
    // Initialize routing table
    InitializeRoutingTable();
    
    // Reset statistics
    ZeroMemory(m_statistics);
    m_statistics.startTime = TimeCurrent();
    
    m_logger.Info(StringFormat("Component Communication Framework initialized - Channels: %d, Routes: %d",
                              m_channelCount, m_routingEntryCount));
    
    LogCommunicationEvent("FRAMEWORK_INITIALIZED", "Communication framework ready for operation");
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CComponentCommunicationFramework::InitializeConfiguration()
{
    m_routerConfig.enableRouting = true;
    m_routerConfig.defaultRoutingStrategy = "round_robin";
    m_routerConfig.enableLoadBalancing = true;
    m_routerConfig.loadBalancingAlgorithm = "least_connections";
    m_routerConfig.routingThreads = 2;
    m_routerConfig.maxConcurrentRoutes = 100;
    m_routerConfig.enableAsyncRouting = true;
    m_routerConfig.enableFailover = true;
    m_routerConfig.enableRouteLogging = true;
    m_routerConfig.enableMetrics = true;
    m_routerConfig.lastUpdate = TimeCurrent();
    m_routerConfig.isValid = true;
}

//+------------------------------------------------------------------+
//| Publish Message                                               |
//+------------------------------------------------------------------+
bool CComponentCommunicationFramework::PublishMessage(const SEventBusMessage &message)
{
    if(!ValidateMessage(message))
    {
        m_logger.Warning("Invalid message rejected");
        return false;
    }
    
    // Enqueue message
    if(!EnqueueMessage(message))
    {
        m_logger.Error("Failed to enqueue message - queue full");
        m_statistics.totalMessagesFailed++;
        return false;
    }
    
    m_statistics.totalMessagesSent++;
    
    LogCommunicationEvent("MESSAGE_PUBLISHED", 
                         StringFormat("Type: %s, Source: %s, Target: %s", 
                                    EnumToString(message.messageType), 
                                    message.sourceComponent, 
                                    message.targetComponent));
    
    return true;
}

//+------------------------------------------------------------------+
//| Publish Event                                                 |
//+------------------------------------------------------------------+
bool CComponentCommunicationFramework::PublishEvent(const string &eventName, const string &payload, 
                                                   const string &sourceComponent, ENUM_MESSAGE_PRIORITY priority)
{
    SEventBusMessage message;
    ZeroMemory(message);
    
    message.messageId = GenerateMessageId();
    message.messageType = MSG_DATA_UPDATE;
    message.priority = priority;
    message.sourceComponent = sourceComponent;
    message.isBroadcast = true;
    message.eventName = eventName;
    message.payload = payload;
    message.timestamp = GetCurrentTimestamp();
    message.createdTime = message.timestamp;
    message.timeToLive = 300; // 5 minutes
    message.expiryTime = message.timestamp + message.timeToLive;
    message.maxRetries = 3;
    message.isValid = true;
    
    return PublishMessage(message);
}

//+------------------------------------------------------------------+
//| Subscribe to Events                                           |
//+------------------------------------------------------------------+
string CComponentCommunicationFramework::Subscribe(const string &componentName, const string &eventPattern, 
                                                  const string &callbackFunction)
{
    if(m_subscriptionCount >= 100)
    {
        m_logger.Error("Maximum subscriptions reached");
        return "";
    }
    
    SEventSubscription subscription;
    ZeroMemory(subscription);
    
    subscription.subscriptionId = GenerateSubscriptionId();
    subscription.subscriberName = componentName;
    subscription.eventPattern = eventPattern;
    subscription.callbackFunction = callbackFunction;
    subscription.enableFiltering = false;
    subscription.guaranteedDelivery = true;
    subscription.inOrder = false;
    subscription.maxQueueSize = 100;
    subscription.isActive = true;
    subscription.createdTime = GetCurrentTimestamp();
    subscription.isValid = true;
    
    m_subscriptions[m_subscriptionCount] = subscription;
    m_subscriptionCount++;
    
    m_statistics.totalSubscriptions++;
    m_statistics.activeSubscriptions++;
    
    LogCommunicationEvent("SUBSCRIPTION_CREATED", 
                         StringFormat("Component: %s, Pattern: %s, ID: %s", 
                                    componentName, eventPattern, subscription.subscriptionId));
    
    return subscription.subscriptionId;
}

//+------------------------------------------------------------------+
//| Process Messages                                              |
//+------------------------------------------------------------------+
void CComponentCommunicationFramework::ProcessMessages()
{
    datetime startTime = TimeCurrent();
    int processedCount = 0;
    
    // Process messages in priority order
    PrioritizeMessageQueue();
    
    // Process up to 50 messages per cycle to avoid blocking
    while(!IsMessageQueueEmpty() && processedCount < 50)
    {
        SEventBusMessage message;
        if(DequeueMessage(message))
        {
            ProcessMessage(message);
            processedCount++;
        }
    }
    
    if(processedCount > 0)
    {
        double processingTime = TimeCurrent() - startTime;
        m_statistics.totalMessagesProcessed += processedCount;
        
        // Update average latency
        if(m_statistics.totalMessagesProcessed > 0)
        {
            m_statistics.averageLatency = (m_statistics.averageLatency * (m_statistics.totalMessagesProcessed - processedCount) + 
                                         processingTime * 1000.0) / m_statistics.totalMessagesProcessed;
        }
    }
}

//+------------------------------------------------------------------+
//| Process Individual Message                                     |
//+------------------------------------------------------------------+
void CComponentCommunicationFramework::ProcessMessage(const SEventBusMessage &message)
{
    // Check if message has expired
    if(IsMessageExpired(message))
    {
        LogCommunicationEvent("MESSAGE_EXPIRED", StringFormat("ID: %s", message.messageId));
        return;
    }
    
    // Route message to appropriate component(s)
    if(message.isBroadcast)
    {
        NotifySubscribers(message);
    }
    else
    {
        string targetComponent = message.targetComponent;
        if(targetComponent == "")
        {
            targetComponent = RouteMessage(message);
        }
        
        if(targetComponent != "")
        {
            DeliverMessage(message, targetComponent);
        }
        else
        {
            HandleMessageFailure(message, "No route found");
        }
    }
}

//+------------------------------------------------------------------+
//| Create Communication Channel                                   |
//+------------------------------------------------------------------+
string CComponentCommunicationFramework::CreateChannel(const string &channelName, const string &channelType, 
                                                      bool isPersistent, int maxCapacity)
{
    if(m_channelCount >= 50)
    {
        m_logger.Error("Maximum channels reached");
        return "";
    }
    
    SCommunicationChannel channel;
    ZeroMemory(channel);
    
    channel.channelId = GenerateChannelId();
    channel.channelName = channelName;
    channel.description = "Communication channel: " + channelName;
    channel.channelType = channelType;
    channel.isPersistent = isPersistent;
    channel.isDurable = isPersistent;
    channel.maxCapacity = maxCapacity;
    channel.enableOrdering = true;
    channel.enableDeduplication = true;
    channel.enableCompression = false;
    channel.serializationFormat = "JSON";
    channel.requiresAuthentication = false;
    channel.enableEncryption = false;
    channel.messageTimeout = 30000; // 30 seconds
    channel.connectionTimeout = 10000; // 10 seconds
    channel.heartbeatInterval = 60000; // 1 minute
    channel.createdTime = GetCurrentTimestamp();
    channel.lastActivity = channel.createdTime;
    channel.isActive = true;
    channel.isValid = true;
    
    m_channels[m_channelCount] = channel;
    m_channelCount++;
    
    m_statistics.totalChannels++;
    m_statistics.activeChannels++;
    
    LogCommunicationEvent("CHANNEL_CREATED", 
                         StringFormat("Name: %s, Type: %s, ID: %s", 
                                    channelName, channelType, channel.channelId));
    
    return channel.channelId;
}

//+------------------------------------------------------------------+
//| Helper Methods                                                 |
//+------------------------------------------------------------------+

bool CComponentCommunicationFramework::EnqueueMessage(const SEventBusMessage &message)
{
    if(IsMessageQueueFull())
        return false;
    
    m_messageQueue[m_messageTail] = message;
    m_messageTail = (m_messageTail + 1) % 2000;
    m_messageCount++;
    
    return true;
}

bool CComponentCommunicationFramework::DequeueMessage(SEventBusMessage &message)
{
    if(IsMessageQueueEmpty())
        return false;
    
    message = m_messageQueue[m_messageHead];
    m_messageHead = (m_messageHead + 1) % 2000;
    m_messageCount--;
    
    return true;
}

bool CComponentCommunicationFramework::IsMessageQueueFull()
{
    return m_messageCount >= 2000;
}

bool CComponentCommunicationFramework::IsMessageQueueEmpty()
{
    return m_messageCount == 0;
}

string CComponentCommunicationFramework::GenerateMessageId()
{
    static int messageCounter = 0;
    messageCounter++;
    return StringFormat("MSG_%d_%d", TimeCurrent(), messageCounter);
}

string CComponentCommunicationFramework::GenerateSubscriptionId()
{
    static int subscriptionCounter = 0;
    subscriptionCounter++;
    return StringFormat("SUB_%d_%d", TimeCurrent(), subscriptionCounter);
}

string CComponentCommunicationFramework::GenerateChannelId()
{
    static int channelCounter = 0;
    channelCounter++;
    return StringFormat("CH_%d_%d", TimeCurrent(), channelCounter);
}

datetime CComponentCommunicationFramework::GetCurrentTimestamp()
{
    return TimeCurrent();
}

bool CComponentCommunicationFramework::IsMessageExpired(const SEventBusMessage &message)
{
    return (message.expiryTime > 0 && GetCurrentTimestamp() > message.expiryTime);
}

bool CComponentCommunicationFramework::ValidateMessage(const SEventBusMessage &message)
{
    return (message.isValid && 
            message.messageId != "" && 
            message.sourceComponent != "" &&
            message.timestamp > 0);
}

void CComponentCommunicationFramework::LogCommunicationEvent(const string &event, const string &details)
{
    if(m_logger != NULL)
    {
        m_logger.Debug(StringFormat("[COMM] %s: %s", event, details));
    }
}

void CComponentCommunicationFramework::UpdateStatistics()
{
    m_statistics.lastUpdate = GetCurrentTimestamp();
    m_statistics.activeChannels = m_channelCount;
    m_statistics.activeSubscriptions = m_subscriptionCount;
    
    // Calculate delivery rate
    if(m_statistics.totalMessagesSent > 0)
    {
        m_statistics.deliveryRate = (double)(m_statistics.totalMessagesProcessed) / m_statistics.totalMessagesSent * 100.0;
    }
    
    m_statistics.isValid = true;
}

void CComponentCommunicationFramework::SetRouterConfiguration(const SMessageRouterConfig &config)
{
    m_routerConfig = config;
    if(m_logger != NULL)
        m_logger.Info("Communication framework configuration updated");
}

#endif // COMPONENT_COMMUNICATION_FRAMEWORK_MQH
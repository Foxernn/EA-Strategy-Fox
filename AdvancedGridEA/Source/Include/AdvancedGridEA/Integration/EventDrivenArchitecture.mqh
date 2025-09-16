//+------------------------------------------------------------------+
//|                           EventDrivenArchitecture.mqh          |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Event handling system with workflow orchestration              |
//+------------------------------------------------------------------+

#ifndef EVENT_DRIVEN_ARCHITECTURE_MQH
#define EVENT_DRIVEN_ARCHITECTURE_MQH

#include "..\Data\EventData.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Event-Driven Architecture Class                               |
//+------------------------------------------------------------------+
class CEventDrivenArchitecture
{
private:
    CLogger*              m_logger;
    SEventArchitectureConfig m_config;
    SEventProcessingStatistics m_statistics;
    
    // Event queue and processing
    SSystemEvent         m_eventQueue[5000];
    int                   m_eventCount;
    int                   m_eventHead;
    int                   m_eventTail;
    
    // Event handlers
    SEventHandler        m_handlers[100];
    int                   m_handlerCount;
    
    // Workflows
    SEventWorkflow       m_workflows[50];
    int                   m_workflowCount;
    
    // Aggregation rules
    SEventAggregationRule m_aggregationRules[30];
    int                   m_aggregationRuleCount;
    
    // Processing state
    bool                  m_isProcessing;
    datetime              m_lastProcessingTime;
    
public:
                         CEventDrivenArchitecture(CLogger* logger);
                        ~CEventDrivenArchitecture();
    
    bool                  Initialize();
    void                  Update();
    void                  Shutdown();
    
    // Event publishing and processing
    bool                  PublishEvent(const SSystemEvent &event);
    bool                  PublishEvent(ENUM_EVENT_TYPE eventType, const string &eventName, 
                                     const string &eventData, const string &sourceComponent,
                                     ENUM_EVENT_PRIORITY priority = PRIORITY_NORMAL);
    void                  ProcessEvents();
    void                  ProcessEvent(const SSystemEvent &event);
    
    // Event handler management
    string                RegisterEventHandler(const string &handlerName, const string &componentName,
                                             const string &callbackFunction, ENUM_EVENT_TYPE eventTypes[], int typeCount);
    bool                  UnregisterEventHandler(const string &handlerId);
    bool                  EnableEventHandler(const string &handlerId, bool enable = true);
    void                  ConfigureEventHandler(const string &handlerId, const SEventHandler &config);
    
    // Event filtering and routing
    void                  RouteEvent(const SSystemEvent &event);
    bool                  MatchesHandler(const SSystemEvent &event, const SEventHandler &handler);
    void                  FilterEventsByPriority(ENUM_EVENT_PRIORITY minPriority);
    void                  FilterEventsByType(ENUM_EVENT_TYPE eventTypes[], int typeCount);
    
    // Workflow management
    string                CreateWorkflow(const string &workflowName, ENUM_EVENT_TYPE triggerEventType,
                                       const string stepHandlers[], int stepCount);
    bool                  ExecuteWorkflow(const string &workflowId, const SSystemEvent &triggerEvent);
    void                  ProcessWorkflowStep(const string &workflowId, int stepIndex, const SSystemEvent &event);
    bool                  EvaluateWorkflowCondition(const string &condition, const SSystemEvent &event);
    void                  HandleWorkflowError(const string &workflowId, int stepIndex, const string &error);
    
    // Event aggregation
    string                CreateAggregationRule(const string &ruleName, ENUM_EVENT_TYPE eventType,
                                               int windowSizeSeconds, int minEventCount);
    void                  ProcessEventAggregation();
    void                  EvaluateAggregationRule(const SEventAggregationRule &rule);
    void                  TriggerAggregatedEvent(const SEventAggregationRule &rule, const SSystemEvent events[], int eventCount);
    
    // Event correlation and causation
    void                  CorrelateEvents(const string &correlationId, const SSystemEvent events[], int eventCount);
    void                  TrackEventCausation(const string &parentEventId, const string &childEventId);
    void                  GetRelatedEvents(const string &eventId, SSystemEvent relatedEvents[], int &count);
    
    // Event scheduling and timing
    bool                  ScheduleEvent(const SSystemEvent &event, datetime scheduledTime);
    void                  ProcessScheduledEvents();
    void                  HandleEventTimeout(const SSystemEvent &event);
    void                  SetEventExpiry(const string &eventId, datetime expiryTime);
    
    // Event acknowledgment
    bool                  AcknowledgeEvent(const string &eventId, const string &acknowledgedBy);
    void                  ProcessUnacknowledgedEvents();
    void                  HandleUnacknowledgedEvent(const SSystemEvent &event);
    
    // Error handling and retry
    void                  HandleEventError(const SSystemEvent &event, const string &error);
    void                  RetryFailedEvent(const SSystemEvent &event);
    void                  SendToDeadLetterQueue(const SSystemEvent &event);
    void                  ProcessDeadLetterQueue();
    
    // Event validation and security
    bool                  ValidateEvent(const SSystemEvent &event);
    bool                  AuthorizeEventHandler(const string &handlerId, const SSystemEvent &event);
    void                  EncryptEventData(SSystemEvent &event);
    void                  DecryptEventData(SSystemEvent &event);
    
    // Performance optimization
    void                  OptimizeEventProcessing();
    void                  BalanceEventLoad();
    void                  PrioritizeEventQueue();
    void                  BatchEvents(SSystemEvent events[], int &eventCount, int maxBatchSize);
    
    // Monitoring and diagnostics
    void                  UpdateStatistics();
    void                  MonitorEventPerformance();
    void                  DiagnoseEventBottlenecks();
    string                GetEventProcessingReport();
    string                GetHandlerStatusReport();
    string                GetWorkflowStatusReport();
    
    // Event history and tracing
    void                  TraceEvent(const SSystemEvent &event, const string &stage);
    void                  GetEventHistory(const string &eventId, string history[], int &count);
    void                  ArchiveOldEvents(int retentionDays = 30);
    
    // System events
    void                  PublishSystemStartupEvent();
    void                  PublishSystemShutdownEvent();
    void                  PublishComponentEvent(const string &componentName, const string &eventType, const string &details);
    void                  PublishConfigurationChangeEvent(const string &configKey, const string &oldValue, const string &newValue);
    void                  PublishPerformanceEvent(const string &metricName, double value);
    
    // Getters
    SEventProcessingStatistics GetStatistics() const { return m_statistics; }
    int                   GetEventQueueSize() const { return m_eventCount; }
    int                   GetActiveHandlerCount() const;
    int                   GetActiveWorkflowCount() const;
    
    // Configuration
    void                  SetConfiguration(const SEventArchitectureConfig &config);
    SEventArchitectureConfig GetConfiguration() const { return m_config; }
    
private:
    void                  InitializeConfiguration();
    void                  InitializeDefaultHandlers();
    void                  InitializeDefaultWorkflows();
    
    // Event queue management
    bool                  EnqueueEvent(const SSystemEvent &event);
    bool                  DequeueEvent(SSystemEvent &event);
    bool                  IsEventQueueFull();
    bool                  IsEventQueueEmpty();
    void                  SortEventQueueByPriority();
    
    // Handler management helpers
    int                   FindHandlerIndex(const string &handlerId);
    SEventHandler*       GetEventHandler(const string &handlerId);
    bool                  IsHandlerAvailable(const SEventHandler &handler);
    void                  UpdateHandlerStatistics(const string &handlerId, bool success, double processingTime);
    
    // Workflow management helpers
    int                   FindWorkflowIndex(const string &workflowId);
    SEventWorkflow*      GetWorkflow(const string &workflowId);
    bool                  ValidateWorkflow(const SEventWorkflow &workflow);
    
    // Aggregation helpers
    int                   FindAggregationRuleIndex(const string &ruleId);
    SEventAggregationRule* GetAggregationRule(const string &ruleId);
    void                  CollectEventsForAggregation(const SEventAggregationRule &rule, SSystemEvent events[], int &count);
    
    // Utility methods
    string                GenerateEventId();
    string                GenerateHandlerId();
    string                GenerateWorkflowId();
    string                GenerateRuleId();
    datetime              GetCurrentTimestamp();
    bool                  IsEventExpired(const SSystemEvent &event);
    void                  LogEventActivity(const string &activity, const string &details);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CEventDrivenArchitecture::CEventDrivenArchitecture(CLogger* logger)
{
    m_logger = logger;
    m_eventCount = 0;
    m_eventHead = 0;
    m_eventTail = 0;
    m_handlerCount = 0;
    m_workflowCount = 0;
    m_aggregationRuleCount = 0;
    m_isProcessing = false;
    m_lastProcessingTime = 0;
    
    // Initialize structures
    ZeroMemory(m_statistics);
    
    InitializeConfiguration();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CEventDrivenArchitecture::~CEventDrivenArchitecture()
{
    Shutdown();
}

//+------------------------------------------------------------------+
//| Initialize Event Architecture                                  |
//+------------------------------------------------------------------+
bool CEventDrivenArchitecture::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Event-Driven Architecture - Invalid logger");
        return false;
    }
    
    m_logger.Info("Initializing Event-Driven Architecture...");
    
    // Initialize default handlers
    InitializeDefaultHandlers();
    
    // Initialize default workflows
    InitializeDefaultWorkflows();
    
    // Reset statistics
    ZeroMemory(m_statistics);
    m_statistics.startTime = TimeCurrent();
    
    // Publish system startup event
    PublishSystemStartupEvent();
    
    m_logger.Info(StringFormat("Event-Driven Architecture initialized - Handlers: %d, Workflows: %d",
                              m_handlerCount, m_workflowCount));
    
    LogEventActivity("ARCHITECTURE_INITIALIZED", "Event-driven architecture ready for operation");
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CEventDrivenArchitecture::InitializeConfiguration()
{
    m_config.enableEventProcessing = true;
    m_config.maxQueueSize = 5000;
    m_config.processingThreads = 2;
    m_config.enablePriorityQueue = true;
    m_config.batchSize = 10;
    m_config.batchTimeout = 1.0; // 1 second
    m_config.enableAsyncProcessing = true;
    m_config.maxConcurrentEvents = 50;
    m_config.enableRetry = true;
    m_config.defaultMaxRetries = 3;
    m_config.defaultRetryDelay = 2.0; // 2 seconds
    m_config.enableDeadLetterQueue = true;
    m_config.enableWorkflows = true;
    m_config.maxWorkflowSteps = 20;
    m_config.workflowTimeout = 300.0; // 5 minutes
    m_config.enableWorkflowState = true;
    m_config.enableAggregation = true;
    m_config.maxAggregationRules = 30;
    m_config.defaultWindowSize = 60; // 60 seconds
    m_config.enableEventLogging = true;
    m_config.enablePerformanceMonitoring = true;
    m_config.logLevel = "INFO";
    m_config.enableEventTracing = false;
    m_config.enableEventValidation = true;
    m_config.enableHandlerAuth = false;
    m_config.enableEventEncryption = false;
    m_config.lastUpdate = TimeCurrent();
    m_config.isValid = true;
}

//+------------------------------------------------------------------+
//| Publish Event                                                 |
//+------------------------------------------------------------------+
bool CEventDrivenArchitecture::PublishEvent(const SSystemEvent &event)
{
    if(!ValidateEvent(event))
    {
        m_logger.Warning("Invalid event rejected");
        return false;
    }
    
    // Enqueue event
    if(!EnqueueEvent(event))
    {
        m_logger.Error("Failed to enqueue event - queue full");
        m_statistics.failedEvents++;
        return false;
    }
    
    m_statistics.totalEvents++;
    m_statistics.pendingEvents++;
    
    LogEventActivity("EVENT_PUBLISHED", 
                    StringFormat("Type: %s, Name: %s, Source: %s", 
                               EnumToString(event.eventType), 
                               event.eventName, 
                               event.sourceComponent));
    
    return true;
}

//+------------------------------------------------------------------+
//| Publish Event (Simplified)                                    |
//+------------------------------------------------------------------+
bool CEventDrivenArchitecture::PublishEvent(ENUM_EVENT_TYPE eventType, const string &eventName, 
                                           const string &eventData, const string &sourceComponent,
                                           ENUM_EVENT_PRIORITY priority)
{
    SSystemEvent event;
    ZeroMemory(event);
    
    event.eventId = GenerateEventId();
    event.eventType = eventType;
    event.eventName = eventName;
    event.description = "Auto-generated event: " + eventName;
    event.priority = priority;
    event.sourceComponent = sourceComponent;
    event.eventData = eventData;
    event.timestamp = GetCurrentTimestamp();
    event.scheduledTime = event.timestamp;
    event.timeToLive = 3600; // 1 hour
    event.expiryTime = event.timestamp + event.timeToLive;
    event.status = STATUS_PENDING;
    event.maxRetries = m_config.defaultMaxRetries;
    event.retryDelay = m_config.defaultRetryDelay;
    event.requiresAck = false;
    event.isValid = true;
    
    return PublishEvent(event);
}

//+------------------------------------------------------------------+
//| Process Events                                                |
//+------------------------------------------------------------------+
void CEventDrivenArchitecture::ProcessEvents()
{
    if(!m_config.enableEventProcessing || m_isProcessing)
        return;
    
    m_isProcessing = true;
    datetime startTime = TimeCurrent();
    int processedCount = 0;
    
    try
    {
        // Process scheduled events first
        ProcessScheduledEvents();
        
        // Sort queue by priority if enabled
        if(m_config.enablePriorityQueue)
        {
            SortEventQueueByPriority();
        }
        
        // Process events in batches
        SSystemEvent batchEvents[10];
        int batchCount = 0;
        
        while(!IsEventQueueEmpty() && processedCount < 100) // Limit per cycle
        {
            SSystemEvent event;
            if(DequeueEvent(event))
            {
                // Check if event has expired
                if(IsEventExpired(event))
                {
                    LogEventActivity("EVENT_EXPIRED", StringFormat("ID: %s", event.eventId));
                    continue;
                }
                
                // Add to batch or process immediately
                if(m_config.batchSize > 1 && batchCount < m_config.batchSize)
                {
                    batchEvents[batchCount] = event;
                    batchCount++;
                }
                else
                {
                    // Process batch if full
                    if(batchCount > 0)
                    {
                        for(int i = 0; i < batchCount; i++)
                        {
                            ProcessEvent(batchEvents[i]);
                            processedCount++;
                        }
                        batchCount = 0;
                    }
                    
                    // Process current event
                    ProcessEvent(event);
                    processedCount++;
                }
            }
        }
        
        // Process remaining batch
        for(int i = 0; i < batchCount; i++)
        {
            ProcessEvent(batchEvents[i]);
            processedCount++;
        }
        
        // Process event aggregation
        if(m_config.enableAggregation)
        {
            ProcessEventAggregation();
        }
        
        // Update statistics
        double processingTime = TimeCurrent() - startTime;
        m_statistics.averageProcessingTime = (m_statistics.averageProcessingTime * m_statistics.completedEvents + 
                                            processingTime * 1000.0) / (m_statistics.completedEvents + processedCount);
        
        m_statistics.completedEvents += processedCount;
        m_statistics.pendingEvents = m_eventCount;
        
        if(processedCount > 0)
        {
            LogEventActivity("EVENTS_PROCESSED", StringFormat("Count: %d, Time: %.2fms", processedCount, processingTime * 1000.0));
        }
    }
    catch(...)
    {
        m_logger.Error("Exception in event processing");
        m_statistics.totalErrors++;
    }
    
    m_isProcessing = false;
    m_lastProcessingTime = TimeCurrent();
}

//+------------------------------------------------------------------+
//| Process Individual Event                                       |
//+------------------------------------------------------------------+
void CEventDrivenArchitecture::ProcessEvent(const SSystemEvent &event)
{
    datetime startTime = TimeCurrent();
    
    try
    {
        // Update event status
        SSystemEvent processingEvent = event;
        processingEvent.status = STATUS_PROCESSING;
        processingEvent.processingStartTime = startTime;
        
        // Route event to appropriate handlers
        RouteEvent(processingEvent);
        
        // Execute workflows if applicable
        if(m_config.enableWorkflows)
        {
            for(int i = 0; i < m_workflowCount; i++)
            {
                if(m_workflows[i].isActive && 
                   m_workflows[i].triggerEventType == event.eventType)
                {
                    ExecuteWorkflow(m_workflows[i].workflowId, processingEvent);
                }
            }
        }
        
        // Update processing completion
        processingEvent.status = STATUS_COMPLETED;
        processingEvent.processingEndTime = TimeCurrent();
        processingEvent.processingDuration = (processingEvent.processingEndTime - startTime) * 1000.0; // ms
        
        // Handle acknowledgment if required
        if(event.requiresAck && !event.isAcknowledged)
        {
            // Add to unacknowledged events list for follow-up
        }
        
        LogEventActivity("EVENT_PROCESSED", 
                        StringFormat("ID: %s, Duration: %.2fms", 
                                   event.eventId, processingEvent.processingDuration));
    }
    catch(...)
    {
        HandleEventError(event, "Exception during event processing");
    }
}

//+------------------------------------------------------------------+
//| Register Event Handler                                         |
//+------------------------------------------------------------------+
string CEventDrivenArchitecture::RegisterEventHandler(const string &handlerName, const string &componentName,
                                                     const string &callbackFunction, ENUM_EVENT_TYPE eventTypes[], int typeCount)
{
    if(m_handlerCount >= 100)
    {
        m_logger.Error("Maximum event handlers reached");
        return "";
    }
    
    SEventHandler handler;
    ZeroMemory(handler);
    
    handler.handlerId = GenerateHandlerId();
    handler.handlerName = handlerName;
    handler.componentName = componentName;
    handler.description = "Event handler: " + handlerName;
    handler.callbackFunction = callbackFunction;
    handler.isActive = true;
    handler.isAsync = true;
    handler.maxConcurrentEvents = 10;
    handler.queueSize = 100;
    handler.timeoutSeconds = 30.0;
    handler.minPriority = PRIORITY_LOWEST;
    handler.enableBatching = false;
    handler.batchSize = 1;
    handler.batchTimeout = 1.0;
    handler.enableRetry = true;
    handler.maxRetries = 3;
    handler.retryDelay = 2.0;
    handler.registrationTime = GetCurrentTimestamp();
    handler.isValid = true;
    
    // Copy event types
    for(int i = 0; i < typeCount && i < 20; i++)
    {
        handler.eventTypes[i] = eventTypes[i];
    }
    handler.eventTypeCount = MathMin(typeCount, 20);
    
    m_handlers[m_handlerCount] = handler;
    m_handlerCount++;
    
    m_statistics.totalHandlers++;
    m_statistics.activeHandlers++;
    
    LogEventActivity("HANDLER_REGISTERED", 
                    StringFormat("Name: %s, Component: %s, ID: %s", 
                               handlerName, componentName, handler.handlerId));
    
    return handler.handlerId;
}

//+------------------------------------------------------------------+
//| Helper Methods                                                 |
//+------------------------------------------------------------------+

bool CEventDrivenArchitecture::EnqueueEvent(const SSystemEvent &event)
{
    if(IsEventQueueFull())
        return false;
    
    m_eventQueue[m_eventTail] = event;
    m_eventTail = (m_eventTail + 1) % 5000;
    m_eventCount++;
    
    return true;
}

bool CEventDrivenArchitecture::DequeueEvent(SSystemEvent &event)
{
    if(IsEventQueueEmpty())
        return false;
    
    event = m_eventQueue[m_eventHead];
    m_eventHead = (m_eventHead + 1) % 5000;
    m_eventCount--;
    
    return true;
}

bool CEventDrivenArchitecture::IsEventQueueFull()
{
    return m_eventCount >= 5000;
}

bool CEventDrivenArchitecture::IsEventQueueEmpty()
{
    return m_eventCount == 0;
}

void CEventDrivenArchitecture::RouteEvent(const SSystemEvent &event)
{
    for(int i = 0; i < m_handlerCount; i++)
    {
        if(m_handlers[i].isActive && MatchesHandler(event, m_handlers[i]))
        {
            // Simulate handler execution
            datetime handlerStart = TimeCurrent();
            bool success = true; // Simplified - would call actual handler
            double processingTime = (TimeCurrent() - handlerStart) * 1000.0;
            
            UpdateHandlerStatistics(m_handlers[i].handlerId, success, processingTime);
            
            LogEventActivity("EVENT_ROUTED", 
                           StringFormat("Event: %s, Handler: %s", 
                                      event.eventId, m_handlers[i].handlerId));
        }
    }
}

bool CEventDrivenArchitecture::MatchesHandler(const SSystemEvent &event, const SEventHandler &handler)
{
    // Check priority
    if(event.priority < handler.minPriority)
        return false;
    
    // Check event types
    for(int i = 0; i < handler.eventTypeCount; i++)
    {
        if(handler.eventTypes[i] == event.eventType)
            return true;
    }
    
    // Check event patterns (simplified)
    for(int i = 0; i < handler.eventPatternCount; i++)
    {
        if(StringFind(event.eventName, handler.eventPatterns[i]) >= 0)
            return true;
    }
    
    return false;
}

string CEventDrivenArchitecture::GenerateEventId()
{
    static int eventCounter = 0;
    eventCounter++;
    return StringFormat("EVT_%d_%d", TimeCurrent(), eventCounter);
}

string CEventDrivenArchitecture::GenerateHandlerId()
{
    static int handlerCounter = 0;
    handlerCounter++;
    return StringFormat("HDL_%d_%d", TimeCurrent(), handlerCounter);
}

datetime CEventDrivenArchitecture::GetCurrentTimestamp()
{
    return TimeCurrent();
}

bool CEventDrivenArchitecture::IsEventExpired(const SSystemEvent &event)
{
    return (event.expiryTime > 0 && GetCurrentTimestamp() > event.expiryTime);
}

bool CEventDrivenArchitecture::ValidateEvent(const SSystemEvent &event)
{
    return (event.isValid && 
            event.eventId != "" && 
            event.sourceComponent != "" &&
            event.timestamp > 0);
}

void CEventDrivenArchitecture::UpdateHandlerStatistics(const string &handlerId, bool success, double processingTime)
{
    int index = FindHandlerIndex(handlerId);
    if(index >= 0)
    {
        m_handlers[index].eventsProcessed++;
        if(success)
            m_handlers[index].eventsSuccessful++;
        else
            m_handlers[index].eventsFailed++;
        
        m_handlers[index].averageProcessingTime = 
            (m_handlers[index].averageProcessingTime * (m_handlers[index].eventsProcessed - 1) + processingTime) / 
            m_handlers[index].eventsProcessed;
        
        m_handlers[index].lastEventTime = GetCurrentTimestamp();
    }
}

int CEventDrivenArchitecture::FindHandlerIndex(const string &handlerId)
{
    for(int i = 0; i < m_handlerCount; i++)
    {
        if(m_handlers[i].handlerId == handlerId)
            return i;
    }
    return -1;
}

void CEventDrivenArchitecture::HandleEventError(const SSystemEvent &event, const string &error)
{
    m_statistics.totalErrors++;
    
    LogEventActivity("EVENT_ERROR", 
                    StringFormat("Event: %s, Error: %s", event.eventId, error));
    
    // Retry logic would go here
    if(event.retryCount < event.maxRetries)
    {
        RetryFailedEvent(event);
    }
    else
    {
        SendToDeadLetterQueue(event);
    }
}

void CEventDrivenArchitecture::RetryFailedEvent(const SSystemEvent &event)
{
    SSystemEvent retryEvent = event;
    retryEvent.retryCount++;
    retryEvent.status = STATUS_RETRY;
    retryEvent.scheduledTime = GetCurrentTimestamp() + (datetime)(event.retryDelay);
    
    EnqueueEvent(retryEvent);
    
    m_statistics.retryAttempts++;
    
    LogEventActivity("EVENT_RETRY", 
                    StringFormat("Event: %s, Attempt: %d", event.eventId, retryEvent.retryCount));
}

void CEventDrivenArchitecture::SendToDeadLetterQueue(const SSystemEvent &event)
{
    m_statistics.deadLetterEvents++;
    
    LogEventActivity("EVENT_DEAD_LETTER", 
                    StringFormat("Event: %s", event.eventId));
}

void CEventDrivenArchitecture::PublishSystemStartupEvent()
{
    PublishEvent(EVENT_SYSTEM_STARTUP, "SystemStartup", 
                "Advanced Grid EA system started", "System", PRIORITY_HIGH);
}

void CEventDrivenArchitecture::LogEventActivity(const string &activity, const string &details)
{
    if(m_logger != NULL && m_config.enableEventLogging)
    {
        m_logger.Debug(StringFormat("[EVENT] %s: %s", activity, details));
    }
}

void CEventDrivenArchitecture::UpdateStatistics()
{
    m_statistics.lastUpdate = GetCurrentTimestamp();
    m_statistics.queueSize = m_eventCount;
    m_statistics.activeHandlers = m_handlerCount;
    m_statistics.activeWorkflows = m_workflowCount;
    m_statistics.isValid = true;
}

void CEventDrivenArchitecture::SetConfiguration(const SEventArchitectureConfig &config)
{
    m_config = config;
    if(m_logger != NULL)
        m_logger.Info("Event architecture configuration updated");
}

#endif // EVENT_DRIVEN_ARCHITECTURE_MQH
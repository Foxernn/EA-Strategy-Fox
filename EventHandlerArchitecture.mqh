//+------------------------------------------------------------------+
//|                                      EventHandlerArchitecture.mqh |
//|                                    Event Handler and Observer System |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

#ifndef EVENT_HANDLER_ARCHITECTURE_MQH
#define EVENT_HANDLER_ARCHITECTURE_MQH

/**
 * @file EventHandlerArchitecture.mqh
 * @brief Comprehensive event handling and observer pattern implementation
 * 
 * This module provides professional event handling functionality including:
 * - Event-driven architecture with observer pattern
 * - Type-safe event dispatching and handling
 * - Asynchronous event processing capabilities
 * - Event queuing and prioritization system
 * - Performance monitoring for event processing
 * - Error handling and recovery for event failures
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

#include "GlobalDefinitions.mqh"
#include "LoggingFramework.mqh"

//+------------------------------------------------------------------+
//| Event Type Enumeration                                         |
//+------------------------------------------------------------------+
enum ENUM_EVENT_TYPE
{
   EVENT_TYPE_NONE,                  // No event
   EVENT_TYPE_SYSTEM,                // System events
   EVENT_TYPE_TRADING,               // Trading events
   EVENT_TYPE_MARKET_DATA,           // Market data events
   EVENT_TYPE_RISK,                  // Risk management events
   EVENT_TYPE_PERFORMANCE,           // Performance events
   EVENT_TYPE_ERROR,                 // Error events
   EVENT_TYPE_TIMER,                 // Timer events
   EVENT_TYPE_USER,                  // User-defined events
   EVENT_TYPE_NETWORK,               // Network events
   EVENT_TYPE_CONFIGURATION          // Configuration events
};

//+------------------------------------------------------------------+
//| Event Priority Enumeration                                     |
//+------------------------------------------------------------------+
enum ENUM_EVENT_PRIORITY
{
   EVENT_PRIORITY_LOW = 1,           // Low priority
   EVENT_PRIORITY_NORMAL = 2,        // Normal priority
   EVENT_PRIORITY_HIGH = 3,          // High priority
   EVENT_PRIORITY_CRITICAL = 4,      // Critical priority
   EVENT_PRIORITY_EMERGENCY = 5     // Emergency priority
};

//+------------------------------------------------------------------+
//| Event Processing Status                                         |
//+------------------------------------------------------------------+
enum ENUM_EVENT_STATUS
{
   EVENT_STATUS_PENDING,             // Event pending processing
   EVENT_STATUS_PROCESSING,          // Event being processed
   EVENT_STATUS_COMPLETED,           // Event processed successfully
   EVENT_STATUS_FAILED,              // Event processing failed
   EVENT_STATUS_CANCELLED,           // Event cancelled
   EVENT_STATUS_TIMEOUT              // Event processing timeout
};

//+------------------------------------------------------------------+
//| Event Data Structure                                           |
//+------------------------------------------------------------------+
struct SEventData
{
   string               eventId;                 // Unique event identifier
   ENUM_EVENT_TYPE      eventType;              // Event type
   ENUM_EVENT_PRIORITY  priority;               // Event priority
   ENUM_EVENT_STATUS    status;                 // Processing status
   string               source;                 // Event source
   string               target;                 // Event target
   string               eventName;              // Event name
   string               eventData;              // Event data (JSON format)
   datetime             timestamp;              // Event timestamp
   datetime             scheduledTime;          // Scheduled processing time
   datetime             processedTime;          // Actual processing time
   int                  retryCount;             // Retry attempt count
   int                  maxRetries;             // Maximum retry attempts
   double               processingTime;         // Processing time in ms
   string               errorMessage;           // Error message if failed
   bool                 isAsync;                // Asynchronous processing flag
};

//+------------------------------------------------------------------+
//| Event Handler Interface                                        |
//+------------------------------------------------------------------+
interface IEventHandler
{
   bool HandleEvent(const SEventData& eventData);
   string GetHandlerName();
   ENUM_EVENT_TYPE GetSupportedEventType();
   bool IsAsync();
};

//+------------------------------------------------------------------+
//| Event Subscription Structure                                   |
//+------------------------------------------------------------------+
struct SEventSubscription
{
   string               subscriberId;            // Subscriber identifier
   ENUM_EVENT_TYPE      eventType;              // Subscribed event type
   string               eventName;              // Specific event name (optional)
   IEventHandler*       handler;                // Event handler
   bool                 isActive;               // Subscription active flag
   datetime             subscriptionTime;       // Subscription timestamp
   int                  eventsProcessed;        // Events processed count
   double               averageProcessingTime;  // Average processing time
};

//+------------------------------------------------------------------+
//| Event Statistics Structure                                     |
//+------------------------------------------------------------------+
struct SEventStatistics
{
   int                  totalEvents;            // Total events processed
   int                  pendingEvents;          // Events pending processing
   int                  completedEvents;        // Successfully completed events
   int                  failedEvents;           // Failed events
   int                  cancelledEvents;        // Cancelled events
   int                  timeoutEvents;          // Timeout events
   double               averageProcessingTime;  // Average processing time
   double               maxProcessingTime;      // Maximum processing time
   datetime             lastEventTime;          // Last event timestamp
   int                  subscriberCount;        // Number of subscribers
   int                  queueSize;              // Current queue size
   int                  maxQueueSize;           // Maximum queue size reached
};

//+------------------------------------------------------------------+
//| Event Manager Class                                            |
//+------------------------------------------------------------------+
class CEventManager
{
private:
   // Event queue and processing
   SEventData           m_eventQueue[];
   int                  m_queueSize;
   int                  m_queueCapacity;
   int                  m_queueHead;
   int                  m_queueTail;
   
   // Subscriptions
   SEventSubscription   m_subscriptions[];
   int                  m_subscriptionCount;
   
   // Statistics and monitoring
   SEventStatistics     m_statistics;
   datetime             m_lastStatsUpdate;
   
   // Configuration
   bool                 m_isInitialized;
   bool                 m_asyncProcessing;
   int                  m_maxQueueSize;
   int                  m_processingTimeout;
   int                  m_maxRetries;
   
   // Performance tracking
   datetime             m_lastProcessingTime;
   double               m_totalProcessingTime;
   int                  m_processedEventCount;
   
   // Error handling
   string               m_lastError;
   int                  m_errorCount;
   
   // Internal methods
   bool                 AddToQueue(const SEventData& eventData);
   SEventData           GetNextEvent();
   bool                 ProcessEvent(SEventData& eventData);
   void                 NotifySubscribers(const SEventData& eventData);
   bool                 FindSubscribers(ENUM_EVENT_TYPE eventType, const string eventName, 
                                       SEventSubscription& subscribers[]);
   void                 UpdateStatistics(const SEventData& eventData);
   string               GenerateEventId();
   bool                 ValidateEvent(const SEventData& eventData);
   void                 CleanupExpiredEvents();
   void                 SortQueueByPriority();
   
public:
   // Constructor and Destructor
                        CEventManager();
                       ~CEventManager();
   
   // Initialization
   bool                 Initialize(int maxQueueSize = 1000, bool asyncProcessing = true);
   void                 Deinitialize();
   bool                 IsInitialized();
   
   // Configuration
   void                 SetAsyncProcessing(bool enabled);
   void                 SetMaxQueueSize(int size);
   void                 SetProcessingTimeout(int timeoutMs);
   void                 SetMaxRetries(int retries);
   
   // Event publishing
   bool                 PublishEvent(ENUM_EVENT_TYPE eventType, const string eventName, 
                                    const string eventData = "", ENUM_EVENT_PRIORITY priority = EVENT_PRIORITY_NORMAL,
                                    const string source = "", const string target = "");
   bool                 PublishEventAsync(ENUM_EVENT_TYPE eventType, const string eventName, 
                                         const string eventData = "", ENUM_EVENT_PRIORITY priority = EVENT_PRIORITY_NORMAL,
                                         const string source = "", const string target = "");
   bool                 ScheduleEvent(ENUM_EVENT_TYPE eventType, const string eventName, 
                                     datetime scheduledTime, const string eventData = "",
                                     ENUM_EVENT_PRIORITY priority = EVENT_PRIORITY_NORMAL);
   
   // Event subscription
   bool                 Subscribe(const string subscriberId, ENUM_EVENT_TYPE eventType, 
                                 IEventHandler* handler, const string eventName = "");
   bool                 Unsubscribe(const string subscriberId, ENUM_EVENT_TYPE eventType = EVENT_TYPE_NONE);
   bool                 UnsubscribeAll(const string subscriberId);
   int                  GetSubscriptionCount(ENUM_EVENT_TYPE eventType = EVENT_TYPE_NONE);
   
   // Event processing
   bool                 ProcessEvents();
   bool                 ProcessEvent(const string eventId);
   bool                 CancelEvent(const string eventId);
   bool                 RetryFailedEvents();
   void                 ClearEventQueue();
   
   // Queue management
   int                  GetQueueSize();
   int                  GetPendingEventCount();
   bool                 IsQueueFull();
   bool                 IsQueueEmpty();
   SEventData           PeekNextEvent();
   
   // Statistics and monitoring
   SEventStatistics     GetStatistics();
   void                 ResetStatistics();
   void                 PrintStatistics();
   double               GetAverageProcessingTime();
   int                  GetEventCount(ENUM_EVENT_TYPE eventType = EVENT_TYPE_NONE);
   
   // Utility methods
   string               GetEventTypeString(ENUM_EVENT_TYPE eventType);
   string               GetEventPriorityString(ENUM_EVENT_PRIORITY priority);
   string               GetEventStatusString(ENUM_EVENT_STATUS status);
   bool                 ExportEventLog(const string filename);
   
   // Error handling
   string               GetLastError();
   int                  GetErrorCount();
   void                 ClearErrors();
   
   // System events
   void                 OnSystemStart();
   void                 OnSystemStop();
   void                 OnTick();
   void                 OnTimer();
   void                 OnTradeTransaction();
   void                 OnChartEvent();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CEventManager::CEventManager()
{
   // Initialize arrays
   ArrayResize(m_eventQueue, 0);
   ArrayResize(m_subscriptions, 0);
   
   m_queueSize = 0;
   m_queueCapacity = 0;
   m_queueHead = 0;
   m_queueTail = 0;
   m_subscriptionCount = 0;
   
   // Initialize configuration
   m_isInitialized = false;
   m_asyncProcessing = true;
   m_maxQueueSize = 1000;
   m_processingTimeout = 5000; // 5 seconds
   m_maxRetries = 3;
   
   // Initialize statistics
   ZeroMemory(m_statistics);
   m_lastStatsUpdate = TimeCurrent();
   
   // Initialize performance tracking
   m_lastProcessingTime = 0;
   m_totalProcessingTime = 0.0;
   m_processedEventCount = 0;
   
   // Initialize error handling
   m_lastError = "";
   m_errorCount = 0;
   
   LogInfo("Event manager created", "CEventManager::CEventManager");
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CEventManager::~CEventManager()
{
   Deinitialize();
   LogInfo("Event manager destroyed", "CEventManager::~CEventManager");
}

//+------------------------------------------------------------------+
//| Initialize Event Manager                                        |
//+------------------------------------------------------------------+
bool CEventManager::Initialize(int maxQueueSize = 1000, bool asyncProcessing = true)
{
   if(m_isInitialized)
   {
      LogWarning("Event manager already initialized", "CEventManager::Initialize");
      return true;
   }
   
   // Set configuration
   m_maxQueueSize = MathMax(100, MathMin(10000, maxQueueSize));
   m_asyncProcessing = asyncProcessing;
   
   // Initialize event queue
   m_queueCapacity = m_maxQueueSize;
   if(ArrayResize(m_eventQueue, m_queueCapacity) != m_queueCapacity)
   {
      m_lastError = "Failed to allocate event queue memory";
      LogError(m_lastError, "CEventManager::Initialize");
      return false;
   }
   
   // Initialize subscriptions array
   if(ArrayResize(m_subscriptions, 100) != 100) // Initial capacity for 100 subscriptions
   {
      m_lastError = "Failed to allocate subscriptions memory";
      LogError(m_lastError, "CEventManager::Initialize");
      return false;
   }
   
   // Reset queue pointers
   m_queueHead = 0;
   m_queueTail = 0;
   m_queueSize = 0;
   
   // Initialize statistics
   ZeroMemory(m_statistics);
   m_statistics.maxQueueSize = m_maxQueueSize;
   m_lastStatsUpdate = TimeCurrent();
   
   m_isInitialized = true;
   
   LogInfo("Event manager initialized successfully - MaxQueueSize: " + IntegerToString(m_maxQueueSize) +
           ", AsyncProcessing: " + (m_asyncProcessing ? "true" : "false"), "CEventManager::Initialize");
   
   return true;
}

//+------------------------------------------------------------------+
//| Deinitialize Event Manager                                     |
//+------------------------------------------------------------------+
void CEventManager::Deinitialize()
{
   if(!m_isInitialized)
      return;
   
   LogInfo("Event manager shutting down", "CEventManager::Deinitialize");
   
   // Process remaining events
   ProcessEvents();
   
   // Clear arrays
   ArrayFree(m_eventQueue);
   ArrayFree(m_subscriptions);
   
   // Reset state
   m_queueSize = 0;
   m_queueCapacity = 0;
   m_queueHead = 0;
   m_queueTail = 0;
   m_subscriptionCount = 0;
   
   m_isInitialized = false;
   
   LogInfo("Event manager deinitialized", "CEventManager::Deinitialize");
}

//+------------------------------------------------------------------+
//| Publish Event                                                  |
//+------------------------------------------------------------------+
bool CEventManager::PublishEvent(ENUM_EVENT_TYPE eventType, const string eventName, 
                                 const string eventData = "", ENUM_EVENT_PRIORITY priority = EVENT_PRIORITY_NORMAL,
                                 const string source = "", const string target = "")
{
   if(!m_isInitialized)
   {
      m_lastError = "Event manager not initialized";
      return false;
   }
   
   // Create event data
   SEventData event;
   event.eventId = GenerateEventId();
   event.eventType = eventType;
   event.priority = priority;
   event.status = EVENT_STATUS_PENDING;
   event.source = source;
   event.target = target;
   event.eventName = eventName;
   event.eventData = eventData;
   event.timestamp = TimeCurrent();
   event.scheduledTime = TimeCurrent();
   event.processedTime = 0;
   event.retryCount = 0;
   event.maxRetries = m_maxRetries;
   event.processingTime = 0.0;
   event.errorMessage = "";
   event.isAsync = false;
   
   // Validate event
   if(!ValidateEvent(event))
   {
      m_lastError = "Invalid event data";
      LogError(m_lastError, "CEventManager::PublishEvent");
      return false;
   }
   
   // Add to queue
   if(!AddToQueue(event))
   {
      m_lastError = "Failed to add event to queue";
      LogError(m_lastError, "CEventManager::PublishEvent");
      return false;
   }
   
   LogDebug("Event published: " + eventName + " - EventId: " + event.eventId +
            ", Type: " + GetEventTypeString(eventType), "CEventManager::PublishEvent");
   
   // Process immediately if synchronous
   if(!m_asyncProcessing)
   {
      return ProcessEvents();
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Subscribe to Events                                            |
//+------------------------------------------------------------------+
bool CEventManager::Subscribe(const string subscriberId, ENUM_EVENT_TYPE eventType, 
                             IEventHandler* handler, const string eventName = "")
{
   if(!m_isInitialized)
   {
      m_lastError = "Event manager not initialized";
      return false;
   }
   
   if(handler == NULL)
   {
      m_lastError = "Event handler cannot be NULL";
      LogError(m_lastError, "CEventManager::Subscribe");
      return false;
   }
   
   if(StringLen(subscriberId) == 0)
   {
      m_lastError = "Subscriber ID cannot be empty";
      LogError(m_lastError, "CEventManager::Subscribe");
      return false;
   }
   
   // Check if subscription already exists
   for(int i = 0; i < m_subscriptionCount; i++)
   {
      if(m_subscriptions[i].subscriberId == subscriberId && 
         m_subscriptions[i].eventType == eventType &&
         m_subscriptions[i].eventName == eventName)
      {
         LogWarning("Subscription already exists", "CEventManager::Subscribe");
         return true;
      }
   }
   
   // Resize array if needed
   if(m_subscriptionCount >= ArraySize(m_subscriptions))
   {
      int newSize = ArraySize(m_subscriptions) + 50;
      if(ArrayResize(m_subscriptions, newSize) != newSize)
      {
         m_lastError = "Failed to resize subscriptions array";
         LogError(m_lastError, "CEventManager::Subscribe");
         return false;
      }
   }
   
   // Add subscription
   m_subscriptions[m_subscriptionCount].subscriberId = subscriberId;
   m_subscriptions[m_subscriptionCount].eventType = eventType;
   m_subscriptions[m_subscriptionCount].eventName = eventName;
   m_subscriptions[m_subscriptionCount].handler = handler;
   m_subscriptions[m_subscriptionCount].isActive = true;
   m_subscriptions[m_subscriptionCount].subscriptionTime = TimeCurrent();
   m_subscriptions[m_subscriptionCount].eventsProcessed = 0;
   m_subscriptions[m_subscriptionCount].averageProcessingTime = 0.0;
   
   m_subscriptionCount++;
   m_statistics.subscriberCount = m_subscriptionCount;
   
   LogInfo("Event subscription added - Subscriber: " + subscriberId + ", EventType: " + GetEventTypeString(eventType) +
           ", EventName: " + eventName, "CEventManager::Subscribe");
   
   return true;
}

//+------------------------------------------------------------------+
//| Process Events                                                 |
//+------------------------------------------------------------------+
bool CEventManager::ProcessEvents()
{
   if(!m_isInitialized || m_queueSize == 0)
      return true;
   
   ulong startTime = GetMicrosecondCount();
   int processedCount = 0;
   int maxProcessPerCycle = 100; // Limit processing per cycle
   
   while(m_queueSize > 0 && processedCount < maxProcessPerCycle)
   {
      SEventData event = GetNextEvent();
      if(event.eventId == "")
         break;
      
      bool success = ProcessEvent(event);
      processedCount++;
      
      if(success)
      {
         m_statistics.completedEvents++;
      }
      else
      {
         m_statistics.failedEvents++;
      }
   }
   
   ulong endTime = GetMicrosecondCount();
   double processingTime = (double)(endTime - startTime) / 1000.0; // Convert to milliseconds
   
   m_totalProcessingTime += processingTime;
   m_processedEventCount += processedCount;
   
   if(m_processedEventCount > 0)
   {
      m_statistics.averageProcessingTime = m_totalProcessingTime / m_processedEventCount;
   }
   
   if(processingTime > m_statistics.maxProcessingTime)
   {
      m_statistics.maxProcessingTime = processingTime;
   }
   
   LogDebug("Processed " + IntegerToString(processedCount) + " events - ProcessingTime: " +
            DoubleToString(processingTime, 3) + "ms", "CEventManager::ProcessEvents");
   
   return true;
}

//+------------------------------------------------------------------+
//| Add Event to Queue                                            |
//+------------------------------------------------------------------+
bool CEventManager::AddToQueue(const SEventData& eventData)
{
   if(m_queueSize >= m_queueCapacity)
   {
      LogWarning("Event queue is full", "CEventManager::AddToQueue");
      return false;
   }
   
   // Add event to queue
   m_eventQueue[m_queueTail] = eventData;
   m_queueTail = (m_queueTail + 1) % m_queueCapacity;
   m_queueSize++;
   
   // Update statistics
   m_statistics.totalEvents++;
   m_statistics.pendingEvents++;
   m_statistics.queueSize = m_queueSize;
   
   if(m_queueSize > m_statistics.maxQueueSize)
   {
      m_statistics.maxQueueSize = m_queueSize;
   }
   
   // Sort queue by priority if needed
   if(eventData.priority >= EVENT_PRIORITY_HIGH)
   {
      SortQueueByPriority();
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Get Next Event from Queue                                     |
//+------------------------------------------------------------------+
SEventData CEventManager::GetNextEvent()
{
   SEventData emptyEvent;
   ZeroMemory(emptyEvent);
   
   if(m_queueSize == 0)
      return emptyEvent;
   
   SEventData event = m_eventQueue[m_queueHead];
   m_queueHead = (m_queueHead + 1) % m_queueCapacity;
   m_queueSize--;
   
   m_statistics.pendingEvents--;
   m_statistics.queueSize = m_queueSize;
   
   return event;
}

//+------------------------------------------------------------------+
//| Process Single Event                                          |
//+------------------------------------------------------------------+
bool CEventManager::ProcessEvent(SEventData& eventData)
{
   ulong startTime = GetMicrosecondCount();

   eventData.status = EVENT_STATUS_PROCESSING;
   eventData.processedTime = TimeCurrent();
   
   // Find and notify subscribers
   NotifySubscribers(eventData);
   
   ulong endTime = GetMicrosecondCount();
   eventData.processingTime = (double)(endTime - startTime) / 1000.0; // Convert to milliseconds
   
   eventData.status = EVENT_STATUS_COMPLETED;
   
   // Update statistics
   UpdateStatistics(eventData);
   
   LogDebug("Event processed: " + eventData.eventName, "CEventManager::ProcessEvent", 
            "ProcessingTime: " + DoubleToString(eventData.processingTime, 3) + "ms");
   
   return true;
}

//+------------------------------------------------------------------+
//| Notify Subscribers                                            |
//+------------------------------------------------------------------+
void CEventManager::NotifySubscribers(const SEventData& eventData)
{
   for(int i = 0; i < m_subscriptionCount; i++)
   {
      SEventSubscription& subscription = m_subscriptions[i];
      
      if(!subscription.isActive)
         continue;
      
      // Check if subscription matches event
      if(subscription.eventType != eventData.eventType)
         continue;
      
      if(StringLen(subscription.eventName) > 0 && subscription.eventName != eventData.eventName)
         continue;
      
      // Call event handler
      if(subscription.handler != NULL)
      {
         ulong handlerStartTime = GetMicrosecondCount();

         bool success = subscription.handler.HandleEvent(eventData);

         ulong handlerEndTime = GetMicrosecondCount();
         double handlerTime = (double)(handlerEndTime - handlerStartTime) / 1000.0;
         
         // Update subscription statistics
         subscription.eventsProcessed++;
         subscription.averageProcessingTime = 
            (subscription.averageProcessingTime * (subscription.eventsProcessed - 1) + handlerTime) / 
            subscription.eventsProcessed;
         
         if(!success)
         {
            LogWarning("Event handler failed - Handler: " + subscription.handler.GetHandlerName() +
                      ", Event: " + eventData.eventName, "CEventManager::NotifySubscribers");
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Utility Methods                                               |
//+------------------------------------------------------------------+
string CEventManager::GenerateEventId()
{
   return "EVT_" + IntegerToString(TimeCurrent()) + "_" + IntegerToString(MathRand());
}

bool CEventManager::ValidateEvent(const SEventData& eventData)
{
   if(StringLen(eventData.eventName) == 0)
      return false;
   
   if(eventData.eventType < EVENT_TYPE_NONE || eventData.eventType > EVENT_TYPE_CONFIGURATION)
      return false;
   
   if(eventData.priority < EVENT_PRIORITY_LOW || eventData.priority > EVENT_PRIORITY_EMERGENCY)
      return false;
   
   return true;
}

void CEventManager::UpdateStatistics(const SEventData& eventData)
{
   m_statistics.lastEventTime = eventData.processedTime;
   
   if(eventData.processingTime > m_statistics.maxProcessingTime)
   {
      m_statistics.maxProcessingTime = eventData.processingTime;
   }
}

void CEventManager::SortQueueByPriority()
{
   // Simple bubble sort for high priority events (queue is typically small)
   for(int i = 0; i < m_queueSize - 1; i++)
   {
      for(int j = 0; j < m_queueSize - i - 1; j++)
      {
         int idx1 = (m_queueHead + j) % m_queueCapacity;
         int idx2 = (m_queueHead + j + 1) % m_queueCapacity;
         
         if(m_eventQueue[idx1].priority < m_eventQueue[idx2].priority)
         {
            SEventData temp = m_eventQueue[idx1];
            m_eventQueue[idx1] = m_eventQueue[idx2];
            m_eventQueue[idx2] = temp;
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Status and Information Methods                                 |
//+------------------------------------------------------------------+
bool CEventManager::IsInitialized() { return m_isInitialized; }
int CEventManager::GetQueueSize() { return m_queueSize; }
int CEventManager::GetPendingEventCount() { return m_statistics.pendingEvents; }
bool CEventManager::IsQueueFull() { return (m_queueSize >= m_queueCapacity); }
bool CEventManager::IsQueueEmpty() { return (m_queueSize == 0); }
SEventStatistics CEventManager::GetStatistics() { return m_statistics; }
string CEventManager::GetLastError() { return m_lastError; }
int CEventManager::GetErrorCount() { return m_errorCount; }

void CEventManager::ClearErrors()
{
   m_lastError = "";
   m_errorCount = 0;
}

string CEventManager::GetEventTypeString(ENUM_EVENT_TYPE eventType)
{
   switch(eventType)
   {
      case EVENT_TYPE_NONE: return "NONE";
      case EVENT_TYPE_SYSTEM: return "SYSTEM";
      case EVENT_TYPE_TRADING: return "TRADING";
      case EVENT_TYPE_MARKET_DATA: return "MARKET_DATA";
      case EVENT_TYPE_RISK: return "RISK";
      case EVENT_TYPE_PERFORMANCE: return "PERFORMANCE";
      case EVENT_TYPE_ERROR: return "ERROR";
      case EVENT_TYPE_TIMER: return "TIMER";
      case EVENT_TYPE_USER: return "USER";
      case EVENT_TYPE_NETWORK: return "NETWORK";
      case EVENT_TYPE_CONFIGURATION: return "CONFIGURATION";
      default: return "UNKNOWN";
   }
}

string CEventManager::GetEventPriorityString(ENUM_EVENT_PRIORITY priority)
{
   switch(priority)
   {
      case EVENT_PRIORITY_LOW: return "LOW";
      case EVENT_PRIORITY_NORMAL: return "NORMAL";
      case EVENT_PRIORITY_HIGH: return "HIGH";
      case EVENT_PRIORITY_CRITICAL: return "CRITICAL";
      case EVENT_PRIORITY_EMERGENCY: return "EMERGENCY";
      default: return "UNKNOWN";
   }
}

string CEventManager::GetEventStatusString(ENUM_EVENT_STATUS status)
{
   switch(status)
   {
      case EVENT_STATUS_PENDING: return "PENDING";
      case EVENT_STATUS_PROCESSING: return "PROCESSING";
      case EVENT_STATUS_COMPLETED: return "COMPLETED";
      case EVENT_STATUS_FAILED: return "FAILED";
      case EVENT_STATUS_CANCELLED: return "CANCELLED";
      case EVENT_STATUS_TIMEOUT: return "TIMEOUT";
      default: return "UNKNOWN";
   }
}

void CEventManager::PrintStatistics()
{
   Print("=== EVENT MANAGER STATISTICS ===");
   Print("Total Events: ", m_statistics.totalEvents);
   Print("Pending Events: ", m_statistics.pendingEvents);
   Print("Completed Events: ", m_statistics.completedEvents);
   Print("Failed Events: ", m_statistics.failedEvents);
   Print("Average Processing Time: ", DoubleToString(m_statistics.averageProcessingTime, 3), "ms");
   Print("Max Processing Time: ", DoubleToString(m_statistics.maxProcessingTime, 3), "ms");
   Print("Subscriber Count: ", m_statistics.subscriberCount);
   Print("Queue Size: ", m_statistics.queueSize);
   Print("Max Queue Size: ", m_statistics.maxQueueSize);
   Print("================================");
}

//+------------------------------------------------------------------+
//| Global Event Manager Instance                                  |
//+------------------------------------------------------------------+
CEventManager* g_eventManager = NULL;

//+------------------------------------------------------------------+
//| Global Event Management Functions                              |
//+------------------------------------------------------------------+
void InitializeEventManager()
{
   if(g_eventManager == NULL)
   {
      g_eventManager = new CEventManager();
      g_eventManager.Initialize();
   }
}

void DeinitializeEventManager()
{
   if(g_eventManager != NULL)
   {
      delete g_eventManager;
      g_eventManager = NULL;
   }
}

// Convenience global event functions
bool PublishEvent(ENUM_EVENT_TYPE eventType, const string eventName, const string eventData = "")
{
   if(g_eventManager != NULL)
      return g_eventManager.PublishEvent(eventType, eventName, eventData);
   return false;
}

bool SubscribeToEvent(const string subscriberId, ENUM_EVENT_TYPE eventType, IEventHandler* handler)
{
   if(g_eventManager != NULL)
      return g_eventManager.Subscribe(subscriberId, eventType, handler);
   return false;
}

bool ProcessAllEvents()
{
   if(g_eventManager != NULL)
      return g_eventManager.ProcessEvents();
   return false;
}

#endif // EVENT_HANDLER_ARCHITECTURE_MQH

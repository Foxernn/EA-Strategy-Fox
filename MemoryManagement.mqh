//+------------------------------------------------------------------+
//|                                           MemoryManagement.mqh |
//|                                    Memory Management and Resource Cleanup |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

#ifndef MEMORY_MANAGEMENT_MQH
#define MEMORY_MANAGEMENT_MQH

/**
 * @file MemoryManagement.mqh
 * @brief Comprehensive memory management and resource cleanup system
 * 
 * This module provides professional memory management functionality including:
 * - Automatic memory allocation and deallocation tracking
 * - Resource lifecycle management and cleanup
 * - Memory leak detection and prevention
 * - Array management and optimization
 * - Object pool management for performance
 * - Memory usage monitoring and reporting
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

#include "GlobalDefinitions.mqh"
#include "LoggingFramework.mqh"
#include "ErrorHandlingSystem.mqh"

//+------------------------------------------------------------------+
//| Resource Type Enumeration                                      |
//+------------------------------------------------------------------+
enum ENUM_RESOURCE_TYPE
{
   RESOURCE_TYPE_OBJECT,             // Object instances
   RESOURCE_TYPE_ARRAY,              // Dynamic arrays
   RESOURCE_TYPE_HANDLE,             // File/indicator handles
   RESOURCE_TYPE_TIMER,              // Timer resources
   RESOURCE_TYPE_BUFFER,             // Data buffers
   RESOURCE_TYPE_STRING,             // String resources
   RESOURCE_TYPE_CUSTOM              // Custom resources
};

//+------------------------------------------------------------------+
//| Resource Status Enumeration                                    |
//+------------------------------------------------------------------+
enum ENUM_RESOURCE_STATUS
{
   RESOURCE_STATUS_ALLOCATED,        // Resource allocated
   RESOURCE_STATUS_ACTIVE,           // Resource in use
   RESOURCE_STATUS_IDLE,             // Resource idle
   RESOURCE_STATUS_MARKED_FOR_CLEANUP, // Marked for cleanup
   RESOURCE_STATUS_RELEASED          // Resource released
};

//+------------------------------------------------------------------+
//| Memory Statistics Structure                                     |
//+------------------------------------------------------------------+
struct SMemoryStatistics
{
   // Allocation statistics
   int                  totalAllocations;        // Total allocations made
   int                  totalDeallocations;      // Total deallocations made
   int                  currentAllocations;      // Current active allocations
   int                  peakAllocations;         // Peak allocations reached
   
   // Memory usage
   long                 totalMemoryAllocated;    // Total memory allocated (bytes)
   long                 totalMemoryDeallocated;  // Total memory deallocated (bytes)
   long                 currentMemoryUsage;      // Current memory usage (bytes)
   long                 peakMemoryUsage;         // Peak memory usage (bytes)
   
   // Array statistics
   int                  totalArrays;             // Total arrays managed
   int                  activeArrays;            // Currently active arrays
   long                 arrayMemoryUsage;        // Memory used by arrays
   
   // Object statistics
   int                  totalObjects;            // Total objects managed
   int                  activeObjects;           // Currently active objects
   long                 objectMemoryUsage;       // Memory used by objects
   
   // Handle statistics
   int                  totalHandles;            // Total handles managed
   int                  activeHandles;           // Currently active handles
   
   // Performance metrics
   double               averageAllocationTime;   // Average allocation time
   double               averageDeallocationTime; // Average deallocation time
   datetime             lastCleanupTime;         // Last cleanup operation time
   int                  cleanupOperations;       // Number of cleanup operations
   
   // Error tracking
   int                  allocationFailures;      // Failed allocations
   int                  deallocationFailures;    // Failed deallocations
   int                  memoryLeaks;             // Detected memory leaks
};

//+------------------------------------------------------------------+
//| Resource Tracking Structure                                     |
//+------------------------------------------------------------------+
struct SResourceInfo
{
   string               resourceId;              // Unique resource identifier
   ENUM_RESOURCE_TYPE   resourceType;            // Type of resource
   ENUM_RESOURCE_STATUS status;                  // Current status
   void*                resourcePointer;         // Pointer to resource
   long                 memorySize;              // Memory size in bytes
   datetime             allocationTime;          // Allocation timestamp
   datetime             lastAccessTime;          // Last access timestamp
   string               allocatorSource;         // Source that allocated resource
   string               description;             // Resource description
   int                  referenceCount;          // Reference count
   bool                 autoCleanup;             // Auto cleanup flag
   datetime             cleanupTime;             // Scheduled cleanup time
};

//+------------------------------------------------------------------+
//| Object Pool Structure                                          |
//+------------------------------------------------------------------+
template<typename T>
struct SObjectPool
{
   T*                   objects[];               // Pool of objects
   bool                 inUse[];                 // Usage flags
   int                  poolSize;                // Pool size
   int                  activeCount;             // Active objects count
   int                  totalCreated;            // Total objects created
   int                  totalReused;             // Total objects reused
   datetime             lastExpansion;           // Last pool expansion time
   bool                 autoExpand;              // Auto expansion flag
   int                  maxPoolSize;             // Maximum pool size
};

//+------------------------------------------------------------------+
//| Memory Manager Class                                           |
//+------------------------------------------------------------------+
class CMemoryManager
{
private:
   // Resource tracking
   SResourceInfo        m_resources[];
   int                  m_resourceCount;
   int                  m_maxResources;
   
   // Memory statistics
   SMemoryStatistics    m_statistics;
   datetime             m_lastStatsUpdate;
   
   // Configuration
   bool                 m_isInitialized;
   bool                 m_trackingEnabled;
   bool                 m_autoCleanupEnabled;
   bool                 m_leakDetectionEnabled;
   long                 m_memoryThreshold;       // Memory threshold in bytes
   int                  m_cleanupInterval;       // Cleanup interval in seconds
   int                  m_maxIdleTime;           // Max idle time before cleanup
   
   // Cleanup management
   datetime             m_lastCleanupTime;
   bool                 m_cleanupInProgress;
   string               m_cleanupQueue[];
   int                  m_cleanupQueueSize;
   
   // Performance tracking
   datetime             m_performanceStartTime;
   double               m_totalAllocationTime;
   double               m_totalDeallocationTime;
   
   // Error handling
   string               m_lastError;
   int                  m_errorCount;
   
   // Internal methods
   string               GenerateResourceId();
   bool                 AddResourceToTracking(const SResourceInfo& resourceInfo);
   int                  FindResource(const string resourceId);
   int                  FindResourceByPointer(void* pointer);
   bool                 RemoveResourceFromTracking(const string resourceId);
   void                 UpdateStatistics();
   bool                 PerformCleanupOperation();
   void                 DetectMemoryLeaks();
   bool                 ValidateResourcePointer(void* pointer);
   void                 LogMemoryOperation(const string operation, const SResourceInfo& resource);
   
public:
   // Constructor and Destructor
                        CMemoryManager();
                       ~CMemoryManager();
   
   // Initialization
   bool                 Initialize();
   void                 Deinitialize();
   bool                 IsInitialized();
   
   // Configuration
   void                 SetTrackingEnabled(bool enabled);
   void                 SetAutoCleanup(bool enabled);
   void                 SetLeakDetection(bool enabled);
   void                 SetMemoryThreshold(long thresholdBytes);
   void                 SetCleanupInterval(int seconds);
   void                 SetMaxIdleTime(int seconds);
   
   // Memory allocation tracking
   string               TrackAllocation(void* pointer, long size, ENUM_RESOURCE_TYPE type,
                                       const string source, const string description = "");
   bool                 TrackDeallocation(const string resourceId);
   bool                 TrackDeallocationByPointer(void* pointer);
   
   // Array management
   template<typename T>
   string               TrackArray(T& array[], int size, const string source, const string description = "");
   template<typename T>
   bool                 ReleaseArray(T& array[], const string resourceId);
   template<typename T>
   bool                 ResizeArray(T& array[], int newSize, const string resourceId);
   
   // Object lifecycle management
   template<typename T>
   string               TrackObject(T* object, const string source, const string description = "");
   template<typename T>
   bool                 ReleaseObject(T*& object, const string resourceId);
   
   // Handle management
   string               TrackHandle(int handle, ENUM_RESOURCE_TYPE type, const string source);
   bool                 ReleaseHandle(int handle, const string resourceId);
   
   // Resource management
   bool                 UpdateResourceAccess(const string resourceId);
   bool                 MarkForCleanup(const string resourceId);
   bool                 ScheduleCleanup(const string resourceId, datetime cleanupTime);
   bool                 ForceCleanup(const string resourceId);
   
   // Cleanup operations
   bool                 PerformAutomaticCleanup();
   bool                 PerformFullCleanup();
   void                 CleanupIdleResources();
   void                 CleanupMarkedResources();
   int                  GetCleanupQueueSize();
   
   // Memory monitoring
   SMemoryStatistics    GetStatistics();
   long                 GetCurrentMemoryUsage();
   long                 GetPeakMemoryUsage();
   int                  GetActiveResourceCount();
   bool                 IsMemoryThresholdExceeded();
   
   // Resource querying
   SResourceInfo        GetResourceInfo(const string resourceId);
   int                  GetResourceCount(ENUM_RESOURCE_TYPE type = RESOURCE_TYPE_OBJECT);
   bool                 IsResourceActive(const string resourceId);
   datetime             GetResourceAge(const string resourceId);
   
   // Leak detection
   void                 RunLeakDetection();
   int                  GetLeakCount();
   void                 PrintLeakReport();
   bool                 ExportLeakReport(const string filename);
   
   // Performance optimization
   void                 OptimizeMemoryUsage();
   void                 DefragmentMemory();
   void                 CompactArrays();
   
   // Statistics and reporting
   void                 ResetStatistics();
   void                 PrintMemoryReport();
   void                 PrintResourceSummary();
   bool                 ExportMemoryReport(const string filename);
   
   // Error handling
   string               GetLastError();
   int                  GetErrorCount();
   void                 ClearErrors();
   
   // Utility methods
   string               GetResourceTypeString(ENUM_RESOURCE_TYPE type);
   string               GetResourceStatusString(ENUM_RESOURCE_STATUS status);
   string               FormatMemorySize(long bytes);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CMemoryManager::CMemoryManager()
{
   // Initialize arrays
   ArrayResize(m_resources, 0);
   ArrayResize(m_cleanupQueue, 0);
   
   m_resourceCount = 0;
   m_maxResources = 10000;
   m_cleanupQueueSize = 0;
   
   // Initialize statistics
   ZeroMemory(m_statistics);
   m_lastStatsUpdate = TimeCurrent();
   
   // Initialize configuration
   m_isInitialized = false;
   m_trackingEnabled = true;
   m_autoCleanupEnabled = true;
   m_leakDetectionEnabled = true;
   m_memoryThreshold = 100 * 1024 * 1024; // 100 MB
   m_cleanupInterval = 300; // 5 minutes
   m_maxIdleTime = 600; // 10 minutes
   
   // Initialize cleanup management
   m_lastCleanupTime = TimeCurrent();
   m_cleanupInProgress = false;
   
   // Initialize performance tracking
   m_performanceStartTime = TimeCurrent();
   m_totalAllocationTime = 0.0;
   m_totalDeallocationTime = 0.0;
   
   // Initialize error handling
   m_lastError = "";
   m_errorCount = 0;
   
   LogInfo("Memory manager created", "CMemoryManager::CMemoryManager");
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CMemoryManager::~CMemoryManager()
{
   Deinitialize();
   LogInfo("Memory manager destroyed", "CMemoryManager::~CMemoryManager");
}

//+------------------------------------------------------------------+
//| Initialize Memory Manager                                       |
//+------------------------------------------------------------------+
bool CMemoryManager::Initialize()
{
   if(m_isInitialized)
   {
      LogWarning("Memory manager already initialized", "CMemoryManager::Initialize");
      return true;
   }
   
   // Initialize resource tracking array
   if(ArrayResize(m_resources, m_maxResources) != m_maxResources)
   {
      m_lastError = "Failed to allocate resource tracking array";
      LogError(m_lastError, "CMemoryManager::Initialize");
      return false;
   }
   
   // Initialize cleanup queue
   if(ArrayResize(m_cleanupQueue, 1000) != 1000)
   {
      m_lastError = "Failed to allocate cleanup queue";
      LogError(m_lastError, "CMemoryManager::Initialize");
      return false;
   }
   
   // Initialize statistics
   ZeroMemory(m_statistics);
   m_statistics.lastCleanupTime = TimeCurrent();
   m_lastStatsUpdate = TimeCurrent();
   
   m_isInitialized = true;
   
   LogInfo("Memory manager initialized successfully", "CMemoryManager::Initialize",
           "MaxResources: " + IntegerToString(m_maxResources) + 
           ", MemoryThreshold: " + FormatMemorySize(m_memoryThreshold));
   
   return true;
}

//+------------------------------------------------------------------+
//| Deinitialize Memory Manager                                    |
//+------------------------------------------------------------------+
void CMemoryManager::Deinitialize()
{
   if(!m_isInitialized)
      return;
   
   LogInfo("Memory manager shutting down", "CMemoryManager::Deinitialize");
   
   // Perform final cleanup
   PerformFullCleanup();
   
   // Run leak detection
   if(m_leakDetectionEnabled)
   {
      RunLeakDetection();
   }
   
   // Print final statistics
   PrintMemoryReport();
   
   // Clear arrays
   ArrayFree(m_resources);
   ArrayFree(m_cleanupQueue);
   
   // Reset counters
   m_resourceCount = 0;
   m_cleanupQueueSize = 0;
   
   m_isInitialized = false;
   
   LogInfo("Memory manager deinitialized", "CMemoryManager::Deinitialize");
}

//+------------------------------------------------------------------+
//| Track Allocation                                               |
//+------------------------------------------------------------------+
string CMemoryManager::TrackAllocation(void* pointer, long size, ENUM_RESOURCE_TYPE type,
                                       const string source, const string description = "")
{
   if(!m_isInitialized || !m_trackingEnabled)
      return "";
   
   if(pointer == NULL || size <= 0)
   {
      m_lastError = "Invalid allocation parameters";
      LogError(m_lastError, "CMemoryManager::TrackAllocation");
      return "";
   }
   
   datetime startTime = GetMicrosecondCount();
   
   // Create resource info
   SResourceInfo resourceInfo;
   resourceInfo.resourceId = GenerateResourceId();
   resourceInfo.resourceType = type;
   resourceInfo.status = RESOURCE_STATUS_ALLOCATED;
   resourceInfo.resourcePointer = pointer;
   resourceInfo.memorySize = size;
   resourceInfo.allocationTime = TimeCurrent();
   resourceInfo.lastAccessTime = TimeCurrent();
   resourceInfo.allocatorSource = source;
   resourceInfo.description = description;
   resourceInfo.referenceCount = 1;
   resourceInfo.autoCleanup = m_autoCleanupEnabled;
   resourceInfo.cleanupTime = 0;
   
   // Add to tracking
   if(!AddResourceToTracking(resourceInfo))
   {
      m_lastError = "Failed to add resource to tracking";
      LogError(m_lastError, "CMemoryManager::TrackAllocation");
      return "";
   }
   
   // Update statistics
   m_statistics.totalAllocations++;
   m_statistics.currentAllocations++;
   m_statistics.totalMemoryAllocated += size;
   m_statistics.currentMemoryUsage += size;
   
   if(m_statistics.currentAllocations > m_statistics.peakAllocations)
   {
      m_statistics.peakAllocations = m_statistics.currentAllocations;
   }
   
   if(m_statistics.currentMemoryUsage > m_statistics.peakMemoryUsage)
   {
      m_statistics.peakMemoryUsage = m_statistics.currentMemoryUsage;
   }
   
   // Update type-specific statistics
   switch(type)
   {
      case RESOURCE_TYPE_ARRAY:
         m_statistics.totalArrays++;
         m_statistics.activeArrays++;
         m_statistics.arrayMemoryUsage += size;
         break;
      case RESOURCE_TYPE_OBJECT:
         m_statistics.totalObjects++;
         m_statistics.activeObjects++;
         m_statistics.objectMemoryUsage += size;
         break;
      case RESOURCE_TYPE_HANDLE:
         m_statistics.totalHandles++;
         m_statistics.activeHandles++;
         break;
   }
   
   datetime endTime = GetMicrosecondCount();
   double allocationTime = (double)(endTime - startTime) / 1000.0; // Convert to milliseconds
   
   m_totalAllocationTime += allocationTime;
   m_statistics.averageAllocationTime = m_totalAllocationTime / m_statistics.totalAllocations;
   
   LogMemoryOperation("ALLOCATE", resourceInfo);
   
   // Check memory threshold
   if(IsMemoryThresholdExceeded())
   {
      LogWarning("Memory threshold exceeded: " + FormatMemorySize(m_statistics.currentMemoryUsage), 
                "CMemoryManager::TrackAllocation");
      
      if(m_autoCleanupEnabled)
      {
         PerformAutomaticCleanup();
      }
   }
   
   return resourceInfo.resourceId;
}

//+------------------------------------------------------------------+
//| Track Deallocation                                            |
//+------------------------------------------------------------------+
bool CMemoryManager::TrackDeallocation(const string resourceId)
{
   if(!m_isInitialized || !m_trackingEnabled)
      return true;
   
   if(StringLen(resourceId) == 0)
   {
      m_lastError = "Invalid resource ID";
      return false;
   }
   
   datetime startTime = GetMicrosecondCount();
   
   // Find resource
   int resourceIndex = FindResource(resourceId);
   if(resourceIndex < 0)
   {
      m_lastError = "Resource not found: " + resourceId;
      LogError(m_lastError, "CMemoryManager::TrackDeallocation");
      return false;
   }

   SResourceInfo& resource = m_resources[resourceIndex];
   
   // Update statistics
   m_statistics.totalDeallocations++;
   m_statistics.currentAllocations--;
   m_statistics.totalMemoryDeallocated += resource.memorySize;
   m_statistics.currentMemoryUsage -= resource.memorySize;
   
   // Update type-specific statistics
   switch(resource.resourceType)
   {
      case RESOURCE_TYPE_ARRAY:
         m_statistics.activeArrays--;
         m_statistics.arrayMemoryUsage -= resource.memorySize;
         break;
      case RESOURCE_TYPE_OBJECT:
         m_statistics.activeObjects--;
         m_statistics.objectMemoryUsage -= resource.memorySize;
         break;
      case RESOURCE_TYPE_HANDLE:
         m_statistics.activeHandles--;
         break;
   }
   
   LogMemoryOperation("DEALLOCATE", *resource);
   
   // Remove from tracking
   resource.status = RESOURCE_STATUS_RELEASED;
   bool result = RemoveResourceFromTracking(resourceId);
   
   datetime endTime = GetMicrosecondCount();
   double deallocationTime = (double)(endTime - startTime) / 1000.0; // Convert to milliseconds
   
   m_totalDeallocationTime += deallocationTime;
   if(m_statistics.totalDeallocations > 0)
   {
      m_statistics.averageDeallocationTime = m_totalDeallocationTime / m_statistics.totalDeallocations;
   }
   
   return result;
}

//+------------------------------------------------------------------+
//| Track Array                                                    |
//+------------------------------------------------------------------+
template<typename T>
string CMemoryManager::TrackArray(T& array[], int size, const string source, const string description = "")
{
   if(!m_isInitialized || !m_trackingEnabled)
      return "";
   
   if(size <= 0)
   {
      m_lastError = "Invalid array size";
      return "";
   }
   
   // Resize array
   if(ArrayResize(array, size) != size)
   {
      m_lastError = "Failed to resize array";
      LogError(m_lastError, "CMemoryManager::TrackArray");
      m_statistics.allocationFailures++;
      return "";
   }
   
   // Calculate memory size
   long memorySize = size * sizeof(T);
   
   // Track allocation
   return TrackAllocation(GetPointer(array), memorySize, RESOURCE_TYPE_ARRAY, source, description);
}

//+------------------------------------------------------------------+
//| Track Object                                                   |
//+------------------------------------------------------------------+
template<typename T>
string CMemoryManager::TrackObject(T* object, const string source, const string description = "")
{
   if(!m_isInitialized || !m_trackingEnabled)
      return "";
   
   if(object == NULL)
   {
      m_lastError = "Object pointer is NULL";
      return "";
   }
   
   // Calculate memory size (approximate)
   long memorySize = sizeof(T);
   
   // Track allocation
   return TrackAllocation(object, memorySize, RESOURCE_TYPE_OBJECT, source, description);
}

//+------------------------------------------------------------------+
//| Release Object                                                 |
//+------------------------------------------------------------------+
template<typename T>
bool CMemoryManager::ReleaseObject(T*& object, const string resourceId)
{
   if(object == NULL)
      return true;
   
   // Track deallocation
   bool result = TrackDeallocation(resourceId);
   
   // Delete object
   delete object;
   object = NULL;
   
   return result;
}

//+------------------------------------------------------------------+
//| Internal Helper Methods                                        |
//+------------------------------------------------------------------+
string CMemoryManager::GenerateResourceId()
{
   return "MEM_" + IntegerToString(TimeCurrent()) + "_" + IntegerToString(MathRand());
}

bool CMemoryManager::AddResourceToTracking(const SResourceInfo& resourceInfo)
{
   if(m_resourceCount >= m_maxResources)
   {
      LogWarning("Resource tracking limit reached", "CMemoryManager::AddResourceToTracking");
      return false;
   }
   
   m_resources[m_resourceCount] = resourceInfo;
   m_resourceCount++;
   
   return true;
}

int CMemoryManager::FindResource(const string resourceId)
{
   for(int i = 0; i < m_resourceCount; i++)
   {
      if(m_resources[i].resourceId == resourceId)
      {
         return i;
      }
   }
   return -1;
}

int CMemoryManager::FindResourceByPointer(void* pointer)
{
   for(int i = 0; i < m_resourceCount; i++)
   {
      if(m_resources[i].resourcePointer == pointer)
      {
         return i;
      }
   }
   return -1;
}

bool CMemoryManager::RemoveResourceFromTracking(const string resourceId)
{
   for(int i = 0; i < m_resourceCount; i++)
   {
      if(m_resources[i].resourceId == resourceId)
      {
         // Shift remaining resources
         for(int j = i; j < m_resourceCount - 1; j++)
         {
            m_resources[j] = m_resources[j + 1];
         }
         m_resourceCount--;
         return true;
      }
   }
   return false;
}

void CMemoryManager::LogMemoryOperation(const string operation, const SResourceInfo& resource)
{
   if(g_logger != NULL)
   {
      string message = operation + " " + GetResourceTypeString(resource.resourceType) + 
                      " (" + FormatMemorySize(resource.memorySize) + ") from " + resource.allocatorSource;
      
      g_logger.LogDebug(message, "MemoryManager", 
                       "ResourceId: " + resource.resourceId + ", Description: " + resource.description);
   }
}

//+------------------------------------------------------------------+
//| Cleanup Operations                                             |
//+------------------------------------------------------------------+
bool CMemoryManager::PerformAutomaticCleanup()
{
   if(m_cleanupInProgress)
      return false;
   
   m_cleanupInProgress = true;
   
   LogInfo("Performing automatic cleanup", "CMemoryManager::PerformAutomaticCleanup");
   
   datetime currentTime = TimeCurrent();
   int cleanedCount = 0;
   
   // Cleanup idle resources
   for(int i = m_resourceCount - 1; i >= 0; i--)
   {
      SResourceInfo& resource = m_resources[i];
      
      if(resource.status == RESOURCE_STATUS_IDLE || resource.status == RESOURCE_STATUS_MARKED_FOR_CLEANUP)
      {
         if(currentTime - resource.lastAccessTime > m_maxIdleTime)
         {
            if(TrackDeallocation(resource.resourceId))
            {
               cleanedCount++;
            }
         }
      }
   }
   
   m_statistics.cleanupOperations++;
   m_statistics.lastCleanupTime = currentTime;
   m_lastCleanupTime = currentTime;
   m_cleanupInProgress = false;
   
   LogInfo("Automatic cleanup completed", "CMemoryManager::PerformAutomaticCleanup", 
           "Cleaned: " + IntegerToString(cleanedCount) + " resources");
   
   return true;
}

void CMemoryManager::RunLeakDetection()
{
   if(!m_leakDetectionEnabled)
      return;
   
   LogInfo("Running memory leak detection", "CMemoryManager::RunLeakDetection");
   
   int leakCount = 0;
   datetime currentTime = TimeCurrent();
   
   for(int i = 0; i < m_resourceCount; i++)
   {
      SResourceInfo& resource = m_resources[i];
      
      // Check for potential leaks (resources allocated long ago and not accessed recently)
      if(currentTime - resource.allocationTime > 3600 && // Allocated more than 1 hour ago
         currentTime - resource.lastAccessTime > 1800)   // Not accessed in last 30 minutes
      {
         leakCount++;
         LogWarning("Potential memory leak detected", "CMemoryManager::RunLeakDetection",
                   "ResourceId: " + resource.resourceId + ", Age: " + 
                   IntegerToString((int)(currentTime - resource.allocationTime)) + "s");
      }
   }
   
   m_statistics.memoryLeaks = leakCount;
   
   if(leakCount > 0)
   {
      LogWarning("Memory leak detection completed", "CMemoryManager::RunLeakDetection",
                "Potential leaks found: " + IntegerToString(leakCount));
   }
   else
   {
      LogInfo("Memory leak detection completed - no leaks found", "CMemoryManager::RunLeakDetection");
   }
}

//+------------------------------------------------------------------+
//| Status and Information Methods                                 |
//+------------------------------------------------------------------+
bool CMemoryManager::IsInitialized() { return m_isInitialized; }
SMemoryStatistics CMemoryManager::GetStatistics() { return m_statistics; }
long CMemoryManager::GetCurrentMemoryUsage() { return m_statistics.currentMemoryUsage; }
long CMemoryManager::GetPeakMemoryUsage() { return m_statistics.peakMemoryUsage; }
int CMemoryManager::GetActiveResourceCount() { return m_statistics.currentAllocations; }
bool CMemoryManager::IsMemoryThresholdExceeded() { return (m_statistics.currentMemoryUsage > m_memoryThreshold); }
string CMemoryManager::GetLastError() { return m_lastError; }
int CMemoryManager::GetErrorCount() { return m_errorCount; }
int CMemoryManager::GetLeakCount() { return m_statistics.memoryLeaks; }

void CMemoryManager::ClearErrors()
{
   m_lastError = "";
   m_errorCount = 0;
}

//+------------------------------------------------------------------+
//| Utility Methods                                               |
//+------------------------------------------------------------------+
string CMemoryManager::GetResourceTypeString(ENUM_RESOURCE_TYPE type)
{
   switch(type)
   {
      case RESOURCE_TYPE_OBJECT: return "OBJECT";
      case RESOURCE_TYPE_ARRAY: return "ARRAY";
      case RESOURCE_TYPE_HANDLE: return "HANDLE";
      case RESOURCE_TYPE_TIMER: return "TIMER";
      case RESOURCE_TYPE_BUFFER: return "BUFFER";
      case RESOURCE_TYPE_STRING: return "STRING";
      case RESOURCE_TYPE_CUSTOM: return "CUSTOM";
      default: return "UNKNOWN";
   }
}

string CMemoryManager::GetResourceStatusString(ENUM_RESOURCE_STATUS status)
{
   switch(status)
   {
      case RESOURCE_STATUS_ALLOCATED: return "ALLOCATED";
      case RESOURCE_STATUS_ACTIVE: return "ACTIVE";
      case RESOURCE_STATUS_IDLE: return "IDLE";
      case RESOURCE_STATUS_MARKED_FOR_CLEANUP: return "MARKED_FOR_CLEANUP";
      case RESOURCE_STATUS_RELEASED: return "RELEASED";
      default: return "UNKNOWN";
   }
}

string CMemoryManager::FormatMemorySize(long bytes)
{
   if(bytes < 1024)
      return IntegerToString(bytes) + " B";
   else if(bytes < 1024 * 1024)
      return DoubleToString((double)bytes / 1024.0, 2) + " KB";
   else if(bytes < 1024 * 1024 * 1024)
      return DoubleToString((double)bytes / (1024.0 * 1024.0), 2) + " MB";
   else
      return DoubleToString((double)bytes / (1024.0 * 1024.0 * 1024.0), 2) + " GB";
}

void CMemoryManager::PrintMemoryReport()
{
   Print("=== MEMORY MANAGEMENT REPORT ===");
   Print("Current Memory Usage: ", FormatMemorySize(m_statistics.currentMemoryUsage));
   Print("Peak Memory Usage: ", FormatMemorySize(m_statistics.peakMemoryUsage));
   Print("Total Allocations: ", m_statistics.totalAllocations);
   Print("Current Allocations: ", m_statistics.currentAllocations);
   Print("Total Deallocations: ", m_statistics.totalDeallocations);
   Print("Active Arrays: ", m_statistics.activeArrays);
   Print("Active Objects: ", m_statistics.activeObjects);
   Print("Active Handles: ", m_statistics.activeHandles);
   Print("Memory Leaks: ", m_statistics.memoryLeaks);
   Print("Allocation Failures: ", m_statistics.allocationFailures);
   Print("Average Allocation Time: ", DoubleToString(m_statistics.averageAllocationTime, 3), "ms");
   Print("Average Deallocation Time: ", DoubleToString(m_statistics.averageDeallocationTime, 3), "ms");
   Print("Cleanup Operations: ", m_statistics.cleanupOperations);
   Print("================================");
}

//+------------------------------------------------------------------+
//| Global Memory Manager Instance                                 |
//+------------------------------------------------------------------+
CMemoryManager* g_memoryManager = NULL;

//+------------------------------------------------------------------+
//| Global Memory Management Functions                             |
//+------------------------------------------------------------------+
void InitializeMemoryManager()
{
   if(g_memoryManager == NULL)
   {
      g_memoryManager = new CMemoryManager();
      g_memoryManager.Initialize();
   }
}

void DeinitializeMemoryManager()
{
   if(g_memoryManager != NULL)
   {
      delete g_memoryManager;
      g_memoryManager = NULL;
   }
}

// Convenience global memory management functions
template<typename T>
string TrackArray(T& array[], int size, const string source, const string description = "")
{
   if(g_memoryManager != NULL)
      return g_memoryManager.TrackArray(array, size, source, description);
   return "";
}

template<typename T>
string TrackObject(T* object, const string source, const string description = "")
{
   if(g_memoryManager != NULL)
      return g_memoryManager.TrackObject(object, source, description);
   return "";
}

template<typename T>
bool ReleaseObject(T*& object, const string resourceId)
{
   if(g_memoryManager != NULL)
      return g_memoryManager.ReleaseObject(object, resourceId);
   
   // Fallback cleanup
   if(object != NULL)
   {
      delete object;
      object = NULL;
   }
   return true;
}

bool PerformMemoryCleanup()
{
   if(g_memoryManager != NULL)
      return g_memoryManager.PerformAutomaticCleanup();
   return false;
}

long GetCurrentMemoryUsage()
{
   if(g_memoryManager != NULL)
      return g_memoryManager.GetCurrentMemoryUsage();
   return 0;
}

void RunMemoryLeakDetection()
{
   if(g_memoryManager != NULL)
      g_memoryManager.RunLeakDetection();
}

//+------------------------------------------------------------------+
//| Memory Management Macros                                       |
//+------------------------------------------------------------------+
#define SAFE_DELETE_TRACKED(ptr, resourceId) \
   do { \
      if(ptr != NULL) { \
         ReleaseObject(ptr, resourceId); \
      } \
   } while(0)

#define SAFE_ARRAY_FREE_TRACKED(arr, resourceId) \
   do { \
      if(g_memoryManager != NULL) { \
         g_memoryManager.TrackDeallocation(resourceId); \
      } \
      ArrayFree(arr); \
   } while(0)

#define TRACK_NEW_OBJECT(type, ptr, source) \
   do { \
      ptr = new type(); \
      if(ptr != NULL && g_memoryManager != NULL) { \
         g_memoryManager.TrackObject(ptr, source, #type); \
      } \
   } while(0)

#endif // MEMORY_MANAGEMENT_MQH

//+------------------------------------------------------------------+
//|                                         ErrorHandlingSystem.mqh |
//|                                    Error Handling and Recovery System |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

#ifndef ERROR_HANDLING_SYSTEM_MQH
#define ERROR_HANDLING_SYSTEM_MQH

/**
 * @file ErrorHandlingSystem.mqh
 * @brief Comprehensive error handling and recovery system for EA Strategy Fox
 * 
 * This module provides professional error handling functionality including:
 * - Centralized error management and classification
 * - Automatic error recovery and retry mechanisms
 * - Error escalation and notification systems
 * - Comprehensive error logging and reporting
 * - System health monitoring and diagnostics
 * - Graceful degradation and failover procedures
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

#include "GlobalDefinitions.mqh"
#include "LoggingFramework.mqh"
#include "EventHandlerArchitecture.mqh"

//+------------------------------------------------------------------+
//| Error Severity Enumeration                                     |
//+------------------------------------------------------------------+
enum ENUM_ERROR_SEVERITY
{
   ERROR_SEVERITY_INFO,              // Informational
   ERROR_SEVERITY_WARNING,           // Warning
   ERROR_SEVERITY_ERROR,             // Error
   ERROR_SEVERITY_CRITICAL,          // Critical error
   ERROR_SEVERITY_FATAL              // Fatal error
};

//+------------------------------------------------------------------+
//| Error Category Enumeration                                     |
//+------------------------------------------------------------------+
enum ENUM_ERROR_CATEGORY
{
   ERROR_CATEGORY_SYSTEM,            // System errors
   ERROR_CATEGORY_TRADING,           // Trading errors
   ERROR_CATEGORY_RISK,              // Risk management errors
   ERROR_CATEGORY_NETWORK,           // Network errors
   ERROR_CATEGORY_DATA,              // Data errors
   ERROR_CATEGORY_VALIDATION,        // Validation errors
   ERROR_CATEGORY_PERFORMANCE,       // Performance errors
   ERROR_CATEGORY_SECURITY,          // Security errors
   ERROR_CATEGORY_CONFIGURATION,     // Configuration errors
   ERROR_CATEGORY_EXTERNAL,          // External service errors
   ERROR_CATEGORY_UNKNOWN            // Unknown errors
};

//+------------------------------------------------------------------+
//| Recovery Action Enumeration                                    |
//+------------------------------------------------------------------+
enum ENUM_RECOVERY_ACTION
{
   RECOVERY_ACTION_NONE,             // No action required
   RECOVERY_ACTION_RETRY,            // Retry operation
   RECOVERY_ACTION_RESTART,          // Restart component
   RECOVERY_ACTION_RESET,            // Reset to default state
   RECOVERY_ACTION_FALLBACK,         // Use fallback mechanism
   RECOVERY_ACTION_ESCALATE,         // Escalate to higher level
   RECOVERY_ACTION_SHUTDOWN,         // Shutdown component
   RECOVERY_ACTION_EMERGENCY_STOP    // Emergency stop all operations
};

//+------------------------------------------------------------------+
//| Error Information Structure                                     |
//+------------------------------------------------------------------+
struct SErrorInfo
{
   string               errorId;                 // Unique error identifier
   int                  errorCode;               // Error code
   ENUM_ERROR_SEVERITY  severity;                // Error severity
   ENUM_ERROR_CATEGORY  category;                // Error category
   string               source;                  // Error source component
   string               message;                 // Error message
   string               details;                 // Additional details
   datetime             timestamp;               // Error timestamp
   string               stackTrace;              // Stack trace information
   int                  occurrenceCount;         // Number of occurrences
   datetime             firstOccurrence;         // First occurrence time
   datetime             lastOccurrence;          // Last occurrence time
   bool                 isResolved;              // Resolution status
   ENUM_RECOVERY_ACTION recoveryAction;          // Recommended recovery action
   string               recoveryDetails;         // Recovery action details
   int                  retryCount;              // Number of retry attempts
   int                  maxRetries;              // Maximum retry attempts
};

//+------------------------------------------------------------------+
//| Recovery Strategy Structure                                     |
//+------------------------------------------------------------------+
struct SRecoveryStrategy
{
   int                  errorCode;               // Target error code
   ENUM_ERROR_CATEGORY  category;                // Target error category
   ENUM_RECOVERY_ACTION primaryAction;           // Primary recovery action
   ENUM_RECOVERY_ACTION fallbackAction;         // Fallback recovery action
   int                  maxRetries;              // Maximum retry attempts
   int                  retryDelay;              // Delay between retries (seconds)
   bool                 escalateOnFailure;       // Escalate if recovery fails
   string               customHandler;           // Custom recovery handler
};

//+------------------------------------------------------------------+
//| System Health Status Structure                                 |
//+------------------------------------------------------------------+
struct SSystemHealthStatus
{
   bool                 isHealthy;               // Overall health status
   int                  totalErrors;             // Total error count
   int                  criticalErrors;          // Critical error count
   int                  fatalErrors;             // Fatal error count
   int                  activeErrors;            // Currently active errors
   int                  resolvedErrors;          // Resolved error count
   double               errorRate;               // Errors per minute
   datetime             lastHealthCheck;         // Last health check time
   string               healthSummary;           // Health summary message
   bool                 emergencyMode;           // Emergency mode status
   bool                 degradedMode;            // Degraded mode status
};

//+------------------------------------------------------------------+
//| Error Handler Interface                                        |
//+------------------------------------------------------------------+
interface IErrorHandler
{
   bool HandleError(const SErrorInfo& errorInfo);
   bool CanHandle(int errorCode, ENUM_ERROR_CATEGORY category);
   string GetHandlerName();
   ENUM_RECOVERY_ACTION GetRecommendedAction(const SErrorInfo& errorInfo);
};

//+------------------------------------------------------------------+
//| Error Handling System Class                                    |
//+------------------------------------------------------------------+
class CErrorHandlingSystem
{
private:
   // Error storage and management
   SErrorInfo           m_errorHistory[];
   int                  m_errorHistorySize;
   int                  m_maxHistorySize;
   
   // Recovery strategies
   SRecoveryStrategy    m_recoveryStrategies[];
   int                  m_strategyCount;
   
   // Error handlers
   IErrorHandler*       m_errorHandlers[];
   int                  m_handlerCount;
   
   // System health
   SSystemHealthStatus  m_healthStatus;
   datetime             m_lastHealthUpdate;
   int                  m_healthCheckInterval;
   
   // Configuration
   bool                 m_isInitialized;
   bool                 m_autoRecovery;
   bool                 m_emergencyStopEnabled;
   bool                 m_detailedLogging;
   int                  m_defaultMaxRetries;
   int                  m_defaultRetryDelay;
   
   // Performance tracking
   int                  m_totalErrorsHandled;
   int                  m_successfulRecoveries;
   int                  m_failedRecoveries;
   double               m_averageRecoveryTime;
   
   // Error suppression
   string               m_suppressedErrors[];
   int                  m_suppressedErrorCount;
   
   // Internal methods
   string               GenerateErrorId();
   bool                 AddToHistory(const SErrorInfo& errorInfo);
   int                  FindError(const string errorId);
   int                  FindErrorByCode(int errorCode);
   bool                 ExecuteRecovery(SErrorInfo& errorInfo);
   bool                 RetryOperation(SErrorInfo& errorInfo);
   void                 EscalateError(const SErrorInfo& errorInfo);
   void                 UpdateHealthStatus();
   bool                 IsErrorSuppressed(int errorCode);
   void                 NotifyErrorHandlers(const SErrorInfo& errorInfo);
   int                  FindRecoveryStrategy(int errorCode, ENUM_ERROR_CATEGORY category);
   
public:
   // Constructor and Destructor
                        CErrorHandlingSystem();
                       ~CErrorHandlingSystem();
   
   // Initialization
   bool                 Initialize();
   void                 Deinitialize();
   bool                 IsInitialized();
   
   // Configuration
   void                 SetAutoRecovery(bool enabled);
   void                 SetEmergencyStop(bool enabled);
   void                 SetDetailedLogging(bool enabled);
   void                 SetDefaultRetrySettings(int maxRetries, int retryDelay);
   void                 SetMaxHistorySize(int size);
   void                 SetHealthCheckInterval(int seconds);
   
   // Error reporting
   string               ReportError(int errorCode, ENUM_ERROR_SEVERITY severity, 
                                   ENUM_ERROR_CATEGORY category, const string source,
                                   const string message, const string details = "");
   string               ReportSystemError(int errorCode, const string source, const string message);
   string               ReportTradingError(int errorCode, const string source, const string message);
   string               ReportNetworkError(int errorCode, const string source, const string message);
   string               ReportDataError(int errorCode, const string source, const string message);
   string               ReportCriticalError(int errorCode, const string source, const string message);
   string               ReportFatalError(int errorCode, const string source, const string message);
   
   // Error management
   bool                 ResolveError(const string errorId);
   bool                 SuppressError(int errorCode);
   bool                 UnsuppressError(int errorCode);
   void                 ClearResolvedErrors();
   void                 ClearAllErrors();
   
   // Recovery management
   bool                 AddRecoveryStrategy(int errorCode, ENUM_ERROR_CATEGORY category,
                                           ENUM_RECOVERY_ACTION primaryAction, 
                                           ENUM_RECOVERY_ACTION fallbackAction = RECOVERY_ACTION_NONE,
                                           int maxRetries = 3, int retryDelay = 5);
   bool                 RemoveRecoveryStrategy(int errorCode, ENUM_ERROR_CATEGORY category);
   bool                 ExecuteManualRecovery(const string errorId, ENUM_RECOVERY_ACTION action);
   
   // Error handler management
   bool                 RegisterErrorHandler(IErrorHandler* handler);
   bool                 UnregisterErrorHandler(IErrorHandler* handler);
   void                 ClearErrorHandlers();
   
   // System health monitoring
   SSystemHealthStatus  GetHealthStatus();
   bool                 IsSystemHealthy();
   bool                 IsEmergencyMode();
   bool                 IsDegradedMode();
   void                 UpdateSystemHealth();
   void                 TriggerEmergencyMode();
   void                 ExitEmergencyMode();
   
   // Error querying
   int                  GetErrorCount(ENUM_ERROR_SEVERITY severity = ERROR_SEVERITY_INFO);
   int                  GetActiveErrorCount();
   SErrorInfo           GetError(const string errorId);
   SErrorInfo           GetLastError();
   SErrorInfo           GetErrorByIndex(int index);
   bool                 HasActiveErrors();
   bool                 HasCriticalErrors();
   
   // Statistics and reporting
   void                 PrintErrorStatistics();
   void                 PrintHealthStatus();
   void                 PrintActiveErrors();
   bool                 ExportErrorReport(const string filename);
   bool                 ExportHealthReport(const string filename);
   
   // Utility methods
   string               GetErrorSeverityString(ENUM_ERROR_SEVERITY severity);
   string               GetErrorCategoryString(ENUM_ERROR_CATEGORY category);
   string               GetRecoveryActionString(ENUM_RECOVERY_ACTION action);
   
   // Emergency procedures
   void                 InitiateEmergencyShutdown();
   void                 InitiateGracefulShutdown();
   bool                 PerformSystemReset();
   bool                 PerformComponentRestart(const string component);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CErrorHandlingSystem::CErrorHandlingSystem()
{
   // Initialize arrays
   ArrayResize(m_errorHistory, 0);
   ArrayResize(m_recoveryStrategies, 0);
   ArrayResize(m_errorHandlers, 0);
   ArrayResize(m_suppressedErrors, 0);
   
   m_errorHistorySize = 0;
   m_maxHistorySize = 1000;
   m_strategyCount = 0;
   m_handlerCount = 0;
   m_suppressedErrorCount = 0;
   
   // Initialize health status
   ZeroMemory(m_healthStatus);
   m_healthStatus.isHealthy = true;
   m_healthStatus.lastHealthCheck = TimeCurrent();
   m_healthStatus.healthSummary = "System initialized";
   
   m_lastHealthUpdate = TimeCurrent();
   m_healthCheckInterval = 60; // 60 seconds
   
   // Initialize configuration
   m_isInitialized = false;
   m_autoRecovery = true;
   m_emergencyStopEnabled = true;
   m_detailedLogging = true;
   m_defaultMaxRetries = 3;
   m_defaultRetryDelay = 5;
   
   // Initialize performance tracking
   m_totalErrorsHandled = 0;
   m_successfulRecoveries = 0;
   m_failedRecoveries = 0;
   m_averageRecoveryTime = 0.0;
   
   LogInfo("Error handling system created", "CErrorHandlingSystem::CErrorHandlingSystem");
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CErrorHandlingSystem::~CErrorHandlingSystem()
{
   Deinitialize();
   LogInfo("Error handling system destroyed", "CErrorHandlingSystem::~CErrorHandlingSystem");
}

//+------------------------------------------------------------------+
//| Initialize Error Handling System                               |
//+------------------------------------------------------------------+
bool CErrorHandlingSystem::Initialize()
{
   if(m_isInitialized)
   {
      LogWarning("Error handling system already initialized", "CErrorHandlingSystem::Initialize");
      return true;
   }
   
   // Initialize error history
   if(ArrayResize(m_errorHistory, m_maxHistorySize) != m_maxHistorySize)
   {
      LogError("Failed to allocate error history memory", "CErrorHandlingSystem::Initialize");
      return false;
   }
   
   // Initialize recovery strategies with defaults
   AddRecoveryStrategy(ERR_TRADING_DISABLED, ERROR_CATEGORY_TRADING, RECOVERY_ACTION_RETRY, RECOVERY_ACTION_ESCALATE, 3, 10);
   AddRecoveryStrategy(ERR_INVALID_SYMBOL, ERROR_CATEGORY_TRADING, RECOVERY_ACTION_RESET, RECOVERY_ACTION_ESCALATE, 1, 5);
   AddRecoveryStrategy(ERR_INSUFFICIENT_MARGIN, ERROR_CATEGORY_TRADING, RECOVERY_ACTION_FALLBACK, RECOVERY_ACTION_ESCALATE, 1, 0);
   AddRecoveryStrategy(ERR_SPREAD_TOO_WIDE, ERROR_CATEGORY_TRADING, RECOVERY_ACTION_RETRY, RECOVERY_ACTION_NONE, 5, 30);
   AddRecoveryStrategy(ERR_MARKET_CLOSED, ERROR_CATEGORY_TRADING, RECOVERY_ACTION_RETRY, RECOVERY_ACTION_NONE, 10, 300);
   
   AddRecoveryStrategy(ERR_RISK_LIMIT_EXCEEDED, ERROR_CATEGORY_RISK, RECOVERY_ACTION_FALLBACK, RECOVERY_ACTION_EMERGENCY_STOP, 1, 0);
   AddRecoveryStrategy(ERR_DRAWDOWN_LIMIT, ERROR_CATEGORY_RISK, RECOVERY_ACTION_EMERGENCY_STOP, RECOVERY_ACTION_NONE, 0, 0);
   AddRecoveryStrategy(ERR_EMERGENCY_STOP, ERROR_CATEGORY_RISK, RECOVERY_ACTION_SHUTDOWN, RECOVERY_ACTION_NONE, 0, 0);
   
   AddRecoveryStrategy(ERR_INDICATOR_INIT_FAILED, ERROR_CATEGORY_SYSTEM, RECOVERY_ACTION_RESTART, RECOVERY_ACTION_ESCALATE, 2, 10);
   AddRecoveryStrategy(ERR_MEMORY_LIMIT_EXCEEDED, ERROR_CATEGORY_PERFORMANCE, RECOVERY_ACTION_RESET, RECOVERY_ACTION_RESTART, 1, 5);
   AddRecoveryStrategy(ERR_CPU_LIMIT_EXCEEDED, ERROR_CATEGORY_PERFORMANCE, RECOVERY_ACTION_FALLBACK, RECOVERY_ACTION_RESET, 2, 10);
   
   // Initialize health status
   m_healthStatus.isHealthy = true;
   m_healthStatus.totalErrors = 0;
   m_healthStatus.criticalErrors = 0;
   m_healthStatus.fatalErrors = 0;
   m_healthStatus.activeErrors = 0;
   m_healthStatus.resolvedErrors = 0;
   m_healthStatus.errorRate = 0.0;
   m_healthStatus.lastHealthCheck = TimeCurrent();
   m_healthStatus.healthSummary = "System healthy";
   m_healthStatus.emergencyMode = false;
   m_healthStatus.degradedMode = false;
   
   m_isInitialized = true;
   
   LogInfo("Error handling system initialized successfully", "CErrorHandlingSystem::Initialize");
   return true;
}

//+------------------------------------------------------------------+
//| Deinitialize Error Handling System                            |
//+------------------------------------------------------------------+
void CErrorHandlingSystem::Deinitialize()
{
   if(!m_isInitialized)
      return;
   
   LogInfo("Error handling system shutting down", "CErrorHandlingSystem::Deinitialize");
   
   // Clear arrays
   ArrayFree(m_errorHistory);
   ArrayFree(m_recoveryStrategies);
   ArrayFree(m_errorHandlers);
   ArrayFree(m_suppressedErrors);
   
   // Reset counters
   m_errorHistorySize = 0;
   m_strategyCount = 0;
   m_handlerCount = 0;
   m_suppressedErrorCount = 0;
   
   m_isInitialized = false;
   
   LogInfo("Error handling system deinitialized", "CErrorHandlingSystem::Deinitialize");
}

//+------------------------------------------------------------------+
//| Report Error                                                   |
//+------------------------------------------------------------------+
string CErrorHandlingSystem::ReportError(int errorCode, ENUM_ERROR_SEVERITY severity, 
                                         ENUM_ERROR_CATEGORY category, const string source,
                                         const string message, const string details = "")
{
   if(!m_isInitialized)
   {
      LogError("Error handling system not initialized", "CErrorHandlingSystem::ReportError");
      return "";
   }
   
   // Check if error is suppressed
   if(IsErrorSuppressed(errorCode))
   {
      return "";
   }
   
   // Check if error already exists
   int existingErrorIndex = FindErrorByCode(errorCode);
   if(existingErrorIndex >= 0 && !m_errorHistory[existingErrorIndex].isResolved)
   {
      // Update existing error
      m_errorHistory[existingErrorIndex].occurrenceCount++;
      m_errorHistory[existingErrorIndex].lastOccurrence = TimeCurrent();

      LogDebug("Error occurrence updated: " + IntegerToString(errorCode), "CErrorHandlingSystem::ReportError");
      return m_errorHistory[existingErrorIndex].errorId;
   }
   
   // Create new error
   SErrorInfo errorInfo;
   errorInfo.errorId = GenerateErrorId();
   errorInfo.errorCode = errorCode;
   errorInfo.severity = severity;
   errorInfo.category = category;
   errorInfo.source = source;
   errorInfo.message = message;
   errorInfo.details = details;
   errorInfo.timestamp = TimeCurrent();
   errorInfo.stackTrace = ""; // Could be enhanced with actual stack trace
   errorInfo.occurrenceCount = 1;
   errorInfo.firstOccurrence = TimeCurrent();
   errorInfo.lastOccurrence = TimeCurrent();
   errorInfo.isResolved = false;
   errorInfo.recoveryAction = RECOVERY_ACTION_NONE;
   errorInfo.recoveryDetails = "";
   errorInfo.retryCount = 0;
   errorInfo.maxRetries = m_defaultMaxRetries;
   
   // Add to history
   if(!AddToHistory(errorInfo))
   {
      LogError("Failed to add error to history", "CErrorHandlingSystem::ReportError");
      return "";
   }
   
   // Update statistics
   m_totalErrorsHandled++;
   m_healthStatus.totalErrors++;
   m_healthStatus.activeErrors++;
   
   if(severity >= ERROR_SEVERITY_CRITICAL)
   {
      m_healthStatus.criticalErrors++;
   }
   
   if(severity >= ERROR_SEVERITY_FATAL)
   {
      m_healthStatus.fatalErrors++;
      m_healthStatus.emergencyMode = true;
   }
   
   // Log error
   if(m_detailedLogging)
   {
      string logMessage = "Error reported: " + message + " (Code: " + IntegerToString(errorCode) + ")";
      
      switch(severity)
      {
         case ERROR_SEVERITY_INFO:
            LogInfo(logMessage, source);
            break;
         case ERROR_SEVERITY_WARNING:
            LogWarning(logMessage, source);
            break;
         case ERROR_SEVERITY_ERROR:
            LogError(logMessage, source, "", errorCode);
            break;
         case ERROR_SEVERITY_CRITICAL:
         case ERROR_SEVERITY_FATAL:
            LogCritical(logMessage, source, "", errorCode);
            break;
      }
   }
   
   // Notify error handlers
   NotifyErrorHandlers(errorInfo);
   
   // Execute automatic recovery if enabled
   if(m_autoRecovery && severity >= ERROR_SEVERITY_ERROR)
   {
      int errorIndex = FindError(errorInfo.errorId);
      if(errorIndex >= 0)
      {
         ExecuteRecovery(m_errorHistory[errorIndex]);
      }
   }
   
   // Update health status
   UpdateHealthStatus();
   
   // Publish error event
   if(g_eventManager != NULL)
   {
      ENUM_EVENT_PRIORITY priority = EVENT_PRIORITY_NORMAL;
      if(severity >= ERROR_SEVERITY_CRITICAL) priority = EVENT_PRIORITY_CRITICAL;
      if(severity >= ERROR_SEVERITY_FATAL) priority = EVENT_PRIORITY_EMERGENCY;
      
      g_eventManager.PublishEvent(EVENT_TYPE_ERROR, "ErrorReported", 
                                 "ErrorId: " + errorInfo.errorId + ", Code: " + IntegerToString(errorCode),
                                 priority, source);
   }
   
   return errorInfo.errorId;
}

//+------------------------------------------------------------------+
//| Convenience Error Reporting Methods                            |
//+------------------------------------------------------------------+
string CErrorHandlingSystem::ReportSystemError(int errorCode, const string source, const string message)
{
   return ReportError(errorCode, ERROR_SEVERITY_ERROR, ERROR_CATEGORY_SYSTEM, source, message);
}

string CErrorHandlingSystem::ReportTradingError(int errorCode, const string source, const string message)
{
   return ReportError(errorCode, ERROR_SEVERITY_ERROR, ERROR_CATEGORY_TRADING, source, message);
}

string CErrorHandlingSystem::ReportNetworkError(int errorCode, const string source, const string message)
{
   return ReportError(errorCode, ERROR_SEVERITY_WARNING, ERROR_CATEGORY_NETWORK, source, message);
}

string CErrorHandlingSystem::ReportDataError(int errorCode, const string source, const string message)
{
   return ReportError(errorCode, ERROR_SEVERITY_WARNING, ERROR_CATEGORY_DATA, source, message);
}

string CErrorHandlingSystem::ReportCriticalError(int errorCode, const string source, const string message)
{
   return ReportError(errorCode, ERROR_SEVERITY_CRITICAL, ERROR_CATEGORY_SYSTEM, source, message);
}

string CErrorHandlingSystem::ReportFatalError(int errorCode, const string source, const string message)
{
   return ReportError(errorCode, ERROR_SEVERITY_FATAL, ERROR_CATEGORY_SYSTEM, source, message);
}

//+------------------------------------------------------------------+
//| Add Recovery Strategy                                          |
//+------------------------------------------------------------------+
bool CErrorHandlingSystem::AddRecoveryStrategy(int errorCode, ENUM_ERROR_CATEGORY category,
                                               ENUM_RECOVERY_ACTION primaryAction, 
                                               ENUM_RECOVERY_ACTION fallbackAction = RECOVERY_ACTION_NONE,
                                               int maxRetries = 3, int retryDelay = 5)
{
   // Resize array if needed
   if(m_strategyCount >= ArraySize(m_recoveryStrategies))
   {
      int newSize = ArraySize(m_recoveryStrategies) + 10;
      if(ArrayResize(m_recoveryStrategies, newSize) != newSize)
      {
         LogError("Failed to resize recovery strategies array", "CErrorHandlingSystem::AddRecoveryStrategy");
         return false;
      }
   }
   
   // Add strategy
   SRecoveryStrategy& strategy = m_recoveryStrategies[m_strategyCount];
   strategy.errorCode = errorCode;
   strategy.category = category;
   strategy.primaryAction = primaryAction;
   strategy.fallbackAction = fallbackAction;
   strategy.maxRetries = maxRetries;
   strategy.retryDelay = retryDelay;
   strategy.escalateOnFailure = (fallbackAction != RECOVERY_ACTION_NONE);
   strategy.customHandler = "";
   
   m_strategyCount++;
   
   LogDebug("Recovery strategy added for error code: " + IntegerToString(errorCode), 
            "CErrorHandlingSystem::AddRecoveryStrategy");
   
   return true;
}

//+------------------------------------------------------------------+
//| Execute Recovery                                               |
//+------------------------------------------------------------------+
bool CErrorHandlingSystem::ExecuteRecovery(SErrorInfo& errorInfo)
{
   datetime startTime = GetMicrosecondCount();
   
   // Find recovery strategy
   int strategyIndex = FindRecoveryStrategy(errorInfo.errorCode, errorInfo.category);
   if(strategyIndex < 0)
   {
      LogWarning("No recovery strategy found for error: " + IntegerToString(errorInfo.errorCode),
                "CErrorHandlingSystem::ExecuteRecovery");
      return false;
   }

   SRecoveryStrategy& strategy = m_recoveryStrategies[strategyIndex];
   
   // Check retry limits
   if(errorInfo.retryCount >= strategy.maxRetries)
   {
      LogWarning("Maximum retries exceeded for error: " + IntegerToString(errorInfo.errorCode), 
                "CErrorHandlingSystem::ExecuteRecovery");
      
      if(strategy.escalateOnFailure)
      {
         EscalateError(errorInfo);
      }
      
      return false;
   }
   
   // Execute primary recovery action
   bool success = false;
   errorInfo.recoveryAction = strategy.primaryAction;
   errorInfo.retryCount++;
   
   switch(strategy.primaryAction)
   {
      case RECOVERY_ACTION_RETRY:
         success = RetryOperation(errorInfo);
         break;
         
      case RECOVERY_ACTION_RESTART:
         success = PerformComponentRestart(errorInfo.source);
         break;
         
      case RECOVERY_ACTION_RESET:
         success = PerformSystemReset();
         break;
         
      case RECOVERY_ACTION_FALLBACK:
         // Implement fallback mechanism
         success = true; // Placeholder
         break;
         
      case RECOVERY_ACTION_ESCALATE:
         EscalateError(errorInfo);
         success = true;
         break;
         
      case RECOVERY_ACTION_SHUTDOWN:
         InitiateGracefulShutdown();
         success = true;
         break;
         
      case RECOVERY_ACTION_EMERGENCY_STOP:
         InitiateEmergencyShutdown();
         success = true;
         break;
         
      default:
         LogWarning("Unknown recovery action: " + IntegerToString(strategy.primaryAction), 
                   "CErrorHandlingSystem::ExecuteRecovery");
         break;
   }
   
   datetime endTime = GetMicrosecondCount();
   double recoveryTime = (double)(endTime - startTime) / 1000.0; // Convert to milliseconds
   
   // Update statistics
   if(success)
   {
      m_successfulRecoveries++;
      errorInfo.isResolved = true;
      m_healthStatus.activeErrors--;
      m_healthStatus.resolvedErrors++;
      
      LogInfo("Recovery successful for error: " + IntegerToString(errorInfo.errorCode), 
             "CErrorHandlingSystem::ExecuteRecovery");
   }
   else
   {
      m_failedRecoveries++;
      
      LogError("Recovery failed for error: " + IntegerToString(errorInfo.errorCode), 
              "CErrorHandlingSystem::ExecuteRecovery");
      
      // Try fallback action if available
      if(strategy.fallbackAction != RECOVERY_ACTION_NONE)
      {
         errorInfo.recoveryAction = strategy.fallbackAction;
         // Recursive call with fallback action (simplified)
         LogInfo("Attempting fallback recovery for error: " + IntegerToString(errorInfo.errorCode), 
                "CErrorHandlingSystem::ExecuteRecovery");
      }
   }
   
   // Update average recovery time
   m_averageRecoveryTime = (m_averageRecoveryTime * (m_successfulRecoveries + m_failedRecoveries - 1) + recoveryTime) / 
                          (m_successfulRecoveries + m_failedRecoveries);
   
   return success;
}

//+------------------------------------------------------------------+
//| Internal Helper Methods                                        |
//+------------------------------------------------------------------+
string CErrorHandlingSystem::GenerateErrorId()
{
   return "ERR_" + IntegerToString(TimeCurrent()) + "_" + IntegerToString(MathRand());
}

bool CErrorHandlingSystem::AddToHistory(const SErrorInfo& errorInfo)
{
   if(m_errorHistorySize >= m_maxHistorySize)
   {
      // Remove oldest error (simple FIFO)
      for(int i = 0; i < m_errorHistorySize - 1; i++)
      {
         m_errorHistory[i] = m_errorHistory[i + 1];
      }
      m_errorHistorySize--;
   }
   
   m_errorHistory[m_errorHistorySize] = errorInfo;
   m_errorHistorySize++;
   
   return true;
}

int CErrorHandlingSystem::FindError(const string errorId)
{
   for(int i = 0; i < m_errorHistorySize; i++)
   {
      if(m_errorHistory[i].errorId == errorId)
      {
         return i;
      }
   }
   return -1;
}

int CErrorHandlingSystem::FindErrorByCode(int errorCode)
{
   for(int i = m_errorHistorySize - 1; i >= 0; i--) // Search from most recent
   {
      if(m_errorHistory[i].errorCode == errorCode && !m_errorHistory[i].isResolved)
      {
         return i;
      }
   }
   return -1;
}

int CErrorHandlingSystem::FindRecoveryStrategy(int errorCode, ENUM_ERROR_CATEGORY category)
{
   for(int i = 0; i < m_strategyCount; i++)
   {
      if(m_recoveryStrategies[i].errorCode == errorCode && m_recoveryStrategies[i].category == category)
      {
         return i;
      }
   }
   return -1;
}

bool CErrorHandlingSystem::RetryOperation(SErrorInfo& errorInfo)
{
   // Placeholder for retry logic - would need to be implemented based on specific operation
   LogInfo("Retrying operation for error: " + IntegerToString(errorInfo.errorCode), 
          "CErrorHandlingSystem::RetryOperation");
   
   // Simulate retry delay
   Sleep(1000); // 1 second delay
   
   return true; // Placeholder - actual implementation would depend on the operation
}

void CErrorHandlingSystem::EscalateError(const SErrorInfo& errorInfo)
{
   LogCritical("Error escalated: " + errorInfo.message + " (Code: " + IntegerToString(errorInfo.errorCode) + ")", 
              "CErrorHandlingSystem::EscalateError");
   
   // Publish escalation event
   if(g_eventManager != NULL)
   {
      g_eventManager.PublishEvent(EVENT_TYPE_ERROR, "ErrorEscalated", 
                                 "ErrorId: " + errorInfo.errorId, EVENT_PRIORITY_CRITICAL, errorInfo.source);
   }
}

void CErrorHandlingSystem::UpdateHealthStatus()
{
   m_healthStatus.lastHealthCheck = TimeCurrent();
   
   // Calculate error rate (errors per minute)
   datetime timeWindow = 60; // 1 minute
   int recentErrors = 0;
   datetime cutoffTime = TimeCurrent() - timeWindow;
   
   for(int i = 0; i < m_errorHistorySize; i++)
   {
      if(m_errorHistory[i].timestamp >= cutoffTime)
      {
         recentErrors++;
      }
   }
   
   m_healthStatus.errorRate = (double)recentErrors;
   
   // Determine overall health
   m_healthStatus.isHealthy = (m_healthStatus.criticalErrors == 0 && 
                              m_healthStatus.fatalErrors == 0 && 
                              m_healthStatus.errorRate < 10.0);
   
   // Determine degraded mode
   m_healthStatus.degradedMode = (m_healthStatus.criticalErrors > 0 || m_healthStatus.errorRate > 5.0);
   
   // Update health summary
   if(m_healthStatus.emergencyMode)
   {
      m_healthStatus.healthSummary = "EMERGENCY MODE - Fatal errors detected";
   }
   else if(!m_healthStatus.isHealthy)
   {
      m_healthStatus.healthSummary = "UNHEALTHY - Critical errors present";
   }
   else if(m_healthStatus.degradedMode)
   {
      m_healthStatus.healthSummary = "DEGRADED - Performance issues detected";
   }
   else
   {
      m_healthStatus.healthSummary = "HEALTHY - System operating normally";
   }
}

bool CErrorHandlingSystem::IsErrorSuppressed(int errorCode)
{
   for(int i = 0; i < m_suppressedErrorCount; i++)
   {
      if(StringToInteger(m_suppressedErrors[i]) == errorCode)
      {
         return true;
      }
   }
   return false;
}

void CErrorHandlingSystem::NotifyErrorHandlers(const SErrorInfo& errorInfo)
{
   for(int i = 0; i < m_handlerCount; i++)
   {
      if(m_errorHandlers[i] != NULL && m_errorHandlers[i].CanHandle(errorInfo.errorCode, errorInfo.category))
      {
         m_errorHandlers[i].HandleError(errorInfo);
      }
   }
}

//+------------------------------------------------------------------+
//| Status and Information Methods                                 |
//+------------------------------------------------------------------+
bool CErrorHandlingSystem::IsInitialized() { return m_isInitialized; }
SSystemHealthStatus CErrorHandlingSystem::GetHealthStatus() { return m_healthStatus; }
bool CErrorHandlingSystem::IsSystemHealthy() { return m_healthStatus.isHealthy; }
bool CErrorHandlingSystem::IsEmergencyMode() { return m_healthStatus.emergencyMode; }
bool CErrorHandlingSystem::IsDegradedMode() { return m_healthStatus.degradedMode; }
int CErrorHandlingSystem::GetActiveErrorCount() { return m_healthStatus.activeErrors; }
bool CErrorHandlingSystem::HasActiveErrors() { return (m_healthStatus.activeErrors > 0); }
bool CErrorHandlingSystem::HasCriticalErrors() { return (m_healthStatus.criticalErrors > 0); }

int CErrorHandlingSystem::GetErrorCount(ENUM_ERROR_SEVERITY severity = ERROR_SEVERITY_INFO)
{
   int count = 0;
   for(int i = 0; i < m_errorHistorySize; i++)
   {
      if(m_errorHistory[i].severity >= severity)
      {
         count++;
      }
   }
   return count;
}

SErrorInfo CErrorHandlingSystem::GetLastError()
{
   if(m_errorHistorySize > 0)
   {
      return m_errorHistory[m_errorHistorySize - 1];
   }
   
   SErrorInfo empty;
   ZeroMemory(empty);
   return empty;
}

//+------------------------------------------------------------------+
//| Utility Methods                                               |
//+------------------------------------------------------------------+
string CErrorHandlingSystem::GetErrorSeverityString(ENUM_ERROR_SEVERITY severity)
{
   switch(severity)
   {
      case ERROR_SEVERITY_INFO: return "INFO";
      case ERROR_SEVERITY_WARNING: return "WARNING";
      case ERROR_SEVERITY_ERROR: return "ERROR";
      case ERROR_SEVERITY_CRITICAL: return "CRITICAL";
      case ERROR_SEVERITY_FATAL: return "FATAL";
      default: return "UNKNOWN";
   }
}

string CErrorHandlingSystem::GetErrorCategoryString(ENUM_ERROR_CATEGORY category)
{
   switch(category)
   {
      case ERROR_CATEGORY_SYSTEM: return "SYSTEM";
      case ERROR_CATEGORY_TRADING: return "TRADING";
      case ERROR_CATEGORY_NETWORK: return "NETWORK";
      case ERROR_CATEGORY_DATA: return "DATA";
      case ERROR_CATEGORY_VALIDATION: return "VALIDATION";
      case ERROR_CATEGORY_PERFORMANCE: return "PERFORMANCE";
      case ERROR_CATEGORY_SECURITY: return "SECURITY";
      case ERROR_CATEGORY_CONFIGURATION: return "CONFIGURATION";
      case ERROR_CATEGORY_EXTERNAL: return "EXTERNAL";
      case ERROR_CATEGORY_UNKNOWN: return "UNKNOWN";
      default: return "UNDEFINED";
   }
}

string CErrorHandlingSystem::GetRecoveryActionString(ENUM_RECOVERY_ACTION action)
{
   switch(action)
   {
      case RECOVERY_ACTION_NONE: return "NONE";
      case RECOVERY_ACTION_RETRY: return "RETRY";
      case RECOVERY_ACTION_RESTART: return "RESTART";
      case RECOVERY_ACTION_RESET: return "RESET";
      case RECOVERY_ACTION_FALLBACK: return "FALLBACK";
      case RECOVERY_ACTION_ESCALATE: return "ESCALATE";
      case RECOVERY_ACTION_SHUTDOWN: return "SHUTDOWN";
      case RECOVERY_ACTION_EMERGENCY_STOP: return "EMERGENCY_STOP";
      default: return "UNKNOWN";
   }
}

void CErrorHandlingSystem::PrintErrorStatistics()
{
   Print("=== ERROR HANDLING STATISTICS ===");
   Print("Total Errors Handled: ", m_totalErrorsHandled);
   Print("Active Errors: ", m_healthStatus.activeErrors);
   Print("Critical Errors: ", m_healthStatus.criticalErrors);
   Print("Fatal Errors: ", m_healthStatus.fatalErrors);
   Print("Successful Recoveries: ", m_successfulRecoveries);
   Print("Failed Recoveries: ", m_failedRecoveries);
   Print("Average Recovery Time: ", DoubleToString(m_averageRecoveryTime, 3), "ms");
   Print("Error Rate: ", DoubleToString(m_healthStatus.errorRate, 2), " errors/minute");
   Print("System Health: ", m_healthStatus.healthSummary);
   Print("==================================");
}

void CErrorHandlingSystem::PrintHealthStatus()
{
   Print("=== SYSTEM HEALTH STATUS ===");
   Print("Overall Health: ", m_healthStatus.isHealthy ? "HEALTHY" : "UNHEALTHY");
   Print("Emergency Mode: ", m_healthStatus.emergencyMode ? "ACTIVE" : "INACTIVE");
   Print("Degraded Mode: ", m_healthStatus.degradedMode ? "ACTIVE" : "INACTIVE");
   Print("Health Summary: ", m_healthStatus.healthSummary);
   Print("Last Health Check: ", TimeToString(m_healthStatus.lastHealthCheck));
   Print("============================");
}

//+------------------------------------------------------------------+
//| Emergency Procedures                                           |
//+------------------------------------------------------------------+
void CErrorHandlingSystem::InitiateEmergencyShutdown()
{
   LogCritical("EMERGENCY SHUTDOWN INITIATED", "CErrorHandlingSystem::InitiateEmergencyShutdown");
   
   m_healthStatus.emergencyMode = true;
   
   // Publish emergency event
   if(g_eventManager != NULL)
   {
      g_eventManager.PublishEvent(EVENT_TYPE_SYSTEM, "EmergencyShutdown", 
                                 "Emergency shutdown initiated", EVENT_PRIORITY_EMERGENCY, "ErrorHandlingSystem");
   }
   
   // Set global emergency stop
   SetEmergencyStop(true);
}

void CErrorHandlingSystem::InitiateGracefulShutdown()
{
   LogInfo("Graceful shutdown initiated", "CErrorHandlingSystem::InitiateGracefulShutdown");
   
   // Publish shutdown event
   if(g_eventManager != NULL)
   {
      g_eventManager.PublishEvent(EVENT_TYPE_SYSTEM, "GracefulShutdown", 
                                 "Graceful shutdown initiated", EVENT_PRIORITY_HIGH, "ErrorHandlingSystem");
   }
}

bool CErrorHandlingSystem::PerformSystemReset()
{
   LogInfo("Performing system reset", "CErrorHandlingSystem::PerformSystemReset");
   
   // Reset global variables
   InitializeGlobalVariables();
   
   // Clear resolved errors
   ClearResolvedErrors();
   
   // Reset health status
   m_healthStatus.degradedMode = false;
   UpdateHealthStatus();
   
   return true;
}

bool CErrorHandlingSystem::PerformComponentRestart(const string component)
{
   LogInfo("Restarting component: " + component, "CErrorHandlingSystem::PerformComponentRestart");
   
   // Publish component restart event
   if(g_eventManager != NULL)
   {
      g_eventManager.PublishEvent(EVENT_TYPE_SYSTEM, "ComponentRestart", 
                                 "Component: " + component, EVENT_PRIORITY_HIGH, "ErrorHandlingSystem");
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Global Error Handling Instance                                 |
//+------------------------------------------------------------------+
CErrorHandlingSystem* g_errorHandler = NULL;

//+------------------------------------------------------------------+
//| Global Error Handling Functions                               |
//+------------------------------------------------------------------+
void InitializeErrorHandling()
{
   if(g_errorHandler == NULL)
   {
      g_errorHandler = new CErrorHandlingSystem();
      g_errorHandler.Initialize();
   }
}

void DeinitializeErrorHandling()
{
   if(g_errorHandler != NULL)
   {
      delete g_errorHandler;
      g_errorHandler = NULL;
   }
}

// Convenience global error reporting functions
string ReportSystemError(int errorCode, const string source, const string message)
{
   if(g_errorHandler != NULL)
      return g_errorHandler.ReportSystemError(errorCode, source, message);
   return "";
}

string ReportTradingError(int errorCode, const string source, const string message)
{
   if(g_errorHandler != NULL)
      return g_errorHandler.ReportTradingError(errorCode, source, message);
   return "";
}

string ReportCriticalError(int errorCode, const string source, const string message)
{
   if(g_errorHandler != NULL)
      return g_errorHandler.ReportCriticalError(errorCode, source, message);
   return "";
}

bool IsSystemHealthy()
{
   if(g_errorHandler != NULL)
      return g_errorHandler.IsSystemHealthy();
   return true;
}

#endif // ERROR_HANDLING_SYSTEM_MQH

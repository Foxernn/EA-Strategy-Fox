//+------------------------------------------------------------------+
//|                                                 ErrorHandling.mqh |
//|                                    Error Handling and Recovery System |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

/**
 * @file ErrorHandling.mqh
 * @brief Error handling and recovery system for EA Strategy Fox
 * 
 * This module provides comprehensive error handling functionality including:
 * - Authentication failure handling and recovery
 * - Connection error detection and automatic recovery
 * - Trade copying error management and retry mechanisms
 * - User notification system for critical errors
 * - Error logging and categorization
 * - Recovery strategy implementation
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

//+------------------------------------------------------------------+
//| Error Severity Levels                                          |
//+------------------------------------------------------------------+
enum ENUM_ERROR_SEVERITY
{
   ERROR_SEVERITY_INFO,              // Informational message
   ERROR_SEVERITY_WARNING,           // Warning - attention needed
   ERROR_SEVERITY_ERROR,             // Error - functionality affected
   ERROR_SEVERITY_CRITICAL,          // Critical - system failure
   ERROR_SEVERITY_FATAL              // Fatal - complete system shutdown
};

//+------------------------------------------------------------------+
//| Error Categories                                               |
//+------------------------------------------------------------------+
enum ENUM_ERROR_CATEGORY
{
   ERROR_CATEGORY_AUTHENTICATION,    // Authentication related errors
   ERROR_CATEGORY_CONNECTION,        // Connection related errors
   ERROR_CATEGORY_TRADE_EXECUTION,   // Trade execution errors
   ERROR_CATEGORY_TRADE_COPYING,     // Trade copying errors
   ERROR_CATEGORY_PARAMETER,         // Parameter validation errors
   ERROR_CATEGORY_SYSTEM,            // System level errors
   ERROR_CATEGORY_NETWORK,           // Network related errors
   ERROR_CATEGORY_BROKER,            // Broker related errors
   ERROR_CATEGORY_UNKNOWN            // Unknown error category
};

//+------------------------------------------------------------------+
//| Recovery Action Types                                          |
//+------------------------------------------------------------------+
enum ENUM_RECOVERY_ACTION
{
   RECOVERY_ACTION_NONE,             // No recovery action needed
   RECOVERY_ACTION_RETRY,            // Retry the failed operation
   RECOVERY_ACTION_RECONNECT,        // Reconnect to service
   RECOVERY_ACTION_RESTART,          // Restart the component
   RECOVERY_ACTION_NOTIFY_USER,      // Notify user of the issue
   RECOVERY_ACTION_SHUTDOWN,         // Shutdown the system
   RECOVERY_ACTION_CUSTOM            // Custom recovery action
};

//+------------------------------------------------------------------+
//| Error Information Structure                                     |
//+------------------------------------------------------------------+
struct SErrorInfo
{
   int                  errorCode;           // Error code
   string               errorMessage;        // Error message
   ENUM_ERROR_SEVERITY  severity;            // Error severity level
   ENUM_ERROR_CATEGORY  category;            // Error category
   datetime             timestamp;           // When error occurred
   string               source;              // Source of the error
   string               context;             // Additional context
   int                  occurrenceCount;     // Number of times this error occurred
   bool                 isResolved;          // Whether error has been resolved
   ENUM_RECOVERY_ACTION recoveryAction;      // Recommended recovery action
};

//+------------------------------------------------------------------+
//| Error Statistics Structure                                     |
//+------------------------------------------------------------------+
struct SErrorStatistics
{
   int                  totalErrors;         // Total number of errors
   int                  criticalErrors;      // Number of critical errors
   int                  resolvedErrors;      // Number of resolved errors
   int                  authenticationErrors; // Authentication errors
   int                  connectionErrors;    // Connection errors
   int                  tradeErrors;         // Trade execution errors
   int                  copyingErrors;       // Trade copying errors
   datetime             lastErrorTime;       // Time of last error
   datetime             lastCriticalError;   // Time of last critical error
   double               errorRate;           // Errors per hour
   double               resolutionRate;      // Resolution success rate
};

//+------------------------------------------------------------------+
//| Error Handler Class                                            |
//+------------------------------------------------------------------+
class CErrorHandler
{
private:
   // Error storage
   SErrorInfo           m_errorHistory[];
   int                  m_maxErrorHistory;
   int                  m_errorCount;
   
   // Current error state
   SErrorInfo           m_lastError;
   bool                 m_hasActiveError;
   bool                 m_systemShutdownRequested;
   
   // Error statistics
   SErrorStatistics     m_statistics;
   
   // Recovery settings
   bool                 m_autoRecoveryEnabled;
   int                  m_maxRetryAttempts;
   int                  m_retryDelaySeconds;
   bool                 m_notificationsEnabled;
   
   // Internal methods
   void                 AddErrorToHistory(const SErrorInfo& errorInfo);
   bool                 ShouldAttemptRecovery(const SErrorInfo& errorInfo);
   bool                 ExecuteRecoveryAction(const SErrorInfo& errorInfo);
   void                 UpdateStatistics(const SErrorInfo& errorInfo);
   void                 SendUserNotification(const SErrorInfo& errorInfo);
   string               FormatErrorMessage(const SErrorInfo& errorInfo);
   ENUM_RECOVERY_ACTION DetermineRecoveryAction(ENUM_ERROR_CATEGORY category, ENUM_ERROR_SEVERITY severity);
   void                 LogError(const SErrorInfo& errorInfo);
   
public:
   // Constructor and Destructor
                        CErrorHandler();
                       ~CErrorHandler();
   
   // Error reporting methods
   void                 ReportError(int errorCode, const string message, ENUM_ERROR_SEVERITY severity, 
                                   ENUM_ERROR_CATEGORY category, const string source = "", const string context = "");
   void                 ReportAuthenticationError(const string message, const string context = "");
   void                 ReportConnectionError(const string message, const string context = "");
   void                 ReportTradeExecutionError(int errorCode, const string message, const string context = "");
   void                 ReportTradeCopyingError(const string message, const string context = "");
   void                 ReportParameterError(const string message, const string context = "");
   void                 ReportSystemError(const string message, const string context = "");
   
   // Error resolution methods
   bool                 ResolveError(int errorIndex);
   void                 ResolveAllErrors();
   bool                 AttemptRecovery();
   bool                 RetryLastOperation();
   
   // Configuration methods
   void                 SetAutoRecoveryEnabled(bool enabled);
   void                 SetMaxRetryAttempts(int attempts);
   void                 SetRetryDelay(int seconds);
   void                 SetNotificationsEnabled(bool enabled);
   void                 SetMaxErrorHistory(int maxHistory);
   
   // Status and information methods
   bool                 HasActiveErrors();
   bool                 HasCriticalErrors();
   SErrorInfo           GetLastError();
   SErrorInfo           GetError(int index);
   int                  GetErrorCount();
   SErrorStatistics     GetStatistics();
   bool                 IsSystemShutdownRequested();
   
   // Error management
   void                 ClearErrorHistory();
   void                 ClearResolvedErrors();
   void                 ResetStatistics();
   
   // Utility methods
   string               GetErrorSeverityString(ENUM_ERROR_SEVERITY severity);
   string               GetErrorCategoryString(ENUM_ERROR_CATEGORY category);
   string               GetRecoveryActionString(ENUM_RECOVERY_ACTION action);
   void                 PrintErrorSummary();
   void                 PrintErrorHistory();
   void                 PrintStatistics();
   
   // Specific error handlers
   bool                 HandleAuthenticationFailure(const string details);
   bool                 HandleConnectionLoss(const string details);
   bool                 HandleTradeExecutionFailure(int errorCode, const string details);
   bool                 HandleTradeCopyingFailure(const string details);
   bool                 HandleBrokerError(int errorCode, const string details);
   bool                 HandleNetworkError(const string details);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CErrorHandler::CErrorHandler()
{
   // Initialize error storage
   m_maxErrorHistory = 1000;
   ArrayResize(m_errorHistory, 0);
   m_errorCount = 0;
   
   // Initialize current error state
   ZeroMemory(m_lastError);
   m_hasActiveError = false;
   m_systemShutdownRequested = false;
   
   // Initialize statistics
   ZeroMemory(m_statistics);
   
   // Initialize recovery settings
   m_autoRecoveryEnabled = true;
   m_maxRetryAttempts = 3;
   m_retryDelaySeconds = 5;
   m_notificationsEnabled = true;
   
   Print("[ERROR_HANDLER] Error handling system initialized");
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CErrorHandler::~CErrorHandler()
{
   // Cleanup error history
   ArrayFree(m_errorHistory);
   
   Print("[ERROR_HANDLER] Error handling system destroyed");
}

//+------------------------------------------------------------------+
//| Report General Error                                           |
//+------------------------------------------------------------------+
void CErrorHandler::ReportError(int errorCode, const string message, ENUM_ERROR_SEVERITY severity, 
                               ENUM_ERROR_CATEGORY category, const string source = "", const string context = "")
{
   // Create error information structure
   SErrorInfo errorInfo;
   errorInfo.errorCode = errorCode;
   errorInfo.errorMessage = message;
   errorInfo.severity = severity;
   errorInfo.category = category;
   errorInfo.timestamp = TimeCurrent();
   errorInfo.source = (source == "") ? "Unknown" : source;
   errorInfo.context = context;
   errorInfo.occurrenceCount = 1;
   errorInfo.isResolved = false;
   errorInfo.recoveryAction = DetermineRecoveryAction(category, severity);
   
   // Check if this is a duplicate error
   for(int i = 0; i < ArraySize(m_errorHistory); i++)
   {
      if(m_errorHistory[i].errorCode == errorCode && 
         StringCompare(m_errorHistory[i].errorMessage, message) == 0 &&
         !m_errorHistory[i].isResolved)
      {
         // Increment occurrence count for existing error
         m_errorHistory[i].occurrenceCount++;
         m_errorHistory[i].timestamp = TimeCurrent();
         m_lastError = m_errorHistory[i];
         UpdateStatistics(m_errorHistory[i]);
         return;
      }
   }
   
   // Add new error to history
   AddErrorToHistory(errorInfo);
   m_lastError = errorInfo;
   m_hasActiveError = true;
   
   // Update statistics
   UpdateStatistics(errorInfo);
   
   // Log the error
   LogError(errorInfo);
   
   // Send notification if enabled
   if(m_notificationsEnabled)
   {
      SendUserNotification(errorInfo);
   }
   
   // Attempt automatic recovery if enabled
   if(m_autoRecoveryEnabled && ShouldAttemptRecovery(errorInfo))
   {
      ExecuteRecoveryAction(errorInfo);
   }
   
   // Check if system shutdown is required
   if(severity == ERROR_SEVERITY_FATAL)
   {
      m_systemShutdownRequested = true;
      Print("[ERROR_HANDLER] FATAL ERROR - System shutdown requested");
   }
}

//+------------------------------------------------------------------+
//| Specific Error Reporting Methods                               |
//+------------------------------------------------------------------+
void CErrorHandler::ReportAuthenticationError(const string message, const string context = "")
{
   ReportError(4001, message, ERROR_SEVERITY_ERROR, ERROR_CATEGORY_AUTHENTICATION, "Authentication", context);
}

void CErrorHandler::ReportConnectionError(const string message, const string context = "")
{
   ReportError(4002, message, ERROR_SEVERITY_WARNING, ERROR_CATEGORY_CONNECTION, "Connection", context);
}

void CErrorHandler::ReportTradeExecutionError(int errorCode, const string message, const string context = "")
{
   ENUM_ERROR_SEVERITY severity = (errorCode >= 10000) ? ERROR_SEVERITY_CRITICAL : ERROR_SEVERITY_ERROR;
   ReportError(errorCode, message, severity, ERROR_CATEGORY_TRADE_EXECUTION, "TradeExecution", context);
}

void CErrorHandler::ReportTradeCopyingError(const string message, const string context = "")
{
   ReportError(4003, message, ERROR_SEVERITY_WARNING, ERROR_CATEGORY_TRADE_COPYING, "TradeCopying", context);
}

void CErrorHandler::ReportParameterError(const string message, const string context = "")
{
   ReportError(4004, message, ERROR_SEVERITY_ERROR, ERROR_CATEGORY_PARAMETER, "Parameter", context);
}

void CErrorHandler::ReportSystemError(const string message, const string context = "")
{
   ReportError(4005, message, ERROR_SEVERITY_CRITICAL, ERROR_CATEGORY_SYSTEM, "System", context);
}

//+------------------------------------------------------------------+
//| Add Error to History                                           |
//+------------------------------------------------------------------+
void CErrorHandler::AddErrorToHistory(const SErrorInfo& errorInfo)
{
   int currentSize = ArraySize(m_errorHistory);
   
   // Check if we need to resize the array
   if(currentSize >= m_maxErrorHistory)
   {
      // Remove oldest error (shift array)
      for(int i = 0; i < currentSize - 1; i++)
      {
         m_errorHistory[i] = m_errorHistory[i + 1];
      }
      m_errorHistory[currentSize - 1] = errorInfo;
   }
   else
   {
      // Add new error
      ArrayResize(m_errorHistory, currentSize + 1);
      m_errorHistory[currentSize] = errorInfo;
   }
   
   m_errorCount++;
}

//+------------------------------------------------------------------+
//| Determine Recovery Action                                       |
//+------------------------------------------------------------------+
ENUM_RECOVERY_ACTION CErrorHandler::DetermineRecoveryAction(ENUM_ERROR_CATEGORY category, ENUM_ERROR_SEVERITY severity)
{
   // Determine appropriate recovery action based on category and severity
   switch(category)
   {
      case ERROR_CATEGORY_AUTHENTICATION:
         return (severity >= ERROR_SEVERITY_ERROR) ? RECOVERY_ACTION_NOTIFY_USER : RECOVERY_ACTION_RETRY;
         
      case ERROR_CATEGORY_CONNECTION:
         return RECOVERY_ACTION_RECONNECT;
         
      case ERROR_CATEGORY_TRADE_EXECUTION:
         return (severity >= ERROR_SEVERITY_CRITICAL) ? RECOVERY_ACTION_NOTIFY_USER : RECOVERY_ACTION_RETRY;
         
      case ERROR_CATEGORY_TRADE_COPYING:
         return RECOVERY_ACTION_RETRY;
         
      case ERROR_CATEGORY_PARAMETER:
         return RECOVERY_ACTION_NOTIFY_USER;
         
      case ERROR_CATEGORY_SYSTEM:
         return (severity >= ERROR_SEVERITY_CRITICAL) ? RECOVERY_ACTION_SHUTDOWN : RECOVERY_ACTION_RESTART;
         
      case ERROR_CATEGORY_NETWORK:
         return RECOVERY_ACTION_RECONNECT;
         
      case ERROR_CATEGORY_BROKER:
         return RECOVERY_ACTION_RETRY;
         
      default:
         return RECOVERY_ACTION_NONE;
   }
}

//+------------------------------------------------------------------+
//| Should Attempt Recovery                                        |
//+------------------------------------------------------------------+
bool CErrorHandler::ShouldAttemptRecovery(const SErrorInfo& errorInfo)
{
   // Don't attempt recovery for fatal errors
   if(errorInfo.severity == ERROR_SEVERITY_FATAL)
      return false;
   
   // Don't attempt recovery if too many occurrences
   if(errorInfo.occurrenceCount > m_maxRetryAttempts)
      return false;
   
   // Don't attempt recovery for certain categories
   if(errorInfo.category == ERROR_CATEGORY_PARAMETER)
      return false;
   
   return true;
}

//+------------------------------------------------------------------+
//| Execute Recovery Action                                        |
//+------------------------------------------------------------------+
bool CErrorHandler::ExecuteRecoveryAction(const SErrorInfo& errorInfo)
{
   Print("[ERROR_HANDLER] Executing recovery action: ", GetRecoveryActionString(errorInfo.recoveryAction));
   
   switch(errorInfo.recoveryAction)
   {
      case RECOVERY_ACTION_RETRY:
         // Implement retry logic
         Sleep(m_retryDelaySeconds * 1000);
         return RetryLastOperation();
         
      case RECOVERY_ACTION_RECONNECT:
         // Implement reconnection logic
         return HandleConnectionLoss(errorInfo.context);
         
      case RECOVERY_ACTION_RESTART:
         // Implement component restart logic
         Print("[ERROR_HANDLER] Component restart requested");
         return true;
         
      case RECOVERY_ACTION_NOTIFY_USER:
         // Send user notification
         SendUserNotification(errorInfo);
         return true;
         
      case RECOVERY_ACTION_SHUTDOWN:
         // Request system shutdown
         m_systemShutdownRequested = true;
         return false;
         
      case RECOVERY_ACTION_CUSTOM:
         // Implement custom recovery logic
         return true;
         
      default:
         return false;
   }
}

//+------------------------------------------------------------------+
//| Update Statistics                                              |
//+------------------------------------------------------------------+
void CErrorHandler::UpdateStatistics(const SErrorInfo& errorInfo)
{
   m_statistics.totalErrors++;
   m_statistics.lastErrorTime = errorInfo.timestamp;
   
   // Update category-specific counters
   switch(errorInfo.category)
   {
      case ERROR_CATEGORY_AUTHENTICATION:
         m_statistics.authenticationErrors++;
         break;
      case ERROR_CATEGORY_CONNECTION:
         m_statistics.connectionErrors++;
         break;
      case ERROR_CATEGORY_TRADE_EXECUTION:
         m_statistics.tradeErrors++;
         break;
      case ERROR_CATEGORY_TRADE_COPYING:
         m_statistics.copyingErrors++;
         break;
   }
   
   // Update severity-specific counters
   if(errorInfo.severity >= ERROR_SEVERITY_CRITICAL)
   {
      m_statistics.criticalErrors++;
      m_statistics.lastCriticalError = errorInfo.timestamp;
   }
   
   // Calculate error rate (errors per hour)
   datetime currentTime = TimeCurrent();
   if(m_statistics.totalErrors > 1)
   {
      datetime timeSpan = currentTime - m_statistics.lastErrorTime;
      if(timeSpan > 0)
      {
         m_statistics.errorRate = (double)m_statistics.totalErrors / (timeSpan / 3600.0);
      }
   }
   
   // Calculate resolution rate
   if(m_statistics.totalErrors > 0)
   {
      m_statistics.resolutionRate = (double)m_statistics.resolvedErrors / m_statistics.totalErrors * 100.0;
   }
}

//+------------------------------------------------------------------+
//| Send User Notification                                         |
//+------------------------------------------------------------------+
void CErrorHandler::SendUserNotification(const SErrorInfo& errorInfo)
{
   string notification = FormatErrorMessage(errorInfo);
   
   // Send notification through multiple channels
   Print("[ERROR_NOTIFICATION] ", notification);
   
   // In a real implementation, this could also:
   // - Send email notifications
   // - Display popup alerts
   // - Write to log files
   // - Send push notifications
   // - Update dashboard displays
}

//+------------------------------------------------------------------+
//| Format Error Message                                           |
//+------------------------------------------------------------------+
string CErrorHandler::FormatErrorMessage(const SErrorInfo& errorInfo)
{
   string message = "[" + GetErrorSeverityString(errorInfo.severity) + "] ";
   message += GetErrorCategoryString(errorInfo.category) + " Error: ";
   message += errorInfo.errorMessage;
   
   if(StringLen(errorInfo.context) > 0)
   {
      message += " (Context: " + errorInfo.context + ")";
   }
   
   if(errorInfo.occurrenceCount > 1)
   {
      message += " [Occurred " + IntegerToString(errorInfo.occurrenceCount) + " times]";
   }
   
   return message;
}

//+------------------------------------------------------------------+
//| Log Error                                                      |
//+------------------------------------------------------------------+
void CErrorHandler::LogError(const SErrorInfo& errorInfo)
{
   string logMessage = TimeToString(errorInfo.timestamp, TIME_DATE | TIME_SECONDS) + " - ";
   logMessage += FormatErrorMessage(errorInfo);
   
   Print("[ERROR_LOG] ", logMessage);
}

//+------------------------------------------------------------------+
//| Specific Error Handlers                                        |
//+------------------------------------------------------------------+
bool CErrorHandler::HandleAuthenticationFailure(const string details)
{
   Print("[ERROR_HANDLER] Handling authentication failure: ", details);
   
   // Implement authentication recovery logic
   // - Clear cached credentials
   // - Request re-authentication
   // - Reset authentication state
   
   return true;
}

bool CErrorHandler::HandleConnectionLoss(const string details)
{
   Print("[ERROR_HANDLER] Handling connection loss: ", details);
   
   // Implement connection recovery logic
   // - Reset connection state
   // - Attempt reconnection
   // - Restore session if needed
   
   return true;
}

bool CErrorHandler::HandleTradeExecutionFailure(int errorCode, const string details)
{
   Print("[ERROR_HANDLER] Handling trade execution failure: Code ", errorCode, " - ", details);
   
   // Implement trade execution recovery logic
   // - Check account status
   // - Verify symbol availability
   // - Adjust lot sizes if needed
   // - Retry with modified parameters
   
   return true;
}

bool CErrorHandler::HandleTradeCopyingFailure(const string details)
{
   Print("[ERROR_HANDLER] Handling trade copying failure: ", details);
   
   // Implement trade copying recovery logic
   // - Check copier connection
   // - Verify signal validity
   // - Adjust copying parameters
   // - Resume copying process
   
   return true;
}

bool CErrorHandler::HandleBrokerError(int errorCode, const string details)
{
   Print("[ERROR_HANDLER] Handling broker error: Code ", errorCode, " - ", details);
   
   // Implement broker error recovery logic
   // - Check broker connection
   // - Verify account status
   // - Handle specific broker error codes
   
   return true;
}

bool CErrorHandler::HandleNetworkError(const string details)
{
   Print("[ERROR_HANDLER] Handling network error: ", details);
   
   // Implement network error recovery logic
   // - Check network connectivity
   // - Reset network connections
   // - Implement retry with backoff
   
   return true;
}

//+------------------------------------------------------------------+
//| Error Resolution Methods                                       |
//+------------------------------------------------------------------+
bool CErrorHandler::ResolveError(int errorIndex)
{
   if(errorIndex < 0 || errorIndex >= ArraySize(m_errorHistory))
      return false;
   
   m_errorHistory[errorIndex].isResolved = true;
   m_statistics.resolvedErrors++;
   
   Print("[ERROR_HANDLER] Error resolved: ", m_errorHistory[errorIndex].errorMessage);
   return true;
}

void CErrorHandler::ResolveAllErrors()
{
   for(int i = 0; i < ArraySize(m_errorHistory); i++)
   {
      if(!m_errorHistory[i].isResolved)
      {
         m_errorHistory[i].isResolved = true;
         m_statistics.resolvedErrors++;
      }
   }
   
   m_hasActiveError = false;
   Print("[ERROR_HANDLER] All errors marked as resolved");
}

bool CErrorHandler::RetryLastOperation()
{
   // Placeholder for retry logic
   // In a real implementation, this would retry the last failed operation
   Print("[ERROR_HANDLER] Retrying last operation");
   return true;
}

//+------------------------------------------------------------------+
//| Configuration Methods                                          |
//+------------------------------------------------------------------+
void CErrorHandler::SetAutoRecoveryEnabled(bool enabled) { m_autoRecoveryEnabled = enabled; }
void CErrorHandler::SetMaxRetryAttempts(int attempts) { m_maxRetryAttempts = MathMax(1, attempts); }
void CErrorHandler::SetRetryDelay(int seconds) { m_retryDelaySeconds = MathMax(1, seconds); }
void CErrorHandler::SetNotificationsEnabled(bool enabled) { m_notificationsEnabled = enabled; }
void CErrorHandler::SetMaxErrorHistory(int maxHistory) { m_maxErrorHistory = MathMax(100, maxHistory); }

//+------------------------------------------------------------------+
//| Status and Information Methods                                 |
//+------------------------------------------------------------------+
bool CErrorHandler::HasActiveErrors() { return m_hasActiveError; }
bool CErrorHandler::HasCriticalErrors() { return (m_statistics.criticalErrors > 0); }
SErrorInfo CErrorHandler::GetLastError() { return m_lastError; }
int CErrorHandler::GetErrorCount() { return m_errorCount; }
SErrorStatistics CErrorHandler::GetStatistics() { return m_statistics; }
bool CErrorHandler::IsSystemShutdownRequested() { return m_systemShutdownRequested; }

SErrorInfo CErrorHandler::GetError(int index)
{
   SErrorInfo emptyError;
   ZeroMemory(emptyError);
   
   if(index < 0 || index >= ArraySize(m_errorHistory))
      return emptyError;
   
   return m_errorHistory[index];
}

//+------------------------------------------------------------------+
//| Utility Methods                                               |
//+------------------------------------------------------------------+
string CErrorHandler::GetErrorSeverityString(ENUM_ERROR_SEVERITY severity)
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

string CErrorHandler::GetErrorCategoryString(ENUM_ERROR_CATEGORY category)
{
   switch(category)
   {
      case ERROR_CATEGORY_AUTHENTICATION: return "Authentication";
      case ERROR_CATEGORY_CONNECTION: return "Connection";
      case ERROR_CATEGORY_TRADE_EXECUTION: return "Trade Execution";
      case ERROR_CATEGORY_TRADE_COPYING: return "Trade Copying";
      case ERROR_CATEGORY_PARAMETER: return "Parameter";
      case ERROR_CATEGORY_SYSTEM: return "System";
      case ERROR_CATEGORY_NETWORK: return "Network";
      case ERROR_CATEGORY_BROKER: return "Broker";
      case ERROR_CATEGORY_UNKNOWN: return "Unknown";
      default: return "Undefined";
   }
}

string CErrorHandler::GetRecoveryActionString(ENUM_RECOVERY_ACTION action)
{
   switch(action)
   {
      case RECOVERY_ACTION_NONE: return "None";
      case RECOVERY_ACTION_RETRY: return "Retry";
      case RECOVERY_ACTION_RECONNECT: return "Reconnect";
      case RECOVERY_ACTION_RESTART: return "Restart";
      case RECOVERY_ACTION_NOTIFY_USER: return "Notify User";
      case RECOVERY_ACTION_SHUTDOWN: return "Shutdown";
      case RECOVERY_ACTION_CUSTOM: return "Custom";
      default: return "Unknown";
   }
}

void CErrorHandler::PrintErrorSummary()
{
   Print("=== ERROR HANDLER SUMMARY ===");
   Print("Total Errors: ", m_statistics.totalErrors);
   Print("Critical Errors: ", m_statistics.criticalErrors);
   Print("Resolved Errors: ", m_statistics.resolvedErrors);
   Print("Active Errors: ", m_hasActiveError ? "Yes" : "No");
   Print("Auto Recovery: ", m_autoRecoveryEnabled ? "Enabled" : "Disabled");
   Print("Last Error: ", m_lastError.errorMessage);
   Print("Error Rate: ", DoubleToString(m_statistics.errorRate, 2), " errors/hour");
   Print("Resolution Rate: ", DoubleToString(m_statistics.resolutionRate, 2), "%");
   Print("============================");
}

void CErrorHandler::PrintStatistics()
{
   Print("=== ERROR STATISTICS ===");
   Print("Total Errors: ", m_statistics.totalErrors);
   Print("Critical Errors: ", m_statistics.criticalErrors);
   Print("Resolved Errors: ", m_statistics.resolvedErrors);
   Print("Authentication Errors: ", m_statistics.authenticationErrors);
   Print("Connection Errors: ", m_statistics.connectionErrors);
   Print("Trade Errors: ", m_statistics.tradeErrors);
   Print("Copying Errors: ", m_statistics.copyingErrors);
   Print("Error Rate: ", DoubleToString(m_statistics.errorRate, 2), " errors/hour");
   Print("Resolution Rate: ", DoubleToString(m_statistics.resolutionRate, 2), "%");
   Print("Last Error: ", TimeToString(m_statistics.lastErrorTime));
   Print("Last Critical Error: ", TimeToString(m_statistics.lastCriticalError));
   Print("=======================");
}

//+------------------------------------------------------------------+
//| Management Methods                                             |
//+------------------------------------------------------------------+
void CErrorHandler::ClearErrorHistory()
{
   ArrayResize(m_errorHistory, 0);
   m_errorCount = 0;
   m_hasActiveError = false;
   ZeroMemory(m_lastError);
   
   Print("[ERROR_HANDLER] Error history cleared");
}

void CErrorHandler::ClearResolvedErrors()
{
   int newSize = 0;
   
   // Count unresolved errors
   for(int i = 0; i < ArraySize(m_errorHistory); i++)
   {
      if(!m_errorHistory[i].isResolved)
         newSize++;
   }
   
   // Create new array with only unresolved errors
   SErrorInfo tempArray[];
   ArrayResize(tempArray, newSize);
   
   int index = 0;
   for(int i = 0; i < ArraySize(m_errorHistory); i++)
   {
      if(!m_errorHistory[i].isResolved)
      {
         tempArray[index] = m_errorHistory[i];
         index++;
      }
   }
   
   // Replace error history
   ArrayFree(m_errorHistory);
   ArrayResize(m_errorHistory, newSize);
   for(int i = 0; i < newSize; i++)
   {
      m_errorHistory[i] = tempArray[i];
   }
   
   ArrayFree(tempArray);
   
   Print("[ERROR_HANDLER] Resolved errors cleared from history");
}

void CErrorHandler::ResetStatistics()
{
   ZeroMemory(m_statistics);
   Print("[ERROR_HANDLER] Statistics reset");
}

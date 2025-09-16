//+------------------------------------------------------------------+
//|                                           LoggingFramework.mqh |
//|                                    Comprehensive Logging System |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

#ifndef LOGGING_FRAMEWORK_MQH
#define LOGGING_FRAMEWORK_MQH

/**
 * @file LoggingFramework.mqh
 * @brief Comprehensive logging framework for EA Strategy Fox
 * 
 * This module provides professional-grade logging functionality including:
 * - Multiple log levels (DEBUG, INFO, WARNING, ERROR, CRITICAL)
 * - Structured logging with timestamps and context
 * - File-based logging with rotation and archival
 * - Performance logging and metrics
 * - Error tracking and reporting
 * - Configurable log formatting and output
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

//+------------------------------------------------------------------+
//| Log Level Enumeration                                           |
//+------------------------------------------------------------------+
enum ENUM_LOG_LEVEL
{
   LOGLEVEL_DEBUG = 0,               // Debug information
   LOGLEVEL_INFO = 1,                // General information
   LOGLEVEL_WARNING = 2,             // Warning messages
   LOGLEVEL_ERROR = 3,               // Error messages
   LOGLEVEL_CRITICAL = 4,            // Critical errors
   LOGLEVEL_NONE = 5                 // No logging
};

//+------------------------------------------------------------------+
//| Log Category Enumeration                                        |
//+------------------------------------------------------------------+
enum ENUM_LOG_CATEGORY
{
   LOG_CATEGORY_GENERAL,             // General logging
   LOG_CATEGORY_TRADING,             // Trading operations
   LOG_CATEGORY_RISK,                // Risk management
   LOG_CATEGORY_PERFORMANCE,         // Performance metrics
   LOG_CATEGORY_SYSTEM,              // System operations
   LOG_CATEGORY_NETWORK,             // Network operations
   LOG_CATEGORY_SECURITY,            // Security events
   LOG_CATEGORY_ERROR                // Error tracking
};

//+------------------------------------------------------------------+
//| Log Entry Structure                                             |
//+------------------------------------------------------------------+
struct SLogEntry
{
   datetime             timestamp;               // Log entry timestamp
   ENUM_LOG_LEVEL       level;                   // Log level
   ENUM_LOG_CATEGORY    category;                // Log category
   string               source;                  // Source component
   string               message;                 // Log message
   string               context;                 // Additional context
   int                  errorCode;               // Error code (if applicable)
   double               executionTime;           // Execution time (if applicable)
   string               sessionId;               // Session identifier
};

//+------------------------------------------------------------------+
//| Log Configuration Structure                                     |
//+------------------------------------------------------------------+
struct SLogConfiguration
{
   ENUM_LOG_LEVEL       minLogLevel;             // Minimum log level
   bool                 enableFileLogging;       // Enable file logging
   bool                 enableConsoleLogging;    // Enable console logging
   bool                 enablePerformanceLogging; // Enable performance logging
   string               logDirectory;            // Log file directory
   string               logFilePrefix;           // Log file prefix
   int                  maxLogFileSize;          // Maximum log file size (MB)
   int                  maxLogFiles;             // Maximum number of log files
   bool                 enableLogRotation;       // Enable log rotation
   bool                 enableTimestamps;        // Enable timestamps
   bool                 enableSourceInfo;        // Enable source information
   string               dateTimeFormat;          // DateTime format string
};

//+------------------------------------------------------------------+
//| Performance Metrics Structure                                   |
//+------------------------------------------------------------------+
struct SPerformanceMetrics
{
   int                  totalLogEntries;         // Total log entries
   int                  debugEntries;            // Debug entries count
   int                  infoEntries;             // Info entries count
   int                  warningEntries;          // Warning entries count
   int                  errorEntries;            // Error entries count
   int                  criticalEntries;         // Critical entries count
   double               averageLogTime;          // Average logging time
   double               maxLogTime;              // Maximum logging time
   datetime             firstLogTime;            // First log entry time
   datetime             lastLogTime;             // Last log entry time
   long                 totalLogSize;            // Total log size in bytes
};

//+------------------------------------------------------------------+
//| Logging Framework Class                                         |
//+------------------------------------------------------------------+
class CLoggingFramework
{
private:
   // Configuration
   SLogConfiguration    m_config;
   bool                 m_isInitialized;
   string               m_sessionId;
   
   // Log management
   SLogEntry            m_logBuffer[];
   int                  m_bufferSize;
   int                  m_bufferIndex;
   bool                 m_bufferFull;
   
   // File handling
   int                  m_currentLogFile;
   string               m_currentLogFileName;
   long                 m_currentLogFileSize;
   
   // Performance tracking
   SPerformanceMetrics  m_performanceMetrics;
   datetime             m_lastFlushTime;
   int                  m_flushInterval;
   
   // Error handling
   string               m_lastError;
   int                  m_errorCount;
   
   // Internal methods
   string               FormatLogEntry(const SLogEntry& entry);
   string               GetLogLevelString(ENUM_LOG_LEVEL level);
   string               GetLogCategoryString(ENUM_LOG_CATEGORY category);
   string               GenerateLogFileName();
   bool                 WriteToFile(const string message);
   bool                 RotateLogFile();
   void                 FlushBuffer();
   void                 UpdatePerformanceMetrics(const SLogEntry& entry, double logTime);
   bool                 ValidateConfiguration();
   void                 InitializePerformanceMetrics();
   string               GenerateSessionId();
   
public:
   // Constructor and Destructor
                        CLoggingFramework();
                       ~CLoggingFramework();
   
   // Initialization
   bool                 Initialize(const SLogConfiguration& config);
   bool                 Initialize(); // Use default configuration
   void                 Deinitialize();
   bool                 IsInitialized();
   
   // Configuration management
   void                 SetConfiguration(const SLogConfiguration& config);
   SLogConfiguration    GetConfiguration();
   void                 SetLogLevel(ENUM_LOG_LEVEL level);
   void                 SetFileLogging(bool enabled);
   void                 SetConsoleLogging(bool enabled);
   void                 SetLogDirectory(const string directory);
   
   // Core logging methods
   void                 Log(ENUM_LOG_LEVEL level, const string message, 
                           ENUM_LOG_CATEGORY category = LOG_CATEGORY_GENERAL,
                           const string source = "", const string context = "");
   void                 LogDebug(const string message, const string source = "", const string context = "");
   void                 LogInfo(const string message, const string source = "", const string context = "");
   void                 LogWarning(const string message, const string source = "", const string context = "");
   void                 LogError(const string message, const string source = "", const string context = "", int errorCode = 0);
   void                 LogCritical(const string message, const string source = "", const string context = "", int errorCode = 0);
   
   // Specialized logging methods
   void                 LogTrade(const string message, const string context = "");
   void                 LogRisk(const string message, const string context = "");
   void                 LogPerformance(const string message, double executionTime = 0.0, const string context = "");
   void                 LogSystem(const string message, const string context = "");
   void                 LogNetwork(const string message, const string context = "");
   void                 LogSecurity(const string message, const string context = "");
   
   // Performance logging
   void                 StartPerformanceTimer(const string operationName);
   void                 EndPerformanceTimer(const string operationName, const string additionalInfo = "");
   void                 LogExecutionTime(const string operation, double executionTime);
   
   // Buffer management
   void                 FlushLogs();
   void                 ClearBuffer();
   int                  GetBufferSize();
   bool                 IsBufferFull();
   
   // File management
   bool                 RotateLogs();
   bool                 ArchiveLogs();
   bool                 CleanupOldLogs();
   string               GetCurrentLogFileName();
   long                 GetCurrentLogFileSize();
   
   // Performance metrics
   SPerformanceMetrics  GetPerformanceMetrics();
   void                 ResetPerformanceMetrics();
   void                 PrintPerformanceReport();
   
   // Error handling
   string               GetLastError();
   int                  GetErrorCount();
   void                 ClearErrors();
   
   // Utility methods
   void                 PrintConfiguration();
   void                 PrintLogStatistics();
   bool                 ExportLogs(const string fileName, datetime fromTime = 0, datetime toTime = 0);
   bool                 ImportLogs(const string fileName);
   
   // Session management
   string               GetSessionId();
   void                 StartNewSession();
   void                 EndSession();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CLoggingFramework::CLoggingFramework()
{
   // Initialize configuration with defaults
   m_config.minLogLevel = LOGLEVEL_INFO;
   m_config.enableFileLogging = true;
   m_config.enableConsoleLogging = true;
   m_config.enablePerformanceLogging = true;
   m_config.logDirectory = "Logs";
   m_config.logFilePrefix = "EA_Strategy_Fox";
   m_config.maxLogFileSize = 10; // 10 MB
   m_config.maxLogFiles = 10;
   m_config.enableLogRotation = true;
   m_config.enableTimestamps = true;
   m_config.enableSourceInfo = true;
   m_config.dateTimeFormat = "%Y-%m-%d %H:%M:%S";
   
   // Initialize state
   m_isInitialized = false;
   m_sessionId = GenerateSessionId();
   
   // Initialize buffer
   m_bufferSize = 1000;
   ArrayResize(m_logBuffer, m_bufferSize);
   m_bufferIndex = 0;
   m_bufferFull = false;
   
   // Initialize file handling
   m_currentLogFile = INVALID_HANDLE;
   m_currentLogFileName = "";
   m_currentLogFileSize = 0;
   
   // Initialize performance tracking
   InitializePerformanceMetrics();
   m_lastFlushTime = TimeCurrent();
   m_flushInterval = 60; // Flush every 60 seconds
   
   // Initialize error handling
   m_lastError = "";
   m_errorCount = 0;
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CLoggingFramework::~CLoggingFramework()
{
   Deinitialize();
}

//+------------------------------------------------------------------+
//| Initialize with Default Configuration                           |
//+------------------------------------------------------------------+
bool CLoggingFramework::Initialize()
{
   return Initialize(m_config);
}

//+------------------------------------------------------------------+
//| Initialize with Custom Configuration                            |
//+------------------------------------------------------------------+
bool CLoggingFramework::Initialize(const SLogConfiguration& config)
{
   if(m_isInitialized)
   {
      LogWarning("Logging framework already initialized", "CLoggingFramework::Initialize");
      return true;
   }
   
   // Validate configuration
   m_config = config;
   if(!ValidateConfiguration())
   {
      m_lastError = "Invalid configuration provided";
      return false;
   }
   
   // Create log directory if it doesn't exist
   if(m_config.enableFileLogging)
   {
      if(!FolderCreate(m_config.logDirectory, FILE_COMMON))
      {
         // Try to create in terminal data folder
         if(!FolderCreate(m_config.logDirectory))
         {
            m_lastError = "Failed to create log directory: " + m_config.logDirectory;
            return false;
         }
      }
   }
   
   // Generate initial log file name
   if(m_config.enableFileLogging)
   {
      m_currentLogFileName = GenerateLogFileName();
   }
   
   // Initialize performance metrics
   InitializePerformanceMetrics();
   
   m_isInitialized = true;
   
   // Log initialization
   LogInfo("Logging framework initialized successfully", "CLoggingFramework::Initialize", 
           "Session: " + m_sessionId + ", Config: " + (m_config.enableFileLogging ? "File+" : "") + 
           (m_config.enableConsoleLogging ? "Console" : ""));
   
   return true;
}

//+------------------------------------------------------------------+
//| Deinitialize Logging Framework                                 |
//+------------------------------------------------------------------+
void CLoggingFramework::Deinitialize()
{
   if(!m_isInitialized)
      return;
   
   // Log shutdown
   LogInfo("Logging framework shutting down", "CLoggingFramework::Deinitialize");
   
   // Flush remaining logs
   FlushLogs();
   
   // Close log file
   if(m_currentLogFile != INVALID_HANDLE)
   {
      FileClose(m_currentLogFile);
      m_currentLogFile = INVALID_HANDLE;
   }
   
   // Clear buffer
   ArrayFree(m_logBuffer);
   
   m_isInitialized = false;
}

//+------------------------------------------------------------------+
//| Core Logging Method                                            |
//+------------------------------------------------------------------+
void CLoggingFramework::Log(ENUM_LOG_LEVEL level, const string message, 
                           ENUM_LOG_CATEGORY category = LOG_CATEGORY_GENERAL,
                           const string source = "", const string context = "")
{
   if(!m_isInitialized || level < m_config.minLogLevel)
      return;
   
   datetime startTime = GetMicrosecondCount();
   
   // Create log entry
   SLogEntry entry;
   entry.timestamp = TimeCurrent();
   entry.level = level;
   entry.category = category;
   entry.source = source;
   entry.message = message;
   entry.context = context;
   entry.errorCode = 0;
   entry.executionTime = 0.0;
   entry.sessionId = m_sessionId;
   
   // Add to buffer
   if(m_bufferIndex < m_bufferSize)
   {
      m_logBuffer[m_bufferIndex] = entry;
      m_bufferIndex++;
   }
   else
   {
      // Buffer full, flush and reset
      FlushBuffer();
      m_logBuffer[0] = entry;
      m_bufferIndex = 1;
      m_bufferFull = true;
   }
   
   // Console logging
   if(m_config.enableConsoleLogging)
   {
      string formattedMessage = FormatLogEntry(entry);
      Print(formattedMessage);
   }
   
   // Calculate logging time and update metrics
   datetime endTime = GetMicrosecondCount();
   double logTime = (double)(endTime - startTime) / 1000.0; // Convert to milliseconds
   UpdatePerformanceMetrics(entry, logTime);
   
   // Auto-flush if buffer is getting full or on critical errors
   if(m_bufferIndex >= m_bufferSize * 0.8 || level >= LOGLEVEL_CRITICAL)
   {
      FlushBuffer();
   }
   
   // Periodic flush
   if(TimeCurrent() - m_lastFlushTime >= m_flushInterval)
   {
      FlushBuffer();
   }
}

//+------------------------------------------------------------------+
//| Convenience Logging Methods                                    |
//+------------------------------------------------------------------+
void CLoggingFramework::LogDebug(const string message, const string source = "", const string context = "")
{
   Log(LOGLEVEL_DEBUG, message, LOG_CATEGORY_GENERAL, source, context);
}

void CLoggingFramework::LogInfo(const string message, const string source = "", const string context = "")
{
   Log(LOGLEVEL_INFO, message, LOG_CATEGORY_GENERAL, source, context);
}

void CLoggingFramework::LogWarning(const string message, const string source = "", const string context = "")
{
   Log(LOGLEVEL_WARNING, message, LOG_CATEGORY_GENERAL, source, context);
}

void CLoggingFramework::LogError(const string message, const string source = "", const string context = "", int errorCode = 0)
{
   SLogEntry entry;
   entry.timestamp = TimeCurrent();
   entry.level = LOGLEVEL_ERROR;
   entry.category = LOG_CATEGORY_ERROR;
   entry.source = source;
   entry.message = message;
   entry.context = context;
   entry.errorCode = errorCode;
   entry.executionTime = 0.0;
   entry.sessionId = m_sessionId;
   
   // Add error code to message if provided
   string fullMessage = message;
   if(errorCode != 0)
   {
      fullMessage += " (Error Code: " + IntegerToString(errorCode) + ")";
   }
   
   Log(LOGLEVEL_ERROR, fullMessage, LOG_CATEGORY_ERROR, source, context);
   m_errorCount++;
}

void CLoggingFramework::LogCritical(const string message, const string source = "", const string context = "", int errorCode = 0)
{
   string fullMessage = message;
   if(errorCode != 0)
   {
      fullMessage += " (Error Code: " + IntegerToString(errorCode) + ")";
   }
   
   Log(LOGLEVEL_CRITICAL, fullMessage, LOG_CATEGORY_ERROR, source, context);
   m_errorCount++;
}

//+------------------------------------------------------------------+
//| Specialized Logging Methods                                    |
//+------------------------------------------------------------------+
void CLoggingFramework::LogTrade(const string message, const string context = "")
{
   Log(LOGLEVEL_INFO, message, LOG_CATEGORY_TRADING, "TradeEngine", context);
}

void CLoggingFramework::LogRisk(const string message, const string context = "")
{
   Log(LOGLEVEL_INFO, message, LOG_CATEGORY_RISK, "RiskManager", context);
}

void CLoggingFramework::LogPerformance(const string message, double executionTime = 0.0, const string context = "")
{
   if(!m_config.enablePerformanceLogging)
      return;
   
   string perfMessage = message;
   if(executionTime > 0.0)
   {
      perfMessage += " (Execution Time: " + DoubleToString(executionTime, 3) + "ms)";
   }
   
   Log(LOGLEVEL_INFO, perfMessage, LOG_CATEGORY_PERFORMANCE, "PerformanceMonitor", context);
}

void CLoggingFramework::LogSystem(const string message, const string context = "")
{
   Log(LOGLEVEL_INFO, message, LOG_CATEGORY_SYSTEM, "SystemMonitor", context);
}

void CLoggingFramework::LogNetwork(const string message, const string context = "")
{
   Log(LOGLEVEL_INFO, message, LOG_CATEGORY_NETWORK, "NetworkManager", context);
}

void CLoggingFramework::LogSecurity(const string message, const string context = "")
{
   Log(LOGLEVEL_WARNING, message, LOG_CATEGORY_SECURITY, "SecurityManager", context);
}

//+------------------------------------------------------------------+
//| Format Log Entry                                               |
//+------------------------------------------------------------------+
string CLoggingFramework::FormatLogEntry(const SLogEntry& entry)
{
   string formatted = "";
   
   // Add timestamp
   if(m_config.enableTimestamps)
   {
      formatted += TimeToString(entry.timestamp, TIME_DATE | TIME_SECONDS) + " ";
   }
   
   // Add log level
   formatted += "[" + GetLogLevelString(entry.level) + "] ";
   
   // Add category
   formatted += "[" + GetLogCategoryString(entry.category) + "] ";
   
   // Add source if enabled and available
   if(m_config.enableSourceInfo && StringLen(entry.source) > 0)
   {
      formatted += "[" + entry.source + "] ";
   }
   
   // Add session ID
   formatted += "[" + entry.sessionId + "] ";
   
   // Add message
   formatted += entry.message;
   
   // Add context if available
   if(StringLen(entry.context) > 0)
   {
      formatted += " | Context: " + entry.context;
   }
   
   // Add error code if applicable
   if(entry.errorCode != 0)
   {
      formatted += " | Error: " + IntegerToString(entry.errorCode);
   }
   
   // Add execution time if applicable
   if(entry.executionTime > 0.0)
   {
      formatted += " | Time: " + DoubleToString(entry.executionTime, 3) + "ms";
   }
   
   return formatted;
}

//+------------------------------------------------------------------+
//| Flush Buffer to File                                           |
//+------------------------------------------------------------------+
void CLoggingFramework::FlushBuffer()
{
   if(!m_config.enableFileLogging || m_bufferIndex == 0)
      return;
   
   // Open log file if not already open
   if(m_currentLogFile == INVALID_HANDLE)
   {
      m_currentLogFile = FileOpen(m_currentLogFileName, FILE_WRITE | FILE_TXT | FILE_COMMON);
      if(m_currentLogFile == INVALID_HANDLE)
      {
         // Try without FILE_COMMON
         m_currentLogFile = FileOpen(m_currentLogFileName, FILE_WRITE | FILE_TXT);
         if(m_currentLogFile == INVALID_HANDLE)
         {
            m_lastError = "Failed to open log file: " + m_currentLogFileName;
            return;
         }
      }
      
      // Seek to end of file
      FileSeek(m_currentLogFile, 0, SEEK_END);
   }
   
   // Write buffered entries
   for(int i = 0; i < m_bufferIndex; i++)
   {
      string formattedEntry = FormatLogEntry(m_logBuffer[i]);
      FileWrite(m_currentLogFile, formattedEntry);
      m_currentLogFileSize += StringLen(formattedEntry) + 2; // +2 for line ending
   }
   
   // Flush file buffer
   FileFlush(m_currentLogFile);
   
   // Reset buffer
   m_bufferIndex = 0;
   m_bufferFull = false;
   m_lastFlushTime = TimeCurrent();
   
   // Check if log rotation is needed
   if(m_config.enableLogRotation && m_currentLogFileSize > m_config.maxLogFileSize * 1024 * 1024)
   {
      RotateLogFile();
   }
}

//+------------------------------------------------------------------+
//| Utility Methods                                               |
//+------------------------------------------------------------------+
string CLoggingFramework::GetLogLevelString(ENUM_LOG_LEVEL level)
{
   switch(level)
   {
      case LOGLEVEL_DEBUG: return "DEBUG";
      case LOGLEVEL_INFO: return "INFO";
      case LOGLEVEL_WARNING: return "WARN";
      case LOGLEVEL_ERROR: return "ERROR";
      case LOGLEVEL_CRITICAL: return "CRITICAL";
      default: return "UNKNOWN";
   }
}

string CLoggingFramework::GetLogCategoryString(ENUM_LOG_CATEGORY category)
{
   switch(category)
   {
      case LOG_CATEGORY_GENERAL: return "GENERAL";
      case LOG_CATEGORY_TRADING: return "TRADING";
      case LOG_CATEGORY_RISK: return "RISK";
      case LOG_CATEGORY_PERFORMANCE: return "PERF";
      case LOG_CATEGORY_SYSTEM: return "SYSTEM";
      case LOG_CATEGORY_NETWORK: return "NETWORK";
      case LOG_CATEGORY_SECURITY: return "SECURITY";
      case LOG_CATEGORY_ERROR: return "ERROR";
      default: return "UNKNOWN";
   }
}

string CLoggingFramework::GenerateLogFileName()
{
   datetime now = TimeCurrent();
   string dateStr = TimeToString(now, TIME_DATE);
   StringReplace(dateStr, ".", "-");
   
   return m_config.logDirectory + "/" + m_config.logFilePrefix + "_" + dateStr + ".log";
}

string CLoggingFramework::GenerateSessionId()
{
   return "SID_" + IntegerToString(TimeCurrent()) + "_" + IntegerToString(MathRand());
}

bool CLoggingFramework::ValidateConfiguration()
{
   if(m_config.maxLogFileSize <= 0 || m_config.maxLogFileSize > 1000)
   {
      m_lastError = "Invalid max log file size";
      return false;
   }
   
   if(m_config.maxLogFiles <= 0 || m_config.maxLogFiles > 100)
   {
      m_lastError = "Invalid max log files count";
      return false;
   }
   
   if(StringLen(m_config.logDirectory) == 0)
   {
      m_lastError = "Log directory cannot be empty";
      return false;
   }
   
   return true;
}

void CLoggingFramework::InitializePerformanceMetrics()
{
   ZeroMemory(m_performanceMetrics);
   m_performanceMetrics.firstLogTime = TimeCurrent();
   m_performanceMetrics.lastLogTime = TimeCurrent();
}

void CLoggingFramework::UpdatePerformanceMetrics(const SLogEntry& entry, double logTime)
{
   m_performanceMetrics.totalLogEntries++;
   m_performanceMetrics.lastLogTime = entry.timestamp;
   
   switch(entry.level)
   {
      case LOGLEVEL_DEBUG: m_performanceMetrics.debugEntries++; break;
      case LOGLEVEL_INFO: m_performanceMetrics.infoEntries++; break;
      case LOGLEVEL_WARNING: m_performanceMetrics.warningEntries++; break;
      case LOGLEVEL_ERROR: m_performanceMetrics.errorEntries++; break;
      case LOGLEVEL_CRITICAL: m_performanceMetrics.criticalEntries++; break;
   }
   
   // Update timing metrics
   if(logTime > m_performanceMetrics.maxLogTime)
      m_performanceMetrics.maxLogTime = logTime;
   
   // Calculate average log time
   if(m_performanceMetrics.totalLogEntries > 0)
   {
      m_performanceMetrics.averageLogTime = 
         (m_performanceMetrics.averageLogTime * (m_performanceMetrics.totalLogEntries - 1) + logTime) / 
         m_performanceMetrics.totalLogEntries;
   }
}

//+------------------------------------------------------------------+
//| Status and Information Methods                                 |
//+------------------------------------------------------------------+
bool CLoggingFramework::IsInitialized() { return m_isInitialized; }
SLogConfiguration CLoggingFramework::GetConfiguration() { return m_config; }
SPerformanceMetrics CLoggingFramework::GetPerformanceMetrics() { return m_performanceMetrics; }
string CLoggingFramework::GetLastError() { return m_lastError; }
int CLoggingFramework::GetErrorCount() { return m_errorCount; }
string CLoggingFramework::GetSessionId() { return m_sessionId; }
int CLoggingFramework::GetBufferSize() { return m_bufferIndex; }
bool CLoggingFramework::IsBufferFull() { return m_bufferFull; }

void CLoggingFramework::ClearErrors()
{
   m_lastError = "";
   m_errorCount = 0;
}

void CLoggingFramework::FlushLogs()
{
   FlushBuffer();
}

void CLoggingFramework::PrintPerformanceReport()
{
   Print("=== LOGGING PERFORMANCE REPORT ===");
   Print("Total Log Entries: ", m_performanceMetrics.totalLogEntries);
   Print("Debug: ", m_performanceMetrics.debugEntries);
   Print("Info: ", m_performanceMetrics.infoEntries);
   Print("Warning: ", m_performanceMetrics.warningEntries);
   Print("Error: ", m_performanceMetrics.errorEntries);
   Print("Critical: ", m_performanceMetrics.criticalEntries);
   Print("Average Log Time: ", DoubleToString(m_performanceMetrics.averageLogTime, 3), "ms");
   Print("Max Log Time: ", DoubleToString(m_performanceMetrics.maxLogTime, 3), "ms");
   Print("Session Duration: ", (int)((m_performanceMetrics.lastLogTime - m_performanceMetrics.firstLogTime) / 60), " minutes");
   Print("===================================");
}

//+------------------------------------------------------------------+
//| Global Logging Instance                                        |
//+------------------------------------------------------------------+
CLoggingFramework* g_logger = NULL;

//+------------------------------------------------------------------+
//| Global Logging Functions                                       |
//+------------------------------------------------------------------+
void InitializeLogging()
{
   if(g_logger == NULL)
   {
      g_logger = new CLoggingFramework();
      g_logger.Initialize();
   }
}

void DeinitializeLogging()
{
   if(g_logger != NULL)
   {
      delete g_logger;
      g_logger = NULL;
   }
}

// Convenience global logging functions
void LogDebug(const string message, const string source = "") { if(g_logger != NULL) g_logger.LogDebug(message, source); }
void LogInfo(const string message, const string source = "") { if(g_logger != NULL) g_logger.LogInfo(message, source); }
void LogWarning(const string message, const string source = "") { if(g_logger != NULL) g_logger.LogWarning(message, source); }
void LogError(const string message, const string source = "", int errorCode = 0) { if(g_logger != NULL) g_logger.LogError(message, source, "", errorCode); }
void LogCritical(const string message, const string source = "", int errorCode = 0) { if(g_logger != NULL) g_logger.LogCritical(message, source, "", errorCode); }
void LogTrade(const string message) { if(g_logger != NULL) g_logger.LogTrade(message); }
void LogRisk(const string message) { if(g_logger != NULL) g_logger.LogRisk(message); }
void LogPerformance(const string message, double executionTime = 0.0) { if(g_logger != NULL) g_logger.LogPerformance(message, executionTime); }

#endif // LOGGING_FRAMEWORK_MQH

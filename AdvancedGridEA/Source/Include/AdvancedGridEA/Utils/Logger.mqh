//+------------------------------------------------------------------+
//|                                              Logger.mqh        |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Comprehensive logging system for Advanced Grid EA               |
//+------------------------------------------------------------------+

#ifndef LOGGER_MQH
#define LOGGER_MQH

#include "..\Enums\TradingEnums.mqh"

//+------------------------------------------------------------------+
//| Logger Class with Multiple Output Channels                      |
//+------------------------------------------------------------------+
class CLogger
{
private:
    string                m_prefix;
    int                   m_magicNumber;
    ENUM_ERROR_LEVEL     m_logLevel;
    bool                  m_fileLogging;
    int                   m_fileHandle;
    string                m_logFileName;
    
public:
                         CLogger(string prefix, int magicNumber, 
                               ENUM_ERROR_LEVEL logLevel = ERROR_LEVEL_INFO);
                        ~CLogger();

    bool                  Initialize();
    bool                  Initialize(ENUM_LOG_LEVEL logLevel, bool enableFileLogging);
    void                  SetLogLevel(ENUM_ERROR_LEVEL level) { m_logLevel = level; }
    void                  PerformMaintenance();
    void                  Shutdown();
    
    // Logging methods
    void                  Debug(string message);
    void                  Info(string message);
    void                  Warning(string message);
    void                  Error(string message);
    void                  Critical(string message);
    
    // Specialized logging
    void                  LogTrade(string operation, double volume, double price, 
                                 double sl, double tp, int result);
    void                  LogPerformance(double balance, double equity, double drawdown);
    void                  LogSignal(ENUM_SIGNAL_TYPE signal, string details);
    
private:
    void                  WriteLog(ENUM_ERROR_LEVEL level, string message);
    string                GetLevelString(ENUM_ERROR_LEVEL level);
    string                GetTimestamp();
};

//+------------------------------------------------------------------+
//| Logger Constructor                                               |
//+------------------------------------------------------------------+
CLogger::CLogger(string prefix, int magicNumber, ENUM_ERROR_LEVEL logLevel = ERROR_LEVEL_INFO)
{
    m_prefix = prefix;
    m_magicNumber = magicNumber;
    m_logLevel = logLevel;
    m_fileLogging = true;
    m_fileHandle = INVALID_HANDLE;
    
    // Create log file name with timestamp
    datetime now = TimeCurrent();
    m_logFileName = StringFormat("%s_%d_%04d%02d%02d.log", 
                                m_prefix, m_magicNumber,
                                TimeYear(now), TimeMonth(now), TimeDay(now));
}

//+------------------------------------------------------------------+
//| Logger Destructor                                               |
//+------------------------------------------------------------------+
CLogger::~CLogger()
{
    if(m_fileHandle != INVALID_HANDLE)
    {
        FileClose(m_fileHandle);
        m_fileHandle = INVALID_HANDLE;
    }
}

//+------------------------------------------------------------------+
//| Initialize Logger                                               |
//+------------------------------------------------------------------+
bool CLogger::Initialize()
{
    if(m_fileLogging)
    {
        m_fileHandle = FileOpen(m_logFileName, FILE_WRITE|FILE_TXT);
        if(m_fileHandle == INVALID_HANDLE)
        {
            Print("Failed to create log file: ", m_logFileName);
            m_fileLogging = false;
            return false;
        }
        
        WriteLog(ERROR_LEVEL_INFO, "Logger initialized successfully");
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Debug Level Logging                                             |
//+------------------------------------------------------------------+
void CLogger::Debug(string message)
{
    WriteLog(ERROR_LEVEL_DEBUG, message);
}

//+------------------------------------------------------------------+
//| Info Level Logging                                              |
//+------------------------------------------------------------------+
void CLogger::Info(string message)
{
    WriteLog(ERROR_LEVEL_INFO, message);
}

//+------------------------------------------------------------------+
//| Warning Level Logging                                           |
//+------------------------------------------------------------------+
void CLogger::Warning(string message)
{
    WriteLog(ERROR_LEVEL_WARNING, message);
}

//+------------------------------------------------------------------+
//| Error Level Logging                                             |
//+------------------------------------------------------------------+
void CLogger::Error(string message)
{
    WriteLog(ERROR_LEVEL_ERROR, message);
}

//+------------------------------------------------------------------+
//| Critical Level Logging                                          |
//+------------------------------------------------------------------+
void CLogger::Critical(string message)
{
    WriteLog(ERROR_LEVEL_CRITICAL, message);
}

//+------------------------------------------------------------------+
//| Write Log Entry                                                  |
//+------------------------------------------------------------------+
void CLogger::WriteLog(ENUM_ERROR_LEVEL level, string message)
{
    if(level < m_logLevel)
        return;
    
    string logEntry = StringFormat("[%s] %s: %s", 
                                 GetTimestamp(), GetLevelString(level), message);
    
    // Output to terminal
    Print(logEntry);
    
    // Output to file if enabled
    if(m_fileLogging && m_fileHandle != INVALID_HANDLE)
    {
        FileWriteString(m_fileHandle, logEntry + "\n");
        FileFlush(m_fileHandle);
    }
    
    // Critical errors also trigger alerts
    if(level == ERROR_LEVEL_CRITICAL)
    {
        Alert(StringFormat("%s CRITICAL: %s", m_prefix, message));
    }
}

//+------------------------------------------------------------------+
//| Get Level String                                                |
//+------------------------------------------------------------------+
string CLogger::GetLevelString(ENUM_ERROR_LEVEL level)
{
    switch(level)
    {
        case ERROR_LEVEL_DEBUG:    return "DEBUG";
        case ERROR_LEVEL_INFO:     return "INFO";
        case ERROR_LEVEL_WARNING:  return "WARN";
        case ERROR_LEVEL_ERROR:    return "ERROR";
        case ERROR_LEVEL_CRITICAL: return "CRITICAL";
        default:                   return "UNKNOWN";
    }
}

//+------------------------------------------------------------------+
//| Get Timestamp                                                   |
//+------------------------------------------------------------------+
string CLogger::GetTimestamp()
{
    datetime now = TimeCurrent();
    return TimeToString(now, TIME_DATE|TIME_SECONDS);
}

//+------------------------------------------------------------------+
//| Log Trade Operation                                             |
//+------------------------------------------------------------------+
void CLogger::LogTrade(string operation, double volume, double price, 
                      double sl, double tp, int result)
{
    string message = StringFormat("TRADE: %s | Vol: %.2f | Price: %.5f | SL: %.5f | TP: %.5f | Result: %d",
                                 operation, volume, price, sl, tp, result);
    Info(message);
}

//+------------------------------------------------------------------+
//| Log Performance Metrics                                         |
//+------------------------------------------------------------------+
void CLogger::LogPerformance(double balance, double equity, double drawdown)
{
    string message = StringFormat("PERFORMANCE: Balance: %.2f | Equity: %.2f | Drawdown: %.2f%%",
                                 balance, equity, drawdown);
    Info(message);
}

//+------------------------------------------------------------------+
//| Log Signal Information                                          |
//+------------------------------------------------------------------+
void CLogger::LogSignal(ENUM_SIGNAL_TYPE signal, string details)
{
    string signalStr = "";
    switch(signal)
    {
        case SIGNAL_NONE:      signalStr = "NONE"; break;
        case SIGNAL_BUY:       signalStr = "BUY"; break;
        case SIGNAL_SELL:      signalStr = "SELL"; break;
        case SIGNAL_CLOSE_BUY: signalStr = "CLOSE_BUY"; break;
        case SIGNAL_CLOSE_SELL:signalStr = "CLOSE_SELL"; break;
        case SIGNAL_CLOSE_ALL: signalStr = "CLOSE_ALL"; break;
        default:               signalStr = "UNKNOWN"; break;
    }
    
    string message = StringFormat("SIGNAL: %s | Details: %s", signalStr, details);
    Info(message);
}

//+------------------------------------------------------------------+
//| Initialize Logger                                               |
//+------------------------------------------------------------------+
bool CLogger::Initialize(ENUM_LOG_LEVEL logLevel, bool enableFileLogging)
{
    m_logLevel = (ENUM_ERROR_LEVEL)logLevel;
    m_fileLogging = enableFileLogging;

    if(m_fileLogging)
    {
        m_logFileName = StringFormat("AdvancedGridEA_%d_%s.log",
                                    m_magicNumber,
                                    TimeToString(TimeCurrent(), TIME_DATE));

        m_fileHandle = FileOpen(m_logFileName, FILE_WRITE|FILE_TXT);
        if(m_fileHandle == INVALID_HANDLE)
        {
            Print("Failed to create log file: " + m_logFileName);
            m_fileLogging = false;
            return false;
        }
    }

    Info("Logger initialized successfully");
    return true;
}

//+------------------------------------------------------------------+
//| Perform Logger Maintenance                                      |
//+------------------------------------------------------------------+
void CLogger::PerformMaintenance()
{
    if(m_fileLogging && m_fileHandle != INVALID_HANDLE)
    {
        FileFlush(m_fileHandle);
    }
}

//+------------------------------------------------------------------+
//| Shutdown Logger                                                 |
//+------------------------------------------------------------------+
void CLogger::Shutdown()
{
    Info("Logger shutting down");

    if(m_fileLogging && m_fileHandle != INVALID_HANDLE)
    {
        FileClose(m_fileHandle);
        m_fileHandle = INVALID_HANDLE;
    }
}

#endif // LOGGER_MQH
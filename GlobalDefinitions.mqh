//+------------------------------------------------------------------+
//|                                           GlobalDefinitions.mqh |
//|                                    Global Variables and Constants |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

#ifndef GLOBAL_DEFINITIONS_MQH
#define GLOBAL_DEFINITIONS_MQH

/**
 * @file GlobalDefinitions.mqh
 * @brief Global variables, constants, enumerations, and data structures for EA Strategy Fox
 * 
 * This module defines all global elements needed for EA operation including:
 * - System constants and configuration values
 * - Trade state enumerations and status codes
 * - Error codes and result definitions
 * - Global data structures and type definitions
 * - Configuration flags and operational states
 * - Performance and monitoring constants
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

//+------------------------------------------------------------------+
//| System Constants                                               |
//+------------------------------------------------------------------+
#define EA_NAME                    "EA_STRATEGY_FOX"
#define EA_VERSION                 "1.00"
#define EA_COPYRIGHT               "EA Strategy Fox Development Team"
#define EA_LINK                    "https://www.mql5.com"
#define EA_DESCRIPTION             "Professional Trading Expert Advisor"

// System limits and constraints
#define MAX_MAGIC_NUMBER           999999
#define MIN_MAGIC_NUMBER           1
#define MAX_LOT_SIZE               100.0
#define MIN_LOT_SIZE               0.01
#define MAX_SPREAD_PIPS            50.0
#define MIN_SPREAD_PIPS            0.1
#define MAX_ORDERS_PER_SYMBOL      100
#define MAX_GRID_LEVELS            20
#define MIN_GRID_LEVELS            1

// Performance constants
#define MAX_RESPONSE_TIME_MS       100.0
#define MAX_MEMORY_USAGE_MB        100.0
#define MAX_CPU_USAGE_PERCENT      50.0

// Logging constants (LOG_LEVEL values are defined in LoggingFramework.mqh as enum)
#define MAX_LOG_FILE_SIZE_MB       10
#define MAX_LOG_FILES              10
#define BUFFER_SIZE_DEFAULT        1000
#define FLUSH_INTERVAL_SECONDS     60

// Time constants
#define SECONDS_IN_MINUTE          60
#define SECONDS_IN_HOUR            3600
#define SECONDS_IN_DAY             86400
#define SECONDS_IN_WEEK            604800
#define MILLISECONDS_IN_SECOND     1000
#define MICROSECONDS_IN_SECOND     1000000

//+------------------------------------------------------------------+
//| Trade State Enumerations                                       |
//+------------------------------------------------------------------+
enum ENUM_TRADE_STATE
{
   TRADE_STATE_NONE,                 // No active trading
   TRADE_STATE_WAITING,              // Waiting for signal
   TRADE_STATE_SIGNAL_DETECTED,      // Signal detected, preparing trade
   TRADE_STATE_EXECUTING,            // Executing trade
   TRADE_STATE_POSITION_OPEN,        // Position is open
   TRADE_STATE_MANAGING,             // Managing open position
   TRADE_STATE_CLOSING,              // Closing position
   TRADE_STATE_CLOSED,               // Position closed
   TRADE_STATE_ERROR                 // Error state
};

enum ENUM_TRADE_DIRECTION
{
   TRADE_DIRECTION_NONE = -1,        // No Direction
   TRADE_DIRECTION_BUY = 0,          // Buy Only
   TRADE_DIRECTION_SELL = 1,         // Sell Only
   TRADE_DIRECTION_BOTH = 2          // Both Directions
};

enum ENUM_SIGNAL_RESULT
{
   SIGNAL_NONE,                      // No signal
   SIGNAL_BUY,                       // Buy signal
   SIGNAL_SELL,                      // Sell signal
   SIGNAL_CLOSE_BUY,                 // Close buy signal
   SIGNAL_CLOSE_SELL,                // Close sell signal
   SIGNAL_CLOSE_ALL,                 // Close all positions
   SIGNAL_ERROR                      // Signal error
};

enum ENUM_EXECUTION_RESULT
{
   EXECUTION_SUCCESS,                // Execution successful
   EXECUTION_FAILED,                 // Execution failed
   EXECUTION_PARTIAL,                // Partial execution
   EXECUTION_REJECTED,               // Execution rejected
   EXECUTION_TIMEOUT,                // Execution timeout
   EXECUTION_RETRY,                  // Retry required
   EXECUTION_ERROR                   // Execution error
};

enum ENUM_POSITION_SIZING_METHOD
{
   SIZING_FIXED,                     // Fixed lot size
   SIZING_RISK_BASED,                // Risk percentage based
   SIZING_BALANCE_PERCENT,           // Balance percentage based
   SIZING_EQUITY_PERCENT,            // Equity percentage based
   SIZING_KELLY_CRITERION,           // Kelly criterion
   SIZING_OPTIMAL_F,                 // Optimal F
   SIZING_VOLATILITY_ADJUSTED        // Volatility adjusted
};

enum ENUM_RISK_LEVEL
{
   RISK_LEVEL_VERY_LOW,              // Very low risk
   RISK_LEVEL_LOW,                   // Low risk
   RISK_LEVEL_MEDIUM,                // Medium risk
   RISK_LEVEL_HIGH,                  // High risk
   RISK_LEVEL_VERY_HIGH,             // Very high risk
   RISK_LEVEL_CRITICAL               // Critical risk level
};

enum ENUM_MARKET_CONDITION
{
   MARKET_CONDITION_UNKNOWN,         // Unknown market condition
   MARKET_CONDITION_TRENDING_UP,     // Upward trending market
   MARKET_CONDITION_TRENDING_DOWN,   // Downward trending market
   MARKET_CONDITION_RANGING,         // Ranging/sideways market
   MARKET_CONDITION_VOLATILE,        // High volatility market
   MARKET_CONDITION_QUIET,           // Low volatility market
   MARKET_CONDITION_NEWS_EVENT       // News event period
};

enum ENUM_SESSION_TYPE
{
   SESSION_TYPE_ASIAN,               // Asian trading session
   SESSION_TYPE_LONDON,              // London trading session
   SESSION_TYPE_NEW_YORK,            // New York trading session
   SESSION_TYPE_OVERLAP,             // Session overlap period
   SESSION_TYPE_CLOSED               // Market closed
};

//+------------------------------------------------------------------+
//| Error Code Definitions                                         |
//+------------------------------------------------------------------+
enum ENUM_EA_ERROR_CODES
{
   // System errors (5000-5099)
   ERR_EA_INITIALIZATION_FAILED = 5000,     // EA initialization failed
   ERR_EA_INVALID_PARAMETERS = 5001,        // Invalid input parameters
   ERR_EA_MEMORY_ALLOCATION = 5002,         // Memory allocation failed
   ERR_EA_FILE_OPERATION = 5003,            // File operation failed
   ERR_EA_NETWORK_ERROR = 5004,             // Network operation failed
   ERR_EA_TIMEOUT = 5005,                   // Operation timeout
   ERR_EA_RESOURCE_UNAVAILABLE = 5006,      // Resource unavailable
   ERR_EA_CONFIGURATION_ERROR = 5007,       // Configuration error
   ERR_EA_DEPENDENCY_MISSING = 5008,        // Dependency missing
   ERR_EA_VERSION_MISMATCH = 5009,          // Version mismatch
   
   // Trading errors (5100-5199)
   ERR_TRADING_DISABLED = 5100,             // Trading is disabled
   ERR_TRADING_NOT_ALLOWED = 5101,          // Trading not allowed
   ERR_INVALID_SYMBOL = 5102,               // Invalid trading symbol
   ERR_INVALID_LOT_SIZE = 5103,             // Invalid lot size
   ERR_INSUFFICIENT_MARGIN = 5104,          // Insufficient margin
   ERR_SPREAD_TOO_WIDE = 5105,              // Spread too wide
   ERR_MARKET_CLOSED = 5106,                // Market is closed
   ERR_TRADE_EXECUTION_FAILED = 5107,       // Trade execution failed
   ERR_POSITION_NOT_FOUND = 5108,           // Position not found
   ERR_ORDER_NOT_FOUND = 5109,              // Order not found
   
   // Risk management errors (5200-5299)
   ERR_RISK_LIMIT_EXCEEDED = 5200,          // Risk limit exceeded
   ERR_DRAWDOWN_LIMIT = 5201,               // Drawdown limit reached
   ERR_DAILY_LOSS_LIMIT = 5202,             // Daily loss limit reached
   ERR_WEEKLY_LOSS_LIMIT = 5203,            // Weekly loss limit reached
   ERR_MONTHLY_LOSS_LIMIT = 5204,           // Monthly loss limit reached
   ERR_EQUITY_PROTECTION = 5205,            // Equity protection triggered
   ERR_EMERGENCY_STOP = 5206,               // Emergency stop activated
   ERR_POSITION_LIMIT = 5207,               // Position limit exceeded
   ERR_EXPOSURE_LIMIT = 5208,               // Exposure limit exceeded
   ERR_CORRELATION_LIMIT = 5209,            // Correlation limit exceeded
   
   // Technical indicator errors (5300-5399)
   ERR_INDICATOR_INIT_FAILED = 5300,        // Indicator initialization failed
   ERR_INDICATOR_DATA_INVALID = 5301,       // Invalid indicator data
   ERR_INDICATOR_CALCULATION = 5302,        // Indicator calculation error
   ERR_INDICATOR_BUFFER_OVERFLOW = 5303,    // Indicator buffer overflow
   ERR_INDICATOR_TIMEOUT = 5304,            // Indicator calculation timeout
   ERR_INDICATOR_NOT_READY = 5305,          // Indicator not ready
   ERR_INDICATOR_PARAMETER_INVALID = 5306,  // Invalid indicator parameter
   ERR_INDICATOR_HANDLE_INVALID = 5307,     // Invalid indicator handle
   ERR_INDICATOR_DATA_INSUFFICIENT = 5308,  // Insufficient indicator data
   ERR_INDICATOR_SYNCHRONIZATION = 5309,    // Indicator synchronization error
   
   // Performance and monitoring errors (5400-5499)
   ERR_PERFORMANCE_DEGRADED = 5400,         // Performance degraded
   ERR_MEMORY_LIMIT_EXCEEDED = 5401,        // Memory limit exceeded
   ERR_CPU_LIMIT_EXCEEDED = 5402,           // CPU limit exceeded
   ERR_RESPONSE_TIME_EXCEEDED = 5403,       // Response time exceeded
   ERR_MONITORING_FAILED = 5404,            // Monitoring system failed
   ERR_ALERT_SYSTEM_FAILED = 5405,          // Alert system failed
   ERR_LOGGING_FAILED = 5406,               // Logging system failed
   ERR_BACKUP_FAILED = 5407,                // Backup operation failed
   ERR_RECOVERY_FAILED = 5408,              // Recovery operation failed
   ERR_HEALTH_CHECK_FAILED = 5409           // Health check failed
};

//+------------------------------------------------------------------+
//| Configuration Flags                                            |
//+------------------------------------------------------------------+
enum ENUM_CONFIG_FLAGS
{
   CONFIG_FLAG_NONE = 0,                    // No flags
   CONFIG_FLAG_DEBUG_MODE = 1,              // Debug mode enabled
   CONFIG_FLAG_TESTING_MODE = 2,            // Testing mode enabled
   CONFIG_FLAG_DEMO_ONLY = 4,               // Demo account only
   CONFIG_FLAG_LIVE_TRADING = 8,            // Live trading enabled
   CONFIG_FLAG_MONITORING_ENABLED = 16,     // Monitoring enabled
   CONFIG_FLAG_ALERTS_ENABLED = 32,         // Alerts enabled
   CONFIG_FLAG_LOGGING_ENABLED = 64,        // Logging enabled
   CONFIG_FLAG_PERFORMANCE_TRACKING = 128,  // Performance tracking
   CONFIG_FLAG_BACKUP_ENABLED = 256,        // Backup enabled
   CONFIG_FLAG_RECOVERY_ENABLED = 512       // Recovery enabled
};

//+------------------------------------------------------------------+
//| Global Data Structures                                         |
//+------------------------------------------------------------------+
struct SSystemState
{
   bool                 isInitialized;              // System initialization status
   bool                 tradingEnabled;             // Trading enabled flag
   bool                 emergencyStop;              // Emergency stop flag
   ENUM_TRADE_STATE     currentTradeState;          // Current trade state
   ENUM_RISK_LEVEL      currentRiskLevel;           // Current risk level
   ENUM_MARKET_CONDITION marketCondition;          // Current market condition
   ENUM_SESSION_TYPE    currentSession;             // Current trading session
   datetime             lastUpdateTime;             // Last system update time
   datetime             systemStartTime;            // System start time
   int                  configFlags;                // Configuration flags
   string               lastError;                  // Last error message
   int                  errorCount;                 // Total error count
};

struct SPerformanceCounters
{
   int                  totalTicks;                 // Total ticks processed
   int                  totalSignals;               // Total signals generated
   int                  totalTrades;                // Total trades executed
   int                  successfulTrades;           // Successful trades
   int                  failedTrades;               // Failed trades
   double               totalProfit;                // Total profit/loss
   double               totalVolume;                // Total volume traded
   double               averageExecutionTime;       // Average execution time
   double               maxExecutionTime;           // Maximum execution time
   datetime             lastTradeTime;              // Last trade time
   datetime             lastSignalTime;             // Last signal time
   datetime             lastUpdateTime;             // Last update time
   double               averageTickTime;            // Average tick processing time
   double               memoryUsage;                // Current memory usage
   int                  errorCount;                 // Error count
};

struct SResourceUsage
{
   double               cpuUsage;                   // CPU usage percentage
   double               memoryUsage;                // Memory usage in MB
   double               diskUsage;                  // Disk usage percentage
   double               networkUsage;               // Network usage
   int                  handleCount;                // Open handle count
   int                  threadCount;                // Active thread count
   datetime             lastMeasurement;            // Last measurement time
};

struct SMarketData
{
   string               symbol;                     // Trading symbol
   double               bid;                        // Current bid price
   double               ask;                        // Current ask price
   double               spread;                     // Current spread
   double               point;                      // Point value
   double               tickValue;                  // Tick value
   double               tickSize;                   // Tick size
   int                  digits;                     // Price digits
   datetime             lastUpdate;                 // Last update time
   bool                 isValid;                    // Data validity flag
};

//+------------------------------------------------------------------+
//| Global Variables (declared in main EA file)                   |
//+------------------------------------------------------------------+
// Global variables are declared in EA_STRATEGY_FOX.mq5 to avoid multiple definitions

// Global variables are declared in EA_STRATEGY_FOX.mq5 to avoid multiple definitions

//+------------------------------------------------------------------+
//| Global Constants for Trading                                   |
//+------------------------------------------------------------------+
// Default parameter values
const double         DEFAULT_LOT_SIZE = 0.01;
const double         DEFAULT_MAX_SPREAD = 3.0;
const int            DEFAULT_MAGIC_NUMBER = 12345;
const int            DEFAULT_MAX_ORDERS = 10;
const int            DEFAULT_MAX_LEVELS = 6;
const double         DEFAULT_RISK_PERCENT = 2.0;
const double         DEFAULT_MAX_DRAWDOWN = 25.0;
const double         DEFAULT_DAILY_LOSS_LIMIT = 5.0;

// Technical indicator defaults
const int            DEFAULT_EMA_PERIOD_1 = 28;
const int            DEFAULT_EMA_PERIOD_2 = 172;
const int            DEFAULT_EMA_PERIOD_3 = 236;
const int            DEFAULT_RSI_PERIOD = 14;
const double         DEFAULT_RSI_BUY_LEVEL = 30.0;
const double         DEFAULT_RSI_SELL_LEVEL = 70.0;
const int            DEFAULT_ADX_PERIOD = 14;
const double         DEFAULT_MIN_ADX_LEVEL = 25.0;

// Exit management defaults
const double         DEFAULT_TAKE_PROFIT_PIPS = 1300.0;
const double         DEFAULT_STOP_LOSS_PIPS = 886.0;
const double         DEFAULT_TRAIL_START = 100.0;
const double         DEFAULT_TRAIL_STOP = 50.0;
const double         DEFAULT_TRAIL_STEP = 25.0;

//+------------------------------------------------------------------+
//| Global Utility Macros                                          |
//+------------------------------------------------------------------+
#define SAFE_DELETE(ptr) if(ptr != NULL) { delete ptr; ptr = NULL; }
#define SAFE_ARRAY_FREE(arr) ArrayFree(arr)
#define IS_VALID_HANDLE(handle) (handle != INVALID_HANDLE)
#define IS_VALID_POINTER(ptr) (ptr != NULL)
#define CLAMP(value, min_val, max_val) MathMax(min_val, MathMin(max_val, value))
#define IS_DEMO_ACCOUNT() (AccountInfoInteger(ACCOUNT_TRADE_MODE) == ACCOUNT_TRADE_MODE_DEMO)
#define IS_LIVE_ACCOUNT() (AccountInfoInteger(ACCOUNT_TRADE_MODE) == ACCOUNT_TRADE_MODE_REAL)
#define GET_CURRENT_TIME() TimeCurrent()
#define GET_TICK_COUNT() GetTickCount()

//+------------------------------------------------------------------+
//| Global Initialization Function                                 |
//+------------------------------------------------------------------+
// Note: Global variables are now declared in EA_STRATEGY_FOX.mq5
/*
void InitializeGlobalVariables()
{
   // Initialize system state
   ZeroMemory(g_systemState);
   g_systemState.isInitialized = false;
   g_systemState.tradingEnabled = false;
   g_systemState.emergencyStop = false;
   g_systemState.currentTradeState = TRADE_STATE_NONE;
   g_systemState.currentRiskLevel = RISK_LEVEL_LOW;
   g_systemState.marketCondition = MARKET_CONDITION_UNKNOWN;
   g_systemState.currentSession = SESSION_TYPE_CLOSED;
   g_systemState.lastUpdateTime = TimeCurrent();
   g_systemState.systemStartTime = TimeCurrent();
   g_systemState.configFlags = CONFIG_FLAG_NONE;
   g_systemState.lastError = "";
   g_systemState.errorCount = 0;
   
   // Initialize performance counters
   ZeroMemory(g_performanceCounters);
   g_performanceCounters.lastTradeTime = 0;
   g_performanceCounters.lastSignalTime = 0;
   
   // Initialize resource usage
   ZeroMemory(g_resourceUsage);
   g_resourceUsage.lastMeasurement = TimeCurrent();
   
   // Initialize market data
   ZeroMemory(g_marketData);
   g_marketData.symbol = _Symbol;
   g_marketData.isValid = false;
   g_marketData.lastUpdate = 0;
   
   // Reset global flags
   g_tradingAllowed = false;
   g_riskLimitsActive = true;
   g_emergencyStopActive = false;
   g_sessionFilterActive = true;
   g_newsFilterActive = true;
   
   // Reset timing variables
   g_lastPerformanceUpdate = TimeCurrent();
   g_lastHealthCheck = TimeCurrent();
   g_lastBackup = TimeCurrent();
   
   // Reset error tracking
   g_lastErrorMessage = "";
   g_lastErrorCode = 0;
   g_lastErrorTime = 0;
   g_totalErrors = 0;
   g_criticalErrors = 0;
   
   // Reset connectivity
   g_networkConnected = TerminalInfoInteger(TERMINAL_CONNECTED);
   g_brokerConnected = TerminalInfoInteger(TERMINAL_CONNECTED);
   g_lastConnectionCheck = TimeCurrent();
   
   Print("[GLOBAL_DEFINITIONS] Global variables initialized successfully");
}
*/

//+------------------------------------------------------------------+
//| Global Cleanup Function                                        |
//+------------------------------------------------------------------+
/*
void CleanupGlobalVariables()
{
   // Reset all global variables to safe states
   ZeroMemory(g_systemState);
   ZeroMemory(g_performanceCounters);
   ZeroMemory(g_resourceUsage);
   ZeroMemory(g_marketData);
   
   // Reset flags
   g_tradingAllowed = false;
   g_riskLimitsActive = false;
   g_emergencyStopActive = true;
   
   Print("[GLOBAL_DEFINITIONS] Global variables cleaned up");
}
*/

//+------------------------------------------------------------------+
//| Global Status Functions (commented out - using EA functions)  |
//+------------------------------------------------------------------+
// These functions are now implemented in EA_STRATEGY_FOX.mq5
/*
bool IsSystemInitialized() { return g_systemState.isInitialized; }
bool IsTradingEnabled() { return g_systemState.tradingEnabled && g_tradingAllowed; }
bool IsEmergencyStopActive() { return g_systemState.emergencyStop || g_emergencyStopActive; }
ENUM_TRADE_STATE GetCurrentTradeState() { return g_systemState.currentTradeState; }
ENUM_RISK_LEVEL GetCurrentRiskLevel() { return g_systemState.currentRiskLevel; }
ENUM_MARKET_CONDITION GetMarketCondition() { return g_systemState.marketCondition; }
ENUM_SESSION_TYPE GetCurrentSession() { return g_systemState.currentSession; }

void SetSystemInitialized(bool initialized) { g_systemState.isInitialized = initialized; }
void SetTradingEnabled(bool enabled) { g_systemState.tradingEnabled = enabled; g_tradingAllowed = enabled; }
void SetEmergencyStop(bool active) { g_systemState.emergencyStop = active; g_emergencyStopActive = active; }
void SetCurrentTradeState(ENUM_TRADE_STATE state) { g_systemState.currentTradeState = state; }
void SetCurrentRiskLevel(ENUM_RISK_LEVEL level) { g_systemState.currentRiskLevel = level; }
void SetMarketCondition(ENUM_MARKET_CONDITION condition) { g_systemState.marketCondition = condition; }
void SetCurrentSession(ENUM_SESSION_TYPE session) { g_systemState.currentSession = session; }
*/

//+------------------------------------------------------------------+
//| Global Error Handling Functions (commented out)               |
//+------------------------------------------------------------------+
// These functions are now implemented in EA_STRATEGY_FOX.mq5
/*
void SetLastError(const string error, int errorCode = 0)
{
   g_lastErrorMessage = error;
   g_lastErrorCode = errorCode;
   g_lastErrorTime = TimeCurrent();
   g_totalErrors++;
   
   g_systemState.lastError = error;
   g_systemState.errorCount++;
   
   if(errorCode >= ERR_RISK_LIMIT_EXCEEDED && errorCode <= ERR_CORRELATION_LIMIT)
   {
      g_criticalErrors++;
   }
}

string GetLastErrorMessage() { return g_lastErrorMessage; }
int GetLastErrorCode() { return g_lastErrorCode; }
datetime GetLastErrorTime() { return g_lastErrorTime; }
int GetTotalErrors() { return g_totalErrors; }
int GetCriticalErrors() { return g_criticalErrors; }

void ClearErrors()
{
   g_lastErrorMessage = "";
   g_lastErrorCode = 0;
   g_lastErrorTime = 0;
   g_systemState.lastError = "";
}
*/

//+------------------------------------------------------------------+
//| Global Performance Functions (commented out)                  |
//+------------------------------------------------------------------+
// These functions are now implemented in EA_STRATEGY_FOX.mq5
/*
void UpdatePerformanceCounters()
{
   g_performanceCounters.totalTicks++;
   g_lastPerformanceUpdate = TimeCurrent();
}

void IncrementSignalCounter() { g_performanceCounters.totalSignals++; g_performanceCounters.lastSignalTime = TimeCurrent(); }
void IncrementTradeCounter(bool successful)
{
   g_performanceCounters.totalTrades++;
   if(successful) g_performanceCounters.successfulTrades++;
   else g_performanceCounters.failedTrades++;
   g_performanceCounters.lastTradeTime = TimeCurrent();
}
*/

// Getter functions are now implemented in EA_STRATEGY_FOX.mq5
/*
SPerformanceCounters GetPerformanceCounters() { return g_performanceCounters; }
SResourceUsage GetResourceUsage() { return g_resourceUsage; }
SMarketData GetMarketData() { return g_marketData; }
*/

#endif // GLOBAL_DEFINITIONS_MQH

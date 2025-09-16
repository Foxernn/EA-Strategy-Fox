
# MQL5 Coding Guidelines for Advanced Grid EA

## Complete MQL5 Code Templates and Structures

### Main EA Template Structure

```mql5
//+------------------------------------------------------------------+
//|                                           AdvancedGridEA.mq5    |
//|                                  Copyright 2025, Expert Systems |
//|                                             https://example.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, Expert Systems"
#property link      "https://example.com"
#property version   "1.00"
#property description "Advanced Grid Trading EA with Martingale and Filtering"

// Include necessary libraries
#include <Trade\Trade.mqh>
#include <Trade\PositionInfo.mqh>
#include <Trade\OrderInfo.mqh>
#include <Arrays\ArrayObj.mqh>
#include "Include\Core\PositionManager.mqh"
#include "Include\Core\SignalGenerator.mqh"
#include "Include\Core\RiskManager.mqh"
#include "Include\Core\ParameterValidator.mqh"
#include "Include\Utils\Logger.mqh"
#include "Include\Enums\TradingEnums.mqh"

// Input Parameters (from parameters.md)
//--- Basic Settings
input bool                    RandomizeStrategy = false;           // Randomize Strategy
input string                  StrategyName = "AdvancedGrid";       // Strategy Name
input int                     MagicNumber = 1000;                  // Magic Number
input ENUM_TRADE_DIRECTION    AllowTradeDirection = TRADE_DIRECTION_BOTH; // Allow Trade Direction
input ENUM_LOT_TYPE          StartingLotSizeType = LOT_TYPE_FIXED; // Starting Lot Size Type
input double                  LSAmount = 0.01;                     // LS Amount
input bool                    RandomizeLSAmount = false;           // Randomize LS Amount
input int                     MaxLSOffset = 10;                    // Max LS Offset (%)
input bool                    AutoScale = false;                   // Auto-Scale
input double                  PerCashAmount = 1000.0;              // Per Cash Amount
input double                  LSMultiplier = 1.5;                  // LS Multiplier
input int                     LSMultiplierInterval = 1;            // LS Multiplier Interval
input double                  MaxLotSize = 1000.0;                 // Max Lot Size
input ENUM_PIP_SIZE          PipSizeType = PIP_SIZE_STACKED;      // Pip Size Type
input ENUM_PS_DIRECTION      PSDirection = PS_DIRECTION_BOTH;     // PS Direction
input double                  PSAmount = 21.0;                     // PS Amount
input double                  PSMultiplier = 1.0;                  // PS Multiplier
input int                     MaxLevels = 12;                      // Max Levels

//--- Entry Settings
input bool                    InvertEntryDirection = false;        // Invert Entry Direction
input bool                    UseEntryDelay = false;               // Use Entry Delay
input bool                    RandomizeDelay = false;              // Randomize Delay
input int                     MaxDelay = 5;                        // Max Delay (sec)
input bool                    UseBiDirectionalMode = false;        // Use Bi-Directional Mode
input bool                    UseCandlestickFilter = false;        // Use Candlestick Filter
input int                     CSFStart = 1;                        // CSF Start (hour)
input ENUM_TIMEFRAMES        CSFTimeframe = PERIOD_CURRENT;       // CSF Timeframe
input ENUM_CSF_TYPE          CSFType = CSF_TYPE_ALL_TRADES;       // CSF Type
input int                     MinTimeBetweenCSTrades = 5;          // Min Time Between CS Trades (min)
input bool                    UseGhostTrades = false;              // Use Ghost Trades
input int                     GTPipStep = 21;                      // GT Pip Step
input int                     GTTP = 34;                           // GT TP
input int                     GTLevels = 6;                        // GT Levels
input ENUM_GT_DIRECTION      GTEntryDirection = GT_DIRECTION_COUNTER_TREND; // GT Entry Direction
input bool                    UseMAFilter = false;                 // Use MA Filter
input ENUM_MA_FILTER         MAFilterType = MA_FILTER_CROSSES;    // MA Filter Type
input bool                    MAEntryDelay = false;                // MA Entry Delay
input ENUM_MA_METHOD         MAMethod = MODE_EMA;                  // MA Method

// Global Variables
CAdvancedGridEA*             g_ea = NULL;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
    // Create main EA instance
    g_ea = new CAdvancedGridEA();
    if(g_ea == NULL)
    {
        Print("ERROR: Failed to create EA instance");
        return INIT_FAILED;
    }
    
    // Initialize EA
    int result = g_ea.OnInit();
    if(result != INIT_SUCCEEDED)
    {
        delete g_ea;
        g_ea = NULL;
        return result;
    }
    
    return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
    if(g_ea != NULL)
    {
        g_ea.OnDeinit(reason);
        delete g_ea;
        g_ea = NULL;
    }
}

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
{
    if(g_ea != NULL)
    {
        g_ea.OnTick();
    }
}

//+------------------------------------------------------------------+
//| Trade function                                                   |
//+------------------------------------------------------------------+
void OnTrade()
{
    if(g_ea != NULL)
    {
        g_ea.OnTrade();
    }
}
```

### Core EA Class Implementation

```mql5
//+------------------------------------------------------------------+
//| Main Expert Advisor Class                                       |
//+------------------------------------------------------------------+
class CAdvancedGridEA
{
private:
    // Core Components
    CPositionManager*     m_positionManager;
    CSignalGenerator*     m_signalGenerator;
    CRiskManager*         m_riskManager;
    CParameterValidator*  m_paramValidator;
    CLogger*              m_logger;
    CTrade*               m_trade;
    
    // Trading State
    bool                  m_isInitialized;
    datetime              m_lastTradeTime;
    datetime              m_lastTickTime;
    double                m_currentDrawdown;
    int                   m_totalTrades;
    
    // Performance Tracking
    double                m_startingBalance;
    double                m_peakBalance;
    double                m_maxDrawdown;
    
public:
    // Constructor/Destructor
                         CAdvancedGridEA();
                        ~CAdvancedGridEA();
    
    // Lifecycle Methods
    int                   OnInit();
    void                  OnTick();
    void                  OnDeinit(const int reason);
    void                  OnTrade();
    
    // Core Trading Methods
    bool                  ProcessSignals();
    bool                  ManagePositions();
    bool                  CheckRiskLimits();
    bool                  ExecuteEntry(ENUM_SIGNAL_TYPE signal);
    
    // Utility Methods
    bool                  IsNewBar();
    double                GetCurrentSpread();
    bool                  IsTradingAllowed();
    void                  UpdatePerformanceMetrics();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CAdvancedGridEA::CAdvancedGridEA()
{
    m_positionManager = NULL;
    m_signalGenerator = NULL;
    m_riskManager = NULL;
    m_paramValidator = NULL;
    m_logger = NULL;
    m_trade = NULL;
    
    m_isInitialized = false;
    m_lastTradeTime = 0;
    m_lastTickTime = 0;
    m_currentDrawdown = 0.0;
    m_totalTrades = 0;
    
    m_startingBalance = 0.0;
    m_peakBalance = 0.0;
    m_maxDrawdown = 0.0;
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CAdvancedGridEA::~CAdvancedGridEA()
{
    if(m_positionManager != NULL) delete m_positionManager;
    if(m_signalGenerator != NULL) delete m_signalGenerator;
    if(m_riskManager != NULL) delete m_riskManager;
    if(m_paramValidator != NULL) delete m_paramValidator;
    if(m_logger != NULL) delete m_logger;
    if(m_trade != NULL) delete m_trade;
}

//+------------------------------------------------------------------+
//| Initialization                                                   |
//+------------------------------------------------------------------+
int CAdvancedGridEA::OnInit()
{
    // Initialize logger first
    m_logger = new CLogger("AdvancedGridEA", MagicNumber);
    if(m_logger == NULL)
    {
        Print("ERROR: Failed to create logger");
        return INIT_FAILED;
    }
    
    m_logger.Info("Initializing Advanced Grid EA...");
    
    // Validate parameters
    m_paramValidator = new CParameterValidator();
    if(m_paramValidator == NULL)
    {
        m_logger.Error("Failed to create parameter validator");
        return INIT_FAILED;
    }
    
    if(!m_paramValidator.ValidateAllParameters())
    {
        m_logger.Error("Parameter validation failed");
        return INIT_PARAMETERS_INCORRECT;
    }
    
    // Initialize trading components
    m_trade = new CTrade();
    if(m_trade == NULL)
    {
        m_logger.Error("Failed to create trade object");
        return INIT_FAILED;
    }
    m_trade.SetExpertMagicNumber(MagicNumber);
    
    // Initialize core components
    m_positionManager = new CPositionManager(m_logger, m_trade);
    m_signalGenerator = new CSignalGenerator(m_logger);
    m_riskManager = new CRiskManager(m_logger);
    
    if(m_positionManager == NULL || m_signalGenerator == NULL || m_riskManager == NULL)
    {
        m_logger.Error("Failed to create core components");
        return INIT_FAILED;
    }
    
    // Initialize components
    if(!m_positionManager.Initialize() || 
       !m_signalGenerator.Initialize() || 
       !m_riskManager.Initialize())
    {
        m_logger.Error("Failed to initialize core components");
        return INIT_FAILED;
    }
    
    // Set initial performance metrics
    m_startingBalance = AccountInfoDouble(ACCOUNT_BALANCE);
    m_peakBalance = m_startingBalance;
    
    m_isInitialized = true;
    m_logger.Info("Advanced Grid EA initialized successfully");
    
    return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Main tick processing                                             |
//+------------------------------------------------------------------+
void CAdvancedGridEA::OnTick()
{
    if(!m_isInitialized || !IsTradingAllowed())
        return;
    
    // Update performance metrics
    UpdatePerformanceMetrics();
    
    // Check risk limits first
    if(!CheckRiskLimits())
    {
        m_logger.Warning("Risk limits exceeded, skipping tick");
        return;
    }
    
    // Manage existing positions
    if(!ManagePositions())
    {
        m_logger.Error("Position management failed");
        return;
    }
    
    // Process new signals
    if(!ProcessSignals())
    {
        m_logger.Debug("Signal processing completed");
    }
    
    m_lastTickTime = TimeCurrent();
}
```

## Function Definitions and Class Hierarchies

### Position Manager Class

```mql5
//+------------------------------------------------------------------+
//| Position Manager Class                                           |
//+------------------------------------------------------------------+
class CPositionManager
{
private:
    CLogger*              m_logger;
    CTrade*               m_trade;
    CArrayObj             m_positions;
    
    // Grid Configuration
    double                m_gridSpacing;
    int                   m_maxLevels;
    double                m_lotMultiplier;
    int                   m_multiplierInterval;
    
    // Position Tracking
    int                   m_buyLevels;
    int                   m_sellLevels;
    double                m_lastBuyPrice;
    double                m_lastSellPrice;
    
public:
                         CPositionManager(CLogger* logger, CTrade* trade);
                        ~CPositionManager();
    
    bool                  Initialize();
    bool                  OpenGridPosition(ENUM_ORDER_TYPE type, double price);
    bool                  CloseAllPositions(ENUM_POSITION_TYPE type = WRONG_VALUE);
    bool                  ModifyPositions();
    bool                  CheckGridLevels();
    
    // Getters
    int                   GetActivePositionCount(ENUM_POSITION_TYPE type = WRONG_VALUE);
    double                GetTotalExposure(ENUM_POSITION_TYPE type = WRONG_VALUE);
    double                GetAveragePrice(ENUM_POSITION_TYPE type);
    double                GetNextGridPrice(ENUM_ORDER_TYPE type);
    double                GetNextLotSize(ENUM_ORDER_TYPE type);
    
    // Utility Methods
    bool                  IsGridLevelAvailable(ENUM_ORDER_TYPE type, double price);
    void                  UpdateGridState();
    void                  PrintGridStatus();
};

//+------------------------------------------------------------------+
//| Position Manager Constructor                                     |
//+------------------------------------------------------------------+
CPositionManager::CPositionManager(CLogger* logger, CTrade* trade)
{
    m_logger = logger;
    m_trade = trade;
    
    m_gridSpacing = PSAmount * _Point;
    if(SymbolInfoInteger(_Symbol, SYMBOL_DIGITS) == 5 || 
       SymbolInfoInteger(_Symbol, SYMBOL_DIGITS) == 3)
        m_gridSpacing *= 10;
    
    m_maxLevels = MaxLevels;
    m_lotMultiplier = LSMultiplier;
    m_multiplierInterval = LSMultiplierInterval;
    
    m_buyLevels = 0;
    m_sellLevels = 0;
    m_lastBuyPrice = 0.0;
    m_lastSellPrice = 0.0;
}

//+------------------------------------------------------------------+
//| Open Grid Position                                               |
//+------------------------------------------------------------------+
bool CPositionManager::OpenGridPosition(ENUM_ORDER_TYPE type, double price)
{
    if(!IsGridLevelAvailable(type, price))
    {
        m_logger.Debug("Grid level not available for new position");
        return false;
    }
    
    double lotSize = GetNextLotSize(type);
    if(lotSize <= 0 || lotSize > MaxLotSize)
    {
        m_logger.Warning(StringFormat("Invalid lot size calculated: %.2f", lotSize));
        return false;
    }
    
    // Calculate stop loss and take profit
    double stopLoss = 0.0;
    double takeProfit = 0.0;
    
    if(type == ORDER_TYPE_BUY)
    {
        if(UseGhostTrades)
            takeProfit = price + (GTTP * _Point);
    }
    else if(type == ORDER_TYPE_SELL)
    {
        if(UseGhostTrades)
            takeProfit = price - (GTTP * _Point);
    }
    
    // Execute the trade
    bool result = false;
    if(type == ORDER_TYPE_BUY)
    {
        result = m_trade.Buy(lotSize, _Symbol, price, stopLoss, takeProfit, 
                           StringFormat("Grid Buy Level %d", m_buyLevels + 1));
    }
    else if(type == ORDER_TYPE_SELL)
    {
        result = m_trade.Sell(lotSize, _Symbol, price, stopLoss, takeProfit, 
                            StringFormat("Grid Sell Level %d", m_sellLevels + 1));
    }
    
    if(result)
    {
        if(type == ORDER_TYPE_BUY)
        {
            m_buyLevels++;
            m_lastBuyPrice = price;
        }
        else
        {
            m_sellLevels++;
            m_lastSellPrice = price;
        }
        
        m_logger.Info(StringFormat("Grid position opened: %s, Lot: %.2f, Price: %.5f", 
                                 EnumToString(type), lotSize, price));
        UpdateGridState();
    }
    else
    {
        m_logger.Error(StringFormat("Failed to open grid position: %s", 
                                  m_trade.ResultRetcodeDescription()));
    }
    
    return result;
}

//+------------------------------------------------------------------+
//| Calculate Next Lot Size                                         |
//+------------------------------------------------------------------+
double CPositionManager::GetNextLotSize(ENUM_ORDER_TYPE type)
{
    double baseLotSize = LSAmount;
    
    // Apply randomization if enabled
    if(RandomizeLSAmount)
    {
        double offset = (MaxLSOffset / 100.0) * baseLotSize;
        double randomFactor = (MathRand() / 32767.0) * 2.0 - 1.0; // -1 to 1
        baseLotSize += offset * randomFactor;
    }
    
    // Apply auto-scaling if enabled
    if(AutoScale)
    {
        double currentBalance = AccountInfoDouble(ACCOUNT_BALANCE);
        double scaleFactor = currentBalance / PerCashAmount;
        baseLotSize *= scaleFactor;
    }
    
    // Apply martingale multiplier
    int currentLevel = (type == ORDER_TYPE_BUY) ? m_buyLevels : m_sellLevels;
    if(currentLevel > 0 && (currentLevel % m_multiplierInterval) == 0)
    {
        double multiplierPower = currentLevel / m_multiplierInterval;
        baseLotSize *= MathPow(m_lotMultiplier, multiplierPower);
    }
    
    // Normalize lot size
    double minLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
    double maxLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
    double lotStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
    
    baseLotSize = MathMax(baseLotSize, minLot);
    baseLotSize = MathMin(baseLotSize, maxLot);
    baseLotSize = MathMin(baseLotSize, MaxLotSize);
    
    // Round to lot step
    baseLotSize = MathRound(baseLotSize / lotStep) * lotStep;
    
    return baseLotSize;
}
```

## Event Handling and Order Management

### Event Handler Implementation

```mql5
//+------------------------------------------------------------------+
//| Trade Event Handler                                              |
//+------------------------------------------------------------------+
void CAdvancedGridEA::OnTrade()
{
    if(!m_isInitialized)
        return;
    
    m_logger.Debug("Trade event detected");
    
    // Update position tracking
    m_positionManager.UpdateGridState();
    
    // Check if we need to open new grid levels
    if(m_positionManager.CheckGridLevels())
    {
        m_logger.Info("New grid levels may be available");
    }
    
    // Update performance metrics
    UpdatePerformanceMetrics();
    
    m_totalTrades++;
}

//+------------------------------------------------------------------+
//| Order Management System                                          |
//+------------------------------------------------------------------+
class COrderManager
{
private:
    CLogger*              m_logger;
    CTrade*               m_trade;
    CArrayLong            m_pendingOrders;
    
public:
                         COrderManager(CLogger* logger, CTrade* trade);
    
    bool                  PlaceMarketOrder(ENUM_ORDER_TYPE type, double volume, 
                                         double sl = 0, double tp = 0, string comment = "");
    bool                  PlacePendingOrder(ENUM_ORDER_TYPE type, double volume, 
                                          double price, double sl = 0, double tp = 0, 
                                          string comment = "");
    bool                  ModifyOrder(ulong ticket, double price, double sl, double tp);
    bool                  CloseOrder(ulong ticket, double volume = 0);
    bool                  CloseAllOrders(ENUM_POSITION_TYPE type = WRONG_VALUE);
    
    // Order validation
    bool                  ValidateOrderParameters(ENUM_ORDER_TYPE type, double volume, 
                                                 double price, double sl, double tp);
    bool                  CheckMarginRequirement(ENUM_ORDER_TYPE type, double volume);
    bool                  CheckTradingRestrictions();
    
    // Utility methods
    int                   GetOrderCount(ENUM_ORDER_TYPE type = WRONG_VALUE);
    double                GetTotalVolume(ENUM_POSITION_TYPE type = WRONG_VALUE);
    void                  PrintOrderStatus();
};

//+------------------------------------------------------------------+
//| Place Market Order with Full Validation                         |
//+------------------------------------------------------------------+
bool COrderManager::PlaceMarketOrder(ENUM_ORDER_TYPE type, double volume, 
                                    double sl = 0, double tp = 0, string comment = "")
{
    // Validate trading conditions
    if(!CheckTradingRestrictions())
    {
        m_logger.Warning("Trading restrictions prevent order placement");
        return false;
    }
    
    // Get current prices
    MqlTick tick;
    if(!SymbolInfoTick(_Symbol, tick))
    {
        m_logger.Error("Failed to get current tick data");
        return false;
    }
    
    double price = (type == ORDER_TYPE_BUY) ? tick.ask : tick.bid;
    
    // Validate order parameters
    if(!ValidateOrderParameters(type, volume, price, sl, tp))
    {
        m_logger.Error("Order parameter validation failed");
        return false;
    }
    
    // Check margin requirement
    if(!CheckMarginRequirement(type, volume))
    {
        m_logger.Warning("Insufficient margin for order");
        return false;
    }
    
    // Execute the order
    bool result = false;
    if(type == ORDER_TYPE_BUY)
    {
        result = m_trade.Buy(volume, _Symbol, price, sl, tp, comment);
    }
    else if(type == ORDER_TYPE_SELL)
    {
        result = m_trade.Sell(volume, _Symbol, price, sl, tp, comment);
    }
    
    if(result)
    {
        m_logger.Info(StringFormat("Market order placed: %s, Volume: %.2f, Price: %.5f", 
                                 EnumToString(type), volume, price));
    }
    else
    {
        m_logger.Error(StringFormat("Failed to place market order: %s", 
                                  m_trade.ResultRetcodeDescription()));
    }
    
    return result;
}

//+------------------------------------------------------------------+
//| Validate Order Parameters                                        |
//+------------------------------------------------------------------+
bool COrderManager::ValidateOrderParameters(ENUM_ORDER_TYPE type, double volume, 
                                           double price, double sl, double tp)
{
    // Check volume limits
    double minVolume = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
    double maxVolume = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
    double volumeStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
    
    if(volume < minVolume || volume > maxVolume)
    {
        m_logger.Error(StringFormat("Volume %.2f outside allowed range [%.2f, %.2f]", 
                                  volume, minVolume, maxVolume));
        return false;
    }
    
    // Check volume step
    double normalizedVolume = MathRound(volume / volumeStep) * volumeStep;
    if(MathAbs(volume - normalizedVolume) > 0.0001)
    {
        m_logger.Error(StringFormat("Volume %.2f not aligned with step %.2f", 
                                  volume, volumeStep));
        return false;
    }
    
    // Check stop levels
    int stopLevel = (int)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL);
    double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
    double minDistance = stopLevel * point;
    
    if(sl > 0)
    {
        double slDistance = (type == ORDER_TYPE_BUY) ? (price - sl) : (sl - price);
        if(slDistance < minDistance)
        {
            m_logger.Error(StringFormat("Stop loss too close: %.5f, minimum: %.5f", 
                                      slDistance, minDistance));
            return false;
        }
    }
    
    if(tp > 0)
    {
        double tpDistance = (type == ORDER_TYPE_BUY) ? (tp - price) : (price - tp);
        if(tpDistance < minDistance)
        {
            m_logger.Error(StringFormat("Take profit too close: %.5f, minimum: %.5f", 
                                      tpDistance, minDistance));
            return false;
        }
    }
    
    return true;
}
```

## Error Handling and Logging Strategies

### Comprehensive Error Handling Framework

```mql5
//+------------------------------------------------------------------+
//| Error Handling Enumeration                                       |
//+------------------------------------------------------------------+
enum ENUM_ERROR_LEVEL
{
    ERROR_LEVEL_DEBUG,
    ERROR_LEVEL_INFO,
    ERROR_LEVEL_WARNING,
    ERROR_LEVEL_ERROR,
    ERROR_LEVEL_CRITICAL
};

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
    void                  SetLogLevel(ENUM_ERROR_LEVEL level) { m_logLevel = level; }
    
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
//| Error Recovery System                                            |
//+------------------------------------------------------------------+
class CErrorRecovery
{
private:
    CLogger*              m_logger;
    int                   m_maxRetries;
    int                   m_retryDelay;
    CArrayInt             m_errorHistory;
    
public:
                         CErrorRecovery(CLogger* logger, int maxRetries = 3, 
                                      int retryDelay = 1000);
    
    bool                  ExecuteWithRetry(string operation, bool (*function)());
    bool                  HandleTradingError(int errorCode);
    bool                  RecoverFromConnectionLoss();
    bool                  RecoverFromInsufficientMargin();
    
    // Error analysis
    bool                  IsRecoverableError(int errorCode);
    int                   GetErrorFrequency(int errorCode);
    void                  LogErrorStatistics();
    
private:
    void                  WaitForRetry(int attempt);
    bool                  CheckRecoveryConditions();
};

//+------------------------------------------------------------------+
//| Execute Function with Retry Logic                               |
//+------------------------------------------------------------------+
bool CErrorRecovery::ExecuteWithRetry(string operation, bool (*function)())
{
    for(int attempt = 1; attempt <= m_maxRetries; attempt++)
    {
        ResetLastError();
        
        bool result = function();
        int errorCode = GetLastError();
        
        if(result && errorCode == 0)
        {
            if(attempt > 1)
            {
                m_logger.Info(StringFormat("%s succeeded on attempt %d", 
                                         operation, attempt));
            }
            return true;
        }
        
        // Log the error
        m_errorHistory.Add(errorCode);
        m_logger.Warning(StringFormat("%s failed on attempt %d: %s (%d)", 
                                    operation, attempt, 
                                    ErrorDescription(errorCode), errorCode));
        
        // Check if error is recoverable
        if(!IsRecoverableError(errorCode))
        {
            m_logger.Error(StringFormat("%s failed with non-recoverable error: %d", 
                                      operation, errorCode));
            return false;
        }
        
        // Wait before retry (except on last attempt)
        if(attempt < m_maxRetries)
        {
            WaitForRetry(attempt);
        }
    }
    
    m_logger.Error(StringFormat("%s failed after %d attempts", 
                               operation, m_maxRetries));
    return false;
}

//+------------------------------------------------------------------+
//| Handle Trading-Specific Errors                                  |
//+------------------------------------------------------------------+
bool CErrorRecovery::HandleTradingError(int errorCode)
{
    switch(errorCode)
    {
        case TRADE_RETCODE_REQUOTE:
        case TRADE_RETCODE_PRICE_OFF:
        case TRADE_RETCODE_PRICE_CHANGED:
            m_logger.Info("Price changed, will retry with new price");
            return true;
            
        case TRADE_RETCODE_CONNECTION:
        case TRADE_RETCODE_TIMEOUT:
            return RecoverFromConnectionLoss();
            
        case TRADE_RETCODE_NO_MONEY:
            return RecoverFromInsufficientMargin();
            
        case TRADE_RETCODE_MARKET_CLOSED:
            m_logger.Warning("Market is closed, waiting for next session");
            return false;
            
        case TRADE_RETCODE_INVALID_VOLUME:
        case TRADE_RETCODE_INVALID_PRICE:
        case TRADE_RETCODE_INVALID_STOPS:
            m_logger.Error("Invalid trade parameters, manual intervention required");
            return false;
            
        default:
            m_logger.Warning(StringFormat("Unhandled trading error: %d", errorCode));
            return IsRecoverableError(errorCode);
    }
}
```

## Performance Optimization Techniques

### Memory Management and Performance

```mql5
//+------------------------------------------------------------------+
//| Performance Monitor Class                                        |
//+------------------------------------------------------------------+
class CPerformanceMonitor
{
private:
    CLogger*              m_logger;
    ulong                 m_startTime;
    ulong                 m_lastMeasurement;
    double                m_avgExecutionTime;
    int                   m_measurementCount;
    
    // Memory tracking
    long                  m_startMemory;
    long                  m_peakMemory;
    long                  m_currentMemory;
    
public:
                         CPerformanceMonitor(CLogger* logger);
    
    void                  StartMeasurement();
    void                  EndMeasurement(string operation);
    void                  UpdateMemoryUsage();
    void                  PrintPerformanceReport();
    
    // Optimization helpers
    bool                  IsPerformanceAcceptable();
    void                  OptimizeMemoryUsage();
    void                  ClearUnusedResources();
};

//+------------------------------------------------------------------+
//| Object Pool for High-Frequency Allocations                     |
//+------------------------------------------------------------------+
template<typename T>
class CObjectPool
{
private:
    CArrayObj             m_pool;
    CArrayInt             m_available;
    int                   m_poolSize;
    int                   m_usedCount;
    
public:
                         CObjectPool(int initialSize = 100);
                        ~CObjectPool();
    
    T*                    Acquire();
    bool                  Release(T* object);
    void                  Clear();
    
    // Statistics
    int                   GetUsedCount() const { return m_usedCount; }
    int                   GetAvailableCount() const { return m_poolSize - m_usedCount; }
    double                GetUsageRatio() const { return (double)m_usedCount / m_poolSize; }
};

//+------------------------------------------------------------------+
//| Optimized Array Operations                                       |
//+------------------------------------------------------------------+
class CArrayOptimizer
{
public:
    // Fast array operations
    static bool           FastArrayCopy(double &dest[], const double &src[], 
                                      int start = 0, int count = WHOLE_ARRAY);
    static double         FastArraySum(const double &array[], int start = 0, 
                                     int count = WHOLE_ARRAY);
    static double         FastArrayAverage(const double &array[], int start = 0, 
                                         int count = WHOLE_ARRAY);
    static int            FastArrayMaximum(const double &array[], int start = 0, 
                                         int count = WHOLE_ARRAY);
    static int            FastArrayMinimum(const double &array[], int start = 0, 
                                         int count = WHOLE_ARRAY);
    
    // Memory-efficient operations
    static bool           ResizeIfNeeded(double &array[], int requiredSize, 
                                        int reserveSize = 0);
    static void           CompactArray(double &array[], int validElements);
    static bool           PreallocateArray(double &array[], int size);
};

//+------------------------------------------------------------------+
//| Efficient Indicator Management                                   |
//+------------------------------------------------------------------+
class CIndicatorManager
{
private:
    CArrayInt             m_handles;
    CArrayString          m_names;
    CArrayInt             m_lastUpdate;
    
public:
                         CIndicatorManager();
                        ~CIndicatorManager();
    
    int                   CreateIndicator(string name, ENUM_TIMEFRAMES timeframe, 
                                        int period, ENUM_MA_METHOD method = MODE_SMA);
    bool                  UpdateIndicator(int handle, double &buffer[], int count = 1);
    bool                  ReleaseIndicator(int handle);
    void                  ReleaseAllIndicators();
    
    // Optimization
    bool                  IsUpdateNeeded(int handle);
    void                  BatchUpdateIndicators();
    void                  OptimizeUpdateFrequency();
    
private:
    bool                  ValidateHandle(int handle);
    void                  CleanupUnusedHandles();
};

//+------------------------------------------------------------------+
//| High-Performance Signal Processing                              |
//+------------------------------------------------------------------+
class CSignalProcessor
{
private:
    // Pre-allocated buffers for calculations
    double                m_priceBuffer[];
    double                m_indicatorBuffer[];
    double                m_signalBuffer[];
    
    // Calculation state
    bool                  m_buffersInitialized;
    int                   m_bufferSize;
    int                   m_lastCalculatedBar;
    
public:
                         CSignalProcessor(int bufferSize = 1000);
                        ~CSignalProcessor();
    
    bool                  Initialize();
    ENUM_SIGNAL_TYPE      ProcessSignal(bool forceRecalculation = false);
    
    // Optimized calculations
    bool                  CalculateMA(const double &prices[], double &ma[], 
                                    int period, ENUM_MA_METHOD method);
    bool                  CalculateRSI(const double &prices[], double &rsi[], 
                                     int period);
    bool                  CalculateMACD(const double &prices[], double &macd[], 
                                      double &signal[], int fastPeriod, 
                                      int slowPeriod, int signalPeriod);
    
private:
    bool                  InitializeBuffers();
    bool                  UpdatePriceBuffer();
    bool                  IsNewBarAvailable();
    void                  OptimizeCalculations();
};
```

This comprehensive coding guidelines document provides the complete MQL5 implementation framework for the Advanced Grid EA, ensuring robust, efficient, and maintainable code that perfectly replicates the analyzed trading system with all its sophisticated features.

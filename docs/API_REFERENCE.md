# EA Strategy Fox - API Reference

## Table of Contents
1. [Overview](#overview)
2. [Core Classes](#core-classes)
3. [Data Structures](#data-structures)
4. [Function Reference](#function-reference)
5. [Event Handlers](#event-handlers)
6. [Error Codes](#error-codes)
7. [Usage Examples](#usage-examples)
8. [Integration Guide](#integration-guide)

## Overview

The EA Strategy Fox API provides a comprehensive interface for accessing and controlling all aspects of the trading system. This reference documents all public classes, methods, structures, and integration points.

### API Design Principles
- **Modular Architecture**: Clear separation of concerns
- **Type Safety**: Strong typing with validation
- **Error Handling**: Comprehensive error management
- **Performance**: Optimized for real-time trading
- **Extensibility**: Designed for future enhancements

## Core Classes

### CBasicSettings
Core trading configuration and parameter management.

#### Constructor
```cpp
CBasicSettings()
```
Initializes the basic settings manager with default values.

#### Public Methods

##### Initialize
```cpp
bool Initialize(const string symbol, int magicNumber)
```
**Parameters:**
- `symbol`: Trading symbol (e.g., "EURUSD")
- `magicNumber`: Unique EA identifier (1-999999)

**Returns:** `true` if initialization successful, `false` otherwise

**Description:** Initializes the basic settings with symbol and magic number validation.

##### SetLotSize
```cpp
void SetLotSize(double lotSize)
```
**Parameters:**
- `lotSize`: Position size (0.01-100.0)

**Description:** Sets the base lot size with validation against broker limits.

##### GetLotSize
```cpp
double GetLotSize()
```
**Returns:** Current lot size setting

##### SetTradingDirection
```cpp
void SetTradingDirection(bool allowBuy, bool allowSell)
```
**Parameters:**
- `allowBuy`: Enable buy orders
- `allowSell`: Enable sell orders

**Description:** Controls allowed trading directions.

##### ValidateParameters
```cpp
bool ValidateParameters()
```
**Returns:** `true` if all parameters are valid

**Description:** Validates all current parameter settings.

### CEntryFilters
Signal filtering and entry validation system.

#### Constructor
```cpp
CEntryFilters()
```

#### Public Methods

##### Initialize
```cpp
bool Initialize(const string symbol, ENUM_TIMEFRAMES timeframe, 
                CTechnicalIndicators* indicators)
```
**Parameters:**
- `symbol`: Trading symbol
- `timeframe`: Chart timeframe
- `indicators`: Technical indicators instance

**Returns:** `true` if initialization successful

##### SetEMAFilter
```cpp
void SetEMAFilter(bool enabled, int period1, int period2, int period3)
```
**Parameters:**
- `enabled`: Enable EMA filtering
- `period1`: Fast EMA period (default: 28)
- `period2`: Medium EMA period (default: 172)
- `period3`: Slow EMA period (default: 236)

##### SetRSIFilter
```cpp
void SetRSIFilter(bool enabled, int period, double buyLevel, double sellLevel)
```
**Parameters:**
- `enabled`: Enable RSI filtering
- `period`: RSI calculation period (default: 14)
- `buyLevel`: RSI buy threshold (default: 30)
- `sellLevel`: RSI sell threshold (default: 70)

##### EvaluateEntrySignal
```cpp
ENUM_SIGNAL_RESULT EvaluateEntrySignal(ENUM_ORDER_TYPE orderType)
```
**Parameters:**
- `orderType`: ORDER_TYPE_BUY or ORDER_TYPE_SELL

**Returns:** Signal evaluation result

**Description:** Evaluates all active filters for entry signal validation.

### CRiskManager
Comprehensive risk management and monitoring.

#### Constructor
```cpp
CRiskManager()
```

#### Public Methods

##### Initialize
```cpp
bool Initialize(CAccountInfo* accountInfo, CPositionInfo* positionInfo)
```
**Parameters:**
- `accountInfo`: Account information instance
- `positionInfo`: Position information instance

**Returns:** `true` if initialization successful

##### SetMaxDrawdown
```cpp
void SetMaxDrawdown(double percent)
```
**Parameters:**
- `percent`: Maximum drawdown percentage (1.0-50.0)

##### SetDailyLossLimit
```cpp
void SetDailyLossLimit(double percent)
```
**Parameters:**
- `percent`: Daily loss limit percentage (0.1-20.0)

##### UpdateRiskAssessment
```cpp
bool UpdateRiskAssessment()
```
**Returns:** `true` if update successful

**Description:** Updates all risk metrics and assessments.

##### IsTradingAllowed
```cpp
bool IsTradingAllowed()
```
**Returns:** `true` if trading is currently allowed

##### GetCurrentRiskLevel
```cpp
ENUM_RISK_LEVEL GetCurrentRiskLevel()
```
**Returns:** Current risk assessment level

##### GetRiskStatistics
```cpp
SRiskStatistics GetRiskStatistics()
```
**Returns:** Complete risk statistics structure

### CPositionSizing
Advanced position sizing algorithms.

#### Constructor
```cpp
CPositionSizing()
```

#### Public Methods

##### Initialize
```cpp
bool Initialize(const string symbol, CAccountInfo* accountInfo, 
                CSymbolInfo* symbolInfo)
```

##### SetSizingMethod
```cpp
void SetSizingMethod(ENUM_POSITION_SIZING_METHOD method)
```
**Parameters:**
- `method`: Sizing method (FIXED, RISK_BASED, KELLY_CRITERION, etc.)

##### CalculatePositionSize
```cpp
SPositionSizingResult CalculatePositionSize()
```
**Returns:** Position sizing calculation result

##### ValidateTradeRisk
```cpp
bool ValidateTradeRisk(double lotSize, double stopLossPips)
```
**Parameters:**
- `lotSize`: Proposed position size
- `stopLossPips`: Stop loss distance in pips

**Returns:** `true` if risk is acceptable

### CTradeExecution
Robust trade execution engine.

#### Constructor
```cpp
CTradeExecution()
```

#### Public Methods

##### Initialize
```cpp
bool Initialize(CTrade* trade, CPositionInfo* positionInfo, 
                COrderInfo* orderInfo, CSymbolInfo* symbolInfo, 
                CAccountInfo* accountInfo)
```

##### ExecuteTrade
```cpp
STradeResult ExecuteTrade(const STradeRequest& request)
```
**Parameters:**
- `request`: Trade request structure

**Returns:** Trade execution result

##### OpenPosition
```cpp
STradeResult OpenPosition(const string symbol, ENUM_ORDER_TYPE orderType, 
                         double volume, double price, double stopLoss, 
                         double takeProfit, int magic, const string comment)
```

##### ClosePosition
```cpp
STradeResult ClosePosition(ulong ticket, double volume = 0.0)
```
**Parameters:**
- `ticket`: Position ticket
- `volume`: Volume to close (0 = close all)

**Returns:** Execution result

## Data Structures

### STradeRequest
Trade execution request structure.

```cpp
struct STradeRequest
{
    ENUM_ORDER_TYPE_CUSTOM orderType;     // Order type
    string               symbol;          // Trading symbol
    double               volume;          // Order volume
    double               price;           // Order price
    double               stopLoss;        // Stop loss level
    double               takeProfit;      // Take profit level
    double               deviation;       // Price deviation
    int                  magicNumber;     // Magic number
    string               comment;         // Order comment
    datetime             expiration;      // Order expiration
    int                  maxRetries;      // Maximum retries
};
```

### STradeResult
Trade execution result structure.

```cpp
struct STradeResult
{
    ENUM_EXECUTION_RESULT result;         // Execution result
    ulong                ticket;          // Order/position ticket
    double               executedVolume;  // Executed volume
    double               executedPrice;   // Executed price
    double               slippage;        // Price slippage
    uint                 retcode;         // Return code
    string               comment;         // Result comment
    string               errorDescription;// Error description
    datetime             executionTime;   // Execution timestamp
    bool                 isValid;         // Result validity
};
```

### SRiskStatistics
Risk management statistics.

```cpp
struct SRiskStatistics
{
    double               currentEquity;    // Current account equity
    double               startingBalance;  // Starting balance
    double               peakEquity;       // Peak equity reached
    double               currentDrawdown;  // Current drawdown amount
    double               maxDrawdown;      // Maximum drawdown
    double               drawdownPercent;  // Current drawdown percentage
    double               dailyPnL;         // Daily profit/loss
    double               weeklyPnL;        // Weekly profit/loss
    double               monthlyPnL;       // Monthly profit/loss
    ENUM_RISK_LEVEL      currentRiskLevel; // Current risk level
    datetime             lastUpdate;       // Last update timestamp
};
```

### SPositionSizingResult
Position sizing calculation result.

```cpp
struct SPositionSizingResult
{
    double               calculatedLotSize; // Calculated lot size
    double               adjustedLotSize;   // Adjusted lot size
    double               estimatedRisk;     // Estimated risk amount
    double               riskPercentage;    // Risk as percentage
    bool                 isValid;           // Result validity
    string               calculationMethod; // Method used
    string               adjustmentReason;  // Adjustment reason
    datetime             calculationTime;   // Calculation timestamp
};
```

## Function Reference

### Global Functions

#### OnInit()
```cpp
int OnInit()
```
**Returns:** INIT_SUCCEEDED or error code

**Description:** EA initialization function called when EA starts.

#### OnDeinit()
```cpp
void OnDeinit(const int reason)
```
**Parameters:**
- `reason`: Deinitialization reason code

**Description:** EA cleanup function called when EA stops.

#### OnTick()
```cpp
void OnTick()
```
**Description:** Main EA function called on every tick.

#### OnTimer()
```cpp
void OnTimer()
```
**Description:** Timer event handler for periodic operations.

### Utility Functions

#### ValidateInput()
```cpp
bool ValidateInput()
```
**Returns:** `true` if all input parameters are valid

#### LogMessage()
```cpp
void LogMessage(const string message, ENUM_LOG_LEVEL level = LOG_INFO)
```
**Parameters:**
- `message`: Message to log
- `level`: Log level (INFO, WARNING, ERROR)

#### GetEAVersion()
```cpp
string GetEAVersion()
```
**Returns:** Current EA version string

#### GetEAStatus()
```cpp
string GetEAStatus()
```
**Returns:** Current EA status description

## Event Handlers

### Trade Events

#### OnTradeTransaction()
```cpp
void OnTradeTransaction(const MqlTradeTransaction& trans,
                       const MqlTradeRequest& request,
                       const MqlTradeResult& result)
```
**Description:** Handles trade transaction events.

### Timer Events

#### OnTimer()
```cpp
void OnTimer()
```
**Description:** Periodic timer for maintenance operations.

### Chart Events

#### OnChartEvent()
```cpp
void OnChartEvent(const int id, const long& lparam, 
                 const double& dparam, const string& sparam)
```
**Description:** Handles chart events and user interactions.

## Error Codes

### EA-Specific Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 5001 | ERR_EA_INVALID_PARAMETERS | Invalid input parameters |
| 5002 | ERR_EA_INITIALIZATION_FAILED | EA initialization failed |
| 5003 | ERR_EA_RISK_LIMIT_EXCEEDED | Risk limit exceeded |
| 5004 | ERR_EA_TRADING_DISABLED | Trading is disabled |
| 5005 | ERR_EA_INSUFFICIENT_MARGIN | Insufficient margin |
| 5006 | ERR_EA_INVALID_SYMBOL | Invalid trading symbol |
| 5007 | ERR_EA_SPREAD_TOO_WIDE | Spread exceeds maximum |
| 5008 | ERR_EA_SESSION_CLOSED | Trading session closed |
| 5009 | ERR_EA_NEWS_RESTRICTION | News event restriction |
| 5010 | ERR_EA_EMERGENCY_STOP | Emergency stop activated |

### Risk Management Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 5101 | ERR_RISK_DRAWDOWN_EXCEEDED | Maximum drawdown exceeded |
| 5102 | ERR_RISK_DAILY_LIMIT | Daily loss limit reached |
| 5103 | ERR_RISK_WEEKLY_LIMIT | Weekly loss limit reached |
| 5104 | ERR_RISK_EQUITY_PROTECTION | Equity protection triggered |
| 5105 | ERR_RISK_POSITION_LIMIT | Position limit exceeded |

## Usage Examples

### Basic EA Setup
```cpp
// Initialize core components
CBasicSettings* basicSettings = new CBasicSettings();
CRiskManager* riskManager = new CRiskManager();
CEntryFilters* entryFilters = new CEntryFilters();

// Initialize with symbol and magic number
if(!basicSettings.Initialize("EURUSD", 12345))
{
    Print("Failed to initialize basic settings");
    return INIT_FAILED;
}

// Configure risk management
riskManager.SetMaxDrawdown(25.0);
riskManager.SetDailyLossLimit(5.0);
```

### Trade Execution Example
```cpp
// Create trade request
STradeRequest request;
request.orderType = ORDER_TYPE_MARKET_BUY;
request.symbol = "EURUSD";
request.volume = 0.01;
request.stopLoss = 1.1000;
request.takeProfit = 1.1100;
request.magicNumber = 12345;
request.comment = "EA Strategy Fox";

// Execute trade
STradeResult result = tradeExecution.ExecuteTrade(request);

if(result.result == EXECUTION_SUCCESS)
{
    Print("Trade executed successfully. Ticket: ", result.ticket);
}
else
{
    Print("Trade execution failed: ", result.errorDescription);
}
```

### Risk Assessment Example
```cpp
// Update risk assessment
if(riskManager.UpdateRiskAssessment())
{
    SRiskStatistics stats = riskManager.GetRiskStatistics();
    
    Print("Current Equity: ", stats.currentEquity);
    Print("Current Drawdown: ", stats.drawdownPercent, "%");
    Print("Risk Level: ", riskManager.GetCurrentRiskLevel());
    
    if(!riskManager.IsTradingAllowed())
    {
        Print("Trading suspended due to risk limits");
    }
}
```

## Integration Guide

### Custom Indicator Integration
```cpp
// Create custom indicator handle
int customHandle = iCustom(_Symbol, _Period, "CustomIndicator", 
                          parameter1, parameter2);

// Integrate with entry filters
entryFilters.AddCustomIndicator(customHandle, "CustomSignal");
```

### External Signal Integration
```cpp
// Implement signal receiver
class CExternalSignalReceiver
{
public:
    bool ReceiveSignal(const string signal, const double strength)
    {
        // Process external signal
        return entryFilters.ProcessExternalSignal(signal, strength);
    }
};
```

### Database Integration
```cpp
// Log trade to external database
void LogTradeToDatabase(const STradeResult& result)
{
    string query = StringFormat(
        "INSERT INTO trades (ticket, symbol, volume, profit, time) "
        "VALUES (%d, '%s', %.2f, %.2f, '%s')",
        result.ticket, _Symbol, result.executedVolume, 
        result.profit, TimeToString(TimeCurrent())
    );
    
    // Execute database query
    DatabaseExecute(query);
}
```

---

**Note**: This API reference covers the public interface. Internal implementation details may change between versions while maintaining API compatibility.

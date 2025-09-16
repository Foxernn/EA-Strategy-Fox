# Advanced Grid EA - API Reference Documentation

**Version:** 5.0.0  
**Date:** 2025-01-22  
**Author:** Advanced Trading Systems  
**Copyright:** 2025 Advanced Trading Systems  

---

## Table of Contents

1. [Core Classes](#core-classes)
2. [Position Management](#position-management)
3. [Signal Generation](#signal-generation)
4. [Risk Management](#risk-management)
5. [Ghost Trading](#ghost-trading)
6. [Analytics and Performance](#analytics-and-performance)
7. [Utilities](#utilities)
8. [Enumerations](#enumerations)
9. [Data Structures](#data-structures)
10. [Integration APIs](#integration-apis)

---

## Core Classes

### CAdvancedGridEA

**Description:** Main Expert Advisor class that orchestrates all trading operations and component interactions.

**File:** `Source/Include/AdvancedGridEA/Core/AdvancedGridEA.mqh`

#### Public Methods

##### `bool Initialize()`
**Description:** Initializes the EA and all its components.  
**Returns:** `true` if initialization successful, `false` otherwise.  
**Usage:**
```mql5
CAdvancedGridEA* ea = new CAdvancedGridEA();
if(!ea.Initialize()) {
    Print("EA initialization failed");
    return INIT_FAILED;
}
```

##### `void ProcessTick()`
**Description:** Main tick processing method called on every price update.  
**Returns:** `void`  
**Usage:**
```mql5
void OnTick() {
    ea.ProcessTick();
}
```

##### `bool IsInitialized()`
**Description:** Checks if the EA is properly initialized.  
**Returns:** `true` if initialized, `false` otherwise.  

##### `void Shutdown()`
**Description:** Properly shuts down the EA and releases all resources.  
**Returns:** `void`  

#### Private Methods

##### `bool ValidateParameters()`
**Description:** Validates all input parameters for consistency and range compliance.  
**Returns:** `true` if all parameters valid, `false` otherwise.  

##### `bool InitializeComponents()`
**Description:** Initializes all EA components (position manager, signal generator, etc.).  
**Returns:** `true` if all components initialized successfully, `false` otherwise.  

---

## Position Management

### CPositionManager

**Description:** Manages all position-related operations including grid trading, lot sizing, and position tracking.

**File:** `Source/Include/AdvancedGridEA/Core/PositionManager.mqh`

#### Public Methods

##### `bool OpenGridPosition(ENUM_ORDER_TYPE orderType, double price, double lotSize)`
**Description:** Opens a new grid position at the specified price and lot size.  
**Parameters:**
- `orderType`: Order type (ORDER_TYPE_BUY or ORDER_TYPE_SELL)
- `price`: Entry price for the position
- `lotSize`: Lot size for the position

**Returns:** `true` if position opened successfully, `false` otherwise.  

##### `bool CloseAllPositions()`
**Description:** Closes all open positions managed by this EA.  
**Returns:** `true` if all positions closed successfully, `false` otherwise.  

##### `int GetActivePositionCount(ENUM_ORDER_TYPE orderType = -1)`
**Description:** Gets the count of active positions.  
**Parameters:**
- `orderType`: Optional filter by order type (-1 for all types)

**Returns:** Number of active positions.  

##### `double GetTotalExposure()`
**Description:** Calculates total exposure across all positions.  
**Returns:** Total exposure in account currency.  

##### `double CalculateNextLotSize(ENUM_ORDER_TYPE orderType, int level)`
**Description:** Calculates the lot size for the next grid level.  
**Parameters:**
- `orderType`: Order type for the calculation
- `level`: Grid level (0-based)

**Returns:** Calculated lot size for the specified level.  

##### `double GetNextGridPrice(ENUM_ORDER_TYPE orderType, double currentPrice)`
**Description:** Calculates the price for the next grid level.  
**Parameters:**
- `orderType`: Order type for the calculation
- `currentPrice`: Current market price

**Returns:** Price for the next grid level.  

##### `bool CanOpenNewLevel(ENUM_ORDER_TYPE orderType, int currentLevel)`
**Description:** Checks if a new grid level can be opened.  
**Parameters:**
- `orderType`: Order type to check
- `currentLevel`: Current grid level

**Returns:** `true` if new level can be opened, `false` otherwise.  

---

## Signal Generation

### CSignalGenerator

**Description:** Generates trading signals based on various technical analysis methods and filters.

**File:** `Source/Include/AdvancedGridEA/Core/SignalGenerator.mqh`

#### Public Methods

##### `ENUM_SIGNAL_TYPE GetEntrySignal()`
**Description:** Generates entry signal based on all enabled filters and analysis.  
**Returns:** Signal type (SIGNAL_BUY, SIGNAL_SELL, or SIGNAL_NONE).  

##### `bool ValidateSignal(ENUM_SIGNAL_TYPE signal)`
**Description:** Validates a signal against all configured filters.  
**Parameters:**
- `signal`: Signal to validate

**Returns:** `true` if signal is valid, `false` otherwise.  

##### `bool UpdateIndicators()`
**Description:** Updates all technical indicators used for signal generation.  
**Returns:** `true` if indicators updated successfully, `false` otherwise.  

##### `ENUM_MARKET_REGIME GetMarketRegime()`
**Description:** Determines current market regime (trending, ranging, volatile).  
**Returns:** Current market regime enumeration.  

---

## Risk Management

### CRiskManager

**Description:** Manages all risk-related calculations and enforcement of risk limits.

**File:** `Source/Include/AdvancedGridEA/Core/RiskManager.mqh`

#### Public Methods

##### `double CalculateLotSize(double balance, double riskPercent, double stopLossDistance)`
**Description:** Calculates appropriate lot size based on risk parameters.  
**Parameters:**
- `balance`: Account balance
- `riskPercent`: Risk percentage per trade
- `stopLossDistance`: Stop loss distance in points

**Returns:** Calculated lot size.  

##### `bool CheckDrawdownLimit()`
**Description:** Checks if current drawdown exceeds configured limits.  
**Returns:** `true` if within limits, `false` if limits exceeded.  

##### `bool ValidateTradeRisk(double lotSize, double price)`
**Description:** Validates if a trade with given parameters is within risk limits.  
**Parameters:**
- `lotSize`: Proposed lot size
- `price`: Entry price

**Returns:** `true` if trade is within risk limits, `false` otherwise.  

##### `double GetCurrentDrawdown()`
**Description:** Calculates current account drawdown percentage.  
**Returns:** Current drawdown as percentage.  

##### `double GetMaxAllowedLotSize()`
**Description:** Gets maximum allowed lot size based on current risk settings.  
**Returns:** Maximum allowed lot size.  

---

## Ghost Trading

### CGhostTrader

**Description:** Simulates trading operations without actual market execution for strategy validation.

**File:** `Source/Include/AdvancedGridEA/GhostTrading/GhostTrader.mqh`

#### Public Methods

##### `bool OpenGhostPosition(ENUM_ORDER_TYPE orderType, double price, double lotSize)`
**Description:** Opens a virtual position for simulation.  
**Parameters:**
- `orderType`: Order type
- `price`: Entry price
- `lotSize`: Lot size

**Returns:** `true` if ghost position opened successfully, `false` otherwise.  

##### `bool CloseGhostPosition(int positionId, double closePrice)`
**Description:** Closes a virtual position.  
**Parameters:**
- `positionId`: ID of the ghost position to close
- `closePrice`: Closing price

**Returns:** `true` if ghost position closed successfully, `false` otherwise.  

##### `double GetGhostProfit()`
**Description:** Calculates total profit from all ghost positions.  
**Returns:** Total ghost trading profit.  

##### `int GetGhostPositionCount()`
**Description:** Gets count of active ghost positions.  
**Returns:** Number of active ghost positions.  

##### `SGhostTradeResult GetGhostPerformance()`
**Description:** Gets comprehensive ghost trading performance statistics.  
**Returns:** Ghost trading performance structure.  

---

## Analytics and Performance

### CPerformanceAnalyzer

**Description:** Analyzes and tracks trading performance with comprehensive metrics.

**File:** `Source/Include/AdvancedGridEA/Analytics/PerformanceAnalyzer.mqh`

#### Public Methods

##### `void UpdatePerformanceMetrics()`
**Description:** Updates all performance metrics with latest trade data.  
**Returns:** `void`  

##### `double GetProfitFactor()`
**Description:** Calculates profit factor (gross profit / gross loss).  
**Returns:** Current profit factor.  

##### `double GetSharpeRatio()`
**Description:** Calculates Sharpe ratio for risk-adjusted returns.  
**Returns:** Current Sharpe ratio.  

##### `double GetMaxDrawdown()`
**Description:** Gets maximum drawdown experienced.  
**Returns:** Maximum drawdown percentage.  

##### `double GetWinRate()`
**Description:** Calculates win rate percentage.  
**Returns:** Win rate as percentage.  

##### `SPerformanceMetrics GetComprehensiveMetrics()`
**Description:** Gets all performance metrics in a single structure.  
**Returns:** Complete performance metrics structure.  

---

## Utilities

### CLogger

**Description:** Comprehensive logging system for debugging and monitoring.

**File:** `Source/Include/AdvancedGridEA/Utils/Logger.mqh`

#### Public Methods

##### `void Debug(const string &message)`
**Description:** Logs debug-level message.  
**Parameters:**
- `message`: Debug message to log

**Returns:** `void`  

##### `void Info(const string &message)`
**Description:** Logs informational message.  
**Parameters:**
- `message`: Information message to log

**Returns:** `void`  

##### `void Warning(const string &message)`
**Description:** Logs warning message.  
**Parameters:**
- `message`: Warning message to log

**Returns:** `void`  

##### `void Error(const string &message)`
**Description:** Logs error message.  
**Parameters:**
- `message`: Error message to log

**Returns:** `void`  

##### `void SetLogLevel(ENUM_LOG_LEVEL level)`
**Description:** Sets the minimum logging level.  
**Parameters:**
- `level`: Minimum log level to output

**Returns:** `void`  

---

## Enumerations

### ENUM_SIGNAL_TYPE
```mql5
enum ENUM_SIGNAL_TYPE
{
    SIGNAL_NONE,        // No signal
    SIGNAL_BUY,         // Buy signal
    SIGNAL_SELL,        // Sell signal
    SIGNAL_CLOSE_BUY,   // Close buy positions
    SIGNAL_CLOSE_SELL   // Close sell positions
};
```

### ENUM_MARKET_REGIME
```mql5
enum ENUM_MARKET_REGIME
{
    MARKET_REGIME_TRENDING_UP,      // Upward trending market
    MARKET_REGIME_TRENDING_DOWN,    // Downward trending market
    MARKET_REGIME_RANGING,          // Ranging/sideways market
    MARKET_REGIME_VOLATILE,         // High volatility market
    MARKET_REGIME_UNKNOWN           // Unknown/undefined regime
};
```

### ENUM_TRADE_DIRECTION
```mql5
enum ENUM_TRADE_DIRECTION
{
    TRADE_DIRECTION_BUY,    // Only buy trades
    TRADE_DIRECTION_SELL,   // Only sell trades
    TRADE_DIRECTION_BOTH    // Both buy and sell trades
};
```

### ENUM_LOG_LEVEL
```mql5
enum ENUM_LOG_LEVEL
{
    LOG_LEVEL_DEBUG,    // Debug level logging
    LOG_LEVEL_INFO,     // Information level logging
    LOG_LEVEL_WARNING,  // Warning level logging
    LOG_LEVEL_ERROR     // Error level logging
};
```

---

## Data Structures

### SPerformanceMetrics
```mql5
struct SPerformanceMetrics
{
    double profitFactor;        // Profit factor
    double sharpeRatio;         // Sharpe ratio
    double maxDrawdown;         // Maximum drawdown %
    double winRate;             // Win rate %
    double averageWin;          // Average winning trade
    double averageLoss;         // Average losing trade
    double totalProfit;         // Total profit
    double totalLoss;           // Total loss
    int totalTrades;            // Total number of trades
    int winningTrades;          // Number of winning trades
    int losingTrades;           // Number of losing trades
    datetime startDate;         // Analysis start date
    datetime endDate;           // Analysis end date
    bool isValid;               // Structure validity flag
};
```

### SGhostTradeResult
```mql5
struct SGhostTradeResult
{
    double totalProfit;         // Total ghost profit
    double totalLoss;           // Total ghost loss
    double profitFactor;        // Ghost profit factor
    double winRate;             // Ghost win rate
    int totalTrades;            // Total ghost trades
    int activePositions;        // Active ghost positions
    double maxDrawdown;         // Maximum ghost drawdown
    datetime lastUpdate;        // Last update timestamp
    bool isValid;               // Structure validity flag
};
```

### SGridLevel
```mql5
struct SGridLevel
{
    int level;                  // Grid level number
    double price;               // Grid level price
    double lotSize;             // Lot size for this level
    bool isActive;              // Whether level is active
    datetime openTime;          // Level open time
    int ticket;                 // Order ticket number
    double profit;              // Current profit for this level
    ENUM_ORDER_TYPE orderType;  // Order type for this level
};
```

---

## Integration APIs

### External System Integration

#### MetaTrader Platform Integration
```mql5
// Platform event handlers
int OnInit();                           // EA initialization
void OnTick();                          // Tick processing
void OnDeinit(const int reason);        // EA deinitialization
void OnTrade();                         // Trade event handling
void OnTimer();                         // Timer event handling
```

#### Custom Event System
```mql5
// Custom event definitions
#define EVENT_SIGNAL_GENERATED    1001
#define EVENT_POSITION_OPENED     1002
#define EVENT_POSITION_CLOSED     1003
#define EVENT_RISK_LIMIT_EXCEEDED 1004
#define EVENT_GHOST_TRADE_UPDATE  1005

// Event handling
void OnChartEvent(const int id, const long& lparam, const double& dparam, const string& sparam);
```

#### Database Integration
```mql5
// Database operations
bool SaveTradeData(const STradeData& tradeData);
bool LoadHistoricalData(datetime startDate, datetime endDate);
bool UpdatePerformanceData(const SPerformanceMetrics& metrics);
```

---

## Usage Examples

### Basic EA Setup
```mql5
#include "Include/AdvancedGridEA/Core/AdvancedGridEA.mqh"

CAdvancedGridEA* g_ea = NULL;

int OnInit()
{
    g_ea = new CAdvancedGridEA();
    if(!g_ea.Initialize())
    {
        Print("Failed to initialize Advanced Grid EA");
        return INIT_FAILED;
    }
    
    Print("Advanced Grid EA initialized successfully");
    return INIT_SUCCEEDED;
}

void OnTick()
{
    if(g_ea != NULL && g_ea.IsInitialized())
    {
        g_ea.ProcessTick();
    }
}

void OnDeinit(const int reason)
{
    if(g_ea != NULL)
    {
        g_ea.Shutdown();
        delete g_ea;
        g_ea = NULL;
    }
}
```

### Position Management Example
```mql5
CPositionManager* posManager = new CPositionManager(logger, riskManager);

// Open a grid position
if(posManager.CanOpenNewLevel(ORDER_TYPE_BUY, currentLevel))
{
    double lotSize = posManager.CalculateNextLotSize(ORDER_TYPE_BUY, currentLevel);
    double price = posManager.GetNextGridPrice(ORDER_TYPE_BUY, SymbolInfoDouble(_Symbol, SYMBOL_BID));
    
    if(posManager.OpenGridPosition(ORDER_TYPE_BUY, price, lotSize))
    {
        Print("Grid position opened successfully");
    }
}
```

### Signal Generation Example
```mql5
CSignalGenerator* signalGen = new CSignalGenerator(logger);

// Get entry signal
ENUM_SIGNAL_TYPE signal = signalGen.GetEntrySignal();

if(signal != SIGNAL_NONE)
{
    if(signalGen.ValidateSignal(signal))
    {
        Print("Valid signal generated: ", EnumToString(signal));
        // Process the signal
    }
}
```

---

## Error Handling

### Common Error Codes
- `ERR_INVALID_PARAMETERS`: Invalid input parameters
- `ERR_INITIALIZATION_FAILED`: Component initialization failed
- `ERR_INSUFFICIENT_FUNDS`: Insufficient account funds
- `ERR_RISK_LIMIT_EXCEEDED`: Risk limits exceeded
- `ERR_MARKET_CLOSED`: Market is closed
- `ERR_INVALID_SIGNAL`: Invalid trading signal

### Error Handling Best Practices
```mql5
// Always check return values
if(!ea.Initialize())
{
    int error = GetLastError();
    Print("EA initialization failed with error: ", error);
    return INIT_FAILED;
}

// Use try-catch equivalent patterns
bool result = positionManager.OpenGridPosition(ORDER_TYPE_BUY, price, lotSize);
if(!result)
{
    int error = GetLastError();
    logger.Error("Failed to open position: " + IntegerToString(error));
    // Handle error appropriately
}
```

---

## Performance Considerations

### Memory Management
- Always delete dynamically allocated objects
- Use object pooling for frequently created/destroyed objects
- Monitor memory usage in long-running operations

### Execution Speed
- OnTick() execution should complete within 10ms
- Use efficient algorithms for signal generation
- Cache frequently accessed data
- Minimize indicator calculations

### Resource Usage
- Properly manage indicator handles
- Release unused resources promptly
- Monitor CPU and memory usage
- Implement efficient data structures

---

## Support and Contact

For technical support, API questions, or integration assistance:

- **Email:** api-support@advancedtrading.com
- **Documentation:** https://docs.advancedtrading.com/api
- **Developer Forum:** https://forum.advancedtrading.com/api
- **GitHub Repository:** https://github.com/advancedtrading/advanced-grid-ea

**Disclaimer:** This API reference is for the Advanced Grid EA v5.0.0. Always refer to the latest documentation for the most current API specifications.

*Generated by Advanced Grid EA Documentation System v5.0.0*
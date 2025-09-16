# EA STRATEGY FOX - Technical Documentation

## Architecture Overview

EA Strategy Fox is built using a modular architecture with clear separation of concerns. Each module handles specific functionality while maintaining loose coupling for maintainability and extensibility.

## Module Structure

### Core Modules

#### 1. EA_STRATEGY_FOX.mq5 (Main Controller)
**Purpose**: Central coordination and event handling
**Key Functions**:
- `OnInit()`: EA initialization and module setup
- `OnTick()`: Main trading logic coordination
- `OnDeinit()`: Cleanup and final reporting

**Dependencies**: All other modules

#### 2. EmailValidation.mqh
**Purpose**: User authentication and email validation
**Key Classes**: `CEmailValidator`
**Key Methods**:
- `ValidateEmailFormat()`: RFC-compliant email validation
- `IsEmailAuthorized()`: Authorization checking
- `LogValidationAttempt()`: Security logging

#### 3. HeronCopier.mqh
**Purpose**: Trade copying and synchronization
**Key Classes**: `CHeronCopier`
**Key Methods**:
- `Connect()`: Establish copier connection
- `ExecuteTradeCopy()`: Copy trade execution
- `CalculateEquityBasedLotSize()`: Position sizing
- `ManageCopiedPositions()`: Position monitoring

#### 4. ParameterValidator.mqh
**Purpose**: Comprehensive parameter validation
**Key Classes**: `CParameterValidator`
**Key Methods**:
- `ValidateAllParameters()`: Complete validation suite
- `ValidateRange()`: Numeric range checking
- `ValidateParameterDependencies()`: Cross-parameter validation
- `GenerateValidationReport()`: Detailed reporting

#### 5. BasicSettings.mqh
**Purpose**: Core trading settings management
**Key Classes**: `CBasicSettings`
**Key Methods**:
- `CalculateOptimalLotSize()`: Dynamic lot sizing
- `GetNextEntryPrice()`: Grid price calculation
- `UpdatePositionInfo()`: Position tracking
- `CanOpenNewLevel()`: Level management

#### 6. EntryFilters.mqh
**Purpose**: Entry logic and technical analysis
**Key Classes**: `CEntryFilters`
**Key Methods**:
- `CheckEntryConditions()`: Master entry validation
- `CheckEMAFilter()`: Triple EMA analysis
- `CheckRSIFilter()`: Momentum analysis
- `ProcessGhostTrades()`: Virtual trading system

#### 7. ExitManager.mqh
**Purpose**: Exit strategy and risk management
**Key Classes**: `CExitManager`
**Key Methods**:
- `CheckExitConditions()`: Master exit validation
- `CheckEquityProtection()`: Account protection
- `UpdateTrailStops()`: Trailing stop management
- `ExecuteBasketClose()`: Basket closure

#### 8. AdvancedFeatures.mqh
**Purpose**: Session management and advanced features
**Key Classes**: `CAdvancedFeatures`
**Key Methods**:
- `IsTradingAllowed()`: Session and condition checking
- `UpdateTradingSessions()`: Time-based controls
- `IsSpreadAcceptable()`: Spread filtering
- `SendTradeSignal()`: Signal distribution

#### 9. TestingFramework.mqh
**Purpose**: Performance analytics and optimization
**Key Classes**: `CTestingFramework`
**Key Methods**:
- `RecordTrade()`: Trade history tracking
- `UpdatePerformanceMetrics()`: Real-time analytics
- `GeneratePerformanceReport()`: Comprehensive reporting
- `GetOptimizationScore()`: Optimization scoring

## Data Structures

### Core Enumerations

```cpp
enum ENUM_TRADE_DIRECTION
{
   TRADE_DIRECTION_BUY,     // Buy only
   TRADE_DIRECTION_SELL,    // Sell only  
   TRADE_DIRECTION_BOTH     // Both directions
};

enum ENUM_LOT_TYPE
{
   LOT_TYPE_FIXED,          // Fixed lot size
   LOT_TYPE_RISK_BASED,     // Risk percentage based
   LOT_TYPE_BALANCE_PERCENT // Balance percentage based
};

enum ENUM_PIP_STEP_TYPE
{
   PIP_STEP_FIXED,          // Fixed pip step
   PIP_STEP_DYNAMIC,        // Dynamic based on volatility
   PIP_STEP_STACKED         // Increasing with levels
};

enum ENUM_PIP_STEP_DIRECTION
{
   PIP_STEP_UP,             // Upward steps only
   PIP_STEP_DOWN,           // Downward steps only
   PIP_STEP_BOTH,           // Both directions
   PIP_STEP_COUNTDOWN       // Reverse direction
};
```

### Key Structures

#### PerformanceMetrics
```cpp
struct PerformanceMetrics
{
   int totalTrades;
   int winningTrades;
   int losingTrades;
   double grossProfit;
   double grossLoss;
   double maxDrawdown;
   double profitFactor;
   double winRate;
   double sharpeRatio;
   // ... additional metrics
};
```

#### TradeRecord
```cpp
struct TradeRecord
{
   ulong ticket;
   datetime openTime;
   datetime closeTime;
   int type;
   double volume;
   double openPrice;
   double closePrice;
   double profit;
   // ... additional fields
};
```

## Algorithm Details

### Grid Trading Algorithm

1. **Initial Entry Detection**:
   ```cpp
   bool entrySignal = CheckAllFilters(orderType);
   if(entrySignal && CanOpenNewLevel())
   {
      ExecuteGridEntry();
   }
   ```

2. **Grid Expansion Logic**:
   ```cpp
   double nextPrice = lastEntryPrice + (pipStep * direction);
   double lotSize = baseLot * pow(multiplier, currentLevel);
   ```

3. **Profit Calculation**:
   ```cpp
   double basketProfit = SumAllPositionProfits();
   if(basketProfit >= targetProfit)
   {
      CloseAllPositions();
   }
   ```

### Technical Analysis Implementation

#### EMA Filter Algorithm
```cpp
bool CheckEMAFilter(int orderType)
{
   double ema1 = iMA(Symbol(), PERIOD_CURRENT, 28, 0, MODE_EMA, PRICE_CLOSE);
   double ema2 = iMA(Symbol(), PERIOD_CURRENT, 172, 0, MODE_EMA, PRICE_CLOSE);
   double ema3 = iMA(Symbol(), PERIOD_CURRENT, 236, 0, MODE_EMA, PRICE_CLOSE);
   
   bool bullish = (ema1 > ema2 && ema2 > ema3);
   bool bearish = (ema1 < ema2 && ema2 < ema3);
   
   return (orderType == ORDER_TYPE_BUY) ? bullish : bearish;
}
```

#### RSI Filter Algorithm
```cpp
bool CheckRSIFilter(int orderType)
{
   double rsi = iRSI(Symbol(), PERIOD_CURRENT, 14, PRICE_CLOSE);
   
   if(orderType == ORDER_TYPE_BUY)
      return (rsi < RSIBuyLevel);  // Oversold condition
   else
      return (rsi > RSISellLevel); // Overbought condition
}
```

### Risk Management Algorithms

#### Equity Protection
```cpp
void CheckEquityProtection()
{
   double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);
   double protectionLevel = startBalance * (1.0 - protectionPercent/100.0);
   
   if(currentEquity <= protectionLevel)
   {
      TriggerEquityProtection();
      CloseAllPositions();
   }
}
```

#### Drawdown Calculation
```cpp
void CalculateDrawdown()
{
   double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);
   
   if(currentEquity > equityPeak)
      equityPeak = currentEquity;
   
   double drawdown = equityPeak - currentEquity;
   double drawdownPercent = (drawdown / equityPeak) * 100.0;
   
   if(drawdownPercent > maxDrawdownPercent)
      maxDrawdownPercent = drawdownPercent;
}
```

## Performance Optimization

### Memory Management
- Pre-allocated arrays for trade history
- Efficient data structures for real-time processing
- Automatic cleanup in destructors
- Minimal memory footprint for indicators

### Computational Efficiency
- Cached indicator values
- Optimized loop structures
- Early exit conditions
- Reduced redundant calculations

### Backtesting Optimizations
- Bulk data processing
- Simplified logging in optimization mode
- Efficient metric calculations
- Parallel processing support

## Error Handling

### Validation Layers
1. **Parameter Validation**: Range and dependency checking
2. **Runtime Validation**: Market condition verification
3. **Trade Validation**: Order execution verification
4. **System Validation**: Account and platform checks

### Error Recovery
- Automatic reconnection for network issues
- Graceful degradation for missing data
- Fallback mechanisms for failed operations
- Comprehensive error logging

## Integration Points

### MetaTrader 5 Integration
- Standard EA event handlers
- Native indicator functions
- Built-in trade execution
- Platform-specific optimizations

### External System Integration
- HTTP-based signal distribution
- Email notification system
- File-based configuration
- Database connectivity (future)

## Testing Framework

### Unit Testing
- Parameter validation tests
- Algorithm verification tests
- Edge case handling tests
- Performance benchmark tests

### Integration Testing
- Module interaction tests
- End-to-end workflow tests
- Market condition simulation
- Stress testing scenarios

### Performance Testing
- Backtesting validation
- Optimization scoring
- Real-time monitoring
- Resource usage analysis

## Security Considerations

### Input Validation
- All user inputs validated
- SQL injection prevention
- Buffer overflow protection
- Type safety enforcement

### Access Control
- Email-based authentication
- Magic number isolation
- Permission-based operations
- Audit trail logging

## Deployment Guidelines

### Development Environment
- MetaEditor for compilation
- Strategy Tester for validation
- Demo account for testing
- Version control integration

### Production Deployment
- VPS hosting recommended
- Automated monitoring setup
- Backup and recovery procedures
- Performance monitoring tools

## Maintenance Procedures

### Regular Maintenance
- Parameter optimization reviews
- Performance metric analysis
- Log file management
- System health checks

### Update Procedures
- Version compatibility checking
- Parameter migration scripts
- Backward compatibility testing
- Rollback procedures

## API Reference

### Public Methods by Module

#### BasicSettings
- `Initialize()`: Module initialization
- `CalculateOptimalLotSize()`: Dynamic lot calculation
- `GetCurrentLevel()`: Position level tracking
- `CanOpenNewLevel()`: Level validation

#### EntryFilters
- `CheckEntryConditions(int orderType)`: Master entry validation
- `GenerateEntrySignal()`: Signal generation
- `ProcessGhostTrades()`: Virtual trading

#### ExitManager
- `CheckExitConditions()`: Master exit validation
- `ExecuteBasketClose(string reason)`: Basket closure
- `UpdateTrailStops()`: Trailing stop management

#### TestingFramework
- `RecordTrade(...)`: Trade recording
- `GeneratePerformanceReport()`: Report generation
- `GetOptimizationScore()`: Optimization scoring

## Configuration Management

### Parameter Categories
1. **Basic Settings**: Core trading parameters
2. **Entry Settings**: Filter and timing parameters
3. **Exit Settings**: Risk management parameters
4. **Advanced Settings**: Session and feature parameters

### Configuration Validation
- Real-time parameter checking
- Dependency validation
- Range enforcement
- Error reporting

---

This technical documentation provides the foundation for understanding, maintaining, and extending EA Strategy Fox. For implementation details, refer to the source code comments and inline documentation.

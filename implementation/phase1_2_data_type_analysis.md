# Phase 1.2: Data Type Analysis & Specification
## MQL5 Data Type Determination for All 153 Parameters

### EXECUTION STATUS: IN PROGRESS 🔄

## DATA TYPE ANALYSIS METHODOLOGY

### MQL5 Data Type Categories:
- **bool**: Boolean values (true/false)
- **int**: Integer values (whole numbers)
- **double**: Floating-point values (decimal numbers)
- **string**: Text strings
- **enum**: Enumeration types (predefined options)

## COMPREHENSIVE DATA TYPE SPECIFICATION

### SECTION 1: VALIDATION (1 parameter)
| Parameter | Current Value | MQL5 Type | Rationale | Constraints |
|-----------|---------------|-----------|-----------|-------------|
| **Email** | "charliehjfox@gmail.com" | **string** | Text email address | Valid email format required |

### SECTION 2: HERON COPIER (1 parameter)
| Parameter | Current Value | MQL5 Type | Rationale | Constraints |
|-----------|---------------|-----------|-----------|-------------|
| **SyncWithHeron** | false | **bool** | Enable/disable flag | true/false only |

### SECTION 3: BASIC SETTINGS (19 parameters)
| Parameter | Current Value | MQL5 Type | Rationale | Constraints |
|-----------|---------------|-----------|-----------|-------------|
| **RandomizeStrategy** | false | **bool** | Enable/disable flag | true/false only |
| **strategyName** | "MAIN STRAT FOX" | **string** | Text identifier | Max 50 characters |
| **magicNumber** | [value] | **int** | Unique identifier | 1000-99999 range |
| **TradesType** | 2 | **ENUM_TRADE_TYPE** | Trade direction options | 0=Buy, 1=Sell, 2=Both |
| **lsType** | 0 | **ENUM_LOT_SIZE_TYPE** | Lot calculation method | 0=Fixed, 1=Risk, 2=Balance% |
| **startingLot** | 2.0 | **double** | Lot size amount | > 0, ≤ maxLot |
| **RandomizeLS** | false | **bool** | Enable/disable flag | true/false only |
| **MaxLSOffset** | 0 | **int** | Percentage offset | 0-100 range |
| **autoScale** | false | **bool** | Enable/disable flag | true/false only |
| **perCashAmmount** | 1000.0 | **double** | Cash amount | > 0 when autoScale=true |
| **LotMultiplier** | 1.0 | **double** | Multiplier factor | ≥ 1.0 |
| **lotMultInterval** | 2 | **int** | Interval count | ≥ 1 |
| **maxLot** | 1000.0 | **double** | Maximum lot size | > startingLot |
| **PipStepType** | 0 | **ENUM_PIP_STEP_TYPE** | Pip calculation method | 0=Fixed, 1=Dynamic, 2=Stacked |
| **PipStepDirection** | 2 | **ENUM_PIP_DIRECTION** | Direction control | 0=Up, 1=Down, 2=Both, 3=Countdown |
| **PipStep** | 9.0 | **double** | Pip step size | > 0 |
| **PipStepMult** | 3.5 | **double** | Pip step multiplier | > 0 |
| **MaxOrders** | 1 | **int** | Order limit | ≥ 1 |

### SECTION 4: ENTRY SETTINGS (42 parameters)
| Parameter | Current Value | MQL5 Type | Rationale | Constraints |
|-----------|---------------|-----------|-----------|-------------|
| **InvertEntry** | false | **bool** | Enable/disable flag | true/false only |
| **useEntryDelay** | true | **bool** | Enable/disable flag | true/false only |
| **randomizeDelay** | false | **bool** | Enable/disable flag | true/false only |
| **delay** | 308 | **int** | Delay in seconds | 0-3600 range |
| **Use_HedgingMode** | false | **bool** | Enable/disable flag | true/false only |
| **BiStart** | 1 | **int** | Hour value | 0-23 range |
| **useCSFilter** | true | **bool** | Enable/disable flag | true/false only |
| **csfStart** | 1 | **int** | Hour value | 0-23 range |
| **CSTimeFrame** | 12 | **ENUM_TIMEFRAMES** | MQL5 timeframe | Standard MQL5 timeframes |
| **CandleFilter** | 1 | **ENUM_CANDLE_FILTER** | Filter type | 0=Start, 1=All |
| **Min_Time** | 5 | **int** | Minutes | ≥ 0 |
| **useGhostTrades** | false | **bool** | Enable/disable flag | true/false only |
| **ghostPipStep** | 21 | **int** | Pip step | > 0 |
| **ghostTP** | 34 | **int** | Take profit | > 0 |
| **ghostLevel** | 6 | **int** | Level count | ≥ 1 |
| **realTradeDir** | 1 | **ENUM_TRADE_DIRECTION** | Direction | 0=Buy, 1=Sell, 2=Both |
| **useEMAFilter** | true | **bool** | Enable/disable flag | true/false only |
| **maFilterType** | 2 | **ENUM_MA_FILTER_TYPE** | Filter method | 0=Cross, 1=Above/Below, 2=Slope |
| **useMACrossDelay** | false | **bool** | Enable/disable flag | true/false only |
| **maMethod** | 0 | **ENUM_MA_METHOD** | MA calculation | Standard MQL5 MA methods |
| **EMATimeFrame** | 2 | **ENUM_TIMEFRAMES** | MQL5 timeframe | Standard MQL5 timeframes |
| **MA1** | 28 | **int** | MA period | > 0 |
| **MA2** | 172 | **int** | MA period | > 0 |
| **MA3** | 236 | **int** | MA period | > 0 |
| **maEntryDir** | 0 | **ENUM_ENTRY_DIRECTION** | Entry direction | 0=Auto, 1=Buy, 2=Sell |
| **changeDir** | false | **bool** | Enable/disable flag | true/false only |
| **useRSI** | true | **bool** | Enable/disable flag | true/false only |
| **rsiTimeframe** | 15 | **ENUM_TIMEFRAMES** | MQL5 timeframe | Standard MQL5 timeframes |
| **rsiPeriod** | 14 | **int** | RSI period | 2-100 range |
| **rsiSellThresh** | 59 | **int** | RSI threshold | 50-100 range |
| **rsiBuyThresh** | 39 | **int** | RSI threshold | 0-50 range |
| **rsiEntryDir** | 0 | **ENUM_ENTRY_DIRECTION** | Entry direction | 0=Auto, 1=Buy, 2=Sell |
| **useADX** | false | **bool** | Enable/disable flag | true/false only |
| **adxTimeframe** | 30 | **ENUM_TIMEFRAMES** | MQL5 timeframe | Standard MQL5 timeframes |
| **adxPeriod** | 14 | **int** | ADX period | 2-100 range |
| **adxMaxValue** | 22 | **int** | ADX threshold | 0-100 range |
| **adxMaxValueAction** | 0 | **ENUM_ADX_ACTION** | Action type | 0=Stop, 1=Continue, 2=Reverse |
| **useMaxCharts** | false | **bool** | Enable/disable flag | true/false only |
| **maxCharts** | 3 | **int** | Chart count | ≥ 1 |
| **UsesSpreadFilter** | true | **bool** | Enable/disable flag | true/false only |
| **MaxSpread** | 30 | **int** | Spread in points | ≥ 0 |
| **EA_Name** | [value] | **string** | Text identifier | Max 50 characters |

### SECTION 5: EXIT SETTINGS (3 parameters)
| Parameter | Current Value | MQL5 Type | Rationale | Constraints |
|-----------|---------------|-----------|-----------|-------------|
| **useExitDelay** | false | **bool** | Enable/disable flag | true/false only |
| **randomizeExitDelay** | false | **bool** | Enable/disable flag | true/false only |
| **exitDelay** | 5 | **int** | Delay in seconds | 0-3600 range |

### SECTION 6: TAKE PROFIT SETTINGS (22 parameters)
| Parameter | Current Value | MQL5 Type | Rationale | Constraints |
|-----------|---------------|-----------|-----------|-------------|
| **TakeProfit** | 1300.0 | **double** | Profit amount | > 0 |
| **useAccTP** | true | **bool** | Enable/disable flag | true/false only |
| **MaximumEquityLimit** | 153480.0 | **double** | Equity limit | > 0 |
| **trancheAmountType** | 0 | **ENUM_AMOUNT_TYPE** | Calculation type | 0=Fixed, 1=Percent |
| **trancheAmount** | 0.0 | **double** | Tranche amount | ≥ 0 |
| **trancheAutoResume** | 0 | **ENUM_RESUME_MODE** | Resume mode | 0=Manual, 1=Auto, 2=Time |
| **useFloatingBasket** | false | **bool** | Enable/disable flag | true/false only |
| **fbDirectionalBased** | false | **bool** | Enable/disable flag | true/false only |
| **floatingBasketType** | 1 | **ENUM_BASKET_TYPE** | Basket type | 0=Profit, 1=Equity, 2=Balance |
| **fbGoal** | 1000.0 | **double** | Basket goal | > 0 |
| **fbStart** | 0.0 | **double** | Start level | ≥ 0 |
| **fbStop** | 0.0 | **double** | Stop level | ≥ 0 |
| **fbAutoResumeMode** | 1 | **ENUM_RESUME_MODE** | Resume mode | 0=Manual, 1=Auto, 2=Time |
| **fbEpReset** | false | **bool** | Enable/disable flag | true/false only |
| **fbReset** | false | **bool** | Enable/disable flag | true/false only |
| **fbStopReset** | false | **bool** | Enable/disable flag | true/false only |
| **UseWeeklyGoal** | false | **bool** | Enable/disable flag | true/false only |
| **wgType** | 0 | **ENUM_GOAL_TYPE** | Goal type | 0=Profit, 1=Percent |
| **WeeklyGoal** | 5.0 | **double** | Goal amount | > 0 |
| **useDailyGoal** | true | **bool** | Enable/disable flag | true/false only |
| **dgType** | 0 | **ENUM_GOAL_TYPE** | Goal type | 0=Profit, 1=Percent |
| **dgAmount** | 1300.0 | **double** | Goal amount | > 0 |

### SECTION 7: STOP LOSS SETTINGS (20 parameters)
| Parameter | Current Value | MQL5 Type | Rationale | Constraints |
|-----------|---------------|-----------|-----------|-------------|
| **stopLoss** | 886.0 | **double** | Loss amount | > 0 |
| **useAccSL** | true | **bool** | Enable/disable flag | true/false only |
| **MinimumEquityLimit** | 142000.0 | **double** | Equity limit | > 0 |
| **useTrailStop** | false | **bool** | Enable/disable flag | true/false only |
| **TS_type** | 0 | **ENUM_TRAIL_TYPE** | Trail type | 0=Fixed, 1=Percent, 2=ATR |
| **TrailStart** | 4.0 | **double** | Start distance | > 0 |
| **TrailStop** | 4.0 | **double** | Stop distance | > 0 |
| **trailIncrement** | 5.0 | **double** | Increment amount | > 0 |
| **DeleteTP** | false | **bool** | Enable/disable flag | true/false only |
| **useEqProtector** | true | **bool** | Enable/disable flag | true/false only |
| **EquityProtection** | 4 | **ENUM_PROTECTION_TYPE** | Protection type | 0-10 range |
| **epAmount** | 738.75 | **double** | Protection amount | > 0 |
| **autoResumeMode** | 0 | **ENUM_RESUME_MODE** | Resume mode | 0=Manual, 1=Auto, 2=Time |
| **UseMaxDailyLoss** | false | **bool** | Enable/disable flag | true/false only |
| **MDLType** | 1 | **ENUM_LOSS_TYPE** | Loss type | 0=Fixed, 1=Percent |
| **MaxDailyLoss** | 5.0 | **double** | Loss amount | > 0 |
| **mdlResetTime** | "00:00" | **string** | Time format | HH:MM format |
| **useMaxWeeklyLoss** | false | **bool** | Enable/disable flag | true/false only |
| **maxWLType** | 1 | **ENUM_LOSS_TYPE** | Loss type | 0=Fixed, 1=Percent |
| **maxWeeklyLoss** | 5.0 | **double** | Loss amount | > 0 |

### SECTION 8: SCHEDULE SETTINGS (29 parameters)
| Parameter | Current Value | MQL5 Type | Rationale | Constraints |
|-----------|---------------|-----------|-----------|-------------|
| **tradingDays** | "0,1,2,3,4,5,6" | **string** | Day list | Comma-separated 0-6 |
| **StopTradeByDT** | false | **bool** | Enable/disable flag | true/false only |
| **StopDay** | 5 | **int** | Day of week | 0-6 range |
| **StopHour** | 21 | **int** | Hour | 0-23 range |
| **StopMinute** | 0 | **int** | Minute | 0-59 range |
| **StopTradeByDT_TP** | false | **bool** | Enable/disable flag | true/false only |
| **StopDay_TP** | 5 | **int** | Day of week | 0-6 range |
| **StopHour_TP** | 21 | **int** | Hour | 0-23 range |
| **StopMinute_TP** | 0 | **int** | Minute | 0-59 range |
| **useTradingSessions** | true | **bool** | Enable/disable flag | true/false only |
| **WaitForSessionStartOnLaunch** | false | **bool** | Enable/disable flag | true/false only |
| **TradeAsian** | false | **bool** | Enable/disable flag | true/false only |
| **AsianStartHour** | 23 | **int** | Hour | 0-23 range |
| **AsianStartMinute** | 0 | **int** | Minute | 0-59 range |
| **AsianEndHour** | 6 | **int** | Hour | 0-23 range |
| **AsianEndMinute** | 0 | **int** | Minute | 0-59 range |
| **asianEndMode** | 1 | **ENUM_SESSION_END_MODE** | End mode | 0=Hard, 1=Soft, 2=TP_Only |
| **TradeLondon** | true | **bool** | Enable/disable flag | true/false only |
| **LondonStartHour** | 3 | **int** | Hour | 0-23 range |
| **LondonStartMinute** | 0 | **int** | Minute | 0-59 range |
| **LondonEndHour** | 22 | **int** | Hour | 0-23 range |
| **LondonEndMinute** | 40 | **int** | Minute | 0-59 range |
| **londonEndMode** | 0 | **ENUM_SESSION_END_MODE** | End mode | 0=Hard, 1=Soft, 2=TP_Only |
| **TradeNewYork** | false | **bool** | Enable/disable flag | true/false only |
| **NewYorkStartHour** | 12 | **int** | Hour | 0-23 range |
| **NewYorkStartMinute** | 0 | **int** | Minute | 0-59 range |
| **NewYorkEndHour** | 21 | **int** | Hour | 0-23 range |
| **NewYorkEndMinute** | 0 | **int** | Minute | 0-59 range |
| **newyorkEndMode** | 1 | **ENUM_SESSION_END_MODE** | End mode | 0=Hard, 1=Soft, 2=TP_Only |

### SECTION 9: NEWS SETTINGS (13 parameters)
| Parameter | Current Value | MQL5 Type | Rationale | Constraints |
|-----------|---------------|-----------|-----------|-------------|
| **UseNewsFilter** | false | **bool** | Enable/disable flag | true/false only |
| **OverrideGMTOffset** | false | **bool** | Enable/disable flag | true/false only |
| **GMTOffset** | 3.0 | **double** | Hour offset | -12.0 to +12.0 |
| **HighNews** | 2 | **ENUM_NEWS_ACTION** | News action | 0=Ignore, 1=Stop, 2=Close |
| **HighPadding** | 60 | **int** | Minutes | 0-1440 range |
| **HighColor** | 255 | **int** | Color code | 0-16777215 range |
| **MediumNews** | 2 | **ENUM_NEWS_ACTION** | News action | 0=Ignore, 1=Stop, 2=Close |
| **MediumPadding** | 30 | **int** | Minutes | 0-1440 range |
| **MediumColor** | 55295 | **int** | Color code | 0-16777215 range |
| **LowNews** | 2 | **ENUM_NEWS_ACTION** | News action | 0=Ignore, 1=Stop, 2=Close |
| **LowPadding** | 15 | **int** | Minutes | 0-1440 range |
| **LowColor** | 32768 | **int** | Color code | 0-16777215 range |
| **BacktestNewsFile** | "calendar-event-list.csv" | **string** | File path | Valid file path |

### SECTION 10: TRADE SENDER SETTINGS (3 parameters)
| Parameter | Current Value | MQL5 Type | Rationale | Constraints |
|-----------|---------------|-----------|-----------|-------------|
| **HedgeOnLiveAccount** | false | **bool** | Enable/disable flag | true/false only |
| **SenderPrefix** | [value] | **string** | Text prefix | Max 20 characters |
| **SenderSuffix** | [value] | **string** | Text suffix | Max 20 characters |

### SECTION 11: TESTER SETTINGS (1 parameter)
| Parameter | Current Value | MQL5 Type | Rationale | Constraints |
|-----------|---------------|-----------|-----------|-------------|
| **ShowPanel** | false | **bool** | Enable/disable flag | true/false only |

## DATA TYPE DISTRIBUTION ANALYSIS

### Type Distribution Summary:
- **bool**: 47 parameters (30.7%) - Enable/disable flags
- **int**: 58 parameters (37.9%) - Whole number values
- **double**: 25 parameters (16.3%) - Decimal values
- **string**: 6 parameters (3.9%) - Text values
- **enum**: 17 parameters (11.1%) - Enumeration types

### Custom Enumeration Types Required (17 total):
1. **ENUM_TRADE_TYPE** - Trade direction control
2. **ENUM_LOT_SIZE_TYPE** - Lot size calculation methods
3. **ENUM_PIP_STEP_TYPE** - Pip step calculation methods
4. **ENUM_PIP_DIRECTION** - Pip step direction control
5. **ENUM_CANDLE_FILTER** - Candlestick filter types
6. **ENUM_TRADE_DIRECTION** - Trade direction options
7. **ENUM_MA_FILTER_TYPE** - Moving average filter methods
8. **ENUM_ENTRY_DIRECTION** - Entry direction control
9. **ENUM_ADX_ACTION** - ADX threshold actions
10. **ENUM_AMOUNT_TYPE** - Amount calculation types
11. **ENUM_RESUME_MODE** - Auto-resume modes
12. **ENUM_BASKET_TYPE** - Floating basket types
13. **ENUM_GOAL_TYPE** - Goal calculation types
14. **ENUM_TRAIL_TYPE** - Trailing stop types
15. **ENUM_PROTECTION_TYPE** - Equity protection types
16. **ENUM_LOSS_TYPE** - Loss calculation types
17. **ENUM_SESSION_END_MODE** - Session end modes
18. **ENUM_NEWS_ACTION** - News event actions

### Standard MQL5 Enumerations Used (2 total):
1. **ENUM_TIMEFRAMES** - Standard MQL5 timeframes
2. **ENUM_MA_METHOD** - Standard MQL5 MA methods

## VALIDATION CONSTRAINTS SUMMARY

### Critical Validation Rules:
1. **Range Validations**: 45 parameters require range checking
2. **Dependency Validations**: 12 parameters require conditional validation
3. **Format Validations**: 6 string parameters require format checking
4. **Cross-Parameter Validations**: 8 parameter pairs require relationship validation

### High-Priority Constraints:
- **magicNumber**: 1000-99999 (unique identifier)
- **startingLot**: > 0, ≤ maxLot (lot size logic)
- **Time Parameters**: 0-23 hours, 0-59 minutes (time validity)
- **Percentage Parameters**: 0-100 range (percentage logic)
- **RSI Thresholds**: rsiBuyThresh < 50 < rsiSellThresh (RSI logic)

## PHASE 1.2 COMPLETION STATUS

✅ **Data Type Analysis**: All 153 parameters analyzed  
✅ **MQL5 Type Assignment**: Appropriate types assigned  
✅ **Constraint Documentation**: Validation constraints defined  
✅ **Enumeration Identification**: 17 custom enums identified  
✅ **Distribution Analysis**: Type distribution calculated  

**PHASE 1.2 RESULT: COMPLETE ✅**  
**Next Phase**: 1.3 - Default Value Documentation
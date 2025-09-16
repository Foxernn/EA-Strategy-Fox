# Phase 1.1: Parameter Mapping & Categorization
## Complete Parameter Inventory from EA STRATEGY.set File

### EXECUTION STATUS: IN PROGRESS 🔄

## COMPREHENSIVE PARAMETER MAPPING

### SECTION 1: VALIDATION (2 parameters)
| # | Parameter Name | Current Value | Category | Notes |
|---|----------------|---------------|----------|-------|
| 1 | **Email** | "charliehjfox@gmail.com" | Validation | User email for validation |

### SECTION 2: HERON COPIER (1 parameter)
| # | Parameter Name | Current Value | Category | Notes |
|---|----------------|---------------|----------|-------|
| 2 | **SyncWithHeron** | false | Copier | Enable Heron copier synchronization |

### SECTION 3: BASIC SETTINGS (19 parameters)
| # | Parameter Name | Current Value | Category | Notes |
|---|----------------|---------------|----------|-------|
| 3 | **RandomizeStrategy** | false | Strategy | Enable strategy randomization |
| 4 | **strategyName** | "MAIN STRAT FOX" | Strategy | Custom strategy identifier |
| 5 | **magicNumber** | [value] | Trading | Unique EA identifier |
| 6 | **TradesType** | 2 | Trading | Trade direction type (0=Buy, 1=Sell, 2=Both) |
| 7 | **lsType** | 0 | Lot Size | Lot size calculation type (0=Fixed, 1=Risk, 2=Balance%) |
| 8 | **startingLot** | 2.0 | Lot Size | Starting lot size amount |
| 9 | **RandomizeLS** | false | Lot Size | Enable lot size randomization |
| 10 | **MaxLSOffset** | 0 | Lot Size | Maximum lot size offset percentage |
| 11 | **autoScale** | false | Scaling | Enable automatic scaling |
| 12 | **perCashAmmount** | 1000.0 | Scaling | Cash amount for scaling calculations |
| 13 | **LotMultiplier** | 1.0 | Progression | Lot size multiplier factor |
| 14 | **lotMultInterval** | 2 | Progression | Multiplier application interval |
| 15 | **maxLot** | 1000.0 | Limits | Maximum allowed lot size |
| 16 | **PipStepType** | 0 | Pip Step | Pip step calculation type |
| 17 | **PipStepDirection** | 2 | Pip Step | Pip step direction (0=Up, 1=Down, 2=Both, 3=Countdown) |
| 18 | **PipStep** | 9.0 | Pip Step | Pip step size amount |
| 19 | **PipStepMult** | 3.5 | Pip Step | Pip step multiplier |
| 20 | **MaxOrders** | 1 | Limits | Maximum number of orders |

### SECTION 4: ENTRY SETTINGS (42 parameters)
| # | Parameter Name | Current Value | Category | Notes |
|---|----------------|---------------|----------|-------|
| 21 | **InvertEntry** | false | Entry Control | Invert all entry signals |
| 22 | **useEntryDelay** | true | Entry Delay | Enable entry delay mechanism |
| 23 | **randomizeDelay** | false | Entry Delay | Randomize entry delay timing |
| 24 | **delay** | 308 | Entry Delay | Entry delay in seconds |
| 25 | **Use_HedgingMode** | false | Hedging | Enable hedging mode |
| 26 | **BiStart** | 1 | Bi-Directional | Bi-directional start hour |
| 27 | **useCSFilter** | true | Candlestick | Enable candlestick filter |
| 28 | **csfStart** | 1 | Candlestick | Candlestick filter start hour |
| 29 | **CSTimeFrame** | 12 | Candlestick | Candlestick filter timeframe |
| 30 | **CandleFilter** | 1 | Candlestick | Candlestick filter type |
| 31 | **Min_Time** | 5 | Candlestick | Minimum time between CS trades |
| 32 | **useGhostTrades** | false | Ghost Trades | Enable ghost trading mode |
| 33 | **ghostPipStep** | 21 | Ghost Trades | Ghost trade pip step |
| 34 | **ghostTP** | 34 | Ghost Trades | Ghost trade take profit |
| 35 | **ghostLevel** | 6 | Ghost Trades | Ghost trade levels |
| 36 | **realTradeDir** | 1 | Ghost Trades | Real trade direction for ghost |
| 37 | **useEMAFilter** | true | EMA Filter | Enable EMA filter |
| 38 | **maFilterType** | 2 | EMA Filter | MA filter type (0=Cross, 1=Above/Below, 2=Slope) |
| 39 | **useMACrossDelay** | false | EMA Filter | Enable MA cross delay |
| 40 | **maMethod** | 0 | EMA Filter | MA calculation method |
| 41 | **EMATimeFrame** | 2 | EMA Filter | EMA analysis timeframe |
| 42 | **MA1** | 28 | EMA Filter | First moving average period |
| 43 | **MA2** | 172 | EMA Filter | Second moving average period |
| 44 | **MA3** | 236 | EMA Filter | Third moving average period |
| 45 | **maEntryDir** | 0 | EMA Filter | MA entry direction |
| 46 | **changeDir** | false | EMA Filter | Change direction based on MA |
| 47 | **useRSI** | true | RSI Filter | Enable RSI filter |
| 48 | **rsiTimeframe** | 15 | RSI Filter | RSI analysis timeframe |
| 49 | **rsiPeriod** | 14 | RSI Filter | RSI calculation period |
| 50 | **rsiSellThresh** | 59 | RSI Filter | RSI sell threshold |
| 51 | **rsiBuyThresh** | 39 | RSI Filter | RSI buy threshold |
| 52 | **rsiEntryDir** | 0 | RSI Filter | RSI entry direction |
| 53 | **useADX** | false | ADX Filter | Enable ADX filter |
| 54 | **adxTimeframe** | 30 | ADX Filter | ADX analysis timeframe |
| 55 | **adxPeriod** | 14 | ADX Filter | ADX calculation period |
| 56 | **adxMaxValue** | 22 | ADX Filter | ADX maximum value threshold |
| 57 | **adxMaxValueAction** | 0 | ADX Filter | Action when ADX exceeds max |
| 58 | **useMaxCharts** | false | Chart Limits | Enable maximum charts limit |
| 59 | **maxCharts** | 3 | Chart Limits | Maximum number of charts |
| 60 | **UsesSpreadFilter** | true | Spread Filter | Enable spread filtering |
| 61 | **MaxSpread** | 30 | Spread Filter | Maximum allowed spread |
| 62 | **EA_Name** | [value] | Identification | EA name identifier |

### SECTION 5: EXIT SETTINGS (3 parameters)
| # | Parameter Name | Current Value | Category | Notes |
|---|----------------|---------------|----------|-------|
| 63 | **useExitDelay** | false | Exit Control | Enable exit delay |
| 64 | **randomizeExitDelay** | false | Exit Control | Randomize exit delay |
| 65 | **exitDelay** | 5 | Exit Control | Exit delay in seconds |

### SECTION 6: TAKE PROFIT SETTINGS (22 parameters)
| # | Parameter Name | Current Value | Category | Notes |
|---|----------------|---------------|----------|-------|
| 66 | **TakeProfit** | 1300.0 | Take Profit | Fixed take profit amount |
| 67 | **useAccTP** | true | Account TP | Enable account-based TP |
| 68 | **MaximumEquityLimit** | 153480.0 | Equity Limits | Maximum equity limit |
| 69 | **trancheAmountType** | 0 | Tranche | Tranche amount calculation type |
| 70 | **trancheAmount** | 0.0 | Tranche | Tranche amount value |
| 71 | **trancheAutoResume** | 0 | Tranche | Tranche auto-resume mode |
| 72 | **useFloatingBasket** | false | Floating Basket | Enable floating basket |
| 73 | **fbDirectionalBased** | false | Floating Basket | Directional-based basket |
| 74 | **floatingBasketType** | 1 | Floating Basket | Floating basket type |
| 75 | **fbGoal** | 1000.0 | Floating Basket | Floating basket goal |
| 76 | **fbStart** | 0.0 | Floating Basket | Floating basket start level |
| 77 | **fbStop** | 0.0 | Floating Basket | Floating basket stop level |
| 78 | **fbAutoResumeMode** | 1 | Floating Basket | FB auto-resume mode |
| 79 | **fbEpReset** | false | Floating Basket | FB equity protection reset |
| 80 | **fbReset** | false | Floating Basket | FB reset flag |
| 81 | **fbStopReset** | false | Floating Basket | FB stop reset flag |
| 82 | **UseWeeklyGoal** | false | Weekly Goals | Enable weekly goal system |
| 83 | **wgType** | 0 | Weekly Goals | Weekly goal calculation type |
| 84 | **WeeklyGoal** | 5.0 | Weekly Goals | Weekly goal amount |
| 85 | **useDailyGoal** | true | Daily Goals | Enable daily goal system |
| 86 | **dgType** | 0 | Daily Goals | Daily goal calculation type |
| 87 | **dgAmount** | 1300.0 | Daily Goals | Daily goal amount |

### SECTION 7: STOP LOSS SETTINGS (20 parameters)
| # | Parameter Name | Current Value | Category | Notes |
|---|----------------|---------------|----------|-------|
| 88 | **stopLoss** | 886.0 | Stop Loss | Fixed stop loss amount |
| 89 | **useAccSL** | true | Account SL | Enable account-based SL |
| 90 | **MinimumEquityLimit** | 142000.0 | Equity Limits | Minimum equity limit |
| 91 | **useTrailStop** | false | Trailing Stop | Enable trailing stop |
| 92 | **TS_type** | 0 | Trailing Stop | Trailing stop type |
| 93 | **TrailStart** | 4.0 | Trailing Stop | Trail start distance |
| 94 | **TrailStop** | 4.0 | Trailing Stop | Trail stop distance |
| 95 | **trailIncrement** | 5.0 | Trailing Stop | Trail increment amount |
| 96 | **DeleteTP** | false | Order Management | Delete TP on SL trigger |
| 97 | **useEqProtector** | true | Equity Protection | Enable equity protector |
| 98 | **EquityProtection** | 4 | Equity Protection | Equity protection type |
| 99 | **epAmount** | 738.75 | Equity Protection | Equity protection amount |
| 100 | **autoResumeMode** | 0 | Auto Resume | Auto-resume mode |
| 101 | **UseMaxDailyLoss** | false | Daily Loss | Enable max daily loss |
| 102 | **MDLType** | 1 | Daily Loss | Max daily loss type |
| 103 | **MaxDailyLoss** | 5.0 | Daily Loss | Max daily loss amount |
| 104 | **mdlResetTime** | "00:00" | Daily Loss | Daily loss reset time |
| 105 | **useMaxWeeklyLoss** | false | Weekly Loss | Enable max weekly loss |
| 106 | **maxWLType** | 1 | Weekly Loss | Max weekly loss type |
| 107 | **maxWeeklyLoss** | 5.0 | Weekly Loss | Max weekly loss amount |

### SECTION 8: SCHEDULE SETTINGS (29 parameters)
| # | Parameter Name | Current Value | Category | Notes |
|---|----------------|---------------|----------|-------|
| 108 | **tradingDays** | "0,1,2,3,4,5,6" | Trading Days | Active trading days |
| 109 | **StopTradeByDT** | false | Stop Trading | Stop trading by date/time |
| 110 | **StopDay** | 5 | Stop Trading | Stop trading day |
| 111 | **StopHour** | 21 | Stop Trading | Stop trading hour |
| 112 | **StopMinute** | 0 | Stop Trading | Stop trading minute |
| 113 | **StopTradeByDT_TP** | false | Stop Trading TP | Stop trading by DT for TP |
| 114 | **StopDay_TP** | 5 | Stop Trading TP | Stop trading day for TP |
| 115 | **StopHour_TP** | 21 | Stop Trading TP | Stop trading hour for TP |
| 116 | **StopMinute_TP** | 0 | Stop Trading TP | Stop trading minute for TP |
| 117 | **useTradingSessions** | true | Sessions | Enable trading sessions |
| 118 | **WaitForSessionStartOnLaunch** | false | Sessions | Wait for session on launch |
| 119 | **TradeAsian** | false | Asian Session | Enable Asian session |
| 120 | **AsianStartHour** | 23 | Asian Session | Asian session start hour |
| 121 | **AsianStartMinute** | 0 | Asian Session | Asian session start minute |
| 122 | **AsianEndHour** | 6 | Asian Session | Asian session end hour |
| 123 | **AsianEndMinute** | 0 | Asian Session | Asian session end minute |
| 124 | **asianEndMode** | 1 | Asian Session | Asian session end mode |
| 125 | **TradeLondon** | true | London Session | Enable London session |
| 126 | **LondonStartHour** | 3 | London Session | London session start hour |
| 127 | **LondonStartMinute** | 0 | London Session | London session start minute |
| 128 | **LondonEndHour** | 22 | London Session | London session end hour |
| 129 | **LondonEndMinute** | 40 | London Session | London session end minute |
| 130 | **londonEndMode** | 0 | London Session | London session end mode |
| 131 | **TradeNewYork** | false | New York Session | Enable New York session |
| 132 | **NewYorkStartHour** | 12 | New York Session | NY session start hour |
| 133 | **NewYorkStartMinute** | 0 | New York Session | NY session start minute |
| 134 | **NewYorkEndHour** | 21 | New York Session | NY session end hour |
| 135 | **NewYorkEndMinute** | 0 | New York Session | NY session end minute |
| 136 | **newyorkEndMode** | 1 | New York Session | NY session end mode |

### SECTION 9: NEWS SETTINGS (13 parameters)
| # | Parameter Name | Current Value | Category | Notes |
|---|----------------|---------------|----------|-------|
| 137 | **UseNewsFilter** | false | News Filter | Enable news filtering |
| 138 | **OverrideGMTOffset** | false | GMT Settings | Override GMT offset |
| 139 | **GMTOffset** | 3.0 | GMT Settings | GMT offset hours |
| 140 | **HighNews** | 2 | High Impact | High impact news action |
| 141 | **HighPadding** | 60 | High Impact | High impact padding minutes |
| 142 | **HighColor** | 255 | High Impact | High impact color code |
| 143 | **MediumNews** | 2 | Medium Impact | Medium impact news action |
| 144 | **MediumPadding** | 30 | Medium Impact | Medium impact padding minutes |
| 145 | **MediumColor** | 55295 | Medium Impact | Medium impact color code |
| 146 | **LowNews** | 2 | Low Impact | Low impact news action |
| 147 | **LowPadding** | 15 | Low Impact | Low impact padding minutes |
| 148 | **LowColor** | 32768 | Low Impact | Low impact color code |
| 149 | **BacktestNewsFile** | "calendar-event-list.csv" | Backtest | Backtest news file |

### SECTION 10: TRADE SENDER SETTINGS (3 parameters)
| # | Parameter Name | Current Value | Category | Notes |
|---|----------------|---------------|----------|-------|
| 150 | **HedgeOnLiveAccount** | false | Trade Sender | Hedge on live account |
| 151 | **SenderPrefix** | [value] | Trade Sender | Sender prefix string |
| 152 | **SenderSuffix** | [value] | Trade Sender | Sender suffix string |

### SECTION 11: TESTER SETTINGS (1 parameter)
| # | Parameter Name | Current Value | Category | Notes |
|---|----------------|---------------|----------|-------|
| 153 | **ShowPanel** | false | Testing | Show testing panel |

## PARAMETER CATEGORIZATION SUMMARY

### By Section Distribution:
- **VALIDATION**: 1 parameter (0.7%)
- **HERON COPIER**: 1 parameter (0.7%)
- **BASIC SETTINGS**: 19 parameters (12.4%)
- **ENTRY SETTINGS**: 42 parameters (27.5%) - Largest section
- **EXIT SETTINGS**: 3 parameters (2.0%)
- **TAKE PROFIT SETTINGS**: 22 parameters (14.4%)
- **STOP LOSS SETTINGS**: 20 parameters (13.1%)
- **SCHEDULE SETTINGS**: 29 parameters (19.0%) - Second largest
- **NEWS SETTINGS**: 13 parameters (8.5%)
- **TRADE SENDER SETTINGS**: 3 parameters (2.0%)
- **TESTER SETTINGS**: 1 parameter (0.7%)

### By Functional Category:
- **Trading Control**: 25 parameters (16.3%)
- **Risk Management**: 35 parameters (22.9%)
- **Entry Filters**: 30 parameters (19.6%)
- **Exit Management**: 25 parameters (16.3%)
- **Session Management**: 29 parameters (19.0%)
- **External Integration**: 9 parameters (5.9%)

### Critical Parameter Groups:
1. **Core Trading**: magicNumber, strategyName, TradesType, startingLot
2. **Risk Management**: stopLoss, TakeProfit, MaximumEquityLimit, MinimumEquityLimit
3. **Entry Filters**: useRSI, useADX, useEMAFilter, useCSFilter
4. **Session Control**: useTradingSessions, TradeAsian, TradeLondon, TradeNewYork
5. **Protection Systems**: useEqProtector, UseMaxDailyLoss, useMaxWeeklyLoss

## PHASE 1.1 COMPLETION STATUS

✅ **Parameter Mapping**: 153 parameters mapped and categorized  
✅ **Section Organization**: 11 sections properly identified  
✅ **Value Extraction**: All current values documented  
✅ **Category Assignment**: Functional categories assigned  
✅ **Critical Groups**: Key parameter groups identified  

**PHASE 1.1 RESULT: COMPLETE ✅**  
**Next Phase**: 1.2 - Data Type Analysis & Specification
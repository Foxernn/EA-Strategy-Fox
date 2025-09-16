# EA Strategy Fox - Parameter Guide

## Table of Contents
1. [Parameter Overview](#parameter-overview)
2. [Basic Trading Parameters](#basic-trading-parameters)
3. [Entry Filter Parameters](#entry-filter-parameters)
4. [Exit Management Parameters](#exit-management-parameters)
5. [Risk Management Parameters](#risk-management-parameters)
6. [Position Sizing Parameters](#position-sizing-parameters)
7. [Advanced Feature Parameters](#advanced-feature-parameters)
8. [Optimization Guidelines](#optimization-guidelines)

## Parameter Overview

EA Strategy Fox provides comprehensive parameter control across all trading aspects. This guide details each parameter category with recommended values, ranges, and optimization strategies.

### Parameter Categories
- **Basic Trading**: Core trading logic and direction control
- **Entry Filters**: Signal filtering and entry validation
- **Exit Management**: Take profit and stop loss management
- **Risk Management**: Risk control and protection systems
- **Position Sizing**: Lot calculation and scaling methods
- **Advanced Features**: Session management and market conditions

### Parameter Validation
All parameters undergo validation to ensure:
- Values are within acceptable ranges
- Dependencies between parameters are maintained
- Risk limits are not exceeded
- System stability is preserved

## Basic Trading Parameters

### Core Trading Settings

#### Magic Number
```
Parameter: MagicNumber
Type: Integer
Range: 1 - 999999
Default: 12345
Description: Unique identifier for EA trades
```
**Usage**: Distinguishes EA trades from manual trades and other EAs.
**Optimization**: Use unique values for each EA instance.
**Best Practice**: Use meaningful numbers (e.g., date-based: 20241201).

#### Allow Buy/Sell
```
Parameter: AllowBuy, AllowSell
Type: Boolean
Default: true, true
Description: Enable/disable trading directions
```
**Usage**: Control which trade directions are permitted.
**Optimization**: Test individual directions for market bias.
**Best Practice**: Enable both for balanced trading.

#### Lot Size
```
Parameter: LotSize
Type: Double
Range: 0.01 - 100.0
Default: 0.01
Description: Base position size
```
**Usage**: Determines initial position size for trades.
**Optimization**: Start small, increase gradually with proven performance.
**Best Practice**: Never risk more than 2% of account per trade.

#### Maximum Spread
```
Parameter: MaxSpread
Type: Double
Range: 0.1 - 50.0
Default: 3.0
Description: Maximum allowed spread in pips
```
**Usage**: Prevents trading during wide spread conditions.
**Optimization**: Adjust based on broker's typical spreads.
**Best Practice**: Set 2-3x normal spread for major pairs.

### Position Management

#### Maximum Orders
```
Parameter: MaxOrders
Type: Integer
Range: 1 - 100
Default: 10
Description: Maximum number of open positions
```
**Usage**: Limits total open positions to control exposure.
**Optimization**: Balance between opportunity and risk.
**Best Practice**: Start with 5-10, adjust based on account size.

#### Maximum Levels
```
Parameter: MaxLevels
Type: Integer
Range: 1 - 20
Default: 6
Description: Maximum grid levels allowed
```
**Usage**: Controls grid trading depth.
**Optimization**: Higher levels increase risk but may improve recovery.
**Best Practice**: Use 3-6 levels for conservative approach.

## Entry Filter Parameters

### EMA Filter Settings

#### Use EMA Filter
```
Parameter: UseEMAFilter
Type: Boolean
Default: true
Description: Enable/disable EMA filtering
```
**Usage**: Activates triple EMA trend filtering.
**Optimization**: Test with/without for different market conditions.

#### EMA Periods
```
Parameter: EMAPeriod1, EMAPeriod2, EMAPeriod3
Type: Integer
Range: 5 - 500
Default: 28, 172, 236
Description: EMA calculation periods
```
**Usage**: Defines EMA responsiveness and trend identification.
**Optimization**: Shorter periods = more signals, longer = fewer but stronger.
**Best Practice**: Maintain period ratios (1:6:8 approximately).

### RSI Filter Settings

#### Use RSI Filter
```
Parameter: UseRSIFilter
Type: Boolean
Default: true
Description: Enable/disable RSI filtering
```

#### RSI Period
```
Parameter: RSIPeriod
Type: Integer
Range: 5 - 50
Default: 14
Description: RSI calculation period
```
**Usage**: Controls RSI sensitivity to price changes.
**Optimization**: 14 is standard, 21 for smoother signals.

#### RSI Levels
```
Parameter: RSIBuyLevel, RSISellLevel
Type: Double
Range: 10.0 - 90.0
Default: 30.0, 70.0
Description: RSI thresholds for buy/sell signals
```
**Usage**: Defines overbought/oversold levels.
**Optimization**: Tighter levels (40/60) for ranging markets.
**Best Practice**: Wider levels (20/80) for trending markets.

### ADX Filter Settings

#### Use ADX Filter
```
Parameter: UseADXFilter
Type: Boolean
Default: true
Description: Enable/disable ADX filtering
```

#### ADX Period
```
Parameter: ADXPeriod
Type: Integer
Range: 5 - 50
Default: 14
Description: ADX calculation period
```

#### Minimum ADX Level
```
Parameter: MinADXLevel
Type: Double
Range: 10.0 - 50.0
Default: 25.0
Description: Minimum ADX for trend confirmation
```
**Usage**: Filters out weak trend conditions.
**Optimization**: Higher values = stronger trend requirement.
**Best Practice**: 20-30 for most markets.

## Exit Management Parameters

### Take Profit Settings

#### Take Profit Type
```
Parameter: TakeProfitType
Type: Enumeration
Values: FIXED_PIPS, ACCOUNT_PERCENT
Default: FIXED_PIPS
Description: Take profit calculation method
```

#### Take Profit Pips
```
Parameter: TakeProfitPips
Type: Double
Range: 10.0 - 5000.0
Default: 1300.0
Description: Fixed take profit in pips
```
**Usage**: Sets profit target distance from entry.
**Optimization**: Balance between hit rate and profit size.
**Best Practice**: Use 2-3x stop loss distance.

#### Take Profit Percent
```
Parameter: TakeProfitPercent
Type: Double
Range: 0.1 - 10.0
Default: 2.0
Description: Take profit as account percentage
```
**Usage**: Dynamic profit target based on account size.
**Optimization**: Adjust based on risk tolerance.

### Stop Loss Settings

#### Stop Loss Type
```
Parameter: StopLossType
Type: Enumeration
Values: FIXED_PIPS, ACCOUNT_PERCENT
Default: FIXED_PIPS
Description: Stop loss calculation method
```

#### Stop Loss Pips
```
Parameter: StopLossPips
Type: Double
Range: 5.0 - 2000.0
Default: 886.0
Description: Fixed stop loss in pips
```
**Usage**: Sets maximum loss distance from entry.
**Optimization**: Balance between protection and premature exits.
**Best Practice**: Use 1-2x average true range.

### Trailing Stop Settings

#### Use Trailing Stop
```
Parameter: UseTrailingStop
Type: Boolean
Default: false
Description: Enable/disable trailing stop
```

#### Trail Start
```
Parameter: TrailStart
Type: Double
Range: 10.0 - 1000.0
Default: 100.0
Description: Profit level to start trailing
```

#### Trail Stop
```
Parameter: TrailStop
Type: Double
Range: 5.0 - 500.0
Default: 50.0
Description: Trailing distance in pips
```

## Risk Management Parameters

### Equity Protection

#### Max Drawdown Percent
```
Parameter: MaxDrawdownPercent
Type: Double
Range: 5.0 - 50.0
Default: 25.0
Description: Maximum allowed drawdown percentage
```
**Usage**: Triggers emergency stop when exceeded.
**Optimization**: Conservative: 10-15%, Aggressive: 25-30%.
**Best Practice**: Never exceed 30% for retail accounts.

#### Daily Loss Limit
```
Parameter: DailyLossLimit
Type: Double
Range: 1.0 - 20.0
Default: 5.0
Description: Maximum daily loss percentage
```
**Usage**: Stops trading when daily loss limit reached.
**Optimization**: Adjust based on trading frequency.
**Best Practice**: 2-5% for most strategies.

#### Equity Protection Level
```
Parameter: EquityProtectionLevel
Type: Double
Range: 1.0 - 10.0
Default: 4.0
Description: Equity protection threshold percentage
```
**Usage**: Reduces position sizes when equity drops.
**Optimization**: Lower values = more conservative protection.

### Goal Management

#### Daily Profit Goal
```
Parameter: DailyProfitGoal
Type: Double
Range: 0.0 - 1000.0
Default: 100.0
Description: Daily profit target in account currency
```
**Usage**: Optional daily profit target.
**Optimization**: Set realistic goals based on account size.

#### Stop on Goal Reached
```
Parameter: StopOnGoalReached
Type: Boolean
Default: false
Description: Stop trading when goal is reached
```
**Usage**: Prevents overtrading after reaching targets.

## Position Sizing Parameters

### Sizing Method
```
Parameter: SizingMethod
Type: Enumeration
Values: FIXED, RISK_BASED, BALANCE_PERCENT, KELLY_CRITERION
Default: RISK_BASED
Description: Position sizing calculation method
```

### Risk-Based Sizing

#### Risk Percentage
```
Parameter: RiskPercentage
Type: Double
Range: 0.1 - 10.0
Default: 2.0
Description: Risk percentage per trade
```
**Usage**: Percentage of account to risk per trade.
**Optimization**: Conservative: 1-2%, Aggressive: 3-5%.
**Best Practice**: Never exceed 5% per trade.

### Scaling Parameters

#### Lot Multiplier
```
Parameter: LotMultiplier
Type: Double
Range: 1.0 - 5.0
Default: 1.5
Description: Multiplier for subsequent positions
```
**Usage**: Increases position size for grid levels.
**Optimization**: Higher values = faster recovery but higher risk.
**Best Practice**: Use 1.2-2.0 for conservative scaling.

#### Pip Step
```
Parameter: PipStep
Type: Double
Range: 10.0 - 1000.0
Default: 200.0
Description: Distance between grid levels in pips
```
**Usage**: Spacing between additional positions.
**Optimization**: Wider steps = fewer positions, tighter = more.
**Best Practice**: Use 100-300 pips for major pairs.

## Advanced Feature Parameters

### Session Management

#### Allow London Session
```
Parameter: AllowLondonSession
Type: Boolean
Default: true
Description: Enable trading during London session
```

#### Allow Asian Session
```
Parameter: AllowAsianSession
Type: Boolean
Default: true
Description: Enable trading during Asian session
```

#### Allow New York Session
```
Parameter: AllowNewYorkSession
Type: Boolean
Default: true
Description: Enable trading during New York session
```

### News Filter

#### Use News Filter
```
Parameter: UseNewsFilter
Type: Boolean
Default: true
Description: Enable news event filtering
```

#### News Block Minutes
```
Parameter: NewsBlockMinutes
Type: Integer
Range: 5 - 120
Default: 30
Description: Minutes to block trading around news
```

### Spread Filter

#### Max Spread Multiplier
```
Parameter: MaxSpreadMultiplier
Type: Double
Range: 1.0 - 10.0
Default: 2.0
Description: Multiplier for dynamic spread limits
```

## Optimization Guidelines

### Parameter Optimization Strategy

#### Phase 1: Core Parameters
1. **Lot Size**: Start with minimum, increase gradually
2. **Stop Loss**: Optimize based on volatility
3. **Take Profit**: Test various risk/reward ratios
4. **Max Orders**: Balance opportunity vs. risk

#### Phase 2: Filter Optimization
1. **EMA Periods**: Test different period combinations
2. **RSI Levels**: Adjust for market conditions
3. **ADX Threshold**: Optimize trend strength requirement

#### Phase 3: Risk Management
1. **Drawdown Limits**: Set conservative initial limits
2. **Daily Limits**: Adjust based on trading frequency
3. **Position Sizing**: Optimize risk percentage

#### Phase 4: Advanced Features
1. **Session Filters**: Test different session combinations
2. **News Filters**: Optimize blocking periods
3. **Spread Filters**: Adjust for broker conditions

### Optimization Best Practices

#### 1. Sequential Optimization
- Optimize one parameter group at a time
- Maintain other parameters at tested values
- Document all changes and results

#### 2. Walk-Forward Analysis
- Use out-of-sample testing
- Validate on different market conditions
- Check parameter stability over time

#### 3. Risk-First Approach
- Always optimize risk parameters first
- Ensure survival before optimizing profits
- Test worst-case scenarios

#### 4. Market Condition Testing
- Test in trending markets
- Test in ranging markets
- Test during high volatility periods
- Test during low volatility periods

### Parameter Sets by Market Condition

#### Trending Markets
```
EMAPeriod1: 21
EMAPeriod2: 89
EMAPeriod3: 200
RSIBuyLevel: 40
RSISellLevel: 60
MinADXLevel: 30
```

#### Ranging Markets
```
EMAPeriod1: 14
EMAPeriod2: 50
EMAPeriod3: 100
RSIBuyLevel: 20
RSISellLevel: 80
MinADXLevel: 15
```

#### High Volatility
```
MaxSpread: 5.0
StopLossPips: 150
TakeProfitPips: 300
RiskPercentage: 1.0
```

#### Low Volatility
```
MaxSpread: 2.0
StopLossPips: 50
TakeProfitPips: 100
RiskPercentage: 2.0
```

---

**Important**: Always test parameter changes on a demo account before applying to live trading. Parameter optimization should be an ongoing process based on market conditions and performance analysis.

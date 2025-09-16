# EA STRATEGY FOX - Troubleshooting Guide

## Quick Diagnostic Checklist

Before diving into specific issues, run through this quick checklist:

- [ ] AutoTrading is enabled in MetaTrader 5
- [ ] EA shows smiley face icon on chart
- [ ] Account has sufficient free margin
- [ ] No error messages in Expert tab
- [ ] Parameters are within valid ranges
- [ ] Market is open and trading is allowed

## Common Issues and Solutions

### 1. EA Not Starting / Initialization Errors

#### Symptoms
- EA shows sad face icon
- Error messages during initialization
- "EA not properly initialized" in logs

#### Possible Causes and Solutions

**Compilation Errors**
```
Solution: 
1. Open MetaEditor
2. Compile EA_STRATEGY_FOX.mq5
3. Fix any compilation errors
4. Ensure all .mqh files are present
```

**Missing Dependencies**
```
Error: Cannot open include file 'EmailValidation.mqh'
Solution: Verify all module files are in the same directory
```

**Parameter Validation Failures**
```
Error: Parameter validation failed with X errors
Solution: Check Expert tab for specific parameter errors
Common fixes:
- Email format: Use valid email address
- Magic Number: Use unique number (1000-999999)
- Lot sizes: Check minimum/maximum values
```

**Insufficient Account Permissions**
```
Error: Trading not allowed
Solution:
1. Enable AutoTrading in MetaTrader
2. Check account trading permissions
3. Verify EA trading is allowed in settings
```

### 2. No Trades Being Opened

#### Symptoms
- EA running but no positions opened
- Entry signals detected but no execution
- "Trading blocked" messages in logs

#### Diagnostic Steps

**Check Trading Conditions**
```cpp
// Review these conditions in order:
1. Session restrictions (London/Asian/NY sessions)
2. Spread filter (current spread vs MaxSpreadPips)
3. News filter (high impact news blocking)
4. Technical filters (EMA/RSI/ADX conditions)
5. Position limits (MaxOrders/MaxLevels reached)
```

**Common Solutions**

**Session Restrictions**
```
Problem: Trading outside allowed sessions
Solution: 
- Check TradingScheduleEnabled setting
- Verify session times match your broker's timezone
- Enable appropriate sessions (London/Asian/NewYork)
```

**Spread Filter Blocking**
```
Problem: Spread exceeds MaxSpreadPips
Solution:
- Increase MaxSpreadPips (default: 30)
- Check broker spread conditions
- Consider different trading times
```

**Technical Filters Too Restrictive**
```
Problem: All filters must pass for entry
Solution:
- Disable some filters temporarily
- Adjust filter parameters (RSI levels, EMA periods)
- Check InvertEntryDirection setting
```

**Position Limits Reached**
```
Problem: MaxOrders or MaxLevels exceeded
Solution:
- Increase limits if appropriate
- Close existing positions
- Check position counting logic
```

### 3. High Drawdown / Poor Performance

#### Symptoms
- Equity declining rapidly
- High maximum drawdown percentage
- Poor profit factor
- Excessive losing trades

#### Immediate Actions

**Emergency Risk Control**
```
1. Reduce lot sizes immediately:
   - Lower FixedLotSize
   - Reduce RiskPercentage
   - Decrease LotMultiplier

2. Enable protective measures:
   - EquityProtectionEnabled = true
   - Lower EquityProtectionPercent
   - Set conservative DailyGoalAmount

3. Tighten stop losses:
   - Reduce StopLossPips
   - Enable AccountStopLossEnabled
   - Lower AccountStopLossAmount
```

#### Analysis and Optimization

**Performance Review**
```cpp
// Check these metrics in performance report:
- Profit Factor: Should be > 1.2
- Win Rate: Should be 30-70%
- Max Drawdown: Should be < 30%
- Sharpe Ratio: Should be > 0.5
```

**Parameter Adjustment**
```
High Drawdown Solutions:
1. Reduce position sizing
2. Tighten pip steps
3. Lower maximum levels
4. Enable trail stops
5. Adjust filter sensitivity

Poor Win Rate Solutions:
1. Optimize filter parameters
2. Adjust entry timing
3. Review market conditions
4. Consider different timeframes
```

### 4. Parameter Validation Errors

#### Common Validation Messages

**Range Errors**
```
Error: "FixedLotSize (0.001) must be between 0.01 and 100.0"
Solution: Adjust parameter to valid range

Error: "MagicNumber (0) must be between 1 and 999999"
Solution: Set unique magic number
```

**Dependency Errors**
```
Error: "FixedLotSize cannot be greater than MaxLotSize"
Solution: Ensure FixedLotSize ≤ MaxLotSize

Error: "RSIBuyLevel should be less than RSISellLevel"
Solution: Set RSIBuyLevel < RSISellLevel (e.g., 39 < 59)
```

**Time Format Errors**
```
Error: "LondonSessionStart must be in HH:MM format"
Solution: Use format like "03:00" not "3:00"
```

### 5. Technical Indicator Issues

#### Symptoms
- "Failed to get EMA values" errors
- Indicator calculation failures
- Filter validation errors

#### Solutions

**Indicator Initialization**
```cpp
// Check indicator handles are valid
if(ema1Handle == INVALID_HANDLE)
{
   // Reinitialize indicator
   ema1Handle = iMA(Symbol(), PERIOD_CURRENT, EMA1Period, 0, MODE_EMA, PRICE_CLOSE);
}
```

**Data Availability**
```
Problem: Insufficient historical data
Solution:
- Wait for more bars to load
- Reduce indicator periods
- Check symbol data availability
```

**Timeframe Compatibility**
```
Problem: Indicator timeframe mismatch
Solution:
- Use PERIOD_CURRENT for chart timeframe
- Ensure sufficient bars for calculation
- Check CandlestickTimeframe setting
```

### 6. Trade Execution Issues

#### Symptoms
- "OrderSend failed" errors
- Trades not executing despite signals
- Partial fills or rejections

#### Common Causes and Solutions

**Insufficient Margin**
```
Error: "Not enough money"
Solution:
- Reduce lot sizes
- Close existing positions
- Check account leverage
- Verify free margin calculation
```

**Invalid Prices**
```
Error: "Invalid price"
Solution:
- Check spread conditions
- Verify price calculation logic
- Ensure prices are normalized
- Check symbol specifications
```

**Market Closed**
```
Error: "Market is closed"
Solution:
- Check trading session settings
- Verify broker trading hours
- Enable appropriate sessions
```

### 7. Performance and Resource Issues

#### Symptoms
- Slow EA performance
- High CPU usage
- Memory consumption warnings
- Timeout errors

#### Optimization Solutions

**Reduce Computational Load**
```
1. Disable detailed logging:
   TesterDetailedLog = false

2. Optimize indicator calculations:
   - Reduce update frequency
   - Cache calculated values
   - Use efficient algorithms

3. Limit data processing:
   - Reduce history analysis
   - Optimize loop structures
   - Use early exit conditions
```

**Memory Management**
```
1. Monitor array sizes
2. Clean up unused objects
3. Optimize data structures
4. Regular garbage collection
```

### 8. Integration Issues

#### Heron Copier Problems
```
Problem: Trade copying not working
Solutions:
- Check SyncWithHeron setting
- Verify connection status
- Review copier configuration
- Check symbol mapping
```

#### Trade Sender Issues
```
Problem: Signals not being sent
Solutions:
- Verify TradeSenderEnabled setting
- Check TradeSenderURL configuration
- Test network connectivity
- Review timeout settings
```

#### Email Validation Problems
```
Problem: Email validation failing
Solutions:
- Use valid email format
- Check email authorization
- Review validation logs
- Verify email service
```

## Diagnostic Tools

### Log Analysis
Monitor these log categories:
- **[PARAM_VALIDATOR]**: Parameter validation issues
- **[BASIC_SETTINGS]**: Core settings problems
- **[ENTRY_FILTERS]**: Entry logic issues
- **[EXIT_MANAGER]**: Exit and risk management
- **[ADVANCED_FEATURES]**: Session and feature problems
- **[TESTING_FRAMEWORK]**: Performance issues

### Performance Monitoring
```cpp
// Key metrics to monitor:
- Total trades executed
- Current drawdown percentage
- Profit factor trend
- Win rate consistency
- Execution timing
```

### Debug Mode
Enable detailed logging for troubleshooting:
```cpp
TesterDetailedLog = true
```

## Prevention Best Practices

### Regular Maintenance
1. **Daily**: Check equity and drawdown
2. **Weekly**: Review performance metrics
3. **Monthly**: Optimize parameters
4. **Quarterly**: Full system review

### Monitoring Setup
1. Set up equity protection alerts
2. Monitor drawdown thresholds
3. Track performance metrics
4. Review log files regularly

### Risk Management
1. Always test in demo first
2. Start with conservative settings
3. Gradually increase risk as appropriate
4. Maintain proper position sizing

## Getting Help

### Information to Provide
When seeking support, include:
1. EA version and build number
2. MetaTrader 5 version
3. Account type and broker
4. Complete error messages
5. Parameter settings used
6. Market conditions during issue

### Self-Help Resources
1. Check Expert tab for error messages
2. Review performance reports
3. Analyze parameter validation results
4. Monitor real-time metrics
5. Test in Strategy Tester

### Emergency Procedures
If experiencing severe drawdown:
1. Disable AutoTrading immediately
2. Close all positions manually
3. Review and adjust parameters
4. Test new settings in demo
5. Gradually resume live trading

---

Remember: Most issues can be resolved through careful parameter adjustment and proper risk management. Always prioritize account protection over profit maximization.

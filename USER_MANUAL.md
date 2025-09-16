# EA STRATEGY FOX - User Manual

## Table of Contents
1. [Quick Start Guide](#quick-start-guide)
2. [Parameter Reference](#parameter-reference)
3. [Trading Strategy](#trading-strategy)
4. [Risk Management](#risk-management)
5. [Troubleshooting](#troubleshooting)
6. [Best Practices](#best-practices)

## Quick Start Guide

### Step 1: Installation
1. Copy all EA files to `MetaTrader 5/MQL5/Experts/`
2. Open MetaEditor and compile `EA_STRATEGY_FOX.mq5`
3. Restart MetaTrader 5 to refresh Expert Advisors list

### Step 2: Basic Setup
1. Open a chart for your desired trading pair (EURUSD recommended for beginners)
2. Set timeframe to M15 or H1
3. Drag EA from Navigator to chart
4. Configure basic parameters:
   - Email: Your email address for validation
   - Magic Number: Unique number (e.g., 1001)
   - Fixed Lot Size: Start with 0.01 for demo accounts

### Step 3: Enable Auto Trading
1. Click "Auto Trading" button in MetaTrader toolbar
2. Verify EA is active (smiley face icon on chart)
3. Check Expert tab for initialization messages

## Parameter Reference

### Validation Section
- **Email**: Required for EA activation and notifications

### Heron Copier Section
- **Sync With Heron**: Enable trade copying functionality

### Basic Settings Section

#### Strategy Management
- **Strategy Name**: Identifier for your trading setup
- **Strategy Randomization**: Adds random suffix to strategy name
- **Magic Number**: Unique identifier (1000-999999)
  - Use different numbers for multiple EA instances
  - Avoid conflicts with other EAs

#### Trade Direction
- **Both**: Allows buy and sell trades (recommended)
- **Buy Only**: Only opens buy positions
- **Sell Only**: Only opens sell positions

#### Lot Sizing
- **Fixed**: Uses specified lot size for all trades
- **Risk Based**: Calculates lot size based on risk percentage
- **Balance Percent**: Uses percentage of account balance

**Key Parameters:**
- **Fixed Lot Size**: 0.01-100.0 (start with 0.01)
- **Risk Percentage**: 0.1-50.0% (recommended: 1-2%)
- **Lot Multiplier**: 1.1-10.0 (progressive scaling)
- **Max Lot Size**: Safety limit for position sizing

#### Position Management
- **Max Orders**: Maximum simultaneous positions (1-1000)
- **Pip Step Size**: Distance between positions in pips
- **Pip Step Direction**: Up, Down, Both, or Countdown
- **Max Levels**: Maximum grid levels (1-100)

### Entry Settings Section

#### Timing Controls
- **Entry Delay**: Seconds between entry signals (0-3600)
- **Entry Delay Randomization**: Adds random variation
- **Min Time Between Trades**: Minimum interval between trades

#### Technical Filters
- **EMA Filter**: Triple moving average trend filter
  - EMA1 Period: 28 (fast)
  - EMA2 Period: 172 (medium)
  - EMA3 Period: 236 (slow)

- **RSI Filter**: Momentum oscillator filter
  - RSI Period: 14
  - RSI Buy Level: 39 (oversold threshold)
  - RSI Sell Level: 59 (overbought threshold)

- **ADX Filter**: Trend strength filter
  - ADX Period: 14
  - ADX Min Level: 20 (minimum trend strength)

- **Candlestick Filter**: Pattern recognition
  - Timeframe: Chart timeframe for analysis

#### Advanced Entry Options
- **Invert Entry Direction**: Reverses all entry signals
- **Ghost Trade**: Virtual trading for testing
  - Ghost Pip Step: 21 pips
  - Ghost Take Profit: 34 pips
  - Ghost Max Levels: 6

### Exit Settings Section

#### Take Profit Management
- **Take Profit Enabled**: Fixed pip-based profit target
- **Take Profit Pips**: 1300.0 pips (default)
- **Account Take Profit**: Account balance-based target
- **Floating Basket**: Dynamic basket profit management
- **Daily/Weekly Goals**: Automatic goal-based suspension

#### Stop Loss Protection
- **Stop Loss Enabled**: Fixed pip-based loss limit
- **Stop Loss Pips**: 886.0 pips (default)
- **Account Stop Loss**: Account balance-based limit
- **Equity Protection**: Percentage-based protection (4%)
- **Trail Stop**: Progressive profit protection

### Schedule Settings Section
- **Trading Days**: Monday-Sunday selection
- **Session Times**: London session (03:00-22:40 GMT)
- **Asian/New York Sessions**: Additional session controls
- **Max Spread**: Maximum allowed spread (30 pips)

### News Settings Section
- **News Filter**: Economic calendar integration
- **Filter Minutes**: Time window around news (30 minutes)
- **Impact Levels**: High, Medium, Low impact selection

## Trading Strategy

### Grid Trading Approach
EA Strategy Fox implements an intelligent grid trading system:

1. **Initial Entry**: Based on technical filter confirmation
2. **Grid Expansion**: Additional positions at pip step intervals
3. **Progressive Scaling**: Lot multiplier increases position sizes
4. **Profit Taking**: Basket closure at profit targets
5. **Risk Management**: Multiple stop loss mechanisms

### Filter Combination
The EA uses multiple filters for entry validation:
- **Trend Filter**: EMA alignment confirms trend direction
- **Momentum Filter**: RSI identifies overbought/oversold conditions
- **Strength Filter**: ADX ensures sufficient trend strength
- **Pattern Filter**: Candlestick patterns provide confirmation

### Risk Management Layers
1. **Position Limits**: Maximum orders and levels
2. **Lot Size Controls**: Progressive scaling with limits
3. **Equity Protection**: Percentage-based account protection
4. **Time-Based Limits**: Daily and weekly goal management
5. **Market Condition Filters**: Spread and news filtering

## Risk Management

### Essential Risk Controls

#### Position Sizing
- Start with 0.01 lots for demo testing
- Use risk-based sizing for live accounts
- Never risk more than 2% per trade
- Set appropriate maximum lot size

#### Drawdown Management
- Monitor equity protection levels
- Set realistic daily/weekly goals
- Use trail stops for profit protection
- Enable automatic trade suspension

#### Market Condition Awareness
- Avoid trading during high-impact news
- Monitor spread conditions
- Respect trading session restrictions
- Use appropriate timeframes

### Recommended Settings by Account Size

#### Small Account ($1,000-$5,000)
```
Fixed Lot Size: 0.01
Risk Percentage: 1%
Max Orders: 5
Equity Protection: 5%
Daily Goal: $50
```

#### Medium Account ($5,000-$25,000)
```
Lot Type: Risk Based
Risk Percentage: 1.5%
Max Orders: 8
Equity Protection: 4%
Daily Goal: $200
```

#### Large Account ($25,000+)
```
Lot Type: Risk Based
Risk Percentage: 2%
Max Orders: 10
Equity Protection: 3%
Daily Goal: $500
```

## Troubleshooting

### Common Issues and Solutions

#### EA Not Trading
**Symptoms**: No trades opened despite signals
**Solutions**:
1. Check AutoTrading is enabled
2. Verify account has sufficient margin
3. Check spread filter settings
4. Review session time restrictions
5. Confirm filter settings aren't too restrictive

#### High Drawdown
**Symptoms**: Equity declining rapidly
**Solutions**:
1. Reduce lot sizes immediately
2. Enable equity protection
3. Lower lot multiplier
4. Reduce maximum orders
5. Tighten stop loss settings

#### Parameter Validation Errors
**Symptoms**: Error messages in Expert tab
**Solutions**:
1. Check parameter ranges in logs
2. Verify email format
3. Ensure magic number is unique
4. Review lot size settings
5. Check time format for sessions

#### Poor Performance
**Symptoms**: Low profit factor, high drawdown
**Solutions**:
1. Optimize filter parameters
2. Adjust pip step sizes
3. Review market conditions
4. Test different timeframes
5. Consider symbol-specific settings

### Log Analysis
Monitor the Expert tab for important messages:
- **INFO**: Normal operation status
- **WARNING**: Parameter or condition alerts
- **ERROR**: Critical issues requiring attention

## Best Practices

### Testing and Optimization
1. **Demo Testing**: Always test new settings in demo first
2. **Backtesting**: Use Strategy Tester for historical validation
3. **Forward Testing**: Run live demo for at least 1 month
4. **Parameter Optimization**: Use built-in optimization features
5. **Performance Monitoring**: Regular review of statistics

### Live Trading Guidelines
1. **Start Small**: Begin with minimum lot sizes
2. **Monitor Regularly**: Check performance daily
3. **Adjust Gradually**: Make small parameter changes
4. **Keep Records**: Document all changes and results
5. **Stay Informed**: Monitor market conditions and news

### Maintenance Schedule
- **Daily**: Check equity and drawdown levels
- **Weekly**: Review performance statistics
- **Monthly**: Optimize parameters if needed
- **Quarterly**: Full strategy review and adjustment

### Risk Management Checklist
- [ ] Appropriate lot sizing for account
- [ ] Equity protection enabled
- [ ] Daily/weekly goals set
- [ ] Stop loss mechanisms active
- [ ] News filter configured
- [ ] Spread limits appropriate
- [ ] Session restrictions set
- [ ] Maximum orders limited

## Support Resources

### Documentation Files
- `README.md`: Overview and features
- `TECHNICAL_DOCS.md`: Detailed technical specifications
- `TROUBLESHOOTING.md`: Comprehensive problem-solving guide

### Performance Monitoring
- Use built-in testing framework
- Monitor real-time metrics
- Generate performance reports
- Track optimization scores

### Community and Updates
- Check for EA updates regularly
- Join trading communities for tips
- Share experiences with other users
- Report bugs and suggestions

---

**Remember**: Successful trading requires patience, discipline, and continuous learning. Always prioritize risk management over profit maximization.

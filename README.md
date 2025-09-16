# EA STRATEGY FOX - Advanced Trading Expert Advisor

## Overview

EA Strategy Fox is a sophisticated, multi-module Expert Advisor designed for MetaTrader 5 that implements advanced trading strategies with comprehensive risk management, technical analysis filters, and performance monitoring capabilities.

## Key Features

### 🎯 Core Trading Features
- **Multi-Level Grid Trading**: Intelligent position scaling with configurable pip steps
- **Advanced Entry Filters**: EMA, RSI, ADX, and candlestick pattern filters
- **Comprehensive Risk Management**: Account-based and pip-based stop loss/take profit
- **Dynamic Lot Sizing**: Fixed, risk-based, and percentage-based position sizing
- **Trail Stop System**: Advanced trailing stop with multiple algorithms

### 📊 Technical Analysis
- **EMA Filter System**: Triple EMA alignment for trend detection (28, 172, 236 periods)
- **RSI Oscillator**: Configurable buy/sell levels for momentum analysis
- **ADX Trend Strength**: Minimum trend strength validation
- **Candlestick Patterns**: Multi-timeframe pattern recognition
- **Ghost Trading**: Virtual trade simulation for strategy testing

### ⏰ Session Management
- **Trading Sessions**: London, Asian, and New York session controls
- **Schedule Management**: Day-of-week and time-based trading restrictions
- **Spread Filtering**: Maximum spread limits with real-time monitoring
- **News Filter**: Economic calendar integration with impact-based filtering

### 🛡️ Risk Management
- **Equity Protection**: Percentage-based equity protection with auto-resume
- **Daily/Weekly Goals**: Automatic trade suspension upon goal achievement
- **Drawdown Monitoring**: Real-time drawdown tracking and alerts
- **Position Limits**: Maximum orders and levels enforcement

### 📈 Performance Analytics
- **Real-Time Metrics**: Live performance tracking and reporting
- **Backtesting Framework**: Comprehensive historical analysis
- **Optimization Support**: Multi-parameter optimization with scoring
- **Trade Statistics**: Win rate, profit factor, Sharpe ratio, and more

### 🔗 Integration Features
- **Email Validation**: User authentication system
- **Heron Copier**: Trade copying and synchronization
- **Trade Sender**: Signal distribution to external systems
- **Parameter Validation**: Comprehensive input validation and error checking

## Installation

1. **Download Files**: Copy all `.mq5` and `.mqh` files to your MetaTrader 5 `Experts` folder
2. **Compile**: Open `EA_STRATEGY_FOX.mq5` in MetaEditor and compile
3. **Attach to Chart**: Drag the compiled EA to your desired chart
4. **Configure Parameters**: Set up parameters according to your trading strategy

## Parameter Groups

### Basic Settings
- **Strategy Name**: Identifier for the trading strategy
- **Magic Number**: Unique identifier for trades (1000-999999)
- **Trade Direction**: Buy only, Sell only, or Both directions
- **Lot Type**: Fixed, Risk-based, or Balance percentage
- **Lot Multiplier**: Progressive lot sizing multiplier (1.1-10.0)
- **Max Orders**: Maximum number of simultaneous positions (1-1000)

### Entry Settings
- **Entry Delay**: Delay between entry signals (0-3600 seconds)
- **EMA Filter**: Triple EMA trend alignment filter
- **RSI Filter**: Momentum-based entry filter (Buy: 39, Sell: 59)
- **ADX Filter**: Trend strength validation (minimum 20)
- **Candlestick Filter**: Pattern-based entry confirmation
- **Ghost Trading**: Virtual trade simulation system

### Exit Settings
- **Take Profit**: Fixed pip-based or account-based profit targets
- **Stop Loss**: Fixed pip-based or account-based loss limits
- **Floating Basket**: Dynamic basket profit management
- **Trail Stop**: Progressive profit protection system
- **Daily/Weekly Goals**: Automatic goal-based trade suspension

### Advanced Features
- **Trading Sessions**: Time-based trading restrictions
- **Spread Filter**: Maximum spread limits (default: 30 pips)
- **News Filter**: Economic calendar integration
- **Trade Sender**: External signal distribution
- **Chart Limits**: Resource management controls

## Usage Examples

### Conservative Setup
```
Magic Number: 1001
Trade Direction: Both
Lot Type: Risk Based
Risk Percentage: 1.0%
Max Orders: 5
EMA Filter: Enabled
RSI Filter: Enabled
Take Profit: 100 pips
Stop Loss: 50 pips
```

### Aggressive Setup
```
Magic Number: 1002
Trade Direction: Both
Lot Type: Fixed
Fixed Lot Size: 0.1
Lot Multiplier: 2.0
Max Orders: 10
Ghost Trading: Enabled
Floating Basket: Enabled
Trail Stop: Enabled
```

## Risk Warnings

⚠️ **Important Risk Disclaimers**:
- Trading involves substantial risk of loss
- Past performance does not guarantee future results
- Never risk more than you can afford to lose
- Always test strategies in demo environment first
- Monitor drawdown levels carefully
- Use appropriate position sizing for your account

## Technical Requirements

- **Platform**: MetaTrader 5 (Build 3815 or higher)
- **Account Type**: Any (Hedge accounts recommended)
- **Minimum Deposit**: $1000 (for proper risk management)
- **Symbols**: Any forex pair (optimized for major pairs)
- **Timeframes**: Any (M15-H1 recommended for entry signals)

## Support and Documentation

### File Structure
```
EA_STRATEGY_FOX.mq5          # Main EA file
EmailValidation.mqh          # Email validation module
HeronCopier.mqh             # Trade copying module
ParameterValidator.mqh       # Parameter validation
BasicSettings.mqh           # Core settings management
EntryFilters.mqh            # Entry logic and filters
ExitManager.mqh             # Exit strategy and risk management
AdvancedFeatures.mqh        # Session and news management
TestingFramework.mqh        # Performance analytics
```

### Common Issues
1. **Compilation Errors**: Ensure all `.mqh` files are in the same directory
2. **Parameter Validation**: Check parameter ranges in error logs
3. **No Trades**: Verify filters and session settings
4. **High Drawdown**: Reduce lot sizes and enable equity protection

### Performance Optimization
- Use VPS for 24/7 operation
- Enable detailed logging for analysis
- Regular parameter optimization
- Monitor spread conditions
- Keep economic calendar updated

## Version History

### v1.00 (Current)
- Initial release with full feature set
- Comprehensive parameter validation
- Advanced risk management
- Real-time performance monitoring
- Multi-session trading support

## License

This Expert Advisor is provided for educational and research purposes. Users are responsible for their own trading decisions and risk management.

## Contact

For support, updates, and additional resources, please refer to the official documentation and community forums.

---

**Disclaimer**: Trading foreign exchange on margin carries a high level of risk and may not be suitable for all investors. The high degree of leverage can work against you as well as for you. Before deciding to trade foreign exchange, you should carefully consider your investment objectives, level of experience, and risk appetite.

# EA Strategy Fox - User Manual

## Table of Contents
1. [Introduction](#introduction)
2. [Installation Guide](#installation-guide)
3. [Quick Start](#quick-start)
4. [Parameter Configuration](#parameter-configuration)
5. [Risk Management](#risk-management)
6. [Trading Sessions](#trading-sessions)
7. [Performance Monitoring](#performance-monitoring)
8. [Troubleshooting](#troubleshooting)

## Introduction

EA Strategy Fox is a professional-grade Expert Advisor designed for MetaTrader 5 that combines advanced trading algorithms with comprehensive risk management. This manual will guide you through the complete setup and operation of the EA.

### Key Benefits
- **Institutional-Grade Quality**: Built with professional trading standards
- **Comprehensive Risk Management**: Multi-level protection systems
- **Advanced Analytics**: Real-time performance monitoring
- **Flexible Configuration**: Adaptable to various trading styles

## Installation Guide

### System Requirements
- **Platform**: MetaTrader 5 (build 3560 or higher)
- **Operating System**: Windows 10/11 or Windows Server 2016+
- **Memory**: 4 GB RAM minimum (8 GB recommended)
- **Storage**: 1 GB free disk space
- **Internet**: Stable connection (minimum 1 Mbps)

### Installation Steps

#### Step 1: Download and Extract
1. Download the EA Strategy Fox package
2. Extract all files to a temporary folder
3. Verify all files are present:
   - `EA_STRATEGY_FOX.mq5` (main EA file)
   - Multiple `.mqh` files (modules)
   - Documentation files
   - Configuration templates

#### Step 2: Copy Files to MetaTrader 5
1. Open MetaTrader 5
2. Go to **File → Open Data Folder**
3. Navigate to `MQL5/Experts/`
4. Copy `EA_STRATEGY_FOX.mq5` to this folder
5. Navigate to `MQL5/Include/`
6. Copy all `.mqh` files to this folder

#### Step 3: Compile the EA
1. Open MetaEditor (F4 in MetaTrader 5)
2. Open `EA_STRATEGY_FOX.mq5`
3. Click **Compile** (F7) or use the compile button
4. Verify compilation is successful (no errors)
5. Close MetaEditor

#### Step 4: Verify Installation
1. In MetaTrader 5, go to **Navigator → Expert Advisors**
2. Locate "EA_STRATEGY_FOX" in the list
3. If not visible, restart MetaTrader 5

## Quick Start

### First-Time Setup

#### Step 1: Demo Account Testing
**⚠️ Important**: Always test on a demo account first!

1. Open a demo account with your broker
2. Select a major currency pair (EUR/USD recommended)
3. Use H1 (1-hour) timeframe for initial testing

#### Step 2: Attach the EA
1. Drag "EA_STRATEGY_FOX" from Navigator to your chart
2. The EA parameters dialog will open
3. For first-time use, keep default settings
4. Ensure "Allow live trading" is checked
5. Click "OK"

#### Step 3: Verify Operation
1. Check the **Experts** tab for messages
2. Look for initialization messages
3. Verify no error messages appear
4. Monitor for a few hours before making changes

### Basic Configuration

#### Essential Parameters
```
Basic Settings:
- Magic Number: 12345 (unique identifier)
- Allow Buy: true
- Allow Sell: true
- Lot Size: 0.01 (start small)

Risk Management:
- Max Drawdown: 25.0%
- Daily Loss Limit: 5.0%
- Equity Protection: 4.0%
```

## Parameter Configuration

### 1. Basic Trading Settings

#### Core Parameters
- **Magic Number**: Unique identifier for EA trades (1-999999)
- **Allow Buy/Sell**: Enable/disable trade directions
- **Lot Size**: Base position size (0.01-100.0)
- **Max Spread**: Maximum allowed spread in pips

#### Position Management
- **Max Orders**: Maximum number of open positions
- **Max Levels**: Maximum grid levels allowed
- **Pip Step**: Distance between grid levels
- **Lot Multiplier**: Multiplier for subsequent positions

### 2. Entry Filter Settings

#### EMA Filter
- **Use EMA Filter**: Enable/disable EMA filtering
- **EMA Period 1**: Fast EMA period (default: 28)
- **EMA Period 2**: Medium EMA period (default: 172)
- **EMA Period 3**: Slow EMA period (default: 236)

#### RSI Filter
- **Use RSI Filter**: Enable/disable RSI filtering
- **RSI Period**: RSI calculation period (default: 14)
- **RSI Buy Level**: RSI level for buy signals (default: 30)
- **RSI Sell Level**: RSI level for sell signals (default: 70)

#### ADX Filter
- **Use ADX Filter**: Enable/disable ADX filtering
- **ADX Period**: ADX calculation period (default: 14)
- **Min ADX Level**: Minimum ADX for trend confirmation

### 3. Exit Management Settings

#### Take Profit
- **Take Profit Type**: Fixed pips or account percentage
- **Take Profit Pips**: Fixed TP in pips (default: 1300)
- **Take Profit Percent**: Account percentage TP

#### Stop Loss
- **Stop Loss Type**: Fixed pips or account percentage
- **Stop Loss Pips**: Fixed SL in pips (default: 886)
- **Stop Loss Percent**: Account percentage SL

#### Trailing Stop
- **Use Trailing Stop**: Enable/disable trailing
- **Trail Start**: Pips profit before trailing starts
- **Trail Stop**: Trailing distance in pips
- **Trail Step**: Minimum movement to update trail

### 4. Risk Management Settings

#### Equity Protection
- **Equity Protection**: Enable/disable equity protection
- **Protection Level**: Percentage loss to trigger protection
- **Auto Resume**: Automatically resume after recovery

#### Daily/Weekly Limits
- **Daily Loss Limit**: Maximum daily loss percentage
- **Weekly Loss Limit**: Maximum weekly loss percentage
- **Daily Profit Goal**: Daily profit target
- **Weekly Profit Goal**: Weekly profit target

#### Emergency Controls
- **Emergency Stop**: Enable emergency shutdown
- **Emergency Level**: Equity percentage for emergency stop
- **Max Drawdown**: Maximum allowed drawdown

## Risk Management

### Understanding Risk Levels

#### Conservative Profile
```
Max Drawdown: 10%
Daily Loss Limit: 2%
Lot Size: 0.01
Equity Protection: 2%
```

#### Moderate Profile
```
Max Drawdown: 20%
Daily Loss Limit: 5%
Lot Size: 0.05
Equity Protection: 4%
```

#### Aggressive Profile
```
Max Drawdown: 30%
Daily Loss Limit: 10%
Lot Size: 0.1
Equity Protection: 6%
```

### Risk Management Best Practices

#### 1. Start Conservative
- Begin with minimum lot sizes
- Use strict risk limits
- Monitor performance closely
- Gradually increase risk as confidence grows

#### 2. Monitor Key Metrics
- **Drawdown**: Current and maximum drawdown
- **Win Rate**: Percentage of profitable trades
- **Profit Factor**: Ratio of gross profit to gross loss
- **Sharpe Ratio**: Risk-adjusted return measure

#### 3. Regular Review
- Daily performance check
- Weekly parameter review
- Monthly strategy evaluation
- Quarterly optimization

## Trading Sessions

### Session Configuration

#### London Session
- **Start Time**: 08:00 GMT
- **End Time**: 17:00 GMT
- **Characteristics**: High volatility, major news events

#### Asian Session
- **Start Time**: 00:00 GMT
- **End Time**: 09:00 GMT
- **Characteristics**: Lower volatility, range-bound markets

#### New York Session
- **Start Time**: 13:00 GMT
- **End Time**: 22:00 GMT
- **Characteristics**: High volume, trend continuation

### Session Management Settings

#### Time Filters
- **Allow London**: Trade during London session
- **Allow Asian**: Trade during Asian session
- **Allow New York**: Trade during New York session
- **Allow Overlap**: Trade during session overlaps

#### Day Filters
- **Monday**: Enable/disable Monday trading
- **Tuesday-Thursday**: Main trading days
- **Friday**: Often disabled due to weekend risk

### News Filter Integration

#### Economic Calendar
- **High Impact**: Block trading 30 minutes before/after
- **Medium Impact**: Block trading 15 minutes before/after
- **Low Impact**: Continue trading with caution

#### News Sources
- Forex Factory integration
- Economic calendar APIs
- Custom news feed support

## Performance Monitoring

### Real-Time Dashboard

#### Key Metrics Display
- **Current Equity**: Live account equity
- **Daily P&L**: Today's profit/loss
- **Open Positions**: Number of active trades
- **Drawdown**: Current drawdown percentage

#### Performance Indicators
- **Win Rate**: Percentage of winning trades
- **Profit Factor**: Gross profit / Gross loss
- **Average Win**: Average profit per winning trade
- **Average Loss**: Average loss per losing trade

### Historical Analysis

#### Trade Statistics
- Total trades executed
- Winning vs losing trades
- Largest win/loss
- Consecutive wins/losses

#### Risk Metrics
- Maximum drawdown
- Sharpe ratio calculation
- Calmar ratio
- Recovery factor

### Reporting Features

#### Automated Reports
- Daily performance summary
- Weekly analysis report
- Monthly comprehensive review
- Quarterly optimization report

#### Export Options
- CSV data export
- HTML report generation
- PDF performance reports
- Excel-compatible formats

## Troubleshooting

### Common Issues

#### EA Not Trading
**Symptoms**: EA attached but no trades executed
**Solutions**:
1. Check "Allow live trading" is enabled
2. Verify account has sufficient margin
3. Check spread is within limits
4. Ensure trading session is active
5. Verify entry filters are not too restrictive

#### High Drawdown
**Symptoms**: Account equity declining rapidly
**Solutions**:
1. Reduce lot size immediately
2. Tighten stop loss settings
3. Review risk management parameters
4. Consider temporary EA shutdown
5. Analyze recent market conditions

#### Connection Issues
**Symptoms**: EA stops responding or shows connection errors
**Solutions**:
1. Check internet connection stability
2. Verify MetaTrader 5 connection
3. Restart MetaTrader 5
4. Contact broker support
5. Consider VPS hosting

#### Parameter Errors
**Symptoms**: EA shows parameter validation errors
**Solutions**:
1. Reset to default parameters
2. Check parameter ranges
3. Verify input format
4. Review parameter dependencies
5. Consult parameter guide

### Error Codes

#### Common Error Messages
- **Error 4051**: Invalid function parameter value
- **Error 4108**: Invalid ticket
- **Error 4109**: Trading not allowed
- **Error 4110**: Long positions not allowed
- **Error 4111**: Short positions not allowed

### Getting Help

#### Support Channels
- **Email**: support@eastrategy-fox.com
- **Documentation**: Complete online documentation
- **Community**: User forum and discussions
- **Professional**: Custom development services

#### Before Contacting Support
1. Check this manual thoroughly
2. Review error messages in Experts tab
3. Note your MetaTrader 5 build number
4. Prepare account details (without sensitive info)
5. Document the issue with screenshots

---

**Next Steps**: After mastering the basics, explore the [Technical Specifications](TECHNICAL_SPECS.md) and [Parameter Guide](PARAMETER_GUIDE.md) for advanced configuration options.

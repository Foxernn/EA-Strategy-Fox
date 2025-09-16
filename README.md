# EA STRATEGY FOX - Advanced Trading Expert Advisor

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![MetaTrader 5](https://img.shields.io/badge/MetaTrader-5-blue.svg)](https://www.metatrader5.com/)
[![MQL5](https://img.shields.io/badge/MQL5-Compatible-green.svg)](https://www.mql5.com/)

## 🚀 Overview

EA Strategy Fox is a **professional-grade, institutional-quality Expert Advisor** designed for MetaTrader 5 that implements advanced multi-level grid trading strategies with comprehensive risk management, sophisticated technical analysis filters, and real-time performance monitoring capabilities.

This repository contains the complete source code, documentation, and deployment tools for a production-ready trading system that has been extensively tested and optimized for professional trading environments.

## ✨ Key Features

### 🎯 Core Trading System
- **Multi-Level Grid Trading**: Intelligent position scaling with dynamic pip step adjustment
- **Advanced Entry Filters**: EMA, RSI, ADX, and candlestick pattern confirmation system
- **Comprehensive Risk Management**: Account-based and pip-based stop loss/take profit with equity protection
- **Dynamic Position Sizing**: Fixed, risk-based, and percentage-based lot calculation algorithms
- **Advanced Trail Stop System**: Multiple trailing stop algorithms with breakeven protection

### 📊 Technical Analysis Engine
- **Triple EMA Filter System**: Multi-timeframe trend detection (28, 172, 236 periods)
- **RSI Momentum Analysis**: Configurable buy/sell levels with divergence detection
- **ADX Trend Strength**: Minimum trend strength validation with directional bias
- **Candlestick Pattern Recognition**: Multi-timeframe pattern analysis and confirmation
- **Ghost Trading Mode**: Virtual trade simulation for strategy validation and optimization

### ⏰ Session & Time Management
- **Global Trading Sessions**: London, Asian, and New York session controls with timezone support
- **Advanced Schedule Management**: Day-of-week and time-based trading restrictions
- **Spread Filtering**: Real-time spread monitoring with maximum spread limits
- **News Filter Integration**: Economic calendar integration with impact-based trade filtering

### 🛡️ Risk Management Framework
- **Equity Protection**: Percentage-based equity protection with automatic trading suspension and resume
- **Maximum Drawdown Control**: Configurable drawdown limits with automatic position closure
- **Daily/Weekly Profit Targets**: Automatic trading halt upon profit target achievement
- **Position Limits**: Maximum concurrent positions and lot size controls with portfolio management
- **Emergency Stop System**: Manual and automatic emergency stop mechanisms with instant execution

### 🔧 Advanced Features
- **Multi-Currency Support**: Automatic pip value calculation for all major and exotic currency pairs
- **Heron Copier Integration**: Professional trade copying and synchronization capabilities
- **Real-Time Performance Monitoring**: Live performance metrics, analytics, and reporting dashboard
- **Professional Logging Framework**: Comprehensive multi-level logging with file rotation and archiving
- **Advanced Parameter Validation**: Intelligent parameter dependency validation with conflict resolution

### 📈 Monitoring & Analytics
- **Real-Time Trading Dashboard**: Live performance metrics, trade statistics, and system health monitoring
- **Advanced Performance Analytics**: Detailed profit/loss analysis, trade quality metrics, and efficiency scoring
- **Risk Analytics Engine**: Real-time risk exposure analysis, portfolio correlation, and stress testing
- **Trade History Analysis**: Comprehensive trade pattern analysis, success rate tracking, and optimization insights
- **Multi-Channel Alert System**: Email, platform-based, and webhook alert notifications with customizable triggers

## 🚀 Quick Start

### Prerequisites
- **MetaTrader 5**: Build 3815 or higher (latest version recommended)
- **Operating System**: Windows 10/11 or Windows Server 2016+ for optimal performance
- **Hardware**: Minimum 4GB RAM (8GB recommended), 2GB free disk space
- **Network**: Stable internet connection with low latency to your broker
- **Account**: Demo account for testing, live account with minimum $1000 balance for production

### ⚡ Quick Installation (Recommended)
1. **Download**: Get the latest release from [Releases](../../releases)
2. **Install**: Run the automated installer `install.ps1` (Windows PowerShell)
3. **Configure**: Use the setup wizard to configure basic parameters
4. **Test**: Attach to demo account and verify functionality
5. **Deploy**: Move to live account after successful testing

### 🔧 Manual Installation
```bash
# Clone the repository
git clone https://github.com/yourusername/EA-Strategy-Fox.git
cd EA-Strategy-Fox

# Copy files to MetaTrader 5 directories
# Main EA file
copy EA_STRATEGY_FOX.mq5 "%APPDATA%\MetaQuotes\Terminal\[TERMINAL_ID]\MQL5\Experts\"

# Include files (35+ modules)
copy *.mqh "%APPDATA%\MetaQuotes\Terminal\[TERMINAL_ID]\MQL5\Include\"

# Configuration files
copy config\* "%APPDATA%\MetaQuotes\Terminal\[TERMINAL_ID]\MQL5\Files\"

# Restart MetaTrader 5 and compile if needed
```

## ⚙️ Configuration

### 🎯 Basic Setup
| Setting | Recommended Value | Description |
|---------|------------------|-------------|
| **Symbol** | EURUSD, GBPUSD, USDJPY | Major currency pairs with tight spreads |
| **Timeframe** | M15 or H1 | Optimal balance of signal quality and frequency |
| **Account Type** | ECN/Raw Spread | Lower spreads improve profitability |
| **Minimum Balance** | $1000+ | Adequate margin for grid recovery |

### 📊 Parameter Categories
The EA features **200+ configurable parameters** organized into logical groups:

#### 🔹 Core Trading Settings
```mql5
input double   LotSize = 0.01;              // Fixed lot size (0.01-100.0)
input double   RiskPercent = 2.0;           // Risk per trade (0.1-10.0%)
input int      MaxSpread = 30;              // Maximum spread in points
input int      MagicNumber = 12345;         // Unique EA identifier
```

#### 🔹 Grid Trading Configuration
```mql5
input int      GridStepPips = 50;           // Distance between levels (10-500)
input int      MaxGridLevels = 10;          // Maximum grid positions (1-20)
input double   GridMultiplier = 1.5;        // Lot multiplier (1.0-5.0)
input bool     EnableGridRecovery = true;   // Intelligent recovery system
```

#### 🔹 Risk Management
```mql5
input int      StopLossPips = 200;          // Stop loss (0-1000 pips)
input int      TakeProfitPips = 100;        // Take profit (10-2000 pips)
input double   MaxDrawdownPercent = 20.0;   // Max drawdown (5-50%)
input double   DailyProfitTarget = 100.0;   // Daily target in account currency
```

### 📋 Preset Configurations
Choose from professionally optimized presets:
- **Conservative.set**: Low risk, steady returns (recommended for beginners)
- **Moderate.set**: Balanced risk/reward ratio (intermediate traders)
- **Aggressive.set**: Higher risk/reward (experienced traders only)

## 📖 Documentation

### 👤 User Documentation
| Document | Description |
|----------|-------------|
| [📘 User Manual](USER_MANUAL.md) | Complete step-by-step user guide |
| [⚙️ Parameter Guide](docs/PARAMETER_GUIDE.md) | Detailed parameter descriptions and optimization |
| [🔧 Troubleshooting](TROUBLESHOOTING.md) | Common issues and solutions |
| [❓ FAQ](docs/FAQ.md) | Frequently asked questions |

### 🔬 Technical Documentation
| Document | Description |
|----------|-------------|
| [🏗️ Technical Specs](TECHNICAL_DOCS.md) | System architecture and design patterns |
| [📚 API Reference](docs/API_REFERENCE.md) | Complete function and class documentation |
| [🔌 Integration Guide](docs/INTEGRATION_GUIDE.md) | Third-party system integration |
| [💻 Development Guide](docs/DEVELOPMENT_GUIDE.md) | Development environment setup |

### 🧪 Testing & Quality Assurance
| Document | Description |
|----------|-------------|
| [✅ Testing Protocols](docs/TESTING_PROTOCOLS.md) | Comprehensive testing procedures |
| [🛡️ Quality Assurance](QA_CHECKLIST.md) | QA checklist and validation procedures |
| [🔗 Integration Testing](INTEGRATION_TESTING.md) | System integration test specifications |

## 📁 Project Structure

```
EA-Strategy-Fox/
├── 📄 EA_STRATEGY_FOX.mq5              # Main Expert Advisor (7,900+ lines)
├── 📚 *.mqh                            # Include files (35+ modules, 50,000+ lines)
├── ⚙️ *.set                            # Parameter preset files
├── 📖 README.md                        # Project documentation (this file)
├── 📜 LICENSE                          # MIT License
├── 📋 CHANGELOG.md                     # Version history and updates
├── 🚫 .gitignore                       # Git ignore rules for MQL projects
├── 🔧 install.ps1                      # Automated Windows installation script
├── 📁 docs/                            # Comprehensive documentation
│   ├── 📚 API_REFERENCE.md             # Complete API documentation
│   ├── ⚙️ PARAMETER_GUIDE.md           # Parameter configuration guide
│   ├── 🔬 TECHNICAL_SPECS.md           # Technical specifications
│   └── 👤 USER_MANUAL.md               # User manual and tutorials
├── 📁 config/                          # Configuration files and templates
│   └── 📁 risk_profiles/               # Pre-configured risk profiles
│       ├── conservative.ini            # Conservative trading settings
│       ├── moderate.ini                # Balanced trading settings
│       └── aggressive.ini              # Aggressive trading settings
├── 📁 implementation/                  # Implementation details and tools
│   ├── 🔄 ParameterReplicationEA.mq5   # Parameter replication system
│   ├── 📊 enumeration_definitions.mq5  # Core enumeration definitions
│   └── 📋 *.md                         # Implementation documentation
├── 📁 parameter_replication/           # Parameter replication examples
│   ├── 🖼️ *.png                        # Configuration screenshots
│   ├── ⚙️ *.set                        # Example parameter files
│   └── 📖 README.md                    # Replication guide
├── 📁 AdvancedGridEA/                  # Advanced Grid EA subproject
│   ├── 📁 Source/                      # Complete source code
│   │   ├── 📄 AdvancedGridEA.mq5       # Main EA file
│   │   ├── 📁 Include/                 # Include files (80+ modules)
│   │   ├── 📁 Experts/                 # Expert Advisor files
│   │   └── 📁 Indicators/              # Custom indicators
│   ├── 📁 Documentation/               # Project documentation
│   │   ├── 📁 API/                     # API documentation
│   │   ├── 📁 User/                    # User guides
│   │   └── 📁 Technical/               # Technical documentation
│   ├── 📁 Tests/                       # Comprehensive test suite
│   │   ├── 📁 UnitTests/               # Unit tests
│   │   └── 📁 IntegrationTests/        # Integration tests
│   └── 📁 Release/                     # Release packages and installers
└── 📁 Expert_Advisor_Planning_Guide/   # Development planning documents
    ├── 📋 development_plan.md          # Project development plan
    ├── 📝 implementation_checklist.md  # Implementation checklist
    ├── 🧪 testing_strategy.md          # Testing strategy and procedures
    └── 📊 *.pdf                        # PDF versions of planning documents
```

## 🛠️ Development

### 🏗️ Development Environment
| Tool | Version | Purpose |
|------|---------|---------|
| **MetaEditor** | Latest | MQL5 development and compilation |
| **Git** | 2.40+ | Version control and collaboration |
| **Visual Studio Code** | Latest | Documentation and script editing |
| **PowerShell** | 5.1+ | Automation scripts and deployment |

### 🔨 Building from Source
```bash
# 1. Clone the repository
git clone https://github.com/yourusername/EA-Strategy-Fox.git
cd EA-Strategy-Fox

# 2. Open in MetaEditor
# Open EA_STRATEGY_FOX.mq5 in MetaTrader 5 MetaEditor

# 3. Verify include paths
# Ensure all *.mqh files are accessible in Include directory

# 4. Compile the project
# Press F7 or use Compile menu option

# 5. Verify compilation
# Check for zero errors and warnings
```

### 🤝 Contributing
We welcome contributions from the trading and development community!

**Contribution Process:**
1. 🍴 Fork the repository
2. 🌿 Create a feature branch (`git checkout -b feature/amazing-feature`)
3. ✨ Make your changes with comprehensive testing
4. 📝 Add/update documentation for new features
5. 🧪 Ensure all tests pass
6. 📤 Submit a pull request with detailed description

**Code Standards:**
- ✅ Follow MQL5 coding standards and best practices
- 📝 Use meaningful variable and function names
- 💬 Include comprehensive comments and JSDoc documentation
- 🔄 Maintain backward compatibility when possible
- 🧪 Write unit tests for new functionality
- 📊 Update documentation for any changes

## 🧪 Testing

### 🤖 Automated Testing Framework
The project includes a comprehensive testing suite:

| Test Type | Coverage | Purpose |
|-----------|----------|---------|
| **Unit Tests** | Individual components | Verify function-level correctness |
| **Integration Tests** | System interactions | Validate component integration |
| **Performance Tests** | Optimization validation | Ensure performance standards |
| **Stress Tests** | Extreme conditions | Test system resilience |

### 🔍 Manual Testing Procedures
1. **📊 Strategy Tester**: Use MT5 Strategy Tester for comprehensive backtesting
2. **🎮 Demo Account**: Extensive testing on demo accounts before live deployment
3. **👻 Ghost Trading**: Risk-free testing using built-in Ghost Trading mode
4. **📈 Performance Monitoring**: Continuous real-time performance validation

### ✅ Testing Checklist
- [ ] Unit tests pass (100% coverage for core functions)
- [ ] Integration tests pass (all system interactions)
- [ ] Performance benchmarks met (processing speed requirements)
- [ ] Stress tests pass (extreme market conditions)
- [ ] Demo account testing completed (minimum 30 days)
- [ ] Ghost trading validation completed
- [ ] Documentation updated and verified

## 🚀 Deployment

### 🌐 Production Deployment
**Professional VPS Setup:**
1. **🖥️ VPS Configuration**: Windows Server 2019+, 8GB RAM, SSD storage
2. **🔧 MetaTrader Setup**: Latest MT5 build with optimized settings
3. **⚙️ EA Configuration**: Production-ready parameter optimization
4. **📊 Monitoring Setup**: Real-time monitoring and alerting systems
5. **🔒 Security**: Firewall configuration and access controls

### ✅ Pre-Deployment Checklist
- [ ] **Demo Testing**: Minimum 30 days successful demo trading
- [ ] **Parameter Optimization**: Strategy Tester optimization completed
- [ ] **Risk Management**: Appropriate risk parameters configured
- [ ] **Monitoring Systems**: Real-time monitoring and alerts active
- [ ] **Backup Procedures**: Automated backup and recovery systems
- [ ] **Documentation**: All procedures documented and accessible
- [ ] **Support Contacts**: Emergency support contacts established

For detailed deployment procedures, see [📋 Deployment Guide](docs/DEPLOYMENT_GUIDE.md).

## ⚡ Performance

### 🚀 Optimization Achievements
| Metric | Improvement | Impact |
|--------|-------------|--------|
| **OnTick Processing** | 40-60% faster | Reduced latency, better execution |
| **API Calls** | 50-70% reduction | Lower broker costs, improved stability |
| **Memory Usage** | 25-35% optimization | Better VPS performance, lower costs |
| **Real-time Monitoring** | Minimal overhead | Continuous performance tracking |

### 💻 System Requirements
| Configuration | CPU | RAM | Storage | Network |
|---------------|-----|-----|---------|---------|
| **Minimum** | Dual-core 2.0GHz | 4GB | 2GB free | Broadband |
| **Recommended** | Quad-core 2.5GHz | 8GB | 4GB SSD | Low-latency |
| **Professional** | 8-core 3.0GHz | 16GB | 10GB NVMe | Dedicated VPS |

## 🆘 Support

### 📞 Getting Help
| Channel | Response Time | Best For |
|---------|---------------|----------|
| **📖 Documentation** | Immediate | Self-service troubleshooting |
| **🐛 GitHub Issues** | 24-48 hours | Bug reports and feature requests |
| **💬 GitHub Discussions** | Community-driven | General questions and discussions |
| **📧 Email Support** | 48-72 hours | Priority technical support |

### 🌐 Community
- **💬 GitHub Discussions**: [Community Support](../../discussions)
- **🎮 Discord Server**: Real-time chat and support
- **🏛️ MQL5 Community**: [Official MQL5 Thread](https://www.mql5.com/)
- **📈 Forex Factory**: [Trading Forum Discussion](https://www.forexfactory.com/)

## 📄 License

This project is licensed under the **MIT License** - see the [LICENSE](LICENSE) file for complete details.

**Key Points:**
- ✅ Commercial use permitted
- ✅ Modification and distribution allowed
- ✅ Private use permitted
- ❗ No warranty provided
- ❗ Authors not liable for damages

## ⚠️ Risk Disclaimer

**IMPORTANT RISK DISCLOSURE**: 

Trading foreign exchange (Forex) and Contracts for Difference (CFDs) involves substantial risk of loss and may not be suitable for all investors. The high degree of leverage can work against you as well as for you. Before deciding to trade foreign exchange or CFDs, you should carefully consider your investment objectives, level of experience, and risk appetite.

**Key Risk Factors:**
- 📉 **Market Risk**: Currency values can fluctuate rapidly
- 💰 **Leverage Risk**: High leverage amplifies both profits and losses  
- 🤖 **System Risk**: Automated trading systems can malfunction
- 📡 **Connectivity Risk**: Internet/platform failures can impact trading
- 📊 **Backtesting Risk**: Past performance does not guarantee future results

**Recommendations:**
- 🎮 Always test thoroughly on demo accounts first
- 💰 Never risk more than you can afford to lose
- 📚 Understand all system parameters before live trading
- 📞 Maintain adequate support and monitoring systems
- 🔒 Use appropriate risk management settings

The developers and contributors are not responsible for any financial losses incurred through the use of this software.

## 📋 Changelog

### 🎉 Version 2.0.0 (Current Release)
**Release Date**: September 2025

**🆕 Major Features:**
- ✨ Complete system rewrite with modular architecture
- 🔄 Advanced multi-level grid trading with intelligent recovery
- 📊 Multi-timeframe technical analysis integration
- 📝 Professional logging and monitoring framework
- 🛡️ Comprehensive risk management system
- 👻 Ghost trading mode for strategy validation
- ⚡ Performance optimizations (40-60% faster processing)
- 🔧 Advanced parameter validation and dependency checking

**🔧 Technical Improvements:**
- 📈 Enhanced EMA filter system with triple confirmation
- 🎯 Improved RSI and ADX integration
- 🕯️ Advanced candlestick pattern recognition
- 📱 Real-time dashboard and analytics
- 🔔 Multi-channel alert system
- 🌐 Multi-currency support with automatic pip calculation

**🐛 Bug Fixes:**
- Fixed memory leaks in long-running sessions
- Resolved timezone handling issues
- Corrected spread calculation for exotic pairs
- Fixed parameter validation edge cases

For complete version history, see [📋 CHANGELOG.md](CHANGELOG.md).

---

<div align="center">

**🦊 Made with ❤️ by the EA Strategy Fox Team**

*Professional Trading Solutions for the Modern Trader*

[![GitHub Stars](https://img.shields.io/github/stars/yourusername/EA-Strategy-Fox?style=social)](../../stargazers)
[![GitHub Forks](https://img.shields.io/github/forks/yourusername/EA-Strategy-Fox?style=social)](../../network/members)
[![GitHub Issues](https://img.shields.io/github/issues/yourusername/EA-Strategy-Fox)](../../issues)
[![GitHub Pull Requests](https://img.shields.io/github/issues-pr/yourusername/EA-Strategy-Fox)](../../pulls)

</div>


# Project Structure for Advanced Grid EA Development

## Directory Structure for EA Development

### Complete Project Organization

```
AdvancedGridEA/
├── README.md                           # Project overview and quick start guide
├── LICENSE                             # License information
├── CHANGELOG.md                        # Version history and changes
├── .gitignore                          # Git ignore patterns for MQL5 projects
├── .gitattributes                      # Git attributes for binary files
│
├── Documentation/                      # Complete project documentation
│   ├── parameters.md                   # Parameter specifications (existing)
│   ├── development_plan.md             # Development roadmap (existing)
│   ├── coding_guidelines.md            # MQL5 coding standards (existing)
│   ├── testing_strategy.md             # Testing procedures (existing)
│   ├── project_structure.md            # This file
│   ├── UserGuide/
│   │   ├── installation.md             # Installation instructions
│   │   ├── configuration.md            # Configuration guide
│   │   ├── optimization.md             # Optimization guidelines
│   │   └── troubleshooting.md          # Common issues and solutions
│   ├── TechnicalSpecs/
│   │   ├── architecture.md             # System architecture
│   │   ├── algorithms.md               # Trading algorithms description
│   │   ├── risk_management.md          # Risk management specifications
│   │   └── performance_specs.md        # Performance requirements
│   └── API/
│       ├── class_reference.md          # Class documentation
│       ├── function_reference.md       # Function documentation
│       └── examples.md                 # Code examples
│
├── Source/                             # Main source code directory
│   ├── Experts/
│   │   └── AdvancedGridEA/
│   │       ├── AdvancedGridEA.mq5      # Main EA file
│   │       ├── AdvancedGridEA.mqh      # EA header file
│   │       └── Properties/
│   │           ├── icon.ico            # EA icon
│   │           └── presets/            # Parameter preset files
│   │               ├── Conservative.set # Conservative trading preset
│   │               ├── Aggressive.set   # Aggressive trading preset
│   │               ├── Trending.set     # Trending market preset
│   │               └── Ranging.set      # Ranging market preset
│   │
│   ├── Include/                        # Header files and libraries
│   │   ├── AdvancedGridEA/
│   │   │   ├── Core/                   # Core trading components
│   │   │   │   ├── PositionManager.mqh # Position management
│   │   │   │   ├── SignalGenerator.mqh # Signal generation
│   │   │   │   ├── RiskManager.mqh     # Risk management
│   │   │   │   ├── OrderManager.mqh    # Order execution
│   │   │   │   ├── ParameterValidator.mqh # Parameter validation
│   │   │   │   └── PerformanceMonitor.mqh # Performance tracking
│   │   │   │
│   │   │   ├── Filters/                # Signal filtering components
│   │   │   │   ├── MovingAverageFilter.mqh # MA filtering
│   │   │   │   ├── CandlestickFilter.mqh   # Candlestick patterns
│   │   │   │   ├── DirectionalFilter.mqh   # Directional bias
│   │   │   │   ├── TimeFilter.mqh          # Time-based filtering
│   │   │   │   └── VolatilityFilter.mqh    # Volatility filtering
│   │   │   │
│   │   │   ├── Utils/                  # Utility classes
│   │   │   │   ├── Logger.mqh          # Logging system
│   │   │   │   ├── MathUtils.mqh       # Mathematical utilities
│   │   │   │   ├── TimeUtils.mqh       # Time utilities
│   │   │   │   ├── StringUtils.mqh     # String utilities
│   │   │   │   ├── FileUtils.mqh       # File operations
│   │   │   │   └── ErrorHandler.mqh    # Error handling
│   │   │   │
│   │   │   ├── Enums/                  # Enumeration definitions
│   │   │   │   ├── TradingEnums.mqh    # Trading-related enums
│   │   │   │   ├── ParameterEnums.mqh  # Parameter enums
│   │   │   │   ├── SignalEnums.mqh     # Signal type enums
│   │   │   │   └── ErrorEnums.mqh      # Error code enums
│   │   │   │
│   │   │   ├── Interfaces/             # Interface definitions
│   │   │   │   ├── ISignalProvider.mqh # Signal provider interface
│   │   │   │   ├── IFilter.mqh         # Filter interface
│   │   │   │   ├── IRiskManager.mqh    # Risk manager interface
│   │   │   │   └── ILogger.mqh         # Logger interface
│   │   │   │
│   │   │   └── Data/                   # Data structures
│   │   │       ├── TradeSignal.mqh     # Trade signal structure
│   │   │       ├── PositionInfo.mqh    # Position information
│   │   │       ├── RiskMetrics.mqh     # Risk metrics structure
│   │   │       └── PerformanceData.mqh # Performance data
│   │   │
│   │   └── ThirdParty/                 # Third-party libraries
│   │       ├── MQLUnit/                # Unit testing framework
│   │       ├── JSON/                   # JSON parsing library
│   │       └── Statistics/             # Statistical functions
│   │
│   ├── Indicators/                     # Custom indicators
│   │   ├── AdvancedGridEA/
│   │   │   ├── GridLevels.mq5          # Grid levels indicator
│   │   │   ├── SignalStrength.mq5      # Signal strength indicator
│   │   │   ├── RiskMeter.mq5           # Risk level indicator
│   │   │   └── PerformancePanel.mq5    # Performance dashboard
│   │   └── Common/
│   │       ├── TrendStrength.mq5       # Trend strength indicator
│   │       └── VolatilityMeter.mq5     # Volatility measurement
│   │
│   └── Scripts/                        # Utility scripts
│       ├── AdvancedGridEA/
│       │   ├── ParameterOptimizer.mq5  # Parameter optimization script
│       │   ├── BacktestAnalyzer.mq5    # Backtest analysis script
│       │   ├── PerformanceReporter.mq5 # Performance reporting script
│       │   └── ConfigurationWizard.mq5 # Setup wizard script
│       └── Utils/
│           ├── LogAnalyzer.mq5         # Log file analyzer
│           └── DataExporter.mq5        # Data export utility
│
├── Tests/                              # Testing framework and test files
│   ├── UnitTests/                      # Unit test files
│   │   ├── Framework/
│   │   │   ├── TestRunner.mq5          # Main test runner
│   │   │   ├── TestSuite.mqh           # Test suite base class
│   │   │   └── Assertions.mqh          # Assertion helpers
│   │   ├── Core/
│   │   │   ├── TestPositionManager.mq5 # Position manager tests
│   │   │   ├── TestSignalGenerator.mq5 # Signal generator tests
│   │   │   ├── TestRiskManager.mq5     # Risk manager tests
│   │   │   ├── TestOrderManager.mq5    # Order manager tests
│   │   │   └── TestParameterValidator.mq5 # Parameter validation tests
│   │   ├── Filters/
│   │   │   ├── TestMAFilter.mq5        # MA filter tests
│   │   │   ├── TestCandlestickFilter.mq5 # Candlestick filter tests
│   │   │   └── TestDirectionalFilter.mq5 # Directional filter tests
│   │   └── Utils/
│   │       ├── TestLogger.mq5          # Logger tests
│   │       ├── TestMathUtils.mq5       # Math utilities tests
│   │       └── TestErrorHandler.mq5    # Error handler tests
│   │
│   ├── IntegrationTests/               # Integration test files
│   │   ├── TestCompleteSystem.mq5      # Full system integration test
│   │   ├── TestTradingFlow.mq5         # Trading flow integration test
│   │   ├── TestSignalProcessing.mq5    # Signal processing integration
│   │   └── TestRiskIntegration.mq5     # Risk management integration
│   │
│   ├── BacktestSuites/                 # Backtesting test suites
│   │   ├── TrendingMarkets/
│   │   │   ├── StrongUptrend.mq5       # Strong uptrend backtest
│   │   │   ├── StrongDowntrend.mq5     # Strong downtrend backtest
│   │   │   └── WeakTrend.mq5           # Weak trend backtest
│   │   ├── RangingMarkets/
│   │   │   ├── TightRange.mq5          # Tight range backtest
│   │   │   ├── WideRange.mq5           # Wide range backtest
│   │   │   └── VolatileRange.mq5       # Volatile range backtest
│   │   └── StressTesting/
│   │       ├── HighVolatility.mq5      # High volatility stress test
│   │       ├── NewsEvents.mq5          # News event stress test
│   │       └── ExtremeConditions.mq5   # Extreme market conditions
│   │
│   ├── TestData/                       # Test data files
│   │   ├── HistoricalData/
│   │   │   ├── EURUSD_M1_2023.csv      # Historical tick data
│   │   │   ├── GBPUSD_H1_2023.csv      # Historical hourly data
│   │   │   └── USDJPY_D1_2023.csv      # Historical daily data
│   │   ├── MockData/
│   │   │   ├── TrendingScenario.json   # Trending market mock data
│   │   │   ├── RangingScenario.json    # Ranging market mock data
│   │   │   └── VolatileScenario.json   # Volatile market mock data
│   │   └── Benchmarks/
│   │       ├── ExpectedResults.json    # Expected test results
│   │       └── PerformanceTargets.json # Performance benchmarks
│   │
│   └── Reports/                        # Test result reports
│       ├── UnitTestResults/            # Unit test reports
│       ├── IntegrationTestResults/     # Integration test reports
│       ├── BacktestResults/            # Backtest reports
│       └── PerformanceReports/         # Performance analysis reports
│
├── Config/                             # Configuration files
│   ├── Development/
│   │   ├── debug.ini                   # Debug configuration
│   │   ├── logging.ini                 # Logging configuration
│   │   └── testing.ini                 # Testing configuration
│   ├── Production/
│   │   ├── live.ini                    # Live trading configuration
│   │   ├── demo.ini                    # Demo trading configuration
│   │   └── optimization.ini            # Optimization configuration
│   └── Templates/
│       ├── parameter_template.set      # Parameter template
│       ├── backtest_template.ini       # Backtest template
│       └── optimization_template.ini   # Optimization template
│
├── Tools/                              # Development and deployment tools
│   ├── Build/
│   │   ├── build.bat                   # Windows build script
│   │   ├── build.sh                    # Linux build script
│   │   ├── compile.mq5                 # Compilation script
│   │   └── package.mq5                 # Packaging script
│   ├── Deploy/
│   │   ├── deploy.bat                  # Deployment script
│   │   ├── install.mq5                 # Installation script
│   │   └── uninstall.mq5               # Uninstallation script
│   ├── Optimization/
│   │   ├── genetic_optimizer.mq5       # Genetic algorithm optimizer
│   │   ├── grid_optimizer.mq5          # Grid search optimizer
│   │   └── parameter_scanner.mq5       # Parameter range scanner
│   └── Analysis/
│       ├── performance_analyzer.py     # Python performance analysis
│       ├── trade_analyzer.py           # Python trade analysis
│       ├── risk_analyzer.py            # Python risk analysis
│       └── report_generator.py         # Python report generator
│
├── Data/                               # Data storage directory
│   ├── Logs/                           # Log files
│   │   ├── EA/                         # EA log files
│   │   ├── Tests/                      # Test log files
│   │   └── Performance/                # Performance log files
│   ├── Exports/                        # Exported data
│   │   ├── Trades/                     # Trade export files
│   │   ├── Performance/                # Performance export files
│   │   └── Reports/                    # Generated reports
│   ├── Backups/                        # Backup files
│   │   ├── Parameters/                 # Parameter backups
│   │   ├── Code/                       # Code backups
│   │   └── Data/                       # Data backups
│   └── Cache/                          # Temporary cache files
│       ├── Indicators/                 # Indicator cache
│       ├── Calculations/               # Calculation cache
│       └── Optimization/               # Optimization cache
│
├── Examples/                           # Example implementations
│   ├── BasicSetup/
│   │   ├── SimpleGrid.mq5              # Basic grid EA example
│   │   ├── BasicSignals.mq5            # Basic signal example
│   │   └── BasicRisk.mq5               # Basic risk management
│   ├── AdvancedSetup/
│   │   ├── MultiTimeframe.mq5          # Multi-timeframe example
│   │   ├── MultiCurrency.mq5           # Multi-currency example
│   │   └── AdaptiveParameters.mq5      # Adaptive parameter example
│   └── CustomImplementations/
│       ├── CustomSignal.mq5            # Custom signal implementation
│       ├── CustomFilter.mq5            # Custom filter implementation
│       └── CustomRisk.mq5              # Custom risk implementation
│
└── Releases/                           # Release packages
    ├── v1.0.0/
    │   ├── AdvancedGridEA_v1.0.0.ex5   # Compiled EA
    │   ├── Indicators/                  # Compiled indicators
    │   ├── Documentation/               # Release documentation
    │   └── Examples/                    # Release examples
    ├── v1.1.0/
    └── Latest/                         # Latest stable release
        ├── AdvancedGridEA_Latest.ex5
        ├── INSTALL.md
        ├── QUICKSTART.md
        └── CHANGELOG.md
```

## File Naming Conventions

### MQL5 File Naming Standards

#### Expert Advisors
```
Format: [ProjectName][Version].mq5
Examples:
- AdvancedGridEA.mq5          # Main EA file
- AdvancedGridEA_v2.mq5       # Versioned EA file
- AdvancedGridEA_Demo.mq5     # Demo version
- AdvancedGridEA_Lite.mq5     # Lite version
```

#### Header Files
```
Format: [ComponentName].mqh
Examples:
- PositionManager.mqh         # Position management component
- SignalGenerator.mqh         # Signal generation component
- RiskManager.mqh             # Risk management component
- TradingEnums.mqh            # Trading enumerations
```

#### Indicators
```
Format: [ProjectName]_[IndicatorName].mq5
Examples:
- AdvancedGridEA_GridLevels.mq5      # Grid levels indicator
- AdvancedGridEA_SignalStrength.mq5  # Signal strength indicator
- AdvancedGridEA_RiskMeter.mq5       # Risk meter indicator
```

#### Scripts
```
Format: [ProjectName]_[ScriptPurpose].mq5
Examples:
- AdvancedGridEA_Optimizer.mq5       # Parameter optimizer script
- AdvancedGridEA_Analyzer.mq5        # Performance analyzer script
- AdvancedGridEA_Installer.mq5       # Installation script
```

#### Test Files
```
Format: Test[ComponentName].mq5
Examples:
- TestPositionManager.mq5     # Position manager unit tests
- TestSignalGenerator.mq5     # Signal generator unit tests
- TestCompleteSystem.mq5      # Integration tests
```

#### Configuration Files
```
Format: [environment]_[purpose].ini or [purpose].set
Examples:
- production_live.ini         # Live trading configuration
- development_debug.ini       # Debug configuration
- Conservative.set            # Conservative parameter preset
- Aggressive.set              # Aggressive parameter preset
```

### Class and Function Naming

#### Class Names
```cpp
// Use PascalCase with descriptive prefixes
class CAdvancedGridEA          // Main EA class
class CPositionManager         // Position management
class CSignalGenerator         // Signal generation
class CRiskManager            // Risk management
class CLogger                 // Logging utility
class CParameterValidator     // Parameter validation

// Interface classes use 'I' prefix
interface ISignalProvider     // Signal provider interface
interface IFilter             // Filter interface
interface IRiskManager        // Risk manager interface
```

#### Function Names
```cpp
// Use PascalCase for public methods
bool Initialize()             // Initialization method
bool ProcessSignals()         // Signal processing
bool ExecuteTrade()           // Trade execution
void UpdatePerformance()      // Performance update

// Use camelCase for private methods
bool validateParameters()     // Private validation
void calculateMetrics()       // Private calculation
bool checkRiskLimits()       // Private risk check
```

#### Variable Names
```cpp
// Use camelCase for local variables
double currentPrice;          // Current market price
int totalTrades;             // Total number of trades
bool isInitialized;          // Initialization status

// Use m_ prefix for member variables
double m_gridSpacing;        // Member: grid spacing
int m_maxLevels;            // Member: maximum levels
bool m_isActive;            // Member: active status

// Use g_ prefix for global variables
CAdvancedGridEA* g_ea;      // Global: EA instance
CLogger* g_logger;          // Global: logger instance
```

#### Constants and Enums
```cpp
// Use UPPER_CASE for constants
#define MAX_GRID_LEVELS 50
#define DEFAULT_LOT_SIZE 0.01
#define MAGIC_NUMBER_BASE 1000

// Use descriptive enum names
enum ENUM_TRADE_DIRECTION
{
    TRADE_DIRECTION_BUY,
    TRADE_DIRECTION_SELL,
    TRADE_DIRECTION_BOTH
};

enum ENUM_SIGNAL_TYPE
{
    SIGNAL_NONE,
    SIGNAL_BUY,
    SIGNAL_SELL,
    SIGNAL_CLOSE_BUY,
    SIGNAL_CLOSE_SELL
};
```

## Version Control Strategies

### Git Repository Structure

#### Branch Strategy
```
main                          # Production-ready code
├── develop                   # Development integration branch
├── feature/                  # Feature development branches
│   ├── feature/grid-logic    # Grid trading implementation
│   ├── feature/ma-filter     # Moving average filter
│   ├── feature/risk-mgmt     # Risk management enhancement
│   └── feature/performance   # Performance optimization
├── release/                  # Release preparation branches
│   ├── release/v1.0.0        # Version 1.0.0 release
│   ├── release/v1.1.0        # Version 1.1.0 release
│   └── release/v2.0.0        # Version 2.0.0 release
├── hotfix/                   # Critical bug fixes
│   ├── hotfix/order-bug      # Order execution bug fix
│   └── hotfix/memory-leak    # Memory leak fix
└── experimental/             # Experimental features
    ├── experimental/ml-signals # Machine learning signals
    └── experimental/multi-tf   # Multi-timeframe analysis
```

#### Commit Message Convention
```
Format: <type>(<scope>): <description>

Types:
- feat: New feature
- fix: Bug fix
- docs: Documentation changes
- style: Code style changes
- refactor: Code refactoring
- test: Test additions/modifications
- chore: Maintenance tasks

Examples:
feat(grid): implement martingale position sizing
fix(signals): correct MA filter calculation
docs(readme): update installation instructions
test(risk): add risk manager unit tests
refactor(core): optimize position management
style(format): apply consistent code formatting
chore(build): update build scripts
```

#### .gitignore Configuration
```gitignore
# MQL5 compiled files
*.ex5
*.ex4

# MetaEditor temporary files
*.tmp
*.bak
*~

# Log files
*.log
Logs/
Data/Logs/

# Cache and temporary files
Cache/
*.cache
Temp/

# Test results
Tests/Reports/
TestResults/

# IDE files
.vscode/
.idea/
*.suo
*.user

# OS generated files
.DS_Store
.DS_Store?
._*
.Spotlight-V100
.Trashes
ehthumbs.db
Thumbs.db

# Build artifacts
Build/Output/
Releases/Temp/

# Configuration files with sensitive data
Config/Production/live.ini
Config/Production/api_keys.ini

# Large data files
*.csv
*.json
Data/HistoricalData/
Data/Exports/

# Backup files
*.backup
Backups/
```

#### Git Hooks Setup
```bash
#!/bin/sh
# pre-commit hook for code quality checks

# Check for MQL5 syntax errors
echo "Checking MQL5 syntax..."
find Source/ -name "*.mq5" -o -name "*.mqh" | while read file; do
    # Add syntax checking logic here
    echo "Checking $file"
done

# Run unit tests
echo "Running unit tests..."
# Add test execution logic here

# Check code formatting
echo "Checking code formatting..."
# Add formatting check logic here

# Check for TODO/FIXME comments in production code
if git diff --cached --name-only | grep -E "\.(mq5|mqh)$" | xargs grep -l "TODO\|FIXME" > /dev/null; then
    echo "Warning: TODO/FIXME comments found in staged files"
fi

echo "Pre-commit checks completed"
```

### Release Management

#### Semantic Versioning
```
Format: MAJOR.MINOR.PATCH

MAJOR: Incompatible API changes
MINOR: Backward-compatible functionality additions
PATCH: Backward-compatible bug fixes

Examples:
v1.0.0 - Initial release
v1.0.1 - Bug fix release
v1.1.0 - New feature release
v2.0.0 - Major version with breaking changes

Pre-release versions:
v1.1.0-alpha.1 - Alpha release
v1.1.0-beta.1  - Beta release
v1.1.0-rc.1    - Release candidate
```

#### Release Process
```
1. Feature Development
   ├── Create feature branch from develop
   ├── Implement feature
   ├── Write tests
   ├── Update documentation
   └── Merge to develop

2. Release Preparation
   ├── Create release branch from develop
   ├── Update version numbers
   ├── Run full test suite
   ├── Generate release notes
   ├── Create release documentation
   └── Tag release

3. Release Deployment
   ├── Merge release branch to main
   ├── Deploy to production
   ├── Create GitHub release
   ├── Update package repositories
   └── Notify users

4. Post-Release
   ├── Merge main back to develop
   ├── Delete release branch
   ├── Monitor for issues
   └── Plan next release
```

## Documentation Standards

### Code Documentation

#### Header Documentation Template
```cpp
//+------------------------------------------------------------------+
//|                                           AdvancedGridEA.mq5    |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Expert Advisor: Advanced Grid Trading System                    |
//| Version: 1.0.0                                                  |
//| Author: Development Team                                         |
//| Created: 2025-01-01                                             |
//| Modified: 2025-01-15                                            |
//|                                                                  |
//| Description:                                                     |
//| Sophisticated grid trading EA with martingale position sizing,  |
//| advanced filtering systems, and comprehensive risk management.  |
//|                                                                  |
//| Features:                                                        |
//| - Multi-level grid trading with configurable spacing            |
//| - Martingale and anti-martingale position sizing               |
//| - Moving average and candlestick pattern filtering             |
//| - Comprehensive risk management and drawdown protection        |
//| - Real-time performance monitoring and reporting               |
//|                                                                  |
//| Dependencies:                                                    |
//| - MQL5 Standard Library                                         |
//| - Custom trading framework                                       |
//| - Advanced signal processing library                            |
//+------------------------------------------------------------------+
```

#### Function Documentation Template
```cpp
//+------------------------------------------------------------------+
//| Calculate optimal lot size based on risk parameters             |
//|                                                                  |
//| Parameters:                                                      |
//|   accountBalance - Current account balance                       |
//|   riskPercent    - Risk percentage per trade (0.0-100.0)       |
//|   stopLossPoints - Stop loss distance in points                 |
//|   currentLevel   - Current grid level (0-based)                |
//|                                                                  |
//| Returns:                                                         |
//|   double - Calculated lot size, normalized to broker specs      |
//|                                                                  |
//| Notes:                                                           |
//|   - Applies martingale multiplier based on current level        |
//|   - Respects minimum and maximum lot size limits                |
//|   - Includes randomization if enabled in parameters             |
//|   - Validates against available margin                          |
//|                                                                  |
//| Example:                                                         |
//|   double lotSize = CalculateLotSize(10000.0, 2.0, 50, 0);      |
//|   // Returns appropriate lot size for 2% risk on $10,000        |
//+------------------------------------------------------------------+
double CalculateLotSize(double accountBalance, double riskPercent, 
                       int stopLossPoints, int currentLevel)
{
    // Implementation here...
}
```

#### Class Documentation Template
```cpp
//+------------------------------------------------------------------+
//| Position Manager Class                                           |
//|                                                                  |
//| Purpose:                                                         |
//|   Manages grid trading positions including opening, closing,    |
//|   and modification of trades. Handles position tracking,        |
//|   grid level management, and position sizing calculations.      |
//|                                                                  |
//| Key Features:                                                    |
//|   - Multi-level grid position management                        |
//|   - Martingale and anti-martingale position sizing             |
//|   - Automatic grid level calculation and spacing               |
//|   - Position risk monitoring and validation                     |
//|   - Real-time position tracking and reporting                  |
//|                                                                  |
//| Usage:                                                           |
//|   CPositionManager* pm = new CPositionManager(logger, trade);   |
//|   pm.Initialize();                                              |
//|   pm.OpenGridPosition(ORDER_TYPE_BUY, currentPrice);           |
//|   pm.ManagePositions();                                         |
//|                                                                  |
//| Dependencies:                                                    |
//|   - CLogger for logging operations                              |
//|   - CTrade for trade execution                                  |
//|   - Risk management parameters from global settings            |
//+------------------------------------------------------------------+
class CPositionManager
{
    // Class implementation...
};
```

### API Documentation

#### Parameter Documentation Format
```markdown
## Parameter Reference

### Basic Settings

#### Magic Number
- **Type**: `int`
- **Default**: `1000`
- **Range**: `1000-99999`
- **Description**: Unique identifier for orders placed by this EA instance
- **Usage**: Used to distinguish orders from other EAs or manual trades
- **Validation**: Must be unique across all EAs on the same account
- **Example**: `1234`

#### Starting Lot Size Type
- **Type**: `ENUM_LOT_TYPE`
- **Default**: `LOT_TYPE_FIXED`
- **Options**: 
  - `LOT_TYPE_FIXED`: Fixed lot size
  - `LOT_TYPE_RISK_BASED`: Risk-based calculation
  - `LOT_TYPE_BALANCE_PERCENT`: Percentage of balance
- **Description**: Determines how initial position size is calculated
- **Dependencies**: Works with `LS Amount` parameter
- **Example**: `LOT_TYPE_RISK_BASED`
```

### User Documentation

#### Installation Guide Template
```markdown
# Installation Guide

## Prerequisites
- MetaTrader 5 platform (build 3000 or higher)
- Active trading account (demo or live)
- Minimum 4GB RAM
- Stable internet connection

## Installation Steps

### 1. Download Files
1. Download the latest release package
2. Extract files to a temporary directory
3. Verify file integrity using provided checksums

### 2. Install EA Files
1. Open MetaTrader 5
2. Go to File → Open Data Folder
3. Navigate to MQL5/Experts/
4. Copy AdvancedGridEA.ex5 to this directory
5. Copy Include files to MQL5/Include/
6. Copy Indicators to MQL5/Indicators/

### 3. Install Indicators (Optional)
1. Navigate to MQL5/Indicators/
2. Copy indicator files (.ex5)
3. Restart MetaTrader 5

### 4. Verify Installation
1. Open Navigator window (Ctrl+N)
2. Expand Expert Advisors section
3. Verify AdvancedGridEA appears in the list
4. Check for any error messages in the Journal tab

## Configuration

### 1. Basic Setup
1. Drag AdvancedGridEA onto a chart
2. Configure basic parameters:
   - Magic Number (unique value)
   - Starting Lot Size
   - Maximum Levels
   - Grid Spacing
3. Enable "Allow live trading"
4. Click OK to start

### 2. Advanced Configuration
1. Load appropriate preset file:
   - Conservative.set for low-risk trading
   - Aggressive.set for high-risk trading
   - Trending.set for trending markets
   - Ranging.set for ranging markets
2. Adjust parameters based on market conditions
3. Test configuration on demo account first

## Troubleshooting

### Common Issues
1. **EA not appearing in Navigator**
   - Solution: Restart MetaTrader 5, check file permissions

2. **"Expert Advisors disabled" message**
   - Solution: Enable Auto Trading button in toolbar

3. **No trades being placed**
   - Solution: Check trading permissions, verify parameters

4. **High memory usage**
   - Solution: Reduce maximum levels, optimize parameters
```

## Deployment Procedures

### Development Environment Setup

#### Local Development Setup
```bash
# 1. Clone repository
git clone https://github.com/company/AdvancedGridEA.git
cd AdvancedGridEA

# 2. Setup development environment
mkdir -p ~/MetaTrader5/MQL5/Experts/AdvancedGridEA
mkdir -p ~/MetaTrader5/MQL5/Include/AdvancedGridEA
mkdir -p ~/MetaTrader5/MQL5/Indicators/AdvancedGridEA

# 3. Create symbolic links for development
ln -s $(pwd)/Source/Experts/AdvancedGridEA/* ~/MetaTrader5/MQL5/Experts/AdvancedGridEA/
ln -s $(pwd)/Source/Include/AdvancedGridEA/* ~/MetaTrader5/MQL5/Include/AdvancedGridEA/
ln -s $(pwd)/Source/Indicators/AdvancedGridEA/* ~/MetaTrader5/MQL5/Indicators/AdvancedGridEA/

# 4. Setup testing environment
cp Config/Development/* ~/MetaTrader5/MQL5/Files/
cp Tests/TestData/* ~/MetaTrader5/MQL5/Files/TestData/

# 5. Install dependencies
# Copy MQLUnit framework
cp -r Source/Include/ThirdParty/MQLUnit/* ~/MetaTrader5/MQL5/Include/
```

#### Build Process
```mql5
//+------------------------------------------------------------------+
//| Build Script for Advanced Grid EA                               |
//+------------------------------------------------------------------+
#property script_show_inputs

input string BuildVersion = "1.0.0";        // Build version
input bool   IncludeDebugInfo = false;      // Include debug information
input bool   OptimizeCode = true;           // Enable code optimization
input bool   CreatePackage = true;          // Create deployment package

//+------------------------------------------------------------------+
//| Script start function                                           |
//+------------------------------------------------------------------+
void OnStart()
{
    Print("Starting build process for version: " + BuildVersion);
    
    // 1. Validate source files
    if(!ValidateSourceFiles())
    {
        Print("ERROR: Source file validation failed");
        return;
    }
    
    // 2. Run unit tests
    if(!RunUnitTests())
    {
        Print("ERROR: Unit tests failed");
        return;
    }
    
    // 3. Compile main EA
    if(!CompileEA())
    {
        Print("ERROR: EA compilation failed");
        return;
    }
    
    // 4. Compile indicators
    if(!CompileIndicators())
    {
        Print("ERROR: Indicator compilation failed");
        return;
    }
    
    // 5. Create documentation
    if(!GenerateDocumentation())
    {
        Print("WARNING: Documentation generation failed");
    }
    
    // 6. Create deployment package
    if(CreatePackage && !CreateDeploymentPackage())
    {
        Print("ERROR: Package creation failed");
        return;
    }
    
    Print("Build completed successfully for version: " + BuildVersion);
}

//+------------------------------------------------------------------+
//| Validate all source files                                       |
//+------------------------------------------------------------------+
bool ValidateSourceFiles()
{
    string files[] = {
        "Source/Experts/AdvancedGridEA/AdvancedGridEA.mq5",
        "Source/Include/AdvancedGridEA/Core/PositionManager.mqh",
        "Source/Include/AdvancedGridEA/Core/SignalGenerator.mqh",
        "Source/Include/AdvancedGridEA/Core/RiskManager.mqh"
    };
    
    for(int i = 0; i < ArraySize(files); i++)
    {
        if(!FileIsExist(files[i]))
        {
            Print("ERROR: Missing file: " + files[i]);
            return false;
        }
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Run unit test suite                                             |
//+------------------------------------------------------------------+
bool RunUnitTests()
{
    // Execute unit test runner
    string testCommand = "Tests/UnitTests/Framework/TestRunner.ex5";
    
    // This would typically call external test runner
    // For now, we'll simulate the test execution
    Print("Running unit tests...");
    
    // In a real implementation, this would:
    // 1. Execute all unit tests
    // 2. Collect results
    // 3. Generate test report
    // 4. Return success/failure status
    
    return true; // Assume tests pass for this example
}
```

### Production Deployment

#### Deployment Checklist
```markdown
# Production Deployment Checklist

## Pre-Deployment
- [ ] All unit tests passing
- [ ] Integration tests completed
- [ ] Performance benchmarks met
- [ ] Security review completed
- [ ] Documentation updated
- [ ] Version number incremented
- [ ] Release notes prepared
- [ ] Backup of current production version

## Deployment Steps
- [ ] Deploy to staging environment
- [ ] Run smoke tests on staging
- [ ] Deploy to production environment
- [ ] Verify EA loads correctly
- [ ] Check all parameters are valid
- [ ] Verify trading permissions
- [ ] Monitor initial performance
- [ ] Update monitoring dashboards

## Post-Deployment
- [ ] Monitor for 24 hours
- [ ] Check error logs
- [ ] Verify performance metrics
- [ ] Confirm risk limits working
- [ ] Update user documentation
- [ ] Notify users of new version
- [ ] Archive old version
- [ ] Update change log

## Rollback Plan
- [ ] Identify rollback triggers
- [ ] Prepare rollback procedure
- [ ] Test rollback process
- [ ] Document rollback steps
- [ ] Assign rollback responsibilities
```

#### Automated Deployment Script
```bash
#!/bin/bash
# Production deployment script for Advanced Grid EA

set -e  # Exit on any error

# Configuration
VERSION=$1
ENVIRONMENT=$2
BACKUP_DIR="/backups/AdvancedGridEA"
DEPLOY_DIR="/production/MetaTrader5/MQL5"
LOG_FILE="/logs/deployment_$(date +%Y%m%d_%H%M%S).log"

# Logging function
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Validation
if [ -z "$VERSION" ] || [ -z "$ENVIRONMENT" ]; then
    echo "Usage: $0 <version> <environment>"
    echo "Example: $0 1.0.0 production"
    exit 1
fi

log "Starting deployment of AdvancedGridEA v$VERSION to $ENVIRONMENT"

# Create backup
log "Creating backup of current version..."
mkdir -p "$BACKUP_DIR/$(date +%Y%m%d_%H%M%S)"
cp -r "$DEPLOY_DIR/Experts/AdvancedGridEA" "$BACKUP_DIR/$(date +%Y%m%d_%H%M%S)/"

# Deploy new version
log "Deploying new version..."
cp "Releases/v$VERSION/AdvancedGridEA_v$VERSION.ex5" "$DEPLOY_DIR/Experts/AdvancedGridEA/"
cp -r "Releases/v$VERSION/Include/" "$DEPLOY_DIR/Include/"
cp -r "Releases/v$VERSION/Indicators/" "$DEPLOY_DIR/Indicators/"

# Verify deployment
log "Verifying deployment..."
if [ ! -f "$DEPLOY_DIR/Experts/AdvancedGridEA/AdvancedGridEA_v$VERSION.ex5" ]; then
    log "ERROR: Deployment verification failed"
    exit 1
fi

# Update configuration
log "Updating configuration..."
cp "Config/Production/$ENVIRONMENT.ini" "$DEPLOY_DIR/Files/"

# Restart services if needed
if [ "$ENVIRONMENT" = "production" ]; then
    log "Restarting MetaTrader 5 services..."
    # Add service restart commands here
fi

log "Deployment completed successfully"
log "Version $VERSION is now active in $ENVIRONMENT environment"

# Send notification
log "Sending deployment notification..."
# Add notification logic here (email, Slack, etc.)

log "Deployment process finished"
```

This comprehensive project structure provides a robust foundation for developing, testing, and deploying the Advanced Grid EA with proper organization, documentation, and deployment procedures that ensure maintainable and scalable development practices.

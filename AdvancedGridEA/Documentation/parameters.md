# MetaTrader 5 Expert Advisor - Comprehensive Parameter Documentation

## Overview
This document provides complete parameter specifications for a sophisticated MetaTrader 5 Expert Advisor designed for trend-following and swing trading strategies. The EA incorporates advanced entry/exit logic, risk management, and filtering mechanisms.

## Parameter Structure
Each parameter includes:
- **Name**: Variable identifier in MQL5
- **Value**: Current/default setting
- **Start**: Initial optimization value
- **Type**: MQL5 data type
- **Category**: Functional grouping
- **Detailed Explanation**: Purpose, impact, and optimization guidance

---

## 1. BASIC SETTINGS

### Core Strategy Parameters

| Name | Value | Start | Type | Detailed Explanation |
|------|-------|-------|------|---------------------|
| **Randomize Strategy** | false | false | bool | **Purpose**: Enables randomization of entry signals to reduce overfitting and improve robustness across different market conditions. **Trading Impact**: When enabled, introduces controlled randomness to prevent curve-fitting to historical data. **Optimization**: Keep false for consistent backtesting, enable for forward testing robustness. **Dependencies**: Affects all entry logic parameters. **MQL5 Type**: `input bool` |
| **Strategy Name** | - | - | string | **Purpose**: Identifier for the trading strategy variant being used. **Trading Impact**: Used for logging, reporting, and strategy identification in multi-strategy environments. **Optimization**: Not optimizable, used for documentation. **Dependencies**: None. **MQL5 Type**: `input string` |
| **Magic Number** | - | - | int | **Purpose**: Unique identifier for orders placed by this EA instance. **Trading Impact**: Critical for order management, prevents conflicts with other EAs or manual trades. **Optimization**: Use unique values (1000-9999 range recommended). **Dependencies**: Essential for all order management functions. **MQL5 Type**: `input int` || **Allow Trade Direction** | Both | Buy Only | ENUM_TRADE_DIRECTION | **Purpose**: Controls which trade directions are permitted (Buy, Sell, or Both). **Trading Impact**: Fundamental strategy constraint affecting all entry logic. **Optimization**: Test all three options during optimization. **Dependencies**: Affects all entry and exit parameters. **MQL5 Type**: `input ENUM_TRADE_DIRECTION` |
| **Starting Lot Size Type** | Fixed | Fixed | ENUM_LOT_TYPE | **Purpose**: Determines how initial position size is calculated (Fixed, Risk-based, Balance percentage). **Trading Impact**: Core risk management parameter affecting position sizing. **Optimization**: Compare Fixed vs Risk-based performance. **Dependencies**: Interacts with LS Amount and risk parameters. **MQL5 Type**: `input ENUM_LOT_TYPE` |
| **LS Amount** | 0.01 | 0.01 | double | **Purpose**: Base lot size or risk percentage depending on Starting Lot Size Type. **Trading Impact**: Directly controls position size and risk exposure. **Optimization**: Range 0.01-1.0 for fixed lots, 1-10 for risk percentage. **Dependencies**: Works with Starting Lot Size Type and account balance. **MQL5 Type**: `input double` |
| **Randomize LS Amount** | false | false | bool | **Purpose**: Adds randomization to lot size calculations to improve robustness. **Trading Impact**: Introduces controlled variation in position sizing. **Optimization**: Test both true/false for forward testing. **Dependencies**: Modifies LS Amount behavior. **MQL5 Type**: `input bool` |
| **Max LS Offset (%)** | 10 | 10 | int | **Purpose**: Maximum percentage deviation when randomizing lot sizes. **Trading Impact**: Controls the range of lot size variation. **Optimization**: Range 5-25% for reasonable variation. **Dependencies**: Only active when Randomize LS Amount is true. **MQL5 Type**: `input int` |
| **Auto-Scale** | false | false | bool | **Purpose**: Enables automatic scaling of lot sizes based on account balance growth. **Trading Impact**: Allows position sizes to grow with account equity. **Optimization**: Compare performance with/without auto-scaling. **Dependencies**: Interacts with Per Cash Amount parameter. **MQL5 Type**: `input bool` |
| **Per Cash Amount** | 1000.0 | 1000.0 | double | **Purpose**: Account balance increment for auto-scaling lot size increases. **Trading Impact**: Determines how aggressively lot sizes scale with account growth. **Optimization**: Range 500-5000 based on account size. **Dependencies**: Only relevant when Auto-Scale is enabled. **MQL5 Type**: `input double` |

### Position Management Parameters

| Name | Value | Start | Type | Detailed Explanation |
|------|-------|-------|------|---------------------|
| **LS Multiplier** | 1.5 | 1.5 | double | **Purpose**: Multiplier for subsequent position sizes in martingale or averaging strategies. **Trading Impact**: Controls position size progression in multi-position strategies. **Optimization**: Range 1.1-3.0, higher values increase risk exponentially. **Dependencies**: Critical for grid/martingale strategies. **MQL5 Type**: `input double` |
| **LS Multiplier Interval** | 1 | 1 | int | **Purpose**: Number of positions before applying the lot size multiplier. **Trading Impact**: Controls frequency of position size increases. **Optimization**: Range 1-5 positions. **Dependencies**: Works with LS Multiplier for position progression. **MQL5 Type**: `input int` |
| **Max Lot Size** | 1000.0 | 1000.0 | double | **Purpose**: Maximum allowed lot size to prevent excessive risk exposure. **Trading Impact**: Critical risk management constraint. **Optimization**: Set based on account size and risk tolerance. **Dependencies**: Overrides all other lot size calculations. **MQL5 Type**: `input double` |
| **Pip Size Type** | Stacked | Dynamic | ENUM_PIP_SIZE | **Purpose**: Method for calculating pip values (Fixed, Dynamic, Stacked). **Trading Impact**: Affects profit/loss calculations and position spacing. **Optimization**: Test different methods for accuracy. **Dependencies**: Influences all pip-based calculations. **MQL5 Type**: `input ENUM_PIP_SIZE` |
| **PS Direction** | Both | Countdown | ENUM_PS_DIRECTION | **Purpose**: Direction for position stacking or grid placement. **Trading Impact**: Controls how multiple positions are arranged. **Optimization**: Test Both vs directional stacking. **Dependencies**: Affects grid and averaging strategies. **MQL5 Type**: `input ENUM_PS_DIRECTION` |
| **PS Amount** | 21.0 | 21.0 | double | **Purpose**: Distance in pips between stacked positions. **Trading Impact**: Controls position density in grid strategies. **Optimization**: Range 10-100 pips based on volatility. **Dependencies**: Critical for grid spacing calculations. **MQL5 Type**: `input double` |
| **PS Multiplier** | 1.0 | 1.0 | double | **Purpose**: Multiplier for position spacing distances. **Trading Impact**: Allows dynamic adjustment of grid spacing. **Optimization**: Range 0.5-2.0 for spacing variation. **Dependencies**: Modifies PS Amount calculations. **MQL5 Type**: `input double` |
| **Max Levels** | 12 | 12 | int | **Purpose**: Maximum number of grid levels or stacked positions allowed. **Trading Impact**: Limits maximum exposure in grid strategies. **Optimization**: Range 3-20 based on risk tolerance. **Dependencies**: Critical constraint for all multi-position strategies. **MQL5 Type**: `input int` |

---

## 2. ENTRY SETTINGS

### Signal Generation Parameters

| Name | Value | Start | Type | Detailed Explanation |
|------|-------|-------|------|---------------------|
| **Invert Entry Direction** | false | false | bool | **Purpose**: Reverses all entry signals (buy becomes sell, sell becomes buy). **Trading Impact**: Fundamental strategy modification for contrarian approaches. **Optimization**: Test both orientations during development. **Dependencies**: Affects all entry logic and signal interpretation. **MQL5 Type**: `input bool` |
| **Use Entry Delay** | false | false | bool | **Purpose**: Introduces delay between signal generation and order execution. **Trading Impact**: Can improve entry timing by avoiding false signals. **Optimization**: Test with/without delay for signal quality. **Dependencies**: Works with Randomize Delay parameter. **MQL5 Type**: `input bool` |
| **Randomize Delay** | false | false | bool | **Purpose**: Adds randomization to entry delay timing. **Trading Impact**: Reduces predictability and improves robustness. **Optimization**: Test for forward testing improvements. **Dependencies**: Only active when Use Entry Delay is enabled. **MQL5 Type**: `input bool` |
| **Max Delay (sec)** | 5 | 5 | int | **Purpose**: Maximum delay in seconds before executing entry orders. **Trading Impact**: Controls maximum wait time for entry execution. **Optimization**: Range 1-30 seconds based on timeframe. **Dependencies**: Upper limit for delay randomization. **MQL5 Type**: `input int` |

### Directional Bias Parameters

| Name | Value | Start | Type | Detailed Explanation |
|------|-------|-------|------|---------------------|
| **Use Bi-Directional Mode** | false | false | bool | **Purpose**: Enables simultaneous long and short position management. **Trading Impact**: Allows hedging strategies and market-neutral approaches. **Optimization**: Compare with unidirectional trading. **Dependencies**: Affects position management and risk calculations. **MQL5 Type**: `input bool` |
| **Use Candlestick Filter** | false | false | bool | **Purpose**: Applies candlestick pattern filtering to entry signals. **Trading Impact**: Improves signal quality by requiring specific candle formations. **Optimization**: Test impact on win rate and signal frequency. **Dependencies**: Requires candlestick pattern recognition logic. **MQL5 Type**: `input bool` |### Order Management Parameters

| Name | Value | Start | Type | Detailed Explanation |
|------|-------|-------|------|---------------------|
| **CSF Start (hour)** | 1 | 1 | int | **Purpose**: Starting hour for Candlestick Filter activation. **Trading Impact**: Limits pattern recognition to specific time windows. **Optimization**: Align with high-volatility periods. **Dependencies**: Only relevant when Use Candlestick Filter is enabled. **MQL5 Type**: `input int` |
| **CSF Timeframe** | current | current | ENUM_TIMEFRAMES | **Purpose**: Timeframe for candlestick pattern analysis. **Trading Impact**: Determines the time horizon for pattern recognition. **Optimization**: Test multiple timeframes for best results. **Dependencies**: Must align with EA's main timeframe. **MQL5 Type**: `input ENUM_TIMEFRAMES` |
| **CSF Type** | All Trades | Start Trades | ENUM_CSF_TYPE | **Purpose**: Scope of candlestick filter application (all trades vs initial trades only). **Trading Impact**: Controls when pattern filtering is applied. **Optimization**: Test both options for signal quality. **Dependencies**: Affects filter application logic. **MQL5 Type**: `input ENUM_CSF_TYPE` |

### Technical Analysis Parameters

| Name | Value | Start | Type | Detailed Explanation |
|------|-------|-------|------|---------------------|
| **Min Time Between CS Trades (min)** | 5 | 5 | int | **Purpose**: Minimum time interval between candlestick-filtered trades. **Trading Impact**: Prevents over-trading on rapid signal generation. **Optimization**: Range 1-60 minutes based on timeframe. **Dependencies**: Works with candlestick filter timing. **MQL5 Type**: `input int` |
| **Use Ghost Trades** | false | false | bool | **Purpose**: Enables virtual trade tracking for strategy analysis without real execution. **Trading Impact**: Allows strategy testing without capital risk. **Optimization**: Use for strategy development and validation. **Dependencies**: Separate from live trading logic. **MQL5 Type**: `input bool` |
| **GT Pip Step** | 21 | 21 | int | **Purpose**: Pip distance for ghost trade placement and tracking. **Trading Impact**: Controls virtual position spacing for analysis. **Optimization**: Match with real trading parameters. **Dependencies**: Only relevant for ghost trade analysis. **MQL5 Type**: `input int` |
| **GT TP** | 34 | 34 | int | **Purpose**: Take profit distance in pips for ghost trades. **Trading Impact**: Sets profit targets for virtual position analysis. **Optimization**: Align with actual TP settings. **Dependencies**: Used in ghost trade profit calculations. **MQL5 Type**: `input int` |
| **GT Levels** | 6 | 6 | int | **Purpose**: Number of ghost trade levels for virtual grid analysis. **Trading Impact**: Controls depth of virtual position analysis. **Optimization**: Match with Max Levels parameter. **Dependencies**: Determines ghost trade grid size. **MQL5 Type**: `input int` |
| **GT Entry Direction** | Counter Trend | Trend | ENUM_GT_DIRECTION | **Purpose**: Direction bias for ghost trade placement (with or against trend). **Trading Impact**: Tests different directional strategies virtually. **Optimization**: Compare both directions for strategy validation. **Dependencies**: Affects ghost trade signal interpretation. **MQL5 Type**: `input ENUM_GT_DIRECTION` |

### Moving Average Filter Parameters

| Name | Value | Start | Type | Detailed Explanation |
|------|-------|-------|------|---------------------|
| **Use MA Filter** | false | false | bool | **Purpose**: Enables moving average trend filtering for entry signals. **Trading Impact**: Improves signal quality by requiring trend alignment. **Optimization**: Test impact on win rate vs signal frequency. **Dependencies**: Requires MA Filter Type and period settings. **MQL5 Type**: `input bool` |
| **MA Filter Type** | Crosses | Crosses | ENUM_MA_FILTER | **Purpose**: Type of moving average filter (Crosses, Above/Below, Slope). **Trading Impact**: Determines how MA filter validates entry signals. **Optimization**: Test different filter types for best results. **Dependencies**: Affects MA calculation and signal logic. **MQL5 Type**: `input ENUM_MA_FILTER` |
| **MA Entry Delay** | false | false | bool | **Purpose**: Adds delay to entries when MA filter conditions are met. **Trading Impact**: Can improve entry timing by waiting for confirmation. **Optimization**: Test for signal quality improvement. **Dependencies**: Works with MA filter activation. **MQL5 Type**: `input bool` |
| **MA Method** | Exponential | Exponential | ENUM_MA_METHOD | **Purpose**: Moving average calculation method (Simple, Exponential, Smoothed, Linear Weighted). **Trading Impact**: Affects MA responsiveness and signal sensitivity. **Optimization**: Test different methods for trend detection. **Dependencies**: Core parameter for all MA calculations. **MQL5 Type**: `input ENUM_MA_METHOD` |

---

## 3. PARAMETER VALIDATION RULES

### Critical Constraints
1. **Magic Number**: Must be unique (1000-99999)
2. **LS Amount**: Must be > 0 and ≤ Max Lot Size
3. **Max Levels**: Must be ≥ 1 and ≤ 100
4. **PS Amount**: Must be > 0 (minimum 1 pip)
5. **LS Multiplier**: Must be ≥ 1.0
6. **Max Delay**: Must be ≥ 0 and ≤ 300 seconds

### Logical Dependencies
1. **Auto-Scale** requires **Per Cash Amount** > 0
2. **Randomize LS Amount** requires **Max LS Offset** > 0
3. **Use Entry Delay** enables **Randomize Delay** and **Max Delay**
4. **Use Candlestick Filter** enables **CSF** parameters
5. **Use MA Filter** enables **MA Filter Type** and **MA Method**
6. **Use Ghost Trades** enables all **GT** parameters
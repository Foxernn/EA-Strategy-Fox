//+------------------------------------------------------------------+
//|                                           TradingEnums.mqh      |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Trading-related enumeration definitions for Advanced Grid EA    |
//+------------------------------------------------------------------+

#ifndef TRADING_ENUMS_MQH
#define TRADING_ENUMS_MQH

//+------------------------------------------------------------------+
//| Trade Direction Enumeration                                     |
//+------------------------------------------------------------------+
enum ENUM_TRADE_DIRECTION
{
    TRADE_DIRECTION_BUY,        // Buy trades only
    TRADE_DIRECTION_SELL,       // Sell trades only
    TRADE_DIRECTION_BOTH        // Both buy and sell trades
};

//+------------------------------------------------------------------+
//| Lot Size Type Enumeration                                       |
//+------------------------------------------------------------------+
enum ENUM_LOT_TYPE
{
    LOT_TYPE_FIXED,             // Fixed lot size
    LOT_TYPE_RISK_BASED,        // Risk-based calculation
    LOT_TYPE_BALANCE_PERCENT    // Percentage of balance
};

//+------------------------------------------------------------------+
//| Pip Size Calculation Type                                       |
//+------------------------------------------------------------------+
enum ENUM_PIP_SIZE
{
    PIP_SIZE_FIXED,             // Fixed pip value
    PIP_SIZE_DYNAMIC,           // Dynamic based on symbol
    PIP_SIZE_STACKED            // Stacked calculation method
};

//+------------------------------------------------------------------+
//| Position Stacking Direction                                     |
//+------------------------------------------------------------------+
enum ENUM_PS_DIRECTION
{
    PS_DIRECTION_UP,            // Stack positions upward
    PS_DIRECTION_DOWN,          // Stack positions downward
    PS_DIRECTION_BOTH,          // Stack in both directions
    PS_DIRECTION_COUNTDOWN      // Countdown stacking method
};

//+------------------------------------------------------------------+
//| Candlestick Filter Type                                         |
//+------------------------------------------------------------------+
enum ENUM_CSF_TYPE
{
    CSF_TYPE_START_TRADES,      // Apply filter to start trades only
    CSF_TYPE_ALL_TRADES         // Apply filter to all trades
};

//+------------------------------------------------------------------+
//| Ghost Trading Direction                                         |
//+------------------------------------------------------------------+
enum ENUM_GT_DIRECTION
{
    GT_DIRECTION_TREND,         // Ghost trades with trend
    GT_DIRECTION_COUNTER_TREND  // Ghost trades against trend
};

//+------------------------------------------------------------------+
//| Moving Average Filter Type                                      |
//+------------------------------------------------------------------+
enum ENUM_MA_FILTER
{
    MA_FILTER_CROSSES,          // MA crossover filtering
    MA_FILTER_ABOVE_BELOW,      // Price above/below MA
    MA_FILTER_SLOPE             // MA slope filtering
};

//+------------------------------------------------------------------+
//| Signal Type Enumeration                                         |
//+------------------------------------------------------------------+
enum ENUM_SIGNAL_TYPE
{
    SIGNAL_NONE,                // No signal
    SIGNAL_BUY,                 // Buy signal
    SIGNAL_SELL,                // Sell signal
    SIGNAL_CLOSE_BUY,           // Close buy positions
    SIGNAL_CLOSE_SELL,          // Close sell positions
    SIGNAL_CLOSE_ALL            // Close all positions
};

//+------------------------------------------------------------------+
//| Market Condition Type                                           |
//+------------------------------------------------------------------+
enum ENUM_MARKET_CONDITION
{
    MARKET_CONDITION_TRENDING,   // Trending market
    MARKET_CONDITION_RANGING,    // Ranging market
    MARKET_CONDITION_VOLATILE,   // High volatility
    MARKET_CONDITION_QUIET       // Low volatility
};

//+------------------------------------------------------------------+
//| Error Level Enumeration                                         |
//+------------------------------------------------------------------+
enum ENUM_ERROR_LEVEL
{
    ERROR_LEVEL_DEBUG,          // Debug information
    ERROR_LEVEL_INFO,           // General information
    ERROR_LEVEL_WARNING,        // Warning messages
    ERROR_LEVEL_ERROR,          // Error messages
    ERROR_LEVEL_CRITICAL        // Critical errors
};

//+------------------------------------------------------------------+
//| Log Level Enumeration                                           |
//+------------------------------------------------------------------+
enum ENUM_LOG_LEVEL
{
    LOG_LEVEL_DEBUG,            // Debug level logging
    LOG_LEVEL_INFO,             // Information level logging
    LOG_LEVEL_WARNING,          // Warning level logging
    LOG_LEVEL_ERROR,            // Error level logging
    LOG_LEVEL_CRITICAL          // Critical level logging
};

//+------------------------------------------------------------------+
//| Market Regime Adaptation Enumeration                           |
//+------------------------------------------------------------------+
enum ENUM_REGIME_ADAPTATION
{
    REGIME_CONSERVATIVE,        // Conservative adaptation
    REGIME_MODERATE,            // Moderate adaptation
    REGIME_AGGRESSIVE           // Aggressive adaptation
};

#endif // TRADING_ENUMS_MQH
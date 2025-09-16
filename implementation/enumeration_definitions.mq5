//+------------------------------------------------------------------+
//| Enumeration Type Definitions for EA Parameter Replication       |
//| Complete set of 7 custom enumeration types + 2 standard MQL5    |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| CUSTOM ENUMERATION TYPE 1: Trade Direction Control              |
//+------------------------------------------------------------------+
enum ENUM_TRADE_DIRECTION
{
   TRADE_DIRECTION_BUY,      // Buy Only
   TRADE_DIRECTION_SELL,     // Sell Only  
   TRADE_DIRECTION_BOTH      // Both
};

//+------------------------------------------------------------------+
//| CUSTOM ENUMERATION TYPE 2: Lot Size Calculation Method          |
//+------------------------------------------------------------------+
enum ENUM_LOT_TYPE
{
   LOT_TYPE_FIXED,           // Fixed
   LOT_TYPE_RISK_BASED,      // Risk-based
   LOT_TYPE_BALANCE_PERCENT  // Balance percentage
};

//+------------------------------------------------------------------+
//| CUSTOM ENUMERATION TYPE 3: Pip Size Configuration               |
//+------------------------------------------------------------------+enum ENUM_PIP_SIZE
{
   PIP_SIZE_FIXED,           // Fixed
   PIP_SIZE_DYNAMIC,         // Dynamic
   PIP_SIZE_STACKED          // Stacked
};

//+------------------------------------------------------------------+
//| CUSTOM ENUMERATION TYPE 4: Position Size Direction Control      |
//+------------------------------------------------------------------+
enum ENUM_PS_DIRECTION
{
   PS_DIRECTION_UP,          // Up
   PS_DIRECTION_DOWN,        // Down
   PS_DIRECTION_BOTH,        // Both
   PS_DIRECTION_COUNTDOWN    // Countdown
};

//+------------------------------------------------------------------+
//| CUSTOM ENUMERATION TYPE 5: Candlestick Filter Type              |
//+------------------------------------------------------------------+
enum ENUM_CSF_TYPE
{
   CSF_TYPE_START_TRADES,    // Start Trades
   CSF_TYPE_ALL_TRADES       // All Trades
};

//+------------------------------------------------------------------+
//| CUSTOM ENUMERATION TYPE 6: Ghost Trade Direction Control        |
//+------------------------------------------------------------------+
enum ENUM_GT_DIRECTION
{
   GT_DIRECTION_TREND,       // Trend
   GT_DIRECTION_COUNTER_TREND // Counter Trend
};

//+------------------------------------------------------------------+
//| CUSTOM ENUMERATION TYPE 7: Moving Average Filter Configuration  |
//+------------------------------------------------------------------+enum ENUM_MA_FILTER
{
   MA_FILTER_CROSSES,        // Crosses
   MA_FILTER_ABOVE_BELOW,    // Above/Below
   MA_FILTER_SLOPE           // Slope
};

//+------------------------------------------------------------------+
//| STANDARD MQL5 ENUMERATION REFERENCES                            |
//| These are built-in MetaTrader 5 enumerations                    |
//+------------------------------------------------------------------+

// ENUM_TIMEFRAMES - Standard MQL5 timeframe enumeration
// Values: PERIOD_CURRENT, PERIOD_M1, PERIOD_M5, PERIOD_M15, etc.
// Used for: CSFTimeframe parameter

// ENUM_MA_METHOD - Standard MQL5 moving average method enumeration  
// Values: MODE_SMA, MODE_EMA, MODE_SMMA, MODE_LWMA
// Used for: MAMethod parameter

//+------------------------------------------------------------------+
//| ENUMERATION USAGE MAPPING                                        |
//+------------------------------------------------------------------+
/*
Parameter Mapping:
- AllowTradeDirection     → ENUM_TRADE_DIRECTION
- StartingLotSizeType     → ENUM_LOT_TYPE
- PipSizeType            → ENUM_PIP_SIZE
- PSDirection            → ENUM_PS_DIRECTION
- CSFType                → ENUM_CSF_TYPE
- GTEntryDirection       → ENUM_GT_DIRECTION
- MAFilterType           → ENUM_MA_FILTER
- CSFTimeframe           → ENUM_TIMEFRAMES (MQL5 standard)
- MAMethod               → ENUM_MA_METHOD (MQL5 standard)

Total: 7 Custom + 2 Standard = 9 Enumeration Types
*/
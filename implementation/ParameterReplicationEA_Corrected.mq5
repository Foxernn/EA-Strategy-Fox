//+------------------------------------------------------------------+
//| Expert Advisor: Parameter Replication EA                        |
//| Version: 1.0                                                     |
//| Copyright: 2025                                                  |
//| Description: Exact replication of EA parameters                  |
//+------------------------------------------------------------------+

#property copyright "2025"
#property version   "1.00"
#property description "Expert Advisor with exact parameter replication"
#property strict

// Include standard MQL5 libraries
#include <Trade\Trade.mqh>
#include <Trade\PositionInfo.mqh>
#include <Trade\OrderInfo.mqh>
#include <Trade\SymbolInfo.mqh>
#include <Trade\AccountInfo.mqh>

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
//+------------------------------------------------------------------+
enum ENUM_PIP_SIZE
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
//+------------------------------------------------------------------+
enum ENUM_MA_FILTER
{
   MA_FILTER_CROSSES,        // Crosses
   MA_FILTER_ABOVE_BELOW,    // Above/Below
   MA_FILTER_SLOPE           // Slope
};

//+------------------------------------------------------------------+
//| BASIC SETTINGS - Core Strategy Parameters                        |
//+------------------------------------------------------------------+
input group "=== BASIC SETTINGS ==="
input bool                RandomizeStrategy        = false;           // Randomize Strategy
input string              StrategyName             = "";              // Strategy Name  
input int                 MagicNumber              = 1000;            // Magic Number
input ENUM_TRADE_DIRECTION AllowTradeDirection     = TRADE_DIRECTION_BOTH; // Allow Trade Direction
input ENUM_LOT_TYPE       StartingLotSizeType      = LOT_TYPE_FIXED;  // Starting Lot Size Type
input double              LSAmount                 = 0.01;            // LS Amount
input bool                RandomizeLSAmount        = false;           // Randomize LS Amount
input int                 MaxLSOffset              = 10;              // Max LS Offset (%)
input bool                AutoScale                = false;           // Auto-Scale
input double              PerCashAmount            = 1000.0;          // Per Cash Amount
input double              LSMultiplier             = 1.5;             // LS Multiplier
input int                 LSMultiplierInterval     = 1;               // LS Multiplier Interval
input double              MaxLotSize               = 1000.0;          // Max Lot Size
input ENUM_PIP_SIZE       PipSizeType              = PIP_SIZE_STACKED; // Pip Size Type
input ENUM_PS_DIRECTION   PSDirection              = PS_DIRECTION_BOTH; // PS Direction
input double              PSAmount                 = 21.0;            // PS Amount
input double              PSMultiplier             = 1.0;             // PS Multiplier
input int                 MaxLevels                = 12;              // Max Levels

//+------------------------------------------------------------------+
//| ENTRY SETTINGS - Signal Generation Parameters                    |
//+------------------------------------------------------------------+
input group "=== ENTRY SETTINGS ==="
input bool                InvertEntryDirection     = false;           // Invert Entry Direction
input bool                UseEntryDelay            = false;           // Use Entry Delay
input bool                RandomizeDelay           = false;           // Randomize Delay
input int                 MaxDelay                 = 5;               // Max Delay (sec)
input bool                UseBiDirectionalMode     = false;           // Use Bi-Directional Mode
input bool                UseCandlestickFilter     = false;           // Use Candlestick Filter
input int                 CSFStart                 = 1;               // CSF Start (hour)
input ENUM_TIMEFRAMES     CSFTimeframe             = PERIOD_CURRENT;  // CSF Timeframe
input ENUM_CSF_TYPE       CSFType                  = CSF_TYPE_ALL_TRADES; // CSF Type
input int                 MinTimeBetweenCSTrades   = 5;               // Min Time Between CS Trades (min)
input bool                UseGhostTrades           = false;           // Use Ghost Trades
input int                 GTPipStep                = 21;              // GT Pip Step
input int                 GTTP                     = 34;              // GT TP
input int                 GTLevels                 = 6;               // GT Levels
input ENUM_GT_DIRECTION   GTEntryDirection         = GT_DIRECTION_COUNTER_TREND; // GT Entry Direction
input bool                UseMAFilter              = false;           // Use MA Filter
input ENUM_MA_FILTER      MAFilterType             = MA_FILTER_CROSSES; // MA Filter Type
input bool                MAEntryDelay             = false;           // MA Entry Delay
input ENUM_MA_METHOD      MAMethod                 = MODE_EMA;        // MA Method

//+------------------------------------------------------------------+
//| Global Variables for EA State Management                         |
//+------------------------------------------------------------------+

// Trading objects
CTrade         trade;
CPositionInfo  position;
COrderInfo     order;
CSymbolInfo    symbolInfo;
CAccountInfo   accountInfo;

// Validation flags
bool g_parametersValid = false;
bool g_initializationComplete = false;

// Runtime calculation variables
double g_calculatedLotSize = 0.0;
double g_currentPipSize = 0.0;
int    g_lastTradeTime = 0;

// Dependency state tracking
bool g_entryDelayEnabled = false;
bool g_candlestickFilterEnabled = false;
bool g_ghostTradesEnabled = false;
bool g_maFilterEnabled = false;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   // Step 1: Initialize trading objects
   trade.SetExpertMagicNumber(MagicNumber);
   trade.SetMarginMode();
   trade.SetTypeFillingBySymbol(Symbol());
   
   // Initialize symbol and account info
   symbolInfo.Name(Symbol());
   symbolInfo.Refresh();
   accountInfo.Refresh();
   
   // Step 2: Validate all parameters
   if(!ValidateParameters())
   {
      Print("ERROR: Parameter validation failed");
      return(INIT_PARAMETERS_INCORRECT);
   }
   
   // Step 3: Update dependency states
   UpdateDependencyStates();
   
   // Step 4: Initialize calculated values
   CalculateRuntimeValues();
   
   // Step 5: Set initialization complete flag
   g_initializationComplete = true;
   g_parametersValid = true;
   
   Print("EA initialized successfully with 37 parameters");
   Print("Magic Number: ", MagicNumber);
   Print("Strategy Name: ", StrategyName);
   Print("Starting Lot Size: ", LSAmount);
   
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   Print("EA deinitialized. Reason: ", reason);
   g_initializationComplete = false;
   g_parametersValid = false;
}

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
{
   // Verify initialization
   if(!g_initializationComplete || !g_parametersValid)
      return;
      
   // Update symbol information
   symbolInfo.Refresh();
   
   // Main trading logic placeholder
   // This is where the actual trading strategy would be implemented
   // For parameter replication, we focus on parameter structure
   
   static datetime lastCheck = 0;
   if(TimeCurrent() - lastCheck > 60) // Check every minute
   {
      lastCheck = TimeCurrent();
      
      // Log current parameter states for verification
      if(MathMod(TimeCurrent(), 3600) == 0) // Every hour
      {
         LogParameterStates();
      }
   }
}

//+------------------------------------------------------------------+
//| Comprehensive Parameter Validation Function                      |
//+------------------------------------------------------------------+
bool ValidateParameters()
{
   Print("Starting parameter validation...");
   
   // Validate Magic Number
   if(MagicNumber < 1000 || MagicNumber > 99999)
   {
      Print("ERROR: MagicNumber must be between 1000 and 99999. Current: ", MagicNumber);
      return false;
   }
   
   // Validate LS Amount
   if(LSAmount <= 0 || LSAmount > MaxLotSize)
   {
      Print("ERROR: LSAmount must be > 0 and <= MaxLotSize. Current: ", LSAmount, ", Max: ", MaxLotSize);
      return false;
   }
   
   // Validate Max Levels
   if(MaxLevels < 1 || MaxLevels > 100)
   {
      Print("ERROR: MaxLevels must be between 1 and 100. Current: ", MaxLevels);
      return false;
   }
   
   // Validate PS Amount
   if(PSAmount <= 0)
   {
      Print("ERROR: PSAmount must be > 0. Current: ", PSAmount);
      return false;
   }
   
   // Validate LS Multiplier
   if(LSMultiplier < 1.0)
   {
      Print("ERROR: LSMultiplier must be >= 1.0. Current: ", LSMultiplier);
      return false;
   }
   
   // Validate Max Delay
   if(MaxDelay < 0 || MaxDelay > 300)
   {
      Print("ERROR: MaxDelay must be between 0 and 300 seconds. Current: ", MaxDelay);
      return false;
   }
   
   // Validate CSF Start
   if(CSFStart < 0 || CSFStart > 23)
   {
      Print("ERROR: CSFStart must be between 0 and 23 hours. Current: ", CSFStart);
      return false;
   }
   
   // Validate Min Time Between CS Trades
   if(MinTimeBetweenCSTrades < 0)
   {
      Print("ERROR: MinTimeBetweenCSTrades must be >= 0. Current: ", MinTimeBetweenCSTrades);
      return false;
   }
   
   // Validate GT parameters
   if(GTPipStep <= 0)
   {
      Print("ERROR: GTPipStep must be > 0. Current: ", GTPipStep);
      return false;
   }
   
   if(GTTP <= 0)
   {
      Print("ERROR: GTTP must be > 0. Current: ", GTTP);
      return false;
   }
   
   if(GTLevels < 1)
   {
      Print("ERROR: GTLevels must be >= 1. Current: ", GTLevels);
      return false;
   }
   
   // Validate dependency requirements
   if(AutoScale && PerCashAmount <= 0)
   {
      Print("ERROR: AutoScale requires PerCashAmount > 0. Current: ", PerCashAmount);
      return false;
   }
   
   if(RandomizeLSAmount && MaxLSOffset <= 0)
   {
      Print("ERROR: RandomizeLSAmount requires MaxLSOffset > 0. Current: ", MaxLSOffset);
      return false;
   }
   
   Print("All parameters validated successfully");
   return true;
}

//+------------------------------------------------------------------+
//| Update Dependency States Based on Parameter Values               |
//+------------------------------------------------------------------+
void UpdateDependencyStates()
{
   g_entryDelayEnabled = UseEntryDelay;
   g_candlestickFilterEnabled = UseCandlestickFilter;
   g_ghostTradesEnabled = UseGhostTrades;
   g_maFilterEnabled = UseMAFilter;
   
   Print("Dependency states updated:");
   Print("- Entry Delay: ", g_entryDelayEnabled);
   Print("- Candlestick Filter: ", g_candlestickFilterEnabled);
   Print("- Ghost Trades: ", g_ghostTradesEnabled);
   Print("- MA Filter: ", g_maFilterEnabled);
}

//+------------------------------------------------------------------+
//| Calculate Runtime Values Based on Parameter Settings             |
//+------------------------------------------------------------------+
void CalculateRuntimeValues()
{
   // Calculate lot size based on type
   switch(StartingLotSizeType)
   {
      case LOT_TYPE_FIXED:
         g_calculatedLotSize = LSAmount;
         break;
      case LOT_TYPE_RISK_BASED:
         g_calculatedLotSize = LSAmount; // Placeholder for risk calculation
         break;
      case LOT_TYPE_BALANCE_PERCENT:
         g_calculatedLotSize = LSAmount; // Placeholder for balance percentage calculation
         break;
   }
   
   // Calculate pip size based on type
   switch(PipSizeType)
   {
      case PIP_SIZE_FIXED:
         g_currentPipSize = PSAmount;
         break;
      case PIP_SIZE_DYNAMIC:
         g_currentPipSize = PSAmount; // Placeholder for dynamic calculation
         break;
      case PIP_SIZE_STACKED:
         g_currentPipSize = PSAmount; // Placeholder for stacked calculation
         break;
   }
   
   Print("Runtime values calculated:");
   Print("- Calculated Lot Size: ", g_calculatedLotSize);
   Print("- Current Pip Size: ", g_currentPipSize);
}

//+------------------------------------------------------------------+
//| Log Current Parameter States for Verification                    |
//+------------------------------------------------------------------+
void LogParameterStates()
{
   Print("=== PARAMETER STATE LOG ===");
   Print("Timestamp: ", TimeToString(TimeCurrent(), TIME_DATE|TIME_SECONDS));
   
   // Log BASIC SETTINGS
   Print("--- BASIC SETTINGS ---");
   Print("RandomizeStrategy: ", RandomizeStrategy);
   Print("StrategyName: ", StrategyName);
   Print("MagicNumber: ", MagicNumber);
   Print("AllowTradeDirection: ", EnumToString(AllowTradeDirection));
   Print("StartingLotSizeType: ", EnumToString(StartingLotSizeType));
   Print("LSAmount: ", LSAmount);
   Print("RandomizeLSAmount: ", RandomizeLSAmount);
   Print("MaxLSOffset: ", MaxLSOffset);
   Print("AutoScale: ", AutoScale);
   Print("PerCashAmount: ", PerCashAmount);
   Print("LSMultiplier: ", LSMultiplier);
   Print("LSMultiplierInterval: ", LSMultiplierInterval);
   Print("MaxLotSize: ", MaxLotSize);
   Print("PipSizeType: ", EnumToString(PipSizeType));
   Print("PSDirection: ", EnumToString(PSDirection));
   Print("PSAmount: ", PSAmount);
   Print("PSMultiplier: ", PSMultiplier);
   Print("MaxLevels: ", MaxLevels);
   
   // Log ENTRY SETTINGS
   Print("--- ENTRY SETTINGS ---");
   Print("InvertEntryDirection: ", InvertEntryDirection);
   Print("UseEntryDelay: ", UseEntryDelay);
   Print("RandomizeDelay: ", RandomizeDelay);
   Print("MaxDelay: ", MaxDelay);
   Print("UseBiDirectionalMode: ", UseBiDirectionalMode);
   Print("UseCandlestickFilter: ", UseCandlestickFilter);
   Print("CSFStart: ", CSFStart);
   Print("CSFTimeframe: ", EnumToString(CSFTimeframe));
   Print("CSFType: ", EnumToString(CSFType));
   Print("MinTimeBetweenCSTrades: ", MinTimeBetweenCSTrades);
   Print("UseGhostTrades: ", UseGhostTrades);
   Print("GTPipStep: ", GTPipStep);
   Print("GTTP: ", GTTP);
   Print("GTLevels: ", GTLevels);
   Print("GTEntryDirection: ", EnumToString(GTEntryDirection));
   Print("UseMAFilter: ", UseMAFilter);
   Print("MAFilterType: ", EnumToString(MAFilterType));
   Print("MAEntryDelay: ", MAEntryDelay);
   Print("MAMethod: ", EnumToString(MAMethod));
   
   Print("=== END PARAMETER LOG ===");
}
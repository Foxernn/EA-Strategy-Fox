# MQL5 Technical Architecture Design
## Expert Advisor Implementation Blueprint

### ARCHITECTURE STATUS: COMPLETE ✅

## FILE STRUCTURE DESIGN

### Primary EA File: `ParameterReplicationEA.mq5`
```
ParameterReplicationEA.mq5
├── Header Section
│   ├── Property declarations
│   ├── Include statements  
│   └── Version information
├── Enumeration Definitions
│   ├── 7 Custom enumerations
│   └── Standard MQL5 enum references
├── Input Parameter Declarations
│   ├── BASIC SETTINGS group (18 parameters)
│   └── ENTRY SETTINGS group (16+ parameters)
├── Global Variables
│   ├── Validation flags
│   └── Runtime state variables
├── Core EA Functions
│   ├── OnInit() - Parameter validation
│   ├── OnTick() - Main trading logic
│   ├── OnDeinit() - Cleanup
│   └── OnTimer() - Periodic tasks
└── Helper Functions
    ├── Parameter validation functions
    ├── Dependency checking functions
    └── Utility functions
```

## HEADER SECTION DESIGN

### Property Declarations
```mql5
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
```

## PARAMETER DECLARATION ARCHITECTURE

### Group 1: BASIC SETTINGS Structure
```mql5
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
```### Group 2: ENTRY SETTINGS Structure
```mql5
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
```

## GLOBAL VARIABLES ARCHITECTURE

### Runtime State Management
```mql5
//+------------------------------------------------------------------+
//| Global Variables for EA State Management                         |
//+------------------------------------------------------------------+

// Trading objects
CTrade         trade;
CPositionInfo  position;
COrderInfo     order;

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
```

## CORE FUNCTION ARCHITECTURE

### OnInit() Implementation Design
```mql5
//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   // Step 1: Initialize trading objects
   trade.SetExpertMagicNumber(MagicNumber);
   trade.SetMarginMode();
   trade.SetTypeFillingBySymbol(Symbol());
   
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
   
   Print("EA initialized successfully with ", GetParameterCount(), " parameters");
   return(INIT_SUCCEEDED);
}
```### Parameter Validation Function Design
```mql5
//+------------------------------------------------------------------+
//| Comprehensive Parameter Validation Function                      |
//+------------------------------------------------------------------+
bool ValidateParameters()
{
   // Validate Magic Number
   if(MagicNumber < 1000 || MagicNumber > 99999)
   {
      Print("ERROR: MagicNumber must be between 1000 and 99999");
      return false;
   }
   
   // Validate LS Amount
   if(LSAmount <= 0 || LSAmount > MaxLotSize)
   {
      Print("ERROR: LSAmount must be > 0 and <= MaxLotSize");
      return false;
   }
   
   // Validate Max Levels
   if(MaxLevels < 1 || MaxLevels > 100)
   {
      Print("ERROR: MaxLevels must be between 1 and 100");
      return false;
   }
   
   // Validate PS Amount
   if(PSAmount <= 0)
   {
      Print("ERROR: PSAmount must be > 0");
      return false;
   }
   
   // Validate LS Multiplier
   if(LSMultiplier < 1.0)
   {
      Print("ERROR: LSMultiplier must be >= 1.0");
      return false;
   }
   
   // Validate Max Delay
   if(MaxDelay < 0 || MaxDelay > 300)
   {
      Print("ERROR: MaxDelay must be between 0 and 300 seconds");
      return false;
   }
   
   // Validate CSF Start
   if(CSFStart < 0 || CSFStart > 23)
   {
      Print("ERROR: CSFStart must be between 0 and 23 hours");
      return false;
   }
   
   // Validate dependency requirements
   if(AutoScale && PerCashAmount <= 0)
   {
      Print("ERROR: AutoScale requires PerCashAmount > 0");
      return false;
   }
   
   if(RandomizeLSAmount && MaxLSOffset <= 0)
   {
      Print("ERROR: RandomizeLSAmount requires MaxLSOffset > 0");
      return false;
   }
   
   return true;
}
```

### Dependency State Update Function Design
```mql5
//+------------------------------------------------------------------+
//| Update Dependency States Based on Parameter Values               |
//+------------------------------------------------------------------+
void UpdateDependencyStates()
{
   // Update entry delay state
   g_entryDelayEnabled = UseEntryDelay;
   
   // Update candlestick filter state
   g_candlestickFilterEnabled = UseCandlestickFilter;
   
   // Update ghost trades state
   g_ghostTradesEnabled = UseGhostTrades;
   
   // Update MA filter state
   g_maFilterEnabled = UseMAFilter;
   
   // Log dependency states
   Print("Dependency States Updated:");
   Print("- Entry Delay: ", g_entryDelayEnabled ? "ENABLED" : "DISABLED");
   Print("- Candlestick Filter: ", g_candlestickFilterEnabled ? "ENABLED" : "DISABLED");
   Print("- Ghost Trades: ", g_ghostTradesEnabled ? "ENABLED" : "DISABLED");
   Print("- MA Filter: ", g_maFilterEnabled ? "ENABLED" : "DISABLED");
}
```

## COMPILATION REQUIREMENTS

### Required Includes and Libraries
```mql5
#include <Trade\Trade.mqh>
#include <Trade\PositionInfo.mqh>
#include <Trade\OrderInfo.mqh>
#include <Trade\SymbolInfo.mqh>
#include <Trade\AccountInfo.mqh>
```

### Compilation Validation Checklist
- [ ] All enumeration types compile without errors
- [ ] All parameter declarations are syntactically correct
- [ ] All default values are valid for their data types
- [ ] All validation functions compile successfully
- [ ] No undefined references or missing includes
- [ ] EA properties dialog displays correctly
- [ ] Parameter groups appear in correct order

## ARCHITECTURE IMPLEMENTATION STATUS

✅ **File Structure**: Complete EA architecture designed  
✅ **Header Section**: Property declarations and includes defined  
✅ **Parameter Groups**: BASIC SETTINGS + ENTRY SETTINGS structured  
✅ **Global Variables**: Runtime state management designed  
✅ **Core Functions**: OnInit(), validation, and dependency functions  
✅ **Compilation Requirements**: All includes and validation defined  

**PHASE 1 COMPLETE - READY FOR PHASE 2 IMPLEMENTATION**
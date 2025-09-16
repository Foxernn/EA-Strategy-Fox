# Parameter Replication Plan - MetaTrader 5 Expert Advisor
## Exact Copy Implementation Blueprint

### OBJECTIVE
Create a 100% accurate replication of all parameters from the original EA images with zero deviation or omission. This document serves as a technical implementation checklist for AI coders.

---

## SECTION 1: BASIC SETTINGS PARAMETERS

### 1.1 Core Strategy Parameters - Exact Replication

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
```

### 1.2 Position Management Parameters - Exact Replication

```mql5
//+------------------------------------------------------------------+
//| BASIC SETTINGS - Position Management Parameters                  |
//+------------------------------------------------------------------+
input double              LSMultiplier             = 1.5;             // LS Multiplier
input int                 LSMultiplierInterval     = 1;               // LS Multiplier Interval
input double              MaxLotSize               = 1000.0;          // Max Lot Size
input ENUM_PIP_SIZE       PipSizeType              = PIP_SIZE_STACKED; // Pip Size Type
input ENUM_PS_DIRECTION   PSDirection              = PS_DIRECTION_BOTH; // PS Direction
input double              PSAmount                 = 21.0;            // PS Amount
input double              PSMultiplier             = 1.0;             // PS Multiplier
input int                 MaxLevels                = 12;              // Max Levels
```

---

## SECTION 2: ENTRY SETTINGS PARAMETERS

### 2.1 Signal Generation Parameters - Exact Replication

```mql5
//+------------------------------------------------------------------+
//| ENTRY SETTINGS - Signal Generation Parameters                    |
//+------------------------------------------------------------------+
input group "=== ENTRY SETTINGS ==="
input bool                InvertEntryDirection     = false;           // Invert Entry Direction
input bool                UseEntryDelay            = false;           // Use Entry Delay
input bool                RandomizeDelay           = false;           // Randomize Delay
input int                 MaxDelay                 = 5;               // Max Delay (sec)
```

### 2.2 Directional Bias Parameters - Exact Replication

```mql5
//+------------------------------------------------------------------+
//| ENTRY SETTINGS - Directional Bias Parameters                    |
//+------------------------------------------------------------------+
input bool                UseBiDirectionalMode     = false;           // Use Bi-Directional Mode
input bool                UseCandlestickFilter     = false;           // Use Candlestick Filter
```

### 2.3 Order Management Parameters - Exact Replication

```mql5
//+------------------------------------------------------------------+
//| ENTRY SETTINGS - Order Management Parameters                     |
//+------------------------------------------------------------------+
input int                 CSFStart                 = 1;               // CSF Start (hour)
input ENUM_TIMEFRAMES     CSFTimeframe             = PERIOD_CURRENT;  // CSF Timeframe
input ENUM_CSF_TYPE       CSFType                  = CSF_TYPE_ALL_TRADES; // CSF Type
```

### 2.4 Technical Analysis Parameters - Exact Replication

```mql5
//+------------------------------------------------------------------+
//| ENTRY SETTINGS - Technical Analysis Parameters                   |
//+------------------------------------------------------------------+
input int                 MinTimeBetweenCSTrades   = 5;               // Min Time Between CS Trades (min)
input bool                UseGhostTrades           = false;           // Use Ghost Trades
input int                 GTPipStep                = 21;              // GT Pip Step
input int                 GTTP                     = 34;              // GT TP
input int                 GTLevels                 = 6;               // GT Levels
input ENUM_GT_DIRECTION   GTEntryDirection         = GT_DIRECTION_COUNTER_TREND; // GT Entry Direction
```

### 2.5 Moving Average Filter Parameters - Exact Replication

```mql5
//+------------------------------------------------------------------+
//| ENTRY SETTINGS - Moving Average Filter Parameters                |
//+------------------------------------------------------------------+
input bool                UseMAFilter              = false;           // Use MA Filter
input ENUM_MA_FILTER      MAFilterType             = MA_FILTER_CROSSES; // MA Filter Type
input bool                MAEntryDelay             = false;           // MA Entry Delay
input ENUM_MA_METHOD      MAMethod                 = MODE_EMA;        // MA Method
```

---

## SECTION 3: REQUIRED ENUMERATION DEFINITIONS

### 3.1 Mandatory Enumerations - Exact Implementation

```mql5
//+------------------------------------------------------------------+
//| Required Enumeration Definitions                                 |
//+------------------------------------------------------------------+
enum ENUM_TRADE_DIRECTION
{
   TRADE_DIRECTION_BUY,      // Buy Only
   TRADE_DIRECTION_SELL,     // Sell Only  
   TRADE_DIRECTION_BOTH      // Both
};

enum ENUM_LOT_TYPE
{
   LOT_TYPE_FIXED,           // Fixed
   LOT_TYPE_RISK_BASED,      // Risk-based
   LOT_TYPE_BALANCE_PERCENT  // Balance percentage
};

enum ENUM_PIP_SIZE
{
   PIP_SIZE_FIXED,           // Fixed
   PIP_SIZE_DYNAMIC,         // Dynamic
   PIP_SIZE_STACKED          // Stacked
};

enum ENUM_PS_DIRECTION
{
   PS_DIRECTION_UP,          // Up
   PS_DIRECTION_DOWN,        // Down
   PS_DIRECTION_BOTH,        // Both
   PS_DIRECTION_COUNTDOWN    // Countdown
};

enum ENUM_CSF_TYPE
{
   CSF_TYPE_START_TRADES,    // Start Trades
   CSF_TYPE_ALL_TRADES       // All Trades
};

enum ENUM_GT_DIRECTION
{
   GT_DIRECTION_TREND,       // Trend
   GT_DIRECTION_COUNTER_TREND // Counter Trend
};

enum ENUM_MA_FILTER
{
   MA_FILTER_CROSSES,        // Crosses
   MA_FILTER_ABOVE_BELOW,    // Above/Below
   MA_FILTER_SLOPE           // Slope
};
```

---

## SECTION 4: STEP-BY-STEP IMPLEMENTATION CHECKLIST

### Phase 1: File Structure Setup
- [ ] Create new MQL5 Expert Advisor file (.mq5)
- [ ] Add standard MQL5 headers and includes
- [ ] Define all required enumeration types (Section 3.1)
- [ ] Verify enumeration syntax and compilation

### Phase 2: Parameter Declaration Implementation
- [ ] Copy BASIC SETTINGS group header exactly: `input group "=== BASIC SETTINGS ==="`
- [ ] Implement all 18 Basic Settings parameters with exact names, types, and default values
- [ ] Copy ENTRY SETTINGS group header exactly: `input group "=== ENTRY SETTINGS ==="`
- [ ] Implement all 16 Entry Settings parameters with exact names, types, and default values
- [ ] Verify all parameter names match exactly (case-sensitive)
- [ ] Verify all default values match exactly
- [ ] Verify all data types match exactly

### Phase 3: Parameter Validation Implementation
- [ ] Add Magic Number validation (1000-99999 range)
- [ ] Add LS Amount validation (> 0, ≤ Max Lot Size)
- [ ] Add Max Levels validation (≥ 1, ≤ 100)
- [ ] Add PS Amount validation (> 0, minimum 1 pip)
- [ ] Add LS Multiplier validation (≥ 1.0)
- [ ] Add Max Delay validation (≥ 0, ≤ 300 seconds)

### Phase 4: Dependency Logic Implementation
- [ ] Auto-Scale requires Per Cash Amount > 0
- [ ] Randomize LS Amount requires Max LS Offset > 0
- [ ] Use Entry Delay enables Randomize Delay and Max Delay
- [ ] Use Candlestick Filter enables CSF parameters
- [ ] Use MA Filter enables MA Filter Type and MA Method
- [ ] Use Ghost Trades enables all GT parameters

### Phase 5: Compilation and Verification
- [ ] Compile EA without errors
- [ ] Verify all parameters appear in EA properties
- [ ] Check parameter grouping matches original layout
- [ ] Verify parameter order matches original sequence
- [ ] Test parameter value changes and validation

---

## SECTION 5: EXACT VALUE VERIFICATION MATRIX

### 5.1 Critical Default Values - Must Match Exactly

| Parameter Name | Required Default Value | Data Type | Validation Rule |
|----------------|----------------------|-----------|-----------------|
| RandomizeStrategy | false | bool | N/A |
| MagicNumber | 1000 | int | 1000-99999 |
| AllowTradeDirection | TRADE_DIRECTION_BOTH | ENUM_TRADE_DIRECTION | N/A |
| StartingLotSizeType | LOT_TYPE_FIXED | ENUM_LOT_TYPE | N/A |
| LSAmount | 0.01 | double | > 0, ≤ MaxLotSize |
| MaxLSOffset | 10 | int | > 0 |
| PerCashAmount | 1000.0 | double | > 0 |
| LSMultiplier | 1.5 | double | ≥ 1.0 |
| LSMultiplierInterval | 1 | int | ≥ 1 |
| MaxLotSize | 1000.0 | double | > 0 |
| PipSizeType | PIP_SIZE_STACKED | ENUM_PIP_SIZE | N/A |
| PSDirection | PS_DIRECTION_BOTH | ENUM_PS_DIRECTION | N/A |
| PSAmount | 21.0 | double | > 0 |
| PSMultiplier | 1.0 | double | > 0 |
| MaxLevels | 12 | int | ≥ 1, ≤ 100 |
| MaxDelay | 5 | int | ≥ 0, ≤ 300 |
| CSFStart | 1 | int | 0-23 |
| CSFTimeframe | PERIOD_CURRENT | ENUM_TIMEFRAMES | N/A |
| CSFType | CSF_TYPE_ALL_TRADES | ENUM_CSF_TYPE | N/A |
| MinTimeBetweenCSTrades | 5 | int | ≥ 0 |
| GTPipStep | 21 | int | > 0 |
| GTTP | 34 | int | > 0 |
| GTLevels | 6 | int | ≥ 1 |
| GTEntryDirection | GT_DIRECTION_COUNTER_TREND | ENUM_GT_DIRECTION | N/A |
| MAFilterType | MA_FILTER_CROSSES | ENUM_MA_FILTER | N/A |
| MAMethod | MODE_EMA | ENUM_MA_METHOD | N/A |

---

## SECTION 6: PARAMETER GROUPING VALIDATION

### 6.1 Exact Group Structure - Must Replicate Precisely

```mql5
// Group 1: BASIC SETTINGS (18 parameters)
input group "=== BASIC SETTINGS ==="
// Parameters 1-18 as listed in Section 1

// Group 2: ENTRY SETTINGS (16 parameters)  
input group "=== ENTRY SETTINGS ==="
// Parameters 19-34 as listed in Section 2
```

### 6.2 Parameter Sequence Verification
- [ ] BASIC SETTINGS contains exactly 18 parameters
- [ ] ENTRY SETTINGS contains exactly 16 parameters
- [ ] Total parameter count: 34 parameters
- [ ] Parameter order matches original EA interface
- [ ] Group headers use exact text formatting
- [ ] No additional or missing parameters

---

## SECTION 7: FINAL VALIDATION RULES

### 7.1 Compilation Requirements
- [ ] EA compiles without errors or warnings
- [ ] All enumeration types are properly defined
- [ ] All parameter names are valid MQL5 identifiers
- [ ] All default values are syntactically correct

### 7.2 Interface Verification
- [ ] EA properties dialog shows both parameter groups
- [ ] Parameter names display exactly as specified
- [ ] Default values appear correctly in interface
- [ ] Parameter tooltips match comment strings
- [ ] Dropdown menus show correct enumeration options

### 7.3 Functional Validation
- [ ] Parameter changes are accepted and stored
- [ ] Validation rules prevent invalid values
- [ ] Dependent parameters activate/deactivate correctly
- [ ] EA initializes successfully with all parameter combinations

---

## SECTION 8: IMPLEMENTATION SUCCESS CRITERIA

### 8.1 Zero Deviation Requirements
✅ **Parameter Names**: Must match exactly (case-sensitive)  
✅ **Default Values**: Must match exactly (type and value)  
✅ **Data Types**: Must match exactly (bool, int, double, enum)  
✅ **Parameter Order**: Must match original sequence  
✅ **Group Structure**: Must replicate exact grouping  
✅ **Enumeration Values**: Must match exact options  
✅ **Comment Strings**: Must match parameter descriptions  

### 8.2 Completion Verification
- [ ] All 34 parameters implemented
- [ ] All 7 enumeration types defined
- [ ] All validation rules implemented
- [ ] All dependency logic implemented
- [ ] EA compiles and runs successfully
- [ ] Parameter interface matches original exactly

---

## SECTION 9: COMMON IMPLEMENTATION PITFALLS TO AVOID

### 9.1 Critical Errors to Prevent
❌ **Wrong Parameter Names**: Case sensitivity matters  
❌ **Incorrect Default Values**: Must match exactly  
❌ **Missing Enumerations**: All 7 enums required  
❌ **Wrong Data Types**: bool vs int vs double precision  
❌ **Parameter Order Changes**: Sequence must match  
❌ **Missing Group Headers**: Both groups required  
❌ **Validation Logic Omission**: All rules must be implemented  

### 9.2 Quality Assurance Checklist
- [ ] Cross-reference every parameter with original images
- [ ] Verify enumeration dropdown options match exactly
- [ ] Test parameter validation with boundary values
- [ ] Confirm dependent parameter activation logic
- [ ] Validate group structure and parameter organization

---

**IMPLEMENTATION COMPLETE WHEN**: All 34 parameters are implemented exactly as specified, EA compiles without errors, and parameter interface matches original EA images with 100% accuracy and zero deviations.
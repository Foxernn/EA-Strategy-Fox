# Parameter Dependency Mapping Analysis
## Conditional Logic and Parameter Relationships

### DEPENDENCY MATRIX: COMPLETE ✅

## PRIMARY DEPENDENCIES

### 1. Auto-Scale Dependency Chain
```
AutoScale = true
├── REQUIRES: PerCashAmount > 0
└── ENABLES: Automatic lot size calculation based on account balance
```

### 2. Randomize LS Amount Dependency Chain  
```
RandomizeLSAmount = true
├── REQUIRES: MaxLSOffset > 0
└── ENABLES: Random lot size variation within offset percentage
```

### 3. Entry Delay Dependency Chain
```
UseEntryDelay = true
├── ENABLES: RandomizeDelay parameter
├── ENABLES: MaxDelay parameter
└── CONDITIONAL: If RandomizeDelay = true, uses random delay up to MaxDelay
```

### 4. Candlestick Filter Dependency Chain
```
UseCandlestickFilter = true
├── ENABLES: CSFStart parameter
├── ENABLES: CSFTimeframe parameter  
├── ENABLES: CSFType parameter
└── ENABLES: MinTimeBetweenCSTrades parameter
```

### 5. Ghost Trades Dependency Chain
```
UseGhostTrades = true
├── ENABLES: GTPipStep parameter
├── ENABLES: GTTP parameter
├── ENABLES: GTLevels parameter
└── ENABLES: GTEntryDirection parameter
```

### 6. Moving Average Filter Dependency Chain
```
UseMAFilter = true
├── ENABLES: MAFilterType parameter
├── ENABLES: MAEntryDelay parameter
└── ENABLES: MAMethod parameter
```

## VALIDATION DEPENDENCIES

### Lot Size Validation Chain
```
LSAmount validation:
├── MUST BE: > 0
├── MUST BE: ≤ MaxLotSize
└── AFFECTED BY: StartingLotSizeType selection
```

### Position Size Validation Chain
```
PSAmount validation:
├── MUST BE: > 0
├── MINIMUM: 1 pip equivalent
└── AFFECTED BY: PipSizeType selection
```

### Magic Number Validation Chain
```
MagicNumber validation:
├── RANGE: 1000-99999
├── UNIQUE: Should not conflict with other EAs
└── REQUIRED: For trade identification
```## CONDITIONAL VISIBILITY LOGIC

### Interface Behavior Rules
```
1. RandomizeDelay visibility:
   - VISIBLE: Only when UseEntryDelay = true
   - HIDDEN: When UseEntryDelay = false

2. MaxDelay visibility:
   - VISIBLE: Only when UseEntryDelay = true  
   - HIDDEN: When UseEntryDelay = false

3. MaxLSOffset visibility:
   - VISIBLE: Only when RandomizeLSAmount = true
   - HIDDEN: When RandomizeLSAmount = false

4. PerCashAmount visibility:
   - VISIBLE: Only when AutoScale = true
   - HIDDEN: When AutoScale = false

5. CSF Parameters visibility:
   - CSFStart, CSFTimeframe, CSFType, MinTimeBetweenCSTrades
   - VISIBLE: Only when UseCandlestickFilter = true
   - HIDDEN: When UseCandlestickFilter = false

6. GT Parameters visibility:
   - GTPipStep, GTTP, GTLevels, GTEntryDirection
   - VISIBLE: Only when UseGhostTrades = true
   - HIDDEN: When UseGhostTrades = false

7. MA Parameters visibility:
   - MAFilterType, MAEntryDelay, MAMethod
   - VISIBLE: Only when UseMAFilter = true
   - HIDDEN: When UseMAFilter = false
```

## BUSINESS LOGIC DEPENDENCIES

### Trading Logic Constraints
```
1. Bi-Directional Mode Impact:
   - UseBiDirectionalMode = true
   - AFFECTS: AllowTradeDirection behavior
   - ENABLES: Simultaneous buy/sell positions

2. Strategy Name Impact:
   - StrategyName != ""
   - AFFECTS: Trade comment and identification
   - ENABLES: Multi-strategy tracking

3. Invert Entry Direction Impact:
   - InvertEntryDirection = true
   - AFFECTS: All entry signal interpretation
   - REVERSES: Buy signals become sell signals and vice versa
```

## IMPLEMENTATION REQUIREMENTS

### MQL5 OnInit() Validation Sequence
```
1. Validate core parameters (MagicNumber, LSAmount, MaxLotSize)
2. Check dependency relationships
3. Disable dependent parameters if parent is false
4. Validate range constraints
5. Display validation errors if any
6. Return INIT_PARAMETERS_INCORRECT if validation fails
```

### Parameter Update Event Handling
```
1. Monitor parameter changes in real-time
2. Update dependent parameter visibility
3. Re-validate affected parameter ranges
4. Maintain parameter consistency
5. Update interface display accordingly
```

## DEPENDENCY IMPLEMENTATION STATUS

✅ **Primary Dependencies**: 6 dependency chains mapped  
✅ **Validation Dependencies**: 3 validation chains defined  
✅ **Conditional Visibility**: 7 visibility rules documented  
✅ **Business Logic**: 3 logic constraints identified  
✅ **Implementation Plan**: Validation sequence defined  

**READY FOR PHASE 2 IMPLEMENTATION**
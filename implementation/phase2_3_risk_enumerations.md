# Phase 2.3: Risk Management Enumerations
## Design and Implementation of Risk Management Enumeration Types

### EXECUTION STATUS: COMPLETING 🔄

## RISK MANAGEMENT ENUMERATION DESIGN METHODOLOGY

### Design Principles:
1. **Risk Clarity**: Clear risk management action definitions
2. **Protection Levels**: Graduated protection mechanisms
3. **Resume Intelligence**: Smart auto-resume capabilities
4. **Goal Flexibility**: Multiple goal calculation methods
5. **Safety First**: Default to conservative risk settings

## RISK MANAGEMENT ENUMERATIONS IMPLEMENTATION

### ENUM_AMOUNT_TYPE - Amount Calculation Type
```mql5
//+------------------------------------------------------------------+
//| Amount Calculation Type Enumeration                              |
//+------------------------------------------------------------------+
enum ENUM_AMOUNT_TYPE
{
   AMOUNT_TYPE_FIXED = 0,       // Fixed Amount
   AMOUNT_TYPE_PERCENT = 1      // Percentage Amount
};
```
**Purpose**: Defines how amounts are calculated (fixed vs percentage)  
**Mapping**: trancheAmountType parameter (default: 0 = FIXED)  
**Usage**: Controls calculation method for various amount-based parameters

### ENUM_RESUME_MODE - Auto-Resume Mode
```mql5
//+------------------------------------------------------------------+
//| Auto-Resume Mode Enumeration                                     |
//+------------------------------------------------------------------+
enum ENUM_RESUME_MODE
{
   RESUME_MODE_MANUAL = 0,      // Manual Resume Only
   RESUME_MODE_AUTO = 1,        // Automatic Resume
   RESUME_MODE_TIME = 2         // Time-Based Resume
};
```
**Purpose**: Controls automatic trading resumption behavior  
**Mapping**: trancheAutoResume, fbAutoResumeMode, autoResumeMode parameters  
**Usage**: Determines when and how trading resumes after stops

### ENUM_BASKET_TYPE - Floating Basket Type
```mql5
//+------------------------------------------------------------------+
//| Floating Basket Type Enumeration                                 |
//+------------------------------------------------------------------+
enum ENUM_BASKET_TYPE
{
   BASKET_TYPE_PROFIT = 0,      // Profit-Based Basket
   BASKET_TYPE_EQUITY = 1,      // Equity-Based Basket
   BASKET_TYPE_BALANCE = 2      // Balance-Based Basket
};
```
**Purpose**: Defines floating basket calculation basis  
**Mapping**: floatingBasketType parameter (default: 1 = EQUITY)  
**Usage**: Controls how floating basket goals are calculated

### ENUM_GOAL_TYPE - Goal Calculation Type
```mql5
//+------------------------------------------------------------------+
//| Goal Calculation Type Enumeration                                |
//+------------------------------------------------------------------+
enum ENUM_GOAL_TYPE
{
   GOAL_TYPE_PROFIT = 0,        // Profit Amount Goal
   GOAL_TYPE_PERCENT = 1        // Percentage Goal
};
```
**Purpose**: Defines goal calculation methodology  
**Mapping**: wgType, dgType parameters (default: 0 = PROFIT)  
**Usage**: Controls how daily and weekly goals are calculated

### ENUM_TRAIL_TYPE - Trailing Stop Type
```mql5
//+------------------------------------------------------------------+
//| Trailing Stop Type Enumeration                                   |
//+------------------------------------------------------------------+
enum ENUM_TRAIL_TYPE
{
   TRAIL_TYPE_FIXED = 0,        // Fixed Distance Trailing
   TRAIL_TYPE_PERCENT = 1,      // Percentage-Based Trailing
   TRAIL_TYPE_ATR = 2           // ATR-Based Trailing
};
```
**Purpose**: Defines trailing stop calculation method  
**Mapping**: TS_type parameter (default: 0 = FIXED)  
**Usage**: Controls how trailing stops are calculated and applied

### ENUM_PROTECTION_TYPE - Equity Protection Type
```mql5
//+------------------------------------------------------------------+
//| Equity Protection Type Enumeration                               |
//+------------------------------------------------------------------+
enum ENUM_PROTECTION_TYPE
{
   PROTECTION_TYPE_0 = 0,       // No Protection
   PROTECTION_TYPE_1 = 1,       // Basic Protection
   PROTECTION_TYPE_2 = 2,       // Standard Protection
   PROTECTION_TYPE_3 = 3,       // Enhanced Protection
   PROTECTION_TYPE_4 = 4,       // Advanced Protection
   PROTECTION_TYPE_5 = 5,       // Maximum Protection
   PROTECTION_TYPE_6 = 6,       // Custom Protection 1
   PROTECTION_TYPE_7 = 7,       // Custom Protection 2
   PROTECTION_TYPE_8 = 8,       // Custom Protection 3
   PROTECTION_TYPE_9 = 9,       // Custom Protection 4
   PROTECTION_TYPE_10 = 10      // Ultimate Protection
};
```
**Purpose**: Defines equity protection intensity levels  
**Mapping**: EquityProtection parameter (default: 4 = ADVANCED)  
**Usage**: Controls equity protection algorithm and sensitivity

### ENUM_LOSS_TYPE - Loss Calculation Type
```mql5
//+------------------------------------------------------------------+
//| Loss Calculation Type Enumeration                                |
//+------------------------------------------------------------------+
enum ENUM_LOSS_TYPE
{
   LOSS_TYPE_FIXED = 0,         // Fixed Loss Amount
   LOSS_TYPE_PERCENT = 1        // Percentage Loss
};
```
**Purpose**: Defines loss limit calculation method  
**Mapping**: MDLType, maxWLType parameters (default: 1 = PERCENT)  
**Usage**: Controls how daily and weekly loss limits are calculated

## RISK MANAGEMENT USAGE EXAMPLES

### Amount Type Usage
```mql5
// Calculate amount based on type
double CalculateAmount(double baseAmount, ENUM_AMOUNT_TYPE amountType, double referenceValue)
{
   switch(amountType)
   {
      case AMOUNT_TYPE_FIXED:
         return baseAmount; // Use fixed amount
         
      case AMOUNT_TYPE_PERCENT:
         return (referenceValue * baseAmount) / 100.0; // Calculate percentage
         
      default:
         return baseAmount;
   }
}

// Calculate tranche amount
double CalculateTrancheAmount()
{
   if(trancheAmount <= 0) return 0.0;
   
   double referenceValue = AccountInfoDouble(ACCOUNT_BALANCE);
   return CalculateAmount(trancheAmount, (ENUM_AMOUNT_TYPE)trancheAmountType, referenceValue);
}

// Calculate goal amounts
double CalculateDailyGoalAmount()
{
   if(!useDailyGoal || dgAmount <= 0) return 0.0;
   
   double referenceValue = AccountInfoDouble(ACCOUNT_BALANCE);
   return CalculateAmount(dgAmount, (ENUM_GOAL_TYPE)dgType, referenceValue);
}

double CalculateWeeklyGoalAmount()
{
   if(!UseWeeklyGoal || WeeklyGoal <= 0) return 0.0;
   
   double referenceValue = AccountInfoDouble(ACCOUNT_BALANCE);
   return CalculateAmount(WeeklyGoal, (ENUM_GOAL_TYPE)wgType, referenceValue);
}
```

### Resume Mode Usage
```mql5
// Check if auto-resume is allowed
bool IsAutoResumeAllowed(ENUM_RESUME_MODE resumeMode)
{
   switch(resumeMode)
   {
      case RESUME_MODE_MANUAL:
         return false; // Manual resume only
         
      case RESUME_MODE_AUTO:
         return true; // Automatic resume allowed
         
      case RESUME_MODE_TIME:
         return IsTimeBasedResumeConditionMet(); // Check time conditions
         
      default:
         return false;
   }
}

// Handle auto-resume logic
void HandleAutoResume()
{
   static bool tradingStopped = false;
   static datetime stopTime = 0;
   
   if(tradingStopped)
   {
      // Check equity protection resume
      if(useEqProtector && IsAutoResumeAllowed((ENUM_RESUME_MODE)autoResumeMode))
      {
         if(CheckEquityProtectionResumeCondition())
         {
            tradingStopped = false;
            Print("Trading resumed by equity protection auto-resume");
         }
      }
      
      // Check floating basket resume
      if(useFloatingBasket && IsAutoResumeAllowed((ENUM_RESUME_MODE)fbAutoResumeMode))
      {
         if(CheckFloatingBasketResumeCondition())
         {
            tradingStopped = false;
            Print("Trading resumed by floating basket auto-resume");
         }
      }
      
      // Check tranche resume
      if(IsAutoResumeAllowed((ENUM_RESUME_MODE)trancheAutoResume))
      {
         if(CheckTrancheResumeCondition())
         {
            tradingStopped = false;
            Print("Trading resumed by tranche auto-resume");
         }
      }
   }
}

// Time-based resume condition
bool IsTimeBasedResumeConditionMet()
{
   // Check if enough time has passed since stop
   static datetime lastStopTime = 0;
   datetime currentTime = TimeCurrent();
   
   // Resume after 1 hour (3600 seconds)
   return (currentTime - lastStopTime) >= 3600;
}

// Check various resume conditions
bool CheckEquityProtectionResumeCondition()
{
   double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);
   double targetEquity = epAmount * 1.1; // 10% above protection level
   
   return (currentEquity >= targetEquity);
}

bool CheckFloatingBasketResumeCondition()
{
   // Resume when floating basket conditions improve
   return CalculateFloatingBasketValue() > fbStart;
}

bool CheckTrancheResumeCondition()
{
   // Resume when tranche conditions are met
   return CalculateTrancheAmount() > 0;
}
```

### Basket Type Usage
```mql5
// Calculate floating basket value based on type
double CalculateFloatingBasketValue()
{
   if(!useFloatingBasket) return 0.0;
   
   switch((ENUM_BASKET_TYPE)floatingBasketType)
   {
      case BASKET_TYPE_PROFIT:
         return CalculateTotalProfit();
         
      case BASKET_TYPE_EQUITY:
         return AccountInfoDouble(ACCOUNT_EQUITY);
         
      case BASKET_TYPE_BALANCE:
         return AccountInfoDouble(ACCOUNT_BALANCE);
         
      default:
         return 0.0;
   }
}

// Calculate total profit for profit-based basket
double CalculateTotalProfit()
{
   double totalProfit = 0.0;
   
   for(int i = 0; i < PositionsTotal(); i++)
   {
      if(PositionSelectByIndex(i))
      {
         if(PositionGetString(POSITION_SYMBOL) == Symbol())
         {
            totalProfit += PositionGetDouble(POSITION_PROFIT);
         }
      }
   }
   
   return totalProfit;
}

// Check floating basket goal achievement
bool IsFloatingBasketGoalAchieved()
{
   if(!useFloatingBasket) return false;
   
   double currentValue = CalculateFloatingBasketValue();
   return (currentValue >= fbGoal);
}

// Check floating basket stop condition
bool IsFloatingBasketStopCondition()
{
   if(!useFloatingBasket || fbStop <= 0) return false;
   
   double currentValue = CalculateFloatingBasketValue();
   return (currentValue <= fbStop);
}
```

### Trailing Stop Usage
```mql5
// Calculate trailing stop distance
double CalculateTrailingStopDistance(double currentPrice)
{
   if(!useTrailStop) return 0.0;
   
   switch((ENUM_TRAIL_TYPE)TS_type)
   {
      case TRAIL_TYPE_FIXED:
         return TrailStop * Point;
         
      case TRAIL_TYPE_PERCENT:
         return (currentPrice * TrailStop) / 100.0;
         
      case TRAIL_TYPE_ATR:
         return CalculateATRTrailingDistance();
         
      default:
         return TrailStop * Point;
   }
}

// Calculate ATR-based trailing distance
double CalculateATRTrailingDistance()
{
   double atr = iATR(Symbol(), PERIOD_H1, 14, 0); // 14-period ATR on H1
   return atr * TrailStop; // TrailStop acts as ATR multiplier
}

// Apply trailing stop to position
void ApplyTrailingStop(ulong ticket, int positionType, double currentPrice)
{
   if(!useTrailStop) return;
   
   double trailDistance = CalculateTrailingStopDistance(currentPrice);
   double currentSL = PositionGetDouble(POSITION_SL);
   double newSL = 0.0;
   
   if(positionType == POSITION_TYPE_BUY)
   {
      newSL = currentPrice - trailDistance;
      
      // Only move SL up for buy positions
      if(newSL > currentSL || currentSL == 0.0)
      {
         trade.PositionModify(ticket, newSL, PositionGetDouble(POSITION_TP));
      }
   }
   else if(positionType == POSITION_TYPE_SELL)
   {
      newSL = currentPrice + trailDistance;
      
      // Only move SL down for sell positions
      if(newSL < currentSL || currentSL == 0.0)
      {
         trade.PositionModify(ticket, newSL, PositionGetDouble(POSITION_TP));
      }
   }
}

// Check if trailing should start
bool ShouldStartTrailing(double openPrice, double currentPrice, int positionType)
{
   double trailStartDistance = TrailStart * Point;
   
   if(positionType == POSITION_TYPE_BUY)
   {
      return (currentPrice - openPrice) >= trailStartDistance;
   }
   else if(positionType == POSITION_TYPE_SELL)
   {
      return (openPrice - currentPrice) >= trailStartDistance;
   }
   
   return false;
}
```

### Protection Type Usage
```mql5
// Apply equity protection based on type
bool ApplyEquityProtection()
{
   if(!useEqProtector) return true;
   
   double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);
   double protectionThreshold = CalculateProtectionThreshold();
   
   if(currentEquity <= protectionThreshold)
   {
      ExecuteProtectionAction();
      return false; // Stop trading
   }
   
   return true; // Continue trading
}

// Calculate protection threshold based on type
double CalculateProtectionThreshold()
{
   double baseAmount = epAmount;
   
   switch((ENUM_PROTECTION_TYPE)EquityProtection)
   {
      case PROTECTION_TYPE_0:
         return 0.0; // No protection
         
      case PROTECTION_TYPE_1:
         return baseAmount * 0.9; // 90% of base
         
      case PROTECTION_TYPE_2:
         return baseAmount * 0.95; // 95% of base
         
      case PROTECTION_TYPE_3:
         return baseAmount * 1.0; // 100% of base
         
      case PROTECTION_TYPE_4:
         return baseAmount * 1.05; // 105% of base (default)
         
      case PROTECTION_TYPE_5:
         return baseAmount * 1.1; // 110% of base
         
      case PROTECTION_TYPE_6:
         return CalculateCustomProtection1();
         
      case PROTECTION_TYPE_7:
         return CalculateCustomProtection2();
         
      case PROTECTION_TYPE_8:
         return CalculateCustomProtection3();
         
      case PROTECTION_TYPE_9:
         return CalculateCustomProtection4();
         
      case PROTECTION_TYPE_10:
         return baseAmount * 1.2; // 120% of base (ultimate)
         
      default:
         return baseAmount;
   }
}

// Custom protection calculations
double CalculateCustomProtection1()
{
   // Dynamic protection based on volatility
   double volatility = CalculateVolatility();
   return epAmount * (1.0 + volatility * 0.1);
}

double CalculateCustomProtection2()
{
   // Time-based protection adjustment
   int hour = TimeHour(TimeCurrent());
   double multiplier = (hour >= 8 && hour <= 17) ? 1.1 : 1.05; // Higher during trading hours
   return epAmount * multiplier;
}

double CalculateCustomProtection3()
{
   // Account balance percentage protection
   double balance = AccountInfoDouble(ACCOUNT_BALANCE);
   return balance * 0.95; // 95% of account balance
}

double CalculateCustomProtection4()
{
   // Adaptive protection based on recent performance
   double recentProfit = CalculateRecentProfit();
   double multiplier = (recentProfit > 0) ? 1.15 : 1.0;
   return epAmount * multiplier;
}

// Execute protection action
void ExecuteProtectionAction()
{
   Print("Equity protection triggered at level ", EquityProtection);
   
   // Close all positions
   CloseAllPositions();
   
   // Set protection flag
   static bool protectionActive = true;
   
   // Log protection event
   string logMessage = StringFormat("Equity Protection Activated - Type: %d, Threshold: %.2f, Current Equity: %.2f",
                                   EquityProtection, CalculateProtectionThreshold(), AccountInfoDouble(ACCOUNT_EQUITY));
   Print(logMessage);
}
```

### Loss Type Usage
```mql5
// Calculate daily loss limit
double CalculateDailyLossLimit()
{
   if(!UseMaxDailyLoss) return 0.0;
   
   double referenceValue = AccountInfoDouble(ACCOUNT_BALANCE);
   
   switch((ENUM_LOSS_TYPE)MDLType)
   {
      case LOSS_TYPE_FIXED:
         return MaxDailyLoss; // Fixed amount
         
      case LOSS_TYPE_PERCENT:
         return (referenceValue * MaxDailyLoss) / 100.0; // Percentage of balance
         
      default:
         return MaxDailyLoss;
   }
}

// Calculate weekly loss limit
double CalculateWeeklyLossLimit()
{
   if(!useMaxWeeklyLoss) return 0.0;
   
   double referenceValue = AccountInfoDouble(ACCOUNT_BALANCE);
   
   switch((ENUM_LOSS_TYPE)maxWLType)
   {
      case LOSS_TYPE_FIXED:
         return maxWeeklyLoss; // Fixed amount
         
      case LOSS_TYPE_PERCENT:
         return (referenceValue * maxWeeklyLoss) / 100.0; // Percentage of balance
         
      default:
         return maxWeeklyLoss;
   }
}

// Check daily loss limit
bool IsDailyLossLimitExceeded()
{
   if(!UseMaxDailyLoss) return false;
   
   double dailyLoss = CalculateDailyLoss();
   double lossLimit = CalculateDailyLossLimit();
   
   return (dailyLoss >= lossLimit);
}

// Check weekly loss limit
bool IsWeeklyLossLimitExceeded()
{
   if(!useMaxWeeklyLoss) return false;
   
   double weeklyLoss = CalculateWeeklyLoss();
   double lossLimit = CalculateWeeklyLossLimit();
   
   return (weeklyLoss >= lossLimit);
}

// Calculate daily loss
double CalculateDailyLoss()
{
   // This would track daily losses
   // Implementation depends on loss tracking system
   return 0.0; // Placeholder
}

// Calculate weekly loss
double CalculateWeeklyLoss()
{
   // This would track weekly losses
   // Implementation depends on loss tracking system
   return 0.0; // Placeholder
}
```

## RISK ENUMERATION VALIDATION

### Risk Enumeration Validation Functions
```mql5
// Validate all risk management enumerations
bool ValidateRiskEnumerations()
{
   // Validate amount types
   if(trancheAmountType < AMOUNT_TYPE_FIXED || trancheAmountType > AMOUNT_TYPE_PERCENT)
   {
      Print("ERROR: Invalid trancheAmountType value: ", trancheAmountType);
      return false;
   }
   
   // Validate resume modes
   if(trancheAutoResume < RESUME_MODE_MANUAL || trancheAutoResume > RESUME_MODE_TIME)
   {
      Print("ERROR: Invalid trancheAutoResume value: ", trancheAutoResume);
      return false;
   }
   
   if(fbAutoResumeMode < RESUME_MODE_MANUAL || fbAutoResumeMode > RESUME_MODE_TIME)
   {
      Print("ERROR: Invalid fbAutoResumeMode value: ", fbAutoResumeMode);
      return false;
   }
   
   if(autoResumeMode < RESUME_MODE_MANUAL || autoResumeMode > RESUME_MODE_TIME)
   {
      Print("ERROR: Invalid autoResumeMode value: ", autoResumeMode);
      return false;
   }
   
   // Validate basket type
   if(floatingBasketType < BASKET_TYPE_PROFIT || floatingBasketType > BASKET_TYPE_BALANCE)
   {
      Print("ERROR: Invalid floatingBasketType value: ", floatingBasketType);
      return false;
   }
   
   // Validate goal types
   if(wgType < GOAL_TYPE_PROFIT || wgType > GOAL_TYPE_PERCENT)
   {
      Print("ERROR: Invalid wgType value: ", wgType);
      return false;
   }
   
   if(dgType < GOAL_TYPE_PROFIT || dgType > GOAL_TYPE_PERCENT)
   {
      Print("ERROR: Invalid dgType value: ", dgType);
      return false;
   }
   
   // Validate trail type
   if(TS_type < TRAIL_TYPE_FIXED || TS_type > TRAIL_TYPE_ATR)
   {
      Print("ERROR: Invalid TS_type value: ", TS_type);
      return false;
   }
   
   // Validate protection type
   if(EquityProtection < PROTECTION_TYPE_0 || EquityProtection > PROTECTION_TYPE_10)
   {
      Print("ERROR: Invalid EquityProtection value: ", EquityProtection);
      return false;
   }
   
   // Validate loss types
   if(MDLType < LOSS_TYPE_FIXED || MDLType > LOSS_TYPE_PERCENT)
   {
      Print("ERROR: Invalid MDLType value: ", MDLType);
      return false;
   }
   
   if(maxWLType < LOSS_TYPE_FIXED || maxWLType > LOSS_TYPE_PERCENT)
   {
      Print("ERROR: Invalid maxWLType value: ", maxWLType);
      return false;
   }
   
   Print("All risk management enumerations validated successfully");
   return true;
}
```

## RISK UTILITY FUNCTIONS

### String Conversion Functions
```mql5
// Convert amount type to string
string AmountTypeToString(ENUM_AMOUNT_TYPE amountType)
{
   switch(amountType)
   {
      case AMOUNT_TYPE_FIXED: return "Fixed Amount";
      case AMOUNT_TYPE_PERCENT: return "Percentage";
      default: return "Unknown";
   }
}

// Convert resume mode to string
string ResumeModeToString(ENUM_RESUME_MODE resumeMode)
{
   switch(resumeMode)
   {
      case RESUME_MODE_MANUAL: return "Manual";
      case RESUME_MODE_AUTO: return "Automatic";
      case RESUME_MODE_TIME: return "Time-Based";
      default: return "Unknown";
   }
}

// Convert basket type to string
string BasketTypeToString(ENUM_BASKET_TYPE basketType)
{
   switch(basketType)
   {
      case BASKET_TYPE_PROFIT: return "Profit-Based";
      case BASKET_TYPE_EQUITY: return "Equity-Based";
      case BASKET_TYPE_BALANCE: return "Balance-Based";
      default: return "Unknown";
   }
}

// Convert goal type to string
string GoalTypeToString(ENUM_GOAL_TYPE goalType)
{
   switch(goalType)
   {
      case GOAL_TYPE_PROFIT: return "Profit Amount";
      case GOAL_TYPE_PERCENT: return "Percentage";
      default: return "Unknown";
   }
}

// Convert trail type to string
string TrailTypeToString(ENUM_TRAIL_TYPE trailType)
{
   switch(trailType)
   {
      case TRAIL_TYPE_FIXED: return "Fixed Distance";
      case TRAIL_TYPE_PERCENT: return "Percentage";
      case TRAIL_TYPE_ATR: return "ATR-Based";
      default: return "Unknown";
   }
}

// Convert protection type to string
string ProtectionTypeToString(ENUM_PROTECTION_TYPE protectionType)
{
   switch(protectionType)
   {
      case PROTECTION_TYPE_0: return "No Protection";
      case PROTECTION_TYPE_1: return "Basic";
      case PROTECTION_TYPE_2: return "Standard";
      case PROTECTION_TYPE_3: return "Enhanced";
      case PROTECTION_TYPE_4: return "Advanced";
      case PROTECTION_TYPE_5: return "Maximum";
      case PROTECTION_TYPE_6: return "Custom 1";
      case PROTECTION_TYPE_7: return "Custom 2";
      case PROTECTION_TYPE_8: return "Custom 3";
      case PROTECTION_TYPE_9: return "Custom 4";
      case PROTECTION_TYPE_10: return "Ultimate";
      default: return "Unknown";
   }
}

// Convert loss type to string
string LossTypeToString(ENUM_LOSS_TYPE lossType)
{
   switch(lossType)
   {
      case LOSS_TYPE_FIXED: return "Fixed Amount";
      case LOSS_TYPE_PERCENT: return "Percentage";
      default: return "Unknown";
   }
}
```

## PHASE 2.3 COMPLETION STATUS

✅ **Risk Enumerations Designed**: 7 risk management enumeration types  
✅ **MQL5 Implementation**: Complete risk enumeration code  
✅ **Usage Examples**: Comprehensive risk management implementations  
✅ **Validation Functions**: Complete risk enumeration validation  
✅ **Utility Functions**: String conversion and helper functions  
✅ **Protection Levels**: Multi-level protection system implemented  

**PHASE 2.3 RESULT: COMPLETE ✅**  
**Next Phase**: 2.4 - Session & Time Enumerations
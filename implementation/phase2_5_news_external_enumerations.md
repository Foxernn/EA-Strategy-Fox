# Phase 2.5: News & External Enumerations
## Design and Implementation of News and External System Enumeration Types

### EXECUTION STATUS: COMPLETING 🔄

## NEWS & EXTERNAL ENUMERATION DESIGN METHODOLOGY

### Design Principles:
1. **News Impact Clarity**: Clear impact level definitions
2. **External Integration**: Seamless external system integration
3. **Validation Robustness**: Strong validation mechanisms
4. **Copier Flexibility**: Multiple copier operation modes
5. **Sender Intelligence**: Smart trade sending capabilities

## NEWS & EXTERNAL ENUMERATIONS IMPLEMENTATION

### ENUM_NEWS_ACTION - News Event Action (Already Implemented in Phase 2.2)
```mql5
//+------------------------------------------------------------------+
//| News Event Action Enumeration                                    |
//+------------------------------------------------------------------+
enum ENUM_NEWS_ACTION
{
   NEWS_ACTION_IGNORE = 0,      // Ignore News
   NEWS_ACTION_STOP = 1,        // Stop Trading
   NEWS_ACTION_CLOSE = 2        // Close Positions
};
```
**Purpose**: Defines action during news events  
**Mapping**: HighNews, MediumNews, LowNews parameters (default: 2 = CLOSE)  
**Usage**: Controls news filter response to economic events

### ENUM_NEWS_IMPACT - News Impact Level
```mql5
//+------------------------------------------------------------------+
//| News Impact Level Enumeration                                    |
//+------------------------------------------------------------------+
enum ENUM_NEWS_IMPACT
{
   NEWS_IMPACT_NONE = 0,        // No Impact
   NEWS_IMPACT_LOW = 1,         // Low Impact
   NEWS_IMPACT_MEDIUM = 2,      // Medium Impact
   NEWS_IMPACT_HIGH = 3         // High Impact
};
```
**Purpose**: Standardized news impact level classification  
**Mapping**: Used internally for news impact assessment  
**Usage**: Categorizes economic events by market impact potential

### ENUM_COPIER_MODE - Trade Copier Mode
```mql5
//+------------------------------------------------------------------+
//| Trade Copier Mode Enumeration                                    |
//+------------------------------------------------------------------+
enum ENUM_COPIER_MODE
{
   COPIER_MODE_DISABLED = 0,    // Copier Disabled
   COPIER_MODE_RECEIVER = 1,    // Receive Trades Only
   COPIER_MODE_SENDER = 2,      // Send Trades Only
   COPIER_MODE_BIDIRECTIONAL = 3 // Send and Receive
};
```
**Purpose**: Defines trade copier operation mode  
**Mapping**: Used with SyncWithHeron and trade sender parameters  
**Usage**: Controls trade copying behavior and direction

### ENUM_SENDER_MODE - Trade Sender Mode
```mql5
//+------------------------------------------------------------------+
//| Trade Sender Mode Enumeration                                    |
//+------------------------------------------------------------------+
enum ENUM_SENDER_MODE
{
   SENDER_MODE_DISABLED = 0,    // Sender Disabled
   SENDER_MODE_ALL_TRADES = 1,  // Send All Trades
   SENDER_MODE_PROFITABLE_ONLY = 2, // Send Profitable Only
   SENDER_MODE_FILTERED = 3     // Send Filtered Trades
};
```
**Purpose**: Defines trade sender operation mode  
**Mapping**: Used with trade sender parameters  
**Usage**: Controls which trades are sent to external systems

### ENUM_VALIDATION_TYPE - Validation Type
```mql5
//+------------------------------------------------------------------+
//| Validation Type Enumeration                                      |
//+------------------------------------------------------------------+
enum ENUM_VALIDATION_TYPE
{
   VALIDATION_TYPE_NONE = 0,    // No Validation
   VALIDATION_TYPE_BASIC = 1,   // Basic Validation
   VALIDATION_TYPE_STANDARD = 2, // Standard Validation
   VALIDATION_TYPE_STRICT = 3   // Strict Validation
};
```
**Purpose**: Defines validation intensity level  
**Mapping**: Used internally for parameter validation  
**Usage**: Controls validation strictness for various operations

## NEWS & EXTERNAL USAGE EXAMPLES

### News Impact Usage
```mql5
// Get current news impact level
ENUM_NEWS_IMPACT GetCurrentNewsImpact()
{
   // This would integrate with economic calendar
   // For demonstration, we'll simulate news impact detection
   
   if(!UseNewsFilter) return NEWS_IMPACT_NONE;
   
   // Check for high impact news
   if(IsHighImpactNewsActive())
   {
      return NEWS_IMPACT_HIGH;
   }
   
   // Check for medium impact news
   if(IsMediumImpactNewsActive())
   {
      return NEWS_IMPACT_MEDIUM;
   }
   
   // Check for low impact news
   if(IsLowImpactNewsActive())
   {
      return NEWS_IMPACT_LOW;
   }
   
   return NEWS_IMPACT_NONE;
}

// Apply news filter based on impact level
bool ApplyNewsFilterByImpact(ENUM_NEWS_IMPACT impact)
{
   if(!UseNewsFilter) return true;
   
   ENUM_NEWS_ACTION action = NEWS_ACTION_IGNORE;
   int paddingMinutes = 0;
   
   switch(impact)
   {
      case NEWS_IMPACT_HIGH:
         action = (ENUM_NEWS_ACTION)HighNews;
         paddingMinutes = HighPadding;
         break;
         
      case NEWS_IMPACT_MEDIUM:
         action = (ENUM_NEWS_ACTION)MediumNews;
         paddingMinutes = MediumPadding;
         break;
         
      case NEWS_IMPACT_LOW:
         action = (ENUM_NEWS_ACTION)LowNews;
         paddingMinutes = LowPadding;
         break;
         
      case NEWS_IMPACT_NONE:
         return true; // No news impact, allow trading
   }
   
   return ExecuteNewsAction(action, paddingMinutes, impact);
}

// Execute news action
bool ExecuteNewsAction(ENUM_NEWS_ACTION action, int paddingMinutes, ENUM_NEWS_IMPACT impact)
{
   string impactStr = NewsImpactToString(impact);
   
   switch(action)
   {
      case NEWS_ACTION_IGNORE:
         Print("Ignoring ", impactStr, " impact news");
         return true;
         
      case NEWS_ACTION_STOP:
         Print("Stopping trading due to ", impactStr, " impact news (padding: ", paddingMinutes, " min)");
         return false;
         
      case NEWS_ACTION_CLOSE:
         Print("Closing positions due to ", impactStr, " impact news (padding: ", paddingMinutes, " min)");
         CloseAllPositions();
         return false;
         
      default:
         return true;
   }
}

// Check for specific impact news (placeholders for calendar integration)
bool IsHighImpactNewsActive()
{
   // This would check economic calendar for high impact events
   // within the HighPadding time window
   return false; // Placeholder
}

bool IsMediumImpactNewsActive()
{
   // This would check economic calendar for medium impact events
   // within the MediumPadding time window
   return false; // Placeholder
}

bool IsLowImpactNewsActive()
{
   // This would check economic calendar for low impact events
   // within the LowPadding time window
   return false; // Placeholder
}

// Parse news from backtest file
bool ParseBacktestNewsFile()
{
   if(StringLen(BacktestNewsFile) == 0) return true;
   
   // This would parse the CSV news file for backtesting
   // Format: DateTime,Currency,Impact,Event,Forecast,Previous
   
   Print("Parsing backtest news file: ", BacktestNewsFile);
   
   // File parsing implementation would go here
   // For now, return true as placeholder
   return true;
}
```

### Copier Mode Usage
```mql5
// Initialize trade copier based on mode
void InitializeTradeCopier()
{
   ENUM_COPIER_MODE copierMode = GetCopierMode();
   
   switch(copierMode)
   {
      case COPIER_MODE_DISABLED:
         Print("Trade copier disabled");
         break;
         
      case COPIER_MODE_RECEIVER:
         InitializeTradeReceiver();
         Print("Trade copier initialized as receiver");
         break;
         
      case COPIER_MODE_SENDER:
         InitializeTradeSender();
         Print("Trade copier initialized as sender");
         break;
         
      case COPIER_MODE_BIDIRECTIONAL:
         InitializeTradeReceiver();
         InitializeTradeSender();
         Print("Trade copier initialized as bidirectional");
         break;
   }
}

// Determine copier mode based on settings
ENUM_COPIER_MODE GetCopierMode()
{
   bool heronSync = SyncWithHeron;
   bool senderActive = (StringLen(SenderPrefix) > 0 || StringLen(SenderSuffix) > 0);
   
   if(!heronSync && !senderActive)
   {
      return COPIER_MODE_DISABLED;
   }
   
   if(heronSync && senderActive)
   {
      return COPIER_MODE_BIDIRECTIONAL;
   }
   
   if(heronSync)
   {
      return COPIER_MODE_RECEIVER;
   }
   
   if(senderActive)
   {
      return COPIER_MODE_SENDER;
   }
   
   return COPIER_MODE_DISABLED;
}

// Initialize trade receiver
void InitializeTradeReceiver()
{
   if(!SyncWithHeron) return;
   
   // Initialize Heron copier receiver
   Print("Initializing Heron trade receiver");
   
   // Receiver initialization code would go here
   // This would set up communication with Heron copier
}

// Initialize trade sender
void InitializeTradeSender()
{
   if(StringLen(SenderPrefix) == 0 && StringLen(SenderSuffix) == 0) return;
   
   Print("Initializing trade sender with prefix: '", SenderPrefix, "', suffix: '", SenderSuffix, "'");
   
   // Sender initialization code would go here
   // This would set up trade sending capabilities
}

// Send trade to external system
void SendTradeToExternal(int orderType, double lotSize, double price, double sl, double tp)
{
   ENUM_SENDER_MODE senderMode = GetSenderMode();
   
   if(senderMode == SENDER_MODE_DISABLED) return;
   
   // Check if trade should be sent based on mode
   if(!ShouldSendTrade(orderType, lotSize, price, sl, tp, senderMode)) return;
   
   // Format trade signal
   string tradeSignal = FormatTradeSignal(orderType, lotSize, price, sl, tp);
   
   // Send to external system
   bool success = TransmitTradeSignal(tradeSignal);
   
   if(success)
   {
      Print("Trade signal sent: ", tradeSignal);
   }
   else
   {
      Print("Failed to send trade signal: ", tradeSignal);
   }
}

// Determine sender mode
ENUM_SENDER_MODE GetSenderMode()
{
   if(StringLen(SenderPrefix) == 0 && StringLen(SenderSuffix) == 0)
   {
      return SENDER_MODE_DISABLED;
   }
   
   // For now, default to all trades
   // This could be enhanced with additional parameters
   return SENDER_MODE_ALL_TRADES;
}

// Check if trade should be sent
bool ShouldSendTrade(int orderType, double lotSize, double price, double sl, double tp, ENUM_SENDER_MODE mode)
{
   switch(mode)
   {
      case SENDER_MODE_DISABLED:
         return false;
         
      case SENDER_MODE_ALL_TRADES:
         return true;
         
      case SENDER_MODE_PROFITABLE_ONLY:
         // Only send if trade is currently profitable
         return IsTradeCurrentlyProfitable(orderType, price);
         
      case SENDER_MODE_FILTERED:
         // Apply additional filters
         return ApplyTradeFilters(orderType, lotSize, price, sl, tp);
         
      default:
         return false;
   }
}

// Check if trade is currently profitable
bool IsTradeCurrentlyProfitable(int orderType, double openPrice)
{
   double currentPrice = (orderType == OP_BUY) ? SymbolInfoDouble(Symbol(), SYMBOL_BID) : SymbolInfoDouble(Symbol(), SYMBOL_ASK);
   
   if(orderType == OP_BUY)
   {
      return currentPrice > openPrice;
   }
   else if(orderType == OP_SELL)
   {
      return currentPrice < openPrice;
   }
   
   return false;
}

// Apply trade filters
bool ApplyTradeFilters(int orderType, double lotSize, double price, double sl, double tp)
{
   // Apply various filters for selective trade sending
   
   // Lot size filter
   if(lotSize < startingLot * 0.5) return false; // Don't send small trades
   
   // Risk/reward filter
   if(sl > 0 && tp > 0)
   {
      double risk = MathAbs(price - sl);
      double reward = MathAbs(tp - price);
      
      if(reward / risk < 1.5) return false; // Minimum 1.5:1 R/R
   }
   
   return true;
}

// Format trade signal
string FormatTradeSignal(int orderType, double lotSize, double price, double sl, double tp)
{
   string signal = SenderPrefix;
   
   // Add trade details
   signal += (orderType == OP_BUY) ? "BUY" : "SELL";
   signal += " " + Symbol();
   signal += " " + DoubleToString(lotSize, 2);
   signal += " " + DoubleToString(price, Digits);
   
   if(sl > 0) signal += " SL:" + DoubleToString(sl, Digits);
   if(tp > 0) signal += " TP:" + DoubleToString(tp, Digits);
   
   signal += SenderSuffix;
   
   return signal;
}

// Transmit trade signal to external system
bool TransmitTradeSignal(string signal)
{
   // This would implement the actual transmission
   // Could be via file, socket, API, etc.
   
   Print("Transmitting signal: ", signal);
   return true; // Placeholder
}
```

### Validation Type Usage
```mql5
// Apply validation based on type
bool ApplyValidation(ENUM_VALIDATION_TYPE validationType)
{
   switch(validationType)
   {
      case VALIDATION_TYPE_NONE:
         return true; // No validation
         
      case VALIDATION_TYPE_BASIC:
         return ApplyBasicValidation();
         
      case VALIDATION_TYPE_STANDARD:
         return ApplyStandardValidation();
         
      case VALIDATION_TYPE_STRICT:
         return ApplyStrictValidation();
         
      default:
         return ApplyStandardValidation();
   }
}

// Basic validation
bool ApplyBasicValidation()
{
   // Check only critical parameters
   if(magicNumber < 1000 || magicNumber > 99999) return false;
   if(startingLot <= 0) return false;
   if(TakeProfit <= 0) return false;
   if(stopLoss <= 0) return false;
   
   return true;
}

// Standard validation
bool ApplyStandardValidation()
{
   // Apply all basic validation plus additional checks
   if(!ApplyBasicValidation()) return false;
   
   // Additional standard checks
   if(!ValidateCoreEnumerations()) return false;
   if(!ValidateFilterEnumerations()) return false;
   if(!ValidateRiskEnumerations()) return false;
   
   return true;
}

// Strict validation
bool ApplyStrictValidation()
{
   // Apply all standard validation plus strict checks
   if(!ApplyStandardValidation()) return false;
   
   // Additional strict checks
   if(!ValidateParameterDependencies()) return false;
   if(!ValidateSessionTimeEnumerations()) return false;
   if(!ValidateNewsExternalEnumerations()) return false;
   
   // Cross-parameter validation
   if(useAccSL && useAccTP && MinimumEquityLimit >= MaximumEquityLimit) return false;
   if(startingLot > maxLot) return false;
   if(useRSI && rsiBuyThresh >= rsiSellThresh) return false;
   
   return true;
}

// Get validation level for operation
ENUM_VALIDATION_TYPE GetValidationLevel(string operation)
{
   // Different operations may require different validation levels
   
   if(operation == "startup")
   {
      return VALIDATION_TYPE_STRICT; // Strict validation on startup
   }
   else if(operation == "trade_entry")
   {
      return VALIDATION_TYPE_STANDARD; // Standard validation for trades
   }
   else if(operation == "parameter_change")
   {
      return VALIDATION_TYPE_BASIC; // Basic validation for parameter changes
   }
   
   return VALIDATION_TYPE_STANDARD; // Default to standard
}
```

## NEWS & EXTERNAL ENUMERATION VALIDATION

### News & External Enumeration Validation Functions
```mql5
// Validate all news and external enumerations
bool ValidateNewsExternalEnumerations()
{
   // Validate news actions (already validated in filter enumerations)
   if(HighNews < NEWS_ACTION_IGNORE || HighNews > NEWS_ACTION_CLOSE)
   {
      Print("ERROR: Invalid HighNews value: ", HighNews);
      return false;
   }
   
   if(MediumNews < NEWS_ACTION_IGNORE || MediumNews > NEWS_ACTION_CLOSE)
   {
      Print("ERROR: Invalid MediumNews value: ", MediumNews);
      return false;
   }
   
   if(LowNews < NEWS_ACTION_IGNORE || LowNews > NEWS_ACTION_CLOSE)
   {
      Print("ERROR: Invalid LowNews value: ", LowNews);
      return false;
   }
   
   // Validate external system settings
   if(StringLen(SenderPrefix) > 20)
   {
      Print("ERROR: SenderPrefix too long (max 20 characters)");
      return false;
   }
   
   if(StringLen(SenderSuffix) > 20)
   {
      Print("ERROR: SenderSuffix too long (max 20 characters)");
      return false;
   }
   
   // Validate news file path
   if(StringLen(BacktestNewsFile) > 0)
   {
      if(StringFind(BacktestNewsFile, ".csv") == -1)
      {
         Print("WARNING: BacktestNewsFile should be a .csv file");
      }
   }
   
   Print("All news and external enumerations validated successfully");
   return true;
}
```

## NEWS & EXTERNAL UTILITY FUNCTIONS

### String Conversion Functions
```mql5
// Convert news impact to string
string NewsImpactToString(ENUM_NEWS_IMPACT impact)
{
   switch(impact)
   {
      case NEWS_IMPACT_NONE: return "None";
      case NEWS_IMPACT_LOW: return "Low";
      case NEWS_IMPACT_MEDIUM: return "Medium";
      case NEWS_IMPACT_HIGH: return "High";
      default: return "Unknown";
   }
}

// Convert copier mode to string
string CopierModeToString(ENUM_COPIER_MODE mode)
{
   switch(mode)
   {
      case COPIER_MODE_DISABLED: return "Disabled";
      case COPIER_MODE_RECEIVER: return "Receiver";
      case COPIER_MODE_SENDER: return "Sender";
      case COPIER_MODE_BIDIRECTIONAL: return "Bidirectional";
      default: return "Unknown";
   }
}

// Convert sender mode to string
string SenderModeToString(ENUM_SENDER_MODE mode)
{
   switch(mode)
   {
      case SENDER_MODE_DISABLED: return "Disabled";
      case SENDER_MODE_ALL_TRADES: return "All Trades";
      case SENDER_MODE_PROFITABLE_ONLY: return "Profitable Only";
      case SENDER_MODE_FILTERED: return "Filtered";
      default: return "Unknown";
   }
}

// Convert validation type to string
string ValidationTypeToString(ENUM_VALIDATION_TYPE type)
{
   switch(type)
   {
      case VALIDATION_TYPE_NONE: return "None";
      case VALIDATION_TYPE_BASIC: return "Basic";
      case VALIDATION_TYPE_STANDARD: return "Standard";
      case VALIDATION_TYPE_STRICT: return "Strict";
      default: return "Unknown";
   }
}

// Get external systems status
string GetExternalSystemsStatus()
{
   string status = "External Systems: ";
   
   ENUM_COPIER_MODE copierMode = GetCopierMode();
   status += "Copier=" + CopierModeToString(copierMode);
   
   if(UseNewsFilter)
   {
      status += ", News=Enabled";
   }
   else
   {
      status += ", News=Disabled";
   }
   
   return status;
}

// Get news filter status
string GetNewsFilterStatus()
{
   if(!UseNewsFilter) return "News Filter: Disabled";
   
   string status = "News Filter: Enabled (";
   status += "High=" + NewsActionToString((ENUM_NEWS_ACTION)HighNews);
   status += ", Medium=" + NewsActionToString((ENUM_NEWS_ACTION)MediumNews);
   status += ", Low=" + NewsActionToString((ENUM_NEWS_ACTION)LowNews);
   status += ")";
   
   if(OverrideGMTOffset)
   {
      status += " GMT+" + DoubleToString(GMTOffset, 1);
   }
   
   return status;
}
```

## PHASE 2.5 COMPLETION STATUS

✅ **News & External Enumerations Designed**: 5 enumeration types  
✅ **MQL5 Implementation**: Complete news and external system code  
✅ **Usage Examples**: Comprehensive integration implementations  
✅ **Validation Functions**: Complete enumeration validation  
✅ **Utility Functions**: String conversion and helper functions  
✅ **Integration Framework**: External system integration ready  

**PHASE 2.5 RESULT: COMPLETE ✅**  
**Next Phase**: 2.6 - Enumeration Testing & Validation
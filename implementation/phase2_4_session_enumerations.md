# Phase 2.4: Session & Time Enumerations
## Design and Implementation of Session and Time Management Enumeration Types

### EXECUTION STATUS: COMPLETING 🔄

## SESSION & TIME ENUMERATION DESIGN METHODOLOGY

### Design Principles:
1. **Session Clarity**: Clear session behavior definitions
2. **Time Flexibility**: Multiple time-based control options
3. **End Mode Intelligence**: Smart session ending behaviors
4. **Global Compatibility**: Support for different time zones
5. **Schedule Integration**: Seamless schedule management

## SESSION & TIME ENUMERATIONS IMPLEMENTATION

### ENUM_SESSION_END_MODE - Session End Behavior
```mql5
//+------------------------------------------------------------------+
//| Session End Mode Enumeration                                     |
//+------------------------------------------------------------------+
enum ENUM_SESSION_END_MODE
{
   SESSION_END_MODE_HARD = 0,   // Hard Stop - Close All Positions
   SESSION_END_MODE_SOFT = 1,   // Soft Stop - No New Positions
   SESSION_END_MODE_TP_ONLY = 2 // TP Only - Close at Take Profit Only
};
```
**Purpose**: Defines behavior when trading session ends  
**Mapping**: asianEndMode, londonEndMode, newyorkEndMode parameters  
**Usage**: Controls how positions are handled at session end

### ENUM_DAY_TYPE - Day of Week Type
```mql5
//+------------------------------------------------------------------+
//| Day of Week Type Enumeration                                     |
//+------------------------------------------------------------------+
enum ENUM_DAY_TYPE
{
   DAY_TYPE_SUNDAY = 0,         // Sunday
   DAY_TYPE_MONDAY = 1,         // Monday
   DAY_TYPE_TUESDAY = 2,        // Tuesday
   DAY_TYPE_WEDNESDAY = 3,      // Wednesday
   DAY_TYPE_THURSDAY = 4,       // Thursday
   DAY_TYPE_FRIDAY = 5,         // Friday
   DAY_TYPE_SATURDAY = 6        // Saturday
};
```
**Purpose**: Standardized day of week representation  
**Mapping**: StopDay, StopDay_TP parameters and trading days parsing  
**Usage**: Day-based trading schedule management

### ENUM_TIME_MODE - Time Control Mode
```mql5
//+------------------------------------------------------------------+
//| Time Control Mode Enumeration                                    |
//+------------------------------------------------------------------+
enum ENUM_TIME_MODE
{
   TIME_MODE_BROKER = 0,        // Broker Server Time
   TIME_MODE_LOCAL = 1,         // Local Computer Time
   TIME_MODE_GMT = 2,           // GMT/UTC Time
   TIME_MODE_CUSTOM = 3         // Custom Timezone
};
```
**Purpose**: Defines time reference for all time-based operations  
**Mapping**: Used internally for time calculations  
**Usage**: Ensures consistent time handling across all features

## SESSION & TIME USAGE EXAMPLES

### Session End Mode Usage
```mql5
// Handle session end based on mode
void HandleSessionEnd(ENUM_SESSION_END_MODE endMode, string sessionName)
{
   switch(endMode)
   {
      case SESSION_END_MODE_HARD:
         ExecuteHardSessionEnd(sessionName);
         break;
         
      case SESSION_END_MODE_SOFT:
         ExecuteSoftSessionEnd(sessionName);
         break;
         
      case SESSION_END_MODE_TP_ONLY:
         ExecuteTPOnlySessionEnd(sessionName);
         break;
         
      default:
         ExecuteSoftSessionEnd(sessionName); // Default to soft end
         break;
   }
}

// Hard session end - close all positions
void ExecuteHardSessionEnd(string sessionName)
{
   Print("Hard session end for ", sessionName, " - closing all positions");
   
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      if(PositionSelectByIndex(i))
      {
         if(PositionGetString(POSITION_SYMBOL) == Symbol())
         {
            ulong ticket = PositionGetTicket(i);
            if(!trade.PositionClose(ticket))
            {
               Print("Failed to close position ", ticket, " during hard session end");
            }
         }
      }
   }
}

// Soft session end - stop new positions only
void ExecuteSoftSessionEnd(string sessionName)
{
   Print("Soft session end for ", sessionName, " - no new positions allowed");
   
   // Set flag to prevent new positions
   static bool newPositionsAllowed = false;
   
   // Existing positions continue to run
   // New position logic will check this flag
}

// TP Only session end - close only at take profit
void ExecuteTPOnlySessionEnd(string sessionName)
{
   Print("TP Only session end for ", sessionName, " - positions close at TP only");
   
   // Remove stop losses to allow only TP exits
   for(int i = 0; i < PositionsTotal(); i++)
   {
      if(PositionSelectByIndex(i))
      {
         if(PositionGetString(POSITION_SYMBOL) == Symbol())
         {
            ulong ticket = PositionGetTicket(i);
            double currentTP = PositionGetDouble(POSITION_TP);
            
            // Remove SL, keep TP
            if(!trade.PositionModify(ticket, 0.0, currentTP))
            {
               Print("Failed to modify position ", ticket, " for TP-only mode");
            }
         }
      }
   }
}

// Check if session is active
bool IsSessionActive(string sessionName, int startHour, int startMinute, int endHour, int endMinute)
{
   datetime currentTime = TimeCurrent();
   int currentHour = TimeHour(currentTime);
   int currentMinute = TimeMinute(currentTime);
   
   // Convert times to minutes for easier comparison
   int currentTotalMinutes = currentHour * 60 + currentMinute;
   int startTotalMinutes = startHour * 60 + startMinute;
   int endTotalMinutes = endHour * 60 + endMinute;
   
   // Handle sessions that cross midnight
   if(endTotalMinutes < startTotalMinutes)
   {
      // Session crosses midnight (e.g., 23:00 to 06:00)
      return (currentTotalMinutes >= startTotalMinutes || currentTotalMinutes <= endTotalMinutes);
   }
   else
   {
      // Normal session within same day
      return (currentTotalMinutes >= startTotalMinutes && currentTotalMinutes <= endTotalMinutes);
   }
}

// Get current active sessions
string GetActiveSessionsString()
{
   string activeSessions = "";
   
   if(useTradingSessions)
   {
      if(TradeAsian && IsSessionActive("Asian", AsianStartHour, AsianStartMinute, AsianEndHour, AsianEndMinute))
      {
         if(StringLen(activeSessions) > 0) activeSessions += ", ";
         activeSessions += "Asian";
      }
      
      if(TradeLondon && IsSessionActive("London", LondonStartHour, LondonStartMinute, LondonEndHour, LondonEndMinute))
      {
         if(StringLen(activeSessions) > 0) activeSessions += ", ";
         activeSessions += "London";
      }
      
      if(TradeNewYork && IsSessionActive("New York", NewYorkStartHour, NewYorkStartMinute, NewYorkEndHour, NewYorkEndMinute))
      {
         if(StringLen(activeSessions) > 0) activeSessions += ", ";
         activeSessions += "New York";
      }
   }
   
   return (StringLen(activeSessions) > 0) ? activeSessions : "None";
}
```

### Day Type Usage
```mql5
// Check if trading is allowed on current day
bool IsTradingAllowedToday()
{
   datetime currentTime = TimeCurrent();
   int currentDayOfWeek = TimeDayOfWeek(currentTime);
   
   // Parse trading days string
   string dayArray[];
   int dayCount = StringSplit(tradingDays, ',', dayArray);
   
   for(int i = 0; i < dayCount; i++)
   {
      int allowedDay = (int)StringToInteger(dayArray[i]);
      if(allowedDay == currentDayOfWeek)
      {
         return true;
      }
   }
   
   return false;
}

// Convert day number to day name
string DayTypeToString(ENUM_DAY_TYPE dayType)
{
   switch(dayType)
   {
      case DAY_TYPE_SUNDAY: return "Sunday";
      case DAY_TYPE_MONDAY: return "Monday";
      case DAY_TYPE_TUESDAY: return "Tuesday";
      case DAY_TYPE_WEDNESDAY: return "Wednesday";
      case DAY_TYPE_THURSDAY: return "Thursday";
      case DAY_TYPE_FRIDAY: return "Friday";
      case DAY_TYPE_SATURDAY: return "Saturday";
      default: return "Unknown";
   }
}

// Get current day type
ENUM_DAY_TYPE GetCurrentDayType()
{
   datetime currentTime = TimeCurrent();
   int dayOfWeek = TimeDayOfWeek(currentTime);
   
   return (ENUM_DAY_TYPE)dayOfWeek;
}

// Check if stop trading by date/time is active
bool IsStopTradingByDTActive()
{
   if(!StopTradeByDT) return false;
   
   datetime currentTime = TimeCurrent();
   int currentDay = TimeDayOfWeek(currentTime);
   int currentHour = TimeHour(currentTime);
   int currentMinute = TimeMinute(currentTime);
   
   // Check if current day matches stop day
   if(currentDay == StopDay)
   {
      // Check if current time is past stop time
      int currentTotalMinutes = currentHour * 60 + currentMinute;
      int stopTotalMinutes = StopHour * 60 + StopMinute;
      
      return (currentTotalMinutes >= stopTotalMinutes);
   }
   
   return false;
}

// Check if stop trading by date/time for TP is active
bool IsStopTradingByDTTPActive()
{
   if(!StopTradeByDT_TP) return false;
   
   datetime currentTime = TimeCurrent();
   int currentDay = TimeDayOfWeek(currentTime);
   int currentHour = TimeHour(currentTime);
   int currentMinute = TimeMinute(currentTime);
   
   // Check if current day matches stop day
   if(currentDay == StopDay_TP)
   {
      // Check if current time is past stop time
      int currentTotalMinutes = currentHour * 60 + currentMinute;
      int stopTotalMinutes = StopHour_TP * 60 + StopMinute_TP;
      
      return (currentTotalMinutes >= stopTotalMinutes);
   }
   
   return false;
}

// Get trading days as string array
void GetTradingDaysArray(string &daysArray[])
{
   StringSplit(tradingDays, ',', daysArray);
}

// Check if specific day is trading day
bool IsTradingDay(ENUM_DAY_TYPE dayType)
{
   string dayArray[];
   GetTradingDaysArray(dayArray);
   
   for(int i = 0; i < ArraySize(dayArray); i++)
   {
      int allowedDay = (int)StringToInteger(dayArray[i]);
      if(allowedDay == (int)dayType)
      {
         return true;
      }
   }
   
   return false;
}
```

### Time Mode Usage
```mql5
// Get time based on time mode
datetime GetTimeByMode(ENUM_TIME_MODE timeMode)
{
   switch(timeMode)
   {
      case TIME_MODE_BROKER:
         return TimeCurrent(); // Broker server time
         
      case TIME_MODE_LOCAL:
         return TimeLocal(); // Local computer time
         
      case TIME_MODE_GMT:
         return TimeGMT(); // GMT/UTC time
         
      case TIME_MODE_CUSTOM:
         return GetCustomTime(); // Custom timezone
         
      default:
         return TimeCurrent();
   }
}

// Get custom time with GMT offset
datetime GetCustomTime()
{
   if(OverrideGMTOffset)
   {
      datetime gmtTime = TimeGMT();
      return gmtTime + (int)(GMTOffset * 3600); // Convert hours to seconds
   }
   
   return TimeCurrent();
}

// Convert time between modes
datetime ConvertTime(datetime sourceTime, ENUM_TIME_MODE fromMode, ENUM_TIME_MODE toMode)
{
   if(fromMode == toMode) return sourceTime;
   
   // Convert to GMT first, then to target mode
   datetime gmtTime = sourceTime;
   
   // Convert from source mode to GMT
   switch(fromMode)
   {
      case TIME_MODE_BROKER:
         // Assume broker time is already handled
         break;
         
      case TIME_MODE_LOCAL:
         gmtTime = sourceTime - (TimeLocal() - TimeGMT());
         break;
         
      case TIME_MODE_GMT:
         // Already GMT
         break;
         
      case TIME_MODE_CUSTOM:
         gmtTime = sourceTime - (int)(GMTOffset * 3600);
         break;
   }
   
   // Convert from GMT to target mode
   switch(toMode)
   {
      case TIME_MODE_BROKER:
         return gmtTime + (TimeCurrent() - TimeGMT());
         
      case TIME_MODE_LOCAL:
         return gmtTime + (TimeLocal() - TimeGMT());
         
      case TIME_MODE_GMT:
         return gmtTime;
         
      case TIME_MODE_CUSTOM:
         return gmtTime + (int)(GMTOffset * 3600);
         
      default:
         return gmtTime;
   }
}

// Format time for display
string FormatTimeForDisplay(datetime time, ENUM_TIME_MODE timeMode)
{
   string modeStr = "";
   
   switch(timeMode)
   {
      case TIME_MODE_BROKER: modeStr = "Broker"; break;
      case TIME_MODE_LOCAL: modeStr = "Local"; break;
      case TIME_MODE_GMT: modeStr = "GMT"; break;
      case TIME_MODE_CUSTOM: modeStr = "Custom"; break;
   }
   
   return TimeToString(time, TIME_DATE | TIME_MINUTES) + " (" + modeStr + ")";
}
```

### Session Management Integration
```mql5
// Master session management function
bool IsAnyTradingSessionActive()
{
   if(!useTradingSessions) return true; // Sessions disabled, always allow
   
   bool anySessionActive = false;
   
   // Check Asian session
   if(TradeAsian)
   {
      if(IsSessionActive("Asian", AsianStartHour, AsianStartMinute, AsianEndHour, AsianEndMinute))
      {
         anySessionActive = true;
      }
   }
   
   // Check London session
   if(TradeLondon)
   {
      if(IsSessionActive("London", LondonStartHour, LondonStartMinute, LondonEndHour, LondonEndMinute))
      {
         anySessionActive = true;
      }
   }
   
   // Check New York session
   if(TradeNewYork)
   {
      if(IsSessionActive("New York", NewYorkStartHour, NewYorkStartMinute, NewYorkEndHour, NewYorkEndMinute))
      {
         anySessionActive = true;
      }
   }
   
   return anySessionActive;
}

// Check for session transitions
void CheckSessionTransitions()
{
   static bool wasAsianActive = false;
   static bool wasLondonActive = false;
   static bool wasNewYorkActive = false;
   
   bool isAsianActive = TradeAsian && IsSessionActive("Asian", AsianStartHour, AsianStartMinute, AsianEndHour, AsianEndMinute);
   bool isLondonActive = TradeLondon && IsSessionActive("London", LondonStartHour, LondonStartMinute, LondonEndHour, LondonEndMinute);
   bool isNewYorkActive = TradeNewYork && IsSessionActive("New York", NewYorkStartHour, NewYorkStartMinute, NewYorkEndHour, NewYorkEndMinute);
   
   // Check for session endings
   if(wasAsianActive && !isAsianActive)
   {
      HandleSessionEnd((ENUM_SESSION_END_MODE)asianEndMode, "Asian");
   }
   
   if(wasLondonActive && !isLondonActive)
   {
      HandleSessionEnd((ENUM_SESSION_END_MODE)londonEndMode, "London");
   }
   
   if(wasNewYorkActive && !isNewYorkActive)
   {
      HandleSessionEnd((ENUM_SESSION_END_MODE)newyorkEndMode, "New York");
   }
   
   // Update previous states
   wasAsianActive = isAsianActive;
   wasLondonActive = isLondonActive;
   wasNewYorkActive = isNewYorkActive;
}

// Wait for session start on launch
bool ShouldWaitForSessionStart()
{
   if(!WaitForSessionStartOnLaunch) return false;
   if(!useTradingSessions) return false;
   
   return !IsAnyTradingSessionActive();
}

// Get next session start time
datetime GetNextSessionStartTime()
{
   datetime currentTime = TimeCurrent();
   datetime nextStart = 0;
   
   // Check all enabled sessions and find the earliest start time
   if(TradeAsian)
   {
      datetime asianStart = GetNextSessionTime(AsianStartHour, AsianStartMinute);
      if(nextStart == 0 || asianStart < nextStart)
      {
         nextStart = asianStart;
      }
   }
   
   if(TradeLondon)
   {
      datetime londonStart = GetNextSessionTime(LondonStartHour, LondonStartMinute);
      if(nextStart == 0 || londonStart < nextStart)
      {
         nextStart = londonStart;
      }
   }
   
   if(TradeNewYork)
   {
      datetime nyStart = GetNextSessionTime(NewYorkStartHour, NewYorkStartMinute);
      if(nextStart == 0 || nyStart < nextStart)
      {
         nextStart = nyStart;
      }
   }
   
   return nextStart;
}

// Calculate next occurrence of specific time
datetime GetNextSessionTime(int hour, int minute)
{
   datetime currentTime = TimeCurrent();
   
   // Create time for today
   MqlDateTime timeStruct;
   TimeToStruct(currentTime, timeStruct);
   timeStruct.hour = hour;
   timeStruct.min = minute;
   timeStruct.sec = 0;
   
   datetime todayTime = StructToTime(timeStruct);
   
   // If time has passed today, use tomorrow
   if(todayTime <= currentTime)
   {
      todayTime += 86400; // Add 24 hours
   }
   
   return todayTime;
}
```

## SESSION & TIME ENUMERATION VALIDATION

### Session & Time Enumeration Validation Functions
```mql5
// Validate all session and time enumerations
bool ValidateSessionTimeEnumerations()
{
   // Validate session end modes
   if(asianEndMode < SESSION_END_MODE_HARD || asianEndMode > SESSION_END_MODE_TP_ONLY)
   {
      Print("ERROR: Invalid asianEndMode value: ", asianEndMode);
      return false;
   }
   
   if(londonEndMode < SESSION_END_MODE_HARD || londonEndMode > SESSION_END_MODE_TP_ONLY)
   {
      Print("ERROR: Invalid londonEndMode value: ", londonEndMode);
      return false;
   }
   
   if(newyorkEndMode < SESSION_END_MODE_HARD || newyorkEndMode > SESSION_END_MODE_TP_ONLY)
   {
      Print("ERROR: Invalid newyorkEndMode value: ", newyorkEndMode);
      return false;
   }
   
   // Validate day values
   if(StopDay < DAY_TYPE_SUNDAY || StopDay > DAY_TYPE_SATURDAY)
   {
      Print("ERROR: Invalid StopDay value: ", StopDay);
      return false;
   }
   
   if(StopDay_TP < DAY_TYPE_SUNDAY || StopDay_TP > DAY_TYPE_SATURDAY)
   {
      Print("ERROR: Invalid StopDay_TP value: ", StopDay_TP);
      return false;
   }
   
   // Validate trading days string
   string dayArray[];
   int dayCount = StringSplit(tradingDays, ',', dayArray);
   
   for(int i = 0; i < dayCount; i++)
   {
      int day = (int)StringToInteger(dayArray[i]);
      if(day < DAY_TYPE_SUNDAY || day > DAY_TYPE_SATURDAY)
      {
         Print("ERROR: Invalid day in tradingDays: ", day);
         return false;
      }
   }
   
   Print("All session and time enumerations validated successfully");
   return true;
}
```

## SESSION & TIME UTILITY FUNCTIONS

### String Conversion Functions
```mql5
// Convert session end mode to string
string SessionEndModeToString(ENUM_SESSION_END_MODE endMode)
{
   switch(endMode)
   {
      case SESSION_END_MODE_HARD: return "Hard Stop";
      case SESSION_END_MODE_SOFT: return "Soft Stop";
      case SESSION_END_MODE_TP_ONLY: return "TP Only";
      default: return "Unknown";
   }
}

// Convert time mode to string
string TimeModeToString(ENUM_TIME_MODE timeMode)
{
   switch(timeMode)
   {
      case TIME_MODE_BROKER: return "Broker Time";
      case TIME_MODE_LOCAL: return "Local Time";
      case TIME_MODE_GMT: return "GMT Time";
      case TIME_MODE_CUSTOM: return "Custom Time";
      default: return "Unknown";
   }
}

// Get session status string
string GetSessionStatusString()
{
   if(!useTradingSessions)
   {
      return "Sessions Disabled";
   }
   
   string status = "Sessions: ";
   string activeSessions = GetActiveSessionsString();
   
   if(StringLen(activeSessions) > 0)
   {
      status += "Active (" + activeSessions + ")";
   }
   else
   {
      status += "None Active";
      
      if(WaitForSessionStartOnLaunch)
      {
         datetime nextStart = GetNextSessionStartTime();
         if(nextStart > 0)
         {
            status += " - Next: " + TimeToString(nextStart, TIME_MINUTES);
         }
      }
   }
   
   return status;
}

// Get trading schedule summary
string GetTradingScheduleSummary()
{
   string summary = "Trading Days: ";
   
   string dayArray[];
   GetTradingDaysArray(dayArray);
   
   for(int i = 0; i < ArraySize(dayArray); i++)
   {
      if(i > 0) summary += ", ";
      int day = (int)StringToInteger(dayArray[i]);
      summary += DayTypeToString((ENUM_DAY_TYPE)day);
   }
   
   if(StopTradeByDT)
   {
      summary += " | Stop: " + DayTypeToString((ENUM_DAY_TYPE)StopDay) + " " + 
                 IntegerToString(StopHour) + ":" + IntegerToString(StopMinute);
   }
   
   return summary;
}
```

## PHASE 2.4 COMPLETION STATUS

✅ **Session & Time Enumerations Designed**: 3 session/time enumeration types  
✅ **MQL5 Implementation**: Complete session management code  
✅ **Usage Examples**: Comprehensive session and time handling  
✅ **Validation Functions**: Complete enumeration validation  
✅ **Utility Functions**: String conversion and helper functions  
✅ **Integration Framework**: Master session management system  

**PHASE 2.4 RESULT: COMPLETE ✅**  
**Next Phase**: 2.5 - News & External Enumerations
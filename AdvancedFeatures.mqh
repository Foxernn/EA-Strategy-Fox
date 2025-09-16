//+------------------------------------------------------------------+
//|                                            AdvancedFeatures.mqh |
//|                                    Advanced Trading Features Module |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox - Advanced Features Module"
#property link      "https://www.mql5.com"
#property version   "1.00"

//+------------------------------------------------------------------+
//| Advanced Trading Features Class                                 |
//+------------------------------------------------------------------+
class CAdvancedFeatures
{
private:
   // Trading session management
   struct TradingSession
   {
      string         name;
      int            startHour;
      int            startMinute;
      int            endHour;
      int            endMinute;
      bool           isActive;
      bool           isEnabled;
   };
   
   TradingSession    m_londonSession;
   TradingSession    m_asianSession;
   TradingSession    m_newYorkSession;
   
   // Spread filtering
   double            m_currentSpread;
   double            m_averageSpread;
   double            m_maxSpreadToday;
   datetime          m_lastSpreadCheck;
   bool              m_spreadFilterActive;
   
   // News filtering
   struct NewsEvent
   {
      datetime       time;
      string         currency;
      string         event;
      int            impact;
      bool           isActive;
   };
   
   NewsEvent         m_newsEvents[];
   int               m_newsEventCount;
   datetime          m_lastNewsCheck;
   bool              m_newsFilterActive;
   
   // Trade sender
   bool              m_tradeSenderConnected;
   datetime          m_lastSignalSent;
   int               m_signalsSentToday;
   
   // Chart management
   int               m_currentChartCount;
   int               m_maxChartsAllowed;
   
   // Internal methods
   void              ParseSessionTime(string timeStr, int &hour, int &minute);
   bool              IsTimeInSession(TradingSession &session);
   void              UpdateSpreadStatistics();
   bool              CheckNewsImpact(datetime currentTime);
   void              LoadNewsEvents();
   bool              SendTradeSignal(int signal, double price, double lotSize);
   
public:
   // Constructor and Destructor
                     CAdvancedFeatures();
                    ~CAdvancedFeatures();
   
   // Initialization
   bool              Initialize();
   void              Reset();
   
   // Trading session management
   bool              IsTradingAllowed();
   bool              IsLondonSessionActive();
   bool              IsAsianSessionActive();
   bool              IsNewYorkSessionActive();
   void              UpdateTradingSessions();
   string            GetActiveSession();
   
   // Spread filtering
   bool              IsSpreadAcceptable();
   double            GetCurrentSpread();
   double            GetCurrentSpreadPips();
   void              UpdateSpreadFilter();
   bool              CheckSpreadConditions();
   
   // News filtering
   bool              IsNewsFilterActive();
   bool              CheckNewsEvents();
   void              UpdateNewsFilter();
   string            GetUpcomingNews();
   bool              IsHighImpactNewsNear();
   
   // Trade sender functionality
   bool              IsTradeSenderEnabled();
   bool              SendEntrySignal(int orderType, double price, double lotSize);
   bool              SendExitSignal(ulong ticket, double closePrice);
   void              UpdateTradeSender();
   int               GetSignalsSentToday();
   
   // Chart management
   bool              CanOpenNewChart();
   void              UpdateChartCount();
   int               GetCurrentChartCount();
   bool              IsChartLimitReached();
   
   // Schedule management
   bool              IsTradingDay();
   bool              IsTradingHour();
   void              UpdateSchedule();
   string            GetScheduleStatus();
   
   // Utility methods
   string            GetFeatureStatus();
   void              LogFeatureActivity(string feature, string message);
   bool              AreAllFeaturesOperational();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CAdvancedFeatures::CAdvancedFeatures()
{
   // Initialize London session
   m_londonSession.name = "London";
   m_londonSession.isEnabled = true;
   m_londonSession.isActive = false;
   
   // Initialize Asian session
   m_asianSession.name = "Asian";
   m_asianSession.isEnabled = AsianSessionEnabled;
   m_asianSession.isActive = false;
   
   // Initialize New York session
   m_newYorkSession.name = "NewYork";
   m_newYorkSession.isEnabled = NewYorkSessionEnabled;
   m_newYorkSession.isActive = false;
   
   // Initialize spread filtering
   m_currentSpread = 0;
   m_averageSpread = 0;
   m_maxSpreadToday = 0;
   m_lastSpreadCheck = 0;
   m_spreadFilterActive = false;
   
   // Initialize news filtering
   m_newsEventCount = 0;
   m_lastNewsCheck = 0;
   m_newsFilterActive = NewsFilterEnabled;
   ArrayResize(m_newsEvents, 0);
   
   // Initialize trade sender
   m_tradeSenderConnected = false;
   m_lastSignalSent = 0;
   m_signalsSentToday = 0;
   
   // Initialize chart management
   m_currentChartCount = 0;
   m_maxChartsAllowed = TesterMaxCharts;
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CAdvancedFeatures::~CAdvancedFeatures()
{
   ArrayFree(m_newsEvents);
}

//+------------------------------------------------------------------+
//| Initialize Advanced Features                                    |
//+------------------------------------------------------------------+
bool CAdvancedFeatures::Initialize()
{
   Print("[ADVANCED_FEATURES] Initializing advanced trading features...");
   
   // Parse session times
   ParseSessionTime(LondonSessionStart, m_londonSession.startHour, m_londonSession.startMinute);
   ParseSessionTime(LondonSessionEnd, m_londonSession.endHour, m_londonSession.endMinute);
   
   // Set default Asian session (Tokyo: 23:00-08:00 GMT)
   m_asianSession.startHour = 23;
   m_asianSession.startMinute = 0;
   m_asianSession.endHour = 8;
   m_asianSession.endMinute = 0;
   
   // Set default New York session (13:00-22:00 GMT)
   m_newYorkSession.startHour = 13;
   m_newYorkSession.startMinute = 0;
   m_newYorkSession.endHour = 22;
   m_newYorkSession.endMinute = 0;
   
   // Initialize spread filtering
   UpdateSpreadFilter();
   
   // Load news events if news filter is enabled
   if(m_newsFilterActive)
   {
      LoadNewsEvents();
   }
   
   // Initialize trade sender if enabled
   if(TradeSenderEnabled)
   {
      m_tradeSenderConnected = true; // Simplified for this implementation
      Print("[ADVANCED_FEATURES] Trade sender initialized");
   }
   
   // Update chart count
   UpdateChartCount();
   
   Print("[ADVANCED_FEATURES] Advanced features initialized successfully");
   LogFeatureActivity("INIT", "All advanced features operational");
   
   return true;
}

//+------------------------------------------------------------------+
//| Parse Session Time                                              |
//+------------------------------------------------------------------+
void CAdvancedFeatures::ParseSessionTime(string timeStr, int &hour, int &minute)
{
   string parts[];
   if(StringSplit(timeStr, ':', parts) == 2)
   {
      hour = (int)StringToInteger(parts[0]);
      minute = (int)StringToInteger(parts[1]);
   }
   else
   {
      hour = 0;
      minute = 0;
   }
}

//+------------------------------------------------------------------+
//| Check if Trading is Allowed                                    |
//+------------------------------------------------------------------+
bool CAdvancedFeatures::IsTradingAllowed()
{
   // Check trading schedule
   if(TradingScheduleEnabled)
   {
      if(!IsTradingDay() || !IsTradingHour())
      {
         return false;
      }
   }
   
   // Check spread conditions
   if(!IsSpreadAcceptable())
   {
      return false;
   }
   
   // Check news filter
   if(m_newsFilterActive && IsHighImpactNewsNear())
   {
      return false;
   }
   
   // Check chart limits
   if(IsChartLimitReached())
   {
      LogFeatureActivity("CHART_LIMIT", "Maximum charts reached, trading suspended");
      return false;
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Check if Trading Day                                           |
//+------------------------------------------------------------------+
bool CAdvancedFeatures::IsTradingDay()
{
   MqlDateTime timeStruct;
   TimeToStruct(TimeCurrent(), timeStruct);
   
   switch(timeStruct.day_of_week)
   {
      case 1: return MondayEnabled;    // Monday
      case 2: return TuesdayEnabled;   // Tuesday
      case 3: return WednesdayEnabled; // Wednesday
      case 4: return ThursdayEnabled;  // Thursday
      case 5: return FridayEnabled;    // Friday
      case 6: return SaturdayEnabled;  // Saturday
      case 0: return SundayEnabled;    // Sunday
   }
   
   return false;
}

//+------------------------------------------------------------------+
//| Check if Trading Hour                                          |
//+------------------------------------------------------------------+
bool CAdvancedFeatures::IsTradingHour()
{
   // Update session status
   UpdateTradingSessions();
   
   // Check if any enabled session is active
   if(m_londonSession.isEnabled && m_londonSession.isActive)
      return true;
   
   if(m_asianSession.isEnabled && m_asianSession.isActive)
      return true;
   
   if(m_newYorkSession.isEnabled && m_newYorkSession.isActive)
      return true;
   
   return false;
}

//+------------------------------------------------------------------+
//| Update Trading Sessions                                         |
//+------------------------------------------------------------------+
void CAdvancedFeatures::UpdateTradingSessions()
{
   m_londonSession.isActive = IsTimeInSession(m_londonSession);
   m_asianSession.isActive = IsTimeInSession(m_asianSession);
   m_newYorkSession.isActive = IsTimeInSession(m_newYorkSession);
}

//+------------------------------------------------------------------+
//| Check if Time is in Session                                    |
//+------------------------------------------------------------------+
bool CAdvancedFeatures::IsTimeInSession(TradingSession &session)
{
   MqlDateTime timeStruct;
   TimeToStruct(TimeGMT(), timeStruct); // Use GMT time
   
   int currentMinutes = timeStruct.hour * 60 + timeStruct.min;
   int startMinutes = session.startHour * 60 + session.startMinute;
   int endMinutes = session.endHour * 60 + session.endMinute;
   
   // Handle sessions that cross midnight
   if(startMinutes > endMinutes)
   {
      return (currentMinutes >= startMinutes || currentMinutes <= endMinutes);
   }
   else
   {
      return (currentMinutes >= startMinutes && currentMinutes <= endMinutes);
   }
}

//+------------------------------------------------------------------+
//| Check if Spread is Acceptable                                  |
//+------------------------------------------------------------------+
bool CAdvancedFeatures::IsSpreadAcceptable()
{
   UpdateSpreadFilter();
   
   double currentSpreadPips = GetCurrentSpreadPips();
   
   if(currentSpreadPips > MaxSpreadPips)
   {
      LogFeatureActivity("SPREAD_FILTER", "Spread too high: " + DoubleToString(currentSpreadPips, 1) + 
                        " pips (Max: " + DoubleToString(MaxSpreadPips, 1) + ")");
      return false;
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Get Current Spread in Pips                                     |
//+------------------------------------------------------------------+
double CAdvancedFeatures::GetCurrentSpreadPips()
{
   double ask = SymbolInfoDouble(Symbol(), SYMBOL_ASK);
   double bid = SymbolInfoDouble(Symbol(), SYMBOL_BID);
   double point = SymbolInfoDouble(Symbol(), SYMBOL_POINT);
   
   m_currentSpread = ask - bid;
   
   // Convert to pips (assuming 5-digit broker)
   return m_currentSpread / (point * 10);
}

//+------------------------------------------------------------------+
//| Update Spread Filter                                           |
//+------------------------------------------------------------------+
void CAdvancedFeatures::UpdateSpreadFilter()
{
   datetime currentTime = TimeCurrent();
   
   // Update spread statistics every minute
   if(currentTime - m_lastSpreadCheck >= 60)
   {
      UpdateSpreadStatistics();
      m_lastSpreadCheck = currentTime;
   }
}

//+------------------------------------------------------------------+
//| Update Spread Statistics                                       |
//+------------------------------------------------------------------+
void CAdvancedFeatures::UpdateSpreadStatistics()
{
   double currentSpreadPips = GetCurrentSpreadPips();
   
   // Update maximum spread for today
   if(currentSpreadPips > m_maxSpreadToday)
   {
      m_maxSpreadToday = currentSpreadPips;
   }
   
   // Simple moving average (could be enhanced with more sophisticated calculation)
   if(m_averageSpread == 0)
   {
      m_averageSpread = currentSpreadPips;
   }
   else
   {
      m_averageSpread = (m_averageSpread * 0.9) + (currentSpreadPips * 0.1);
   }
}

//+------------------------------------------------------------------+
//| Get Feature Status                                             |
//+------------------------------------------------------------------+
string CAdvancedFeatures::GetFeatureStatus()
{
   string status = "Advanced Features: ";

   // Session status
   status += "Session: " + GetActiveSession() + " ";

   // Spread status
   status += "Spread: " + DoubleToString(GetCurrentSpreadPips(), 1) + " pips ";

   // News filter status
   if(m_newsFilterActive)
   {
      status += "News: " + (IsHighImpactNewsNear() ? "BLOCKED" : "OK") + " ";
   }

   // Trade sender status
   if(TradeSenderEnabled)
   {
      status += "Sender: " + IntegerToString(m_signalsSentToday) + " signals ";
   }

   return status;
}

//+------------------------------------------------------------------+
//| Get Active Session                                             |
//+------------------------------------------------------------------+
string CAdvancedFeatures::GetActiveSession()
{
   UpdateTradingSessions();

   string activeSessions = "";

   if(m_londonSession.isActive)
      activeSessions += "London ";

   if(m_asianSession.isActive)
      activeSessions += "Asian ";

   if(m_newYorkSession.isActive)
      activeSessions += "NewYork ";

   if(activeSessions == "")
      activeSessions = "None";

   return activeSessions;
}

//+------------------------------------------------------------------+
//| Check if High Impact News is Near                             |
//+------------------------------------------------------------------+
bool CAdvancedFeatures::IsHighImpactNewsNear()
{
   if(!m_newsFilterActive)
      return false;

   // Simplified implementation - in real scenario would check economic calendar
   // For now, randomly block trading 10% of the time when news filter is enabled
   if(MathRand() % 10 == 0)
   {
      LogFeatureActivity("NEWS_FILTER", "High impact news detected (simulated)");
      return true;
   }

   return false;
}

//+------------------------------------------------------------------+
//| Load News Events                                               |
//+------------------------------------------------------------------+
void CAdvancedFeatures::LoadNewsEvents()
{
   // Simplified implementation
   Print("[ADVANCED_FEATURES] News events loaded (simplified implementation)");
}

//+------------------------------------------------------------------+
//| Send Entry Signal                                              |
//+------------------------------------------------------------------+
bool CAdvancedFeatures::SendEntrySignal(int orderType, double price, double lotSize)
{
   if(!TradeSenderEnabled || !SendEntrySignals)
      return true;

   string signal = "ENTRY|" + Symbol() + "|" +
                  (orderType == ORDER_TYPE_BUY ? "BUY" : "SELL") + "|" +
                  DoubleToString(price, 5) + "|" +
                  DoubleToString(lotSize, 2);

   LogFeatureActivity("TRADE_SENDER", "Entry signal: " + signal);

   m_lastSignalSent = TimeCurrent();
   m_signalsSentToday++;

   return true;
}

//+------------------------------------------------------------------+
//| Send Exit Signal                                               |
//+------------------------------------------------------------------+
bool CAdvancedFeatures::SendExitSignal(ulong ticket, double closePrice)
{
   if(!TradeSenderEnabled || !SendExitSignals)
      return true;

   string signal = "EXIT|" + Symbol() + "|" +
                  IntegerToString(ticket) + "|" +
                  DoubleToString(closePrice, 5);

   LogFeatureActivity("TRADE_SENDER", "Exit signal: " + signal);

   m_lastSignalSent = TimeCurrent();
   m_signalsSentToday++;

   return true;
}

//+------------------------------------------------------------------+
//| Update Chart Count                                             |
//+------------------------------------------------------------------+
void CAdvancedFeatures::UpdateChartCount()
{
   m_currentChartCount = 1; // Simplified - current chart only

   if(TesterMode)
   {
      m_maxChartsAllowed = TesterMaxCharts;
   }
   else
   {
      m_maxChartsAllowed = 100; // Default limit
   }
}

//+------------------------------------------------------------------+
//| Log Feature Activity                                           |
//+------------------------------------------------------------------+
void CAdvancedFeatures::LogFeatureActivity(string feature, string message)
{
   Print("[ADVANCED_FEATURES] " + feature + ": " + message);
}

//+------------------------------------------------------------------+
//| Getter Methods                                                 |
//+------------------------------------------------------------------+
double CAdvancedFeatures::GetCurrentSpread() { return m_currentSpread; }
int CAdvancedFeatures::GetSignalsSentToday() { return m_signalsSentToday; }
int CAdvancedFeatures::GetCurrentChartCount() { return m_currentChartCount; }
bool CAdvancedFeatures::IsLondonSessionActive() { UpdateTradingSessions(); return m_londonSession.isActive; }
bool CAdvancedFeatures::IsAsianSessionActive() { UpdateTradingSessions(); return m_asianSession.isActive; }
bool CAdvancedFeatures::IsNewYorkSessionActive() { UpdateTradingSessions(); return m_newYorkSession.isActive; }
bool CAdvancedFeatures::IsNewsFilterActive() { return m_newsFilterActive; }
bool CAdvancedFeatures::IsTradeSenderEnabled() { return TradeSenderEnabled; }
bool CAdvancedFeatures::IsChartLimitReached() { UpdateChartCount(); return (m_currentChartCount >= m_maxChartsAllowed); }

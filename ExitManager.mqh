//+------------------------------------------------------------------+
//|                                                  ExitManager.mqh |
//|                                    Exit Strategy & Risk Management Module |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox - Exit Manager Module"
#property link      "https://www.mql5.com"
#property version   "1.00"

#ifndef EXIT_MANAGER_MQH
#define EXIT_MANAGER_MQH

// Include required dependencies
#include "GlobalDefinitions.mqh"

//+------------------------------------------------------------------+
//| Exit Strategy and Risk Management Class                         |
//+------------------------------------------------------------------+
class CExitManager
{
private:
   // Exit timing management
   datetime          m_lastExitTime;
   datetime          m_nextAllowedExitTime;
   bool              m_exitDelayActive;
   
   // Take profit management
   double            m_accountStartBalance;
   double            m_dailyStartBalance;
   double            m_weeklyStartBalance;
   datetime          m_dailyResetTime;
   datetime          m_weeklyResetTime;
   
   // Stop loss and equity protection
   double            m_equityProtectionLevel;
   bool              m_equityProtectionTriggered;
   datetime          m_equityProtectionTime;
   
   // Trail stop management
   struct TrailStopData
   {
      ulong          ticket;
      double         initialSL;
      double         trailLevel;
      double         highestProfit;
      bool           isActive;
   };
   
   TrailStopData     m_trailStops[];
   int               m_trailStopCount;
   
   // Floating basket management
   double            m_basketStartEquity;
   double            m_basketCurrentProfit;
   bool              m_basketProfitTarget;
   
   // Daily/Weekly goals
   double            m_dailyProfitTarget;
   double            m_weeklyProfitTarget;
   double            m_dailyCurrentProfit;
   double            m_weeklyCurrentProfit;
   bool              m_dailyGoalReached;
   bool              m_weeklyGoalReached;
   
   // Internal methods
   void              CalculateExitDelay();
   bool              CheckAccountTakeProfit();
   bool              CheckAccountStopLoss();
   bool              CheckEquityProtection();
   void              UpdateTrailStops();
   void              UpdateDailyWeeklyGoals();
   void              ResetDailyGoals();
   void              ResetWeeklyGoals();
   
public:
   // Constructor and Destructor
                     CExitManager();
                    ~CExitManager();
   
   // Initialization
   bool              Initialize();
   void              Reset();
   
   // Main exit logic
   bool              CheckExitConditions();
   bool              ShouldClosePosition(ulong ticket);
   bool              ShouldCloseAllPositions();
   
   // Take profit management
   bool              CheckTakeProfitConditions();
   bool              CheckFloatingBasketProfit();
   double            CalculateBasketProfit();
   void              UpdateBasketTracking();
   
   // Stop loss management
   bool              CheckStopLossConditions();
   bool              CheckTrailStopConditions();
   void              InitializeTrailStop(ulong ticket);
   void              UpdateTrailStop(ulong ticket, double currentProfit);
   
   // Equity protection
   bool              IsEquityProtectionActive();
   void              TriggerEquityProtection();
   void              ResetEquityProtection();
   double            GetCurrentEquityPercentage();
   
   // Daily/Weekly goals
   bool              CheckDailyGoals();
   bool              CheckWeeklyGoals();
   void              UpdateGoalTracking();
   bool              IsDailyGoalReached();
   bool              IsWeeklyGoalReached();
   
   // Exit execution
   bool              ExecutePositionClose(ulong ticket, string reason);
   bool              ExecuteBasketClose(string reason);
   bool              ExecuteEmergencyClose(string reason);
   
   // Risk management
   bool              IsWithinRiskLimits();
   double            CalculateMaxDrawdown();
   double            CalculateCurrentDrawdown();
   bool              CheckMarginRequirements();
   
   // Reporting and status
   string            GetExitStatus();
   string            GetRiskStatus();
   void              LogExitDecision(string decision, string reason);
   
   // Utility methods
   void              UpdateExitTiming();
   bool              IsExitDelayActive();
   datetime          GetNextAllowedExitTime();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CExitManager::CExitManager()
{
   m_lastExitTime = 0;
   m_nextAllowedExitTime = 0;
   m_exitDelayActive = false;
   
   m_accountStartBalance = 0;
   m_dailyStartBalance = 0;
   m_weeklyStartBalance = 0;
   m_dailyResetTime = 0;
   m_weeklyResetTime = 0;
   
   m_equityProtectionLevel = 0;
   m_equityProtectionTriggered = false;
   m_equityProtectionTime = 0;
   
   m_trailStopCount = 0;
   ArrayResize(m_trailStops, 0);
   
   m_basketStartEquity = 0;
   m_basketCurrentProfit = 0;
   m_basketProfitTarget = false;
   
   m_dailyProfitTarget = 0;
   m_weeklyProfitTarget = 0;
   m_dailyCurrentProfit = 0;
   m_weeklyCurrentProfit = 0;
   m_dailyGoalReached = false;
   m_weeklyGoalReached = false;
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CExitManager::~CExitManager()
{
   ArrayFree(m_trailStops);
}

//+------------------------------------------------------------------+
//| Initialize Exit Manager                                         |
//+------------------------------------------------------------------+
bool CExitManager::Initialize()
{
   Print("[EXIT_MANAGER] Initializing exit manager and risk management...");
   
   // Initialize account tracking
   m_accountStartBalance = AccountInfoDouble(ACCOUNT_BALANCE);
   m_dailyStartBalance = m_accountStartBalance;
   m_weeklyStartBalance = m_accountStartBalance;
   
   // Set daily and weekly reset times
   datetime currentTime = TimeCurrent();
   MqlDateTime timeStruct;
   TimeToStruct(currentTime, timeStruct);
   
   // Set daily reset to midnight
   timeStruct.hour = 0;
   timeStruct.min = 0;
   timeStruct.sec = 0;
   m_dailyResetTime = StructToTime(timeStruct) + 86400; // Next midnight
   
   // Set weekly reset to Monday midnight
   int daysUntilMonday = (8 - timeStruct.day_of_week) % 7;
   if(daysUntilMonday == 0) daysUntilMonday = 7; // If today is Monday, next Monday
   m_weeklyResetTime = m_dailyResetTime + (daysUntilMonday * 86400);
   
   // Initialize equity protection
   if(EquityProtectionEnabled)
   {
      m_equityProtectionLevel = m_accountStartBalance * (1.0 - EquityProtectionPercent / 100.0);
      Print("[EXIT_MANAGER] Equity protection level set to: " + DoubleToString(m_equityProtectionLevel, 2));
   }
   
   // Initialize floating basket tracking
   if(FloatingBasketEnabled)
   {
      m_basketStartEquity = AccountInfoDouble(ACCOUNT_EQUITY);
      Print("[EXIT_MANAGER] Floating basket tracking initialized");
   }
   
   // Initialize daily/weekly goals
   if(DailyGoalEnabled)
   {
      m_dailyProfitTarget = DailyGoalAmount;
      Print("[EXIT_MANAGER] Daily goal set to: " + DoubleToString(m_dailyProfitTarget, 2));
   }
   
   if(WeeklyGoalEnabled)
   {
      m_weeklyProfitTarget = WeeklyGoalAmount;
      Print("[EXIT_MANAGER] Weekly goal set to: " + DoubleToString(m_weeklyProfitTarget, 2));
   }
   
   Print("[EXIT_MANAGER] Exit manager initialized successfully");
   return true;
}

//+------------------------------------------------------------------+
//| Check Exit Conditions                                          |
//+------------------------------------------------------------------+
bool CExitManager::CheckExitConditions()
{
   // Update goal tracking first
   UpdateGoalTracking();
   
   // Check daily/weekly goals
   if(CheckDailyGoals() || CheckWeeklyGoals())
   {
      LogExitDecision("GOAL_REACHED", "Daily or weekly goal achieved");
      return true;
   }
   
   // Check account-based take profit
   if(CheckAccountTakeProfit())
   {
      LogExitDecision("ACCOUNT_TP", "Account take profit level reached");
      return true;
   }
   
   // Check floating basket profit
   if(CheckFloatingBasketProfit())
   {
      LogExitDecision("BASKET_TP", "Floating basket profit target reached");
      return true;
   }
   
   // Check account-based stop loss
   if(CheckAccountStopLoss())
   {
      LogExitDecision("ACCOUNT_SL", "Account stop loss level reached");
      return true;
   }
   
   // Check equity protection
   if(CheckEquityProtection())
   {
      LogExitDecision("EQUITY_PROTECTION", "Equity protection triggered");
      return true;
   }
   
   // Check trail stops
   if(CheckTrailStopConditions())
   {
      LogExitDecision("TRAIL_STOP", "Trail stop conditions met");
      return true;
   }
   
   return false;
}

//+------------------------------------------------------------------+
//| Check Account Take Profit                                      |
//+------------------------------------------------------------------+
bool CExitManager::CheckAccountTakeProfit()
{
   if(!AccountTakeProfitEnabled)
      return false;
   
   double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);
   double targetEquity = m_accountStartBalance + AccountTakeProfitAmount;
   
   if(currentEquity >= targetEquity)
   {
      Print("[EXIT_MANAGER] Account take profit reached - Current: " + DoubleToString(currentEquity, 2) + 
            ", Target: " + DoubleToString(targetEquity, 2));
      return true;
   }
   
   return false;
}

//+------------------------------------------------------------------+
//| Check Account Stop Loss                                        |
//+------------------------------------------------------------------+
bool CExitManager::CheckAccountStopLoss()
{
   if(!AccountStopLossEnabled)
      return false;
   
   double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);
   double stopLossLevel = m_accountStartBalance - AccountStopLossAmount;
   
   if(currentEquity <= stopLossLevel)
   {
      Print("[EXIT_MANAGER] Account stop loss triggered - Current: " + DoubleToString(currentEquity, 2) + 
            ", Stop Level: " + DoubleToString(stopLossLevel, 2));
      return true;
   }
   
   return false;
}

//+------------------------------------------------------------------+
//| Check Equity Protection                                        |
//+------------------------------------------------------------------+
bool CExitManager::CheckEquityProtection()
{
   if(!EquityProtectionEnabled)
      return false;
   
   double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);
   
   if(currentEquity <= m_equityProtectionLevel && !m_equityProtectionTriggered)
   {
      TriggerEquityProtection();
      return true;
   }
   
   // Check for auto-resume
   if(m_equityProtectionTriggered && EquityAutoResumeEnabled)
   {
      double resumeLevel = m_equityProtectionLevel * 1.1; // 10% above protection level
      if(currentEquity >= resumeLevel)
      {
         ResetEquityProtection();
         Print("[EXIT_MANAGER] Equity protection auto-resume activated");
      }
   }
   
   return m_equityProtectionTriggered;
}

//+------------------------------------------------------------------+
//| Check Floating Basket Profit                                  |
//+------------------------------------------------------------------+
bool CExitManager::CheckFloatingBasketProfit()
{
   if(!FloatingBasketEnabled)
      return false;
   
   double basketProfit = CalculateBasketProfit();
   
   if(basketProfit >= FloatingBasketProfit)
   {
      Print("[EXIT_MANAGER] Floating basket profit target reached - Profit: " + 
            DoubleToString(basketProfit, 2));
      return true;
   }
   
   return false;
}

//+------------------------------------------------------------------+
//| Calculate Basket Profit                                        |
//+------------------------------------------------------------------+
double CExitManager::CalculateBasketProfit()
{
   double totalProfit = 0;
   
   // Calculate profit from all open positions
   for(int i = 0; i < PositionsTotal(); i++)
   {
      if(PositionGetTicket(i) > 0)
      {
         if(PositionGetInteger(POSITION_MAGIC) == g_basicSettings.GetEffectiveMagicNumber())
         {
            totalProfit += PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP);
         }
      }
   }
   
   return totalProfit;
}

//+------------------------------------------------------------------+
//| Check Daily Goals                                              |
//+------------------------------------------------------------------+
bool CExitManager::CheckDailyGoals()
{
   if(!DailyGoalEnabled || m_dailyGoalReached)
      return m_dailyGoalReached;

   if(m_dailyCurrentProfit >= m_dailyProfitTarget)
   {
      m_dailyGoalReached = true;
      Print("[EXIT_MANAGER] Daily goal reached - Profit: " + DoubleToString(m_dailyCurrentProfit, 2) +
            ", Target: " + DoubleToString(m_dailyProfitTarget, 2));
      return true;
   }

   return false;
}

//+------------------------------------------------------------------+
//| Check Weekly Goals                                             |
//+------------------------------------------------------------------+
bool CExitManager::CheckWeeklyGoals()
{
   if(!WeeklyGoalEnabled || m_weeklyGoalReached)
      return m_weeklyGoalReached;

   if(m_weeklyCurrentProfit >= m_weeklyProfitTarget)
   {
      m_weeklyGoalReached = true;
      Print("[EXIT_MANAGER] Weekly goal reached - Profit: " + DoubleToString(m_weeklyCurrentProfit, 2) +
            ", Target: " + DoubleToString(m_weeklyProfitTarget, 2));
      return true;
   }

   return false;
}

//+------------------------------------------------------------------+
//| Update Goal Tracking                                           |
//+------------------------------------------------------------------+
void CExitManager::UpdateGoalTracking()
{
   datetime currentTime = TimeCurrent();

   // Check for daily reset
   if(currentTime >= m_dailyResetTime)
   {
      ResetDailyGoals();
   }

   // Check for weekly reset
   if(currentTime >= m_weeklyResetTime)
   {
      ResetWeeklyGoals();
   }

   // Update current profits
   double currentBalance = AccountInfoDouble(ACCOUNT_BALANCE);
   m_dailyCurrentProfit = currentBalance - m_dailyStartBalance;
   m_weeklyCurrentProfit = currentBalance - m_weeklyStartBalance;
}

//+------------------------------------------------------------------+
//| Reset Daily Goals                                              |
//+------------------------------------------------------------------+
void CExitManager::ResetDailyGoals()
{
   m_dailyStartBalance = AccountInfoDouble(ACCOUNT_BALANCE);
   m_dailyCurrentProfit = 0;
   m_dailyGoalReached = false;
   m_dailyResetTime += 86400; // Next day

   Print("[EXIT_MANAGER] Daily goals reset - New start balance: " + DoubleToString(m_dailyStartBalance, 2));
}

//+------------------------------------------------------------------+
//| Reset Weekly Goals                                             |
//+------------------------------------------------------------------+
void CExitManager::ResetWeeklyGoals()
{
   m_weeklyStartBalance = AccountInfoDouble(ACCOUNT_BALANCE);
   m_weeklyCurrentProfit = 0;
   m_weeklyGoalReached = false;
   m_weeklyResetTime += 604800; // Next week (7 days)

   Print("[EXIT_MANAGER] Weekly goals reset - New start balance: " + DoubleToString(m_weeklyStartBalance, 2));
}

//+------------------------------------------------------------------+
//| Check Trail Stop Conditions                                   |
//+------------------------------------------------------------------+
bool CExitManager::CheckTrailStopConditions()
{
   if(!TrailStopEnabled)
      return false;

   bool shouldClose = false;

   // Update all trail stops
   UpdateTrailStops();

   // Check if any trail stop was triggered
   for(int i = 0; i < m_trailStopCount; i++)
   {
      if(m_trailStops[i].isActive)
      {
         ulong ticket = m_trailStops[i].ticket;
         if(PositionSelectByTicket(ticket))
         {
            double currentProfit = PositionGetDouble(POSITION_PROFIT);
            double trailLevel = m_trailStops[i].trailLevel;

            // Check if profit has fallen below trail level
            if(currentProfit < trailLevel)
            {
               Print("[EXIT_MANAGER] Trail stop triggered for position " + IntegerToString(ticket) +
                     " - Current: " + DoubleToString(currentProfit, 2) +
                     ", Trail: " + DoubleToString(trailLevel, 2));
               shouldClose = true;
            }
         }
      }
   }

   return shouldClose;
}

//+------------------------------------------------------------------+
//| Update Trail Stops                                            |
//+------------------------------------------------------------------+
void CExitManager::UpdateTrailStops()
{
   for(int i = 0; i < m_trailStopCount; i++)
   {
      if(m_trailStops[i].isActive)
      {
         ulong ticket = m_trailStops[i].ticket;
         if(PositionSelectByTicket(ticket))
         {
            double currentProfit = PositionGetDouble(POSITION_PROFIT);
            UpdateTrailStop(ticket, currentProfit);
         }
         else
         {
            // Position closed, deactivate trail stop
            m_trailStops[i].isActive = false;
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Update Individual Trail Stop                                  |
//+------------------------------------------------------------------+
void CExitManager::UpdateTrailStop(ulong ticket, double currentProfit)
{
   // Find trail stop data
   int index = -1;
   for(int i = 0; i < m_trailStopCount; i++)
   {
      if(m_trailStops[i].ticket == ticket && m_trailStops[i].isActive)
      {
         index = i;
         break;
      }
   }

   if(index < 0)
      return;

   // Check if profit is above start level
   if(currentProfit >= TrailStopStart)
   {
      // Update highest profit
      if(currentProfit > m_trailStops[index].highestProfit)
      {
         m_trailStops[index].highestProfit = currentProfit;

         // Update trail level
         m_trailStops[index].trailLevel = currentProfit - TrailStopIncrement;

         Print("[EXIT_MANAGER] Trail stop updated for position " + IntegerToString(ticket) +
               " - New trail level: " + DoubleToString(m_trailStops[index].trailLevel, 2));
      }
   }
}

//+------------------------------------------------------------------+
//| Initialize Trail Stop                                          |
//+------------------------------------------------------------------+
void CExitManager::InitializeTrailStop(ulong ticket)
{
   if(!TrailStopEnabled)
      return;

   // Check if trail stop already exists
   for(int i = 0; i < m_trailStopCount; i++)
   {
      if(m_trailStops[i].ticket == ticket)
      {
         m_trailStops[i].isActive = true;
         return;
      }
   }

   // Add new trail stop
   ArrayResize(m_trailStops, m_trailStopCount + 1);

   m_trailStops[m_trailStopCount].ticket = ticket;
   m_trailStops[m_trailStopCount].initialSL = 0;
   m_trailStops[m_trailStopCount].trailLevel = 0;
   m_trailStops[m_trailStopCount].highestProfit = 0;
   m_trailStops[m_trailStopCount].isActive = true;

   m_trailStopCount++;

   Print("[EXIT_MANAGER] Trail stop initialized for position " + IntegerToString(ticket));
}

//+------------------------------------------------------------------+
//| Execute Position Close                                         |
//+------------------------------------------------------------------+
bool CExitManager::ExecutePositionClose(ulong ticket, string reason)
{
   if(!PositionSelectByTicket(ticket))
   {
      Print("[EXIT_MANAGER] Cannot select position for closing: " + IntegerToString(ticket));
      return false;
   }

   string symbol = PositionGetString(POSITION_SYMBOL);
   double volume = PositionGetDouble(POSITION_VOLUME);
   ENUM_POSITION_TYPE positionType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

   // Create close request
   MqlTradeRequest request = {};
   MqlTradeResult result = {};

   request.action = TRADE_ACTION_DEAL;
   request.symbol = symbol;
   request.volume = volume;
   request.position = ticket;
   request.comment = "Exit: " + reason;

   // Set close price and type
   if(positionType == POSITION_TYPE_BUY)
   {
      request.type = ORDER_TYPE_SELL;
      request.price = SymbolInfoDouble(symbol, SYMBOL_BID);
   }
   else
   {
      request.type = ORDER_TYPE_BUY;
      request.price = SymbolInfoDouble(symbol, SYMBOL_ASK);
   }

   // Execute close order
   if(OrderSend(request, result))
   {
      if(result.retcode == TRADE_RETCODE_DONE)
      {
         LogExitDecision("POSITION_CLOSED", "Position " + IntegerToString(ticket) + " closed: " + reason);

         // Deactivate trail stop if exists
         for(int i = 0; i < m_trailStopCount; i++)
         {
            if(m_trailStops[i].ticket == ticket)
            {
               m_trailStops[i].isActive = false;
               break;
            }
         }

         return true;
      }
      else
      {
         Print("[EXIT_MANAGER] Failed to close position " + IntegerToString(ticket) +
               ". Retcode: " + IntegerToString(result.retcode));
      }
   }
   else
   {
      Print("[EXIT_MANAGER] OrderSend failed for position close: " + IntegerToString(ticket));
   }

   return false;
}

//+------------------------------------------------------------------+
//| Execute Basket Close                                           |
//+------------------------------------------------------------------+
bool CExitManager::ExecuteBasketClose(string reason)
{
   bool allClosed = true;
   int closedCount = 0;

   // Close all positions with our magic number
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket > 0)
      {
         if(PositionGetInteger(POSITION_MAGIC) == g_basicSettings.GetEffectiveMagicNumber())
         {
            if(ExecutePositionClose(ticket, reason))
            {
               closedCount++;
            }
            else
            {
               allClosed = false;
            }
         }
      }
   }

   LogExitDecision("BASKET_CLOSED", "Closed " + IntegerToString(closedCount) + " positions: " + reason);

   return allClosed;
}

//+------------------------------------------------------------------+
//| Trigger Equity Protection                                      |
//+------------------------------------------------------------------+
void CExitManager::TriggerEquityProtection()
{
   m_equityProtectionTriggered = true;
   m_equityProtectionTime = TimeCurrent();

   Print("[EXIT_MANAGER] EQUITY PROTECTION TRIGGERED - Current equity: " +
         DoubleToString(AccountInfoDouble(ACCOUNT_EQUITY), 2) +
         ", Protection level: " + DoubleToString(m_equityProtectionLevel, 2));
}

//+------------------------------------------------------------------+
//| Reset Equity Protection                                        |
//+------------------------------------------------------------------+
void CExitManager::ResetEquityProtection()
{
   m_equityProtectionTriggered = false;
   m_equityProtectionTime = 0;

   Print("[EXIT_MANAGER] Equity protection reset");
}

//+------------------------------------------------------------------+
//| Get Exit Status                                               |
//+------------------------------------------------------------------+
string CExitManager::GetExitStatus()
{
   string status = "Exit Status: ";

   if(m_dailyGoalReached)
      status += "Daily Goal Reached ";

   if(m_weeklyGoalReached)
      status += "Weekly Goal Reached ";

   if(m_equityProtectionTriggered)
      status += "Equity Protection Active ";

   if(TrailStopEnabled && m_trailStopCount > 0)
      status += "Trail Stops: " + IntegerToString(m_trailStopCount) + " ";

   return status;
}

//+------------------------------------------------------------------+
//| Log Exit Decision                                             |
//+------------------------------------------------------------------+
void CExitManager::LogExitDecision(string decision, string reason)
{
   string logMessage = "[EXIT_MANAGER] " + TimeToString(TimeCurrent(), TIME_DATE|TIME_SECONDS) +
                      " - " + decision + ": " + reason;
   Print(logMessage);
}

#endif // EXIT_MANAGER_MQH

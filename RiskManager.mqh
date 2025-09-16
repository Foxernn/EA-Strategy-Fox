//+------------------------------------------------------------------+
//|                                                  RiskManager.mqh |
//|                                    Comprehensive Risk Management System |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

#ifndef RISK_MANAGER_MQH
#define RISK_MANAGER_MQH

// Include required dependencies
#include "GlobalDefinitions.mqh"

/**
 * @file RiskManager.mqh
 * @brief Comprehensive risk management system for EA Strategy Fox
 * 
 * This module provides comprehensive risk management functionality including:
 * - Equity protection and drawdown monitoring
 * - Daily, weekly, and monthly goal management
 * - Emergency stop mechanisms and circuit breakers
 * - Position size validation and risk calculation
 * - Account balance protection and margin monitoring
 * - Risk-based trading decisions and alerts
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

#include <Trade\AccountInfo.mqh>
#include <Trade\PositionInfo.mqh>

//+------------------------------------------------------------------+
//| Risk Level Enumeration (defined in GlobalDefinitions.mqh)      |
//+------------------------------------------------------------------+
// ENUM_RISK_LEVEL is already defined in GlobalDefinitions.mqh

//+------------------------------------------------------------------+
//| Risk Alert Type Enumeration                                     |
//+------------------------------------------------------------------+
enum ENUM_RISK_ALERT
{
   RISK_ALERT_NONE,                  // No alert
   RISK_ALERT_WARNING,               // Warning alert
   RISK_ALERT_CRITICAL,              // Critical alert
   RISK_ALERT_EMERGENCY,             // Emergency alert
   RISK_ALERT_SHUTDOWN               // Shutdown alert
};

//+------------------------------------------------------------------+
//| Risk Statistics Structure                                       |
//+------------------------------------------------------------------+
struct SRiskStatistics
{
   double            currentEquity;           // Current account equity
   double            startingBalance;         // Starting balance for period
   double            peakEquity;              // Peak equity reached
   double            currentDrawdown;         // Current drawdown amount
   double            maxDrawdown;             // Maximum drawdown reached
   double            drawdownPercent;         // Current drawdown percentage
   double            maxDrawdownPercent;      // Maximum drawdown percentage
   double            dailyPnL;                // Daily profit/loss
   double            weeklyPnL;               // Weekly profit/loss
   double            monthlyPnL;              // Monthly profit/loss
   double            totalRisk;               // Total portfolio risk
   double            marginUsed;              // Margin currently used
   double            marginLevel;             // Margin level percentage
   int               openPositions;           // Number of open positions
   double            totalVolume;             // Total volume of open positions
   ENUM_RISK_LEVEL   currentRiskLevel;        // Current risk assessment
   datetime          lastUpdate;              // Last update timestamp
};

//+------------------------------------------------------------------+
//| Risk Management Class                                           |
//+------------------------------------------------------------------+
class CRiskManager
{
private:
   // Account information
   CAccountInfo*        m_accountInfo;
   CPositionInfo*       m_positionInfo;
   
   // Risk settings
   bool                 m_riskManagementEnabled;
   double               m_maxDrawdownPercent;
   double               m_maxDailyLossPercent;
   double               m_maxWeeklyLossPercent;
   double               m_maxMonthlyLossPercent;
   double               m_equityProtectionLevel;
   double               m_marginLevelLimit;
   double               m_maxRiskPerTrade;
   double               m_maxTotalRisk;
   
   // Goal management
   bool                 m_useGoalManagement;
   double               m_dailyProfitGoal;
   double               m_weeklyProfitGoal;
   double               m_monthlyProfitGoal;
   bool                 m_stopOnGoalReached;
   
   // Emergency controls
   bool                 m_useEmergencyStop;
   double               m_emergencyStopLevel;
   bool                 m_useCircuitBreaker;
   int                  m_maxConsecutiveLosses;
   double               m_circuitBreakerAmount;
   
   // Risk statistics
   SRiskStatistics      m_riskStats;
   
   // Risk tracking
   double               m_sessionStartBalance;
   double               m_dayStartBalance;
   double               m_weekStartBalance;
   double               m_monthStartBalance;
   datetime             m_sessionStartTime;
   datetime             m_dayStartTime;
   datetime             m_weekStartTime;
   datetime             m_monthStartTime;
   
   // Alert system
   ENUM_RISK_ALERT      m_currentAlert;
   string               m_alertMessage;
   datetime             m_lastAlertTime;
   
   // Trading restrictions
   bool                 m_tradingAllowed;
   bool                 m_emergencyStopActive;
   bool                 m_goalReached;
   int                  m_consecutiveLosses;
   
   // Error handling
   string               m_lastError;
   int                  m_errorCount;
   
   // Internal methods
   void                 UpdateRiskStatistics();
   void                 CalculateDrawdown();
   void                 CalculatePeriodPnL();
   void                 AssessRiskLevel();
   void                 CheckRiskLimits();
   void                 CheckGoalAchievement();
   void                 CheckEmergencyConditions();
   void                 ProcessRiskAlert(ENUM_RISK_ALERT alertType, const string message);
   bool                 IsNewTradingDay();
   bool                 IsNewTradingWeek();
   bool                 IsNewTradingMonth();
   void                 ResetPeriodTracking();
   void                 LogRiskEvent(const string event, const string details);
   void                 LogError(const string error);
   
public:
   // Constructor and Destructor
                        CRiskManager();
                       ~CRiskManager();
   
   // Initialization
   bool                 Initialize(CAccountInfo* accountInfo, CPositionInfo* positionInfo);
   void                 Deinitialize();
   bool                 IsInitialized();
   
   // Risk settings configuration
   void                 SetMaxDrawdown(double percent);
   void                 SetMaxDailyLoss(double percent);
   void                 SetMaxWeeklyLoss(double percent);
   void                 SetMaxMonthlyLoss(double percent);
   void                 SetEquityProtection(double level);
   void                 SetMarginLevelLimit(double level);
   void                 SetMaxRiskPerTrade(double percent);
   void                 SetMaxTotalRisk(double percent);
   
   // Goal management configuration
   void                 SetGoalManagement(bool enabled);
   void                 SetDailyProfitGoal(double amount);
   void                 SetWeeklyProfitGoal(double amount);
   void                 SetMonthlyProfitGoal(double amount);
   void                 SetStopOnGoalReached(bool stop);
   
   // Emergency controls configuration
   void                 SetEmergencyStop(bool enabled, double level);
   void                 SetCircuitBreaker(bool enabled, int maxLosses, double amount);
   
   // Main risk management methods
   bool                 UpdateRiskAssessment();
   bool                 ValidateTradeRisk(double lotSize, double stopLossPips);
   bool                 IsTradingAllowed();
   bool                 IsNewPositionAllowed();
   bool                 IsLotSizeAllowed(double lotSize);
   double               CalculateMaxAllowedLotSize();
   double               CalculateRiskForTrade(double lotSize, double stopLossPips);
   
   // Risk monitoring methods
   ENUM_RISK_LEVEL      GetCurrentRiskLevel();
   ENUM_RISK_ALERT      GetCurrentAlert();
   string               GetAlertMessage();
   SRiskStatistics      GetRiskStatistics();
   bool                 IsEmergencyStopActive();
   bool                 IsGoalReached();
   
   // Manual controls
   void                 ForceEmergencyStop(const string reason);
   void                 ResetEmergencyStop();
   void                 ResetGoalTracking();
   void                 ResetRiskTracking();
   
   // Information methods
   double               GetCurrentDrawdown();
   double               GetCurrentDrawdownPercent();
   double               GetDailyPnL();
   double               GetWeeklyPnL();
   double               GetMonthlyPnL();
   double               GetTotalRisk();
   double               GetMarginLevel();
   int                  GetConsecutiveLosses();
   
   // Status methods
   bool                 IsRiskManagementEnabled();
   void                 SetRiskManagementEnabled(bool enabled);
   string               GetLastError();
   int                  GetErrorCount();
   void                 ClearErrors();
   
   // Utility methods
   void                 PrintRiskStatus();
   void                 PrintRiskStatistics();
   void                 PrintRiskSettings();
   string               GetRiskLevelString(ENUM_RISK_LEVEL level);
   string               GetRiskAlertString(ENUM_RISK_ALERT alert);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CRiskManager::CRiskManager()
{
   // Initialize pointers
   m_accountInfo = NULL;
   m_positionInfo = NULL;
   
   // Initialize risk settings
   m_riskManagementEnabled = true;
   m_maxDrawdownPercent = 25.0;
   m_maxDailyLossPercent = 5.0;
   m_maxWeeklyLossPercent = 15.0;
   m_maxMonthlyLossPercent = 30.0;
   m_equityProtectionLevel = 4.0;
   m_marginLevelLimit = 100.0;
   m_maxRiskPerTrade = 2.0;
   m_maxTotalRisk = 10.0;
   
   // Initialize goal management
   m_useGoalManagement = true;
   m_dailyProfitGoal = 100.0;
   m_weeklyProfitGoal = 500.0;
   m_monthlyProfitGoal = 2000.0;
   m_stopOnGoalReached = false;
   
   // Initialize emergency controls
   m_useEmergencyStop = true;
   m_emergencyStopLevel = 20.0;
   m_useCircuitBreaker = true;
   m_maxConsecutiveLosses = 5;
   m_circuitBreakerAmount = 500.0;
   
   // Initialize risk statistics
   ZeroMemory(m_riskStats);
   
   // Initialize tracking variables
   m_sessionStartBalance = 0.0;
   m_dayStartBalance = 0.0;
   m_weekStartBalance = 0.0;
   m_monthStartBalance = 0.0;
   m_sessionStartTime = 0;
   m_dayStartTime = 0;
   m_weekStartTime = 0;
   m_monthStartTime = 0;
   
   // Initialize alert system
   m_currentAlert = RISK_ALERT_NONE;
   m_alertMessage = "";
   m_lastAlertTime = 0;
   
   // Initialize trading restrictions
   m_tradingAllowed = true;
   m_emergencyStopActive = false;
   m_goalReached = false;
   m_consecutiveLosses = 0;
   
   // Initialize error handling
   m_lastError = "";
   m_errorCount = 0;
   
   Print("[RISK_MANAGER] Risk management system initialized");
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CRiskManager::~CRiskManager()
{
   Deinitialize();
   Print("[RISK_MANAGER] Risk management system destroyed");
}

//+------------------------------------------------------------------+
//| Initialize Risk Manager                                         |
//+------------------------------------------------------------------+
bool CRiskManager::Initialize(CAccountInfo* accountInfo, CPositionInfo* positionInfo)
{
   if(accountInfo == NULL || positionInfo == NULL)
   {
      LogError("AccountInfo or PositionInfo cannot be NULL");
      return false;
   }
   
   m_accountInfo = accountInfo;
   m_positionInfo = positionInfo;
   
   // Initialize tracking balances
   m_sessionStartBalance = m_accountInfo.Balance();
   m_dayStartBalance = m_sessionStartBalance;
   m_weekStartBalance = m_sessionStartBalance;
   m_monthStartBalance = m_sessionStartBalance;
   
   // Initialize tracking times
   datetime currentTime = TimeCurrent();
   m_sessionStartTime = currentTime;
   m_dayStartTime = currentTime;
   m_weekStartTime = currentTime;
   m_monthStartTime = currentTime;
   
   // Initialize risk statistics
   m_riskStats.startingBalance = m_sessionStartBalance;
   m_riskStats.peakEquity = m_accountInfo.Equity();
   m_riskStats.currentRiskLevel = RISK_LEVEL_LOW;
   
   // Perform initial risk assessment
   UpdateRiskAssessment();
   
   Print("[RISK_MANAGER] Initialized with account balance: ", m_sessionStartBalance);
   return true;
}

//+------------------------------------------------------------------+
//| Deinitialize Risk Manager                                       |
//+------------------------------------------------------------------+
void CRiskManager::Deinitialize()
{
   m_accountInfo = NULL;
   m_positionInfo = NULL;
}

//+------------------------------------------------------------------+
//| Update Risk Assessment                                          |
//+------------------------------------------------------------------+
bool CRiskManager::UpdateRiskAssessment()
{
   if(!IsInitialized())
   {
      LogError("Risk manager not initialized");
      return false;
   }
   
   // Check for new trading periods
   if(IsNewTradingDay())
   {
      ResetPeriodTracking();
   }
   
   // Update risk statistics
   UpdateRiskStatistics();
   
   // Check risk limits
   CheckRiskLimits();
   
   // Check goal achievement
   if(m_useGoalManagement)
   {
      CheckGoalAchievement();
   }
   
   // Check emergency conditions
   CheckEmergencyConditions();
   
   // Assess overall risk level
   AssessRiskLevel();
   
   return true;
}

//+------------------------------------------------------------------+
//| Update Risk Statistics                                          |
//+------------------------------------------------------------------+
void CRiskManager::UpdateRiskStatistics()
{
   // Update basic account information
   m_riskStats.currentEquity = m_accountInfo.Equity();
   m_riskStats.marginUsed = m_accountInfo.MarginUsed();
   m_riskStats.marginLevel = m_accountInfo.MarginLevel();
   
   // Update peak equity
   if(m_riskStats.currentEquity > m_riskStats.peakEquity)
   {
      m_riskStats.peakEquity = m_riskStats.currentEquity;
   }
   
   // Calculate drawdown
   CalculateDrawdown();
   
   // Calculate period P&L
   CalculatePeriodPnL();
   
   // Count open positions and calculate total volume
   m_riskStats.openPositions = 0;
   m_riskStats.totalVolume = 0.0;
   m_riskStats.totalRisk = 0.0;
   
   for(int i = 0; i < PositionsTotal(); i++)
   {
      if(m_positionInfo.SelectByIndex(i))
      {
         m_riskStats.openPositions++;
         m_riskStats.totalVolume += m_positionInfo.Volume();
         
         // Calculate risk for this position (simplified)
         double positionRisk = MathAbs(m_positionInfo.Profit());
         m_riskStats.totalRisk += positionRisk;
      }
   }
   
   // Update timestamp
   m_riskStats.lastUpdate = TimeCurrent();
}

//+------------------------------------------------------------------+
//| Calculate Drawdown                                             |
//+------------------------------------------------------------------+
void CRiskManager::CalculateDrawdown()
{
   // Calculate current drawdown from peak
   m_riskStats.currentDrawdown = m_riskStats.peakEquity - m_riskStats.currentEquity;
   
   if(m_riskStats.currentDrawdown < 0)
   {
      m_riskStats.currentDrawdown = 0; // No drawdown if equity is at new high
   }
   
   // Update maximum drawdown
   if(m_riskStats.currentDrawdown > m_riskStats.maxDrawdown)
   {
      m_riskStats.maxDrawdown = m_riskStats.currentDrawdown;
   }
   
   // Calculate drawdown percentages
   if(m_riskStats.peakEquity > 0)
   {
      m_riskStats.drawdownPercent = (m_riskStats.currentDrawdown / m_riskStats.peakEquity) * 100.0;
      m_riskStats.maxDrawdownPercent = (m_riskStats.maxDrawdown / m_riskStats.peakEquity) * 100.0;
   }
}

//+------------------------------------------------------------------+
//| Calculate Period P&L                                           |
//+------------------------------------------------------------------+
void CRiskManager::CalculatePeriodPnL()
{
   double currentEquity = m_riskStats.currentEquity;
   
   // Calculate daily P&L
   m_riskStats.dailyPnL = currentEquity - m_dayStartBalance;
   
   // Calculate weekly P&L
   m_riskStats.weeklyPnL = currentEquity - m_weekStartBalance;
   
   // Calculate monthly P&L
   m_riskStats.monthlyPnL = currentEquity - m_monthStartBalance;
}

//+------------------------------------------------------------------+
//| Assess Risk Level                                              |
//+------------------------------------------------------------------+
void CRiskManager::AssessRiskLevel()
{
   ENUM_RISK_LEVEL newRiskLevel = RISK_LEVEL_LOW;
   
   // Assess based on drawdown percentage
   if(m_riskStats.drawdownPercent >= m_maxDrawdownPercent * 0.8)
   {
      newRiskLevel = RISK_LEVEL_EMERGENCY;
   }
   else if(m_riskStats.drawdownPercent >= m_maxDrawdownPercent * 0.6)
   {
      newRiskLevel = RISK_LEVEL_CRITICAL;
   }
   else if(m_riskStats.drawdownPercent >= m_maxDrawdownPercent * 0.4)
   {
      newRiskLevel = RISK_LEVEL_HIGH;
   }
   else if(m_riskStats.drawdownPercent >= m_maxDrawdownPercent * 0.2)
   {
      newRiskLevel = RISK_LEVEL_MODERATE;
   }
   
   // Assess based on margin level
   if(m_riskStats.marginLevel < m_marginLevelLimit * 1.2)
   {
      if(newRiskLevel < RISK_LEVEL_HIGH)
         newRiskLevel = RISK_LEVEL_HIGH;
   }
   
   // Assess based on consecutive losses
   if(m_consecutiveLosses >= m_maxConsecutiveLosses * 0.8)
   {
      if(newRiskLevel < RISK_LEVEL_CRITICAL)
         newRiskLevel = RISK_LEVEL_CRITICAL;
   }
   
   m_riskStats.currentRiskLevel = newRiskLevel;
}

//+------------------------------------------------------------------+
//| Check Risk Limits                                              |
//+------------------------------------------------------------------+
void CRiskManager::CheckRiskLimits()
{
   // Check maximum drawdown
   if(m_riskStats.drawdownPercent >= m_maxDrawdownPercent)
   {
      ProcessRiskAlert(RISK_ALERT_EMERGENCY, "Maximum drawdown exceeded: " + DoubleToString(m_riskStats.drawdownPercent, 2) + "%");
      m_tradingAllowed = false;
   }
   
   // Check daily loss limit
   double dailyLossPercent = (m_riskStats.dailyPnL / m_dayStartBalance) * 100.0;
   if(dailyLossPercent <= -m_maxDailyLossPercent)
   {
      ProcessRiskAlert(RISK_ALERT_CRITICAL, "Daily loss limit exceeded: " + DoubleToString(dailyLossPercent, 2) + "%");
      m_tradingAllowed = false;
   }
   
   // Check margin level
   if(m_riskStats.marginLevel < m_marginLevelLimit)
   {
      ProcessRiskAlert(RISK_ALERT_CRITICAL, "Margin level too low: " + DoubleToString(m_riskStats.marginLevel, 2) + "%");
      m_tradingAllowed = false;
   }
   
   // Check total risk
   double totalRiskPercent = (m_riskStats.totalRisk / m_riskStats.currentEquity) * 100.0;
   if(totalRiskPercent >= m_maxTotalRisk)
   {
      ProcessRiskAlert(RISK_ALERT_WARNING, "Total risk limit approached: " + DoubleToString(totalRiskPercent, 2) + "%");
   }
}

//+------------------------------------------------------------------+
//| Check Goal Achievement                                          |
//+------------------------------------------------------------------+
void CRiskManager::CheckGoalAchievement()
{
   // Check daily goal
   if(m_dailyProfitGoal > 0 && m_riskStats.dailyPnL >= m_dailyProfitGoal)
   {
      m_goalReached = true;
      ProcessRiskAlert(RISK_ALERT_WARNING, "Daily profit goal reached: " + DoubleToString(m_riskStats.dailyPnL, 2));
      
      if(m_stopOnGoalReached)
      {
         m_tradingAllowed = false;
      }
   }
   
   // Check weekly goal
   if(m_weeklyProfitGoal > 0 && m_riskStats.weeklyPnL >= m_weeklyProfitGoal)
   {
      m_goalReached = true;
      ProcessRiskAlert(RISK_ALERT_WARNING, "Weekly profit goal reached: " + DoubleToString(m_riskStats.weeklyPnL, 2));
      
      if(m_stopOnGoalReached)
      {
         m_tradingAllowed = false;
      }
   }
}

//+------------------------------------------------------------------+
//| Check Emergency Conditions                                      |
//+------------------------------------------------------------------+
void CRiskManager::CheckEmergencyConditions()
{
   if(!m_useEmergencyStop)
      return;
   
   // Check emergency stop level
   double equityPercent = (m_riskStats.currentEquity / m_riskStats.startingBalance) * 100.0;
   if(equityPercent <= (100.0 - m_emergencyStopLevel))
   {
      ForceEmergencyStop("Emergency stop level reached: " + DoubleToString(equityPercent, 2) + "%");
   }
   
   // Check circuit breaker
   if(m_useCircuitBreaker && m_consecutiveLosses >= m_maxConsecutiveLosses)
   {
      ForceEmergencyStop("Circuit breaker triggered: " + IntegerToString(m_consecutiveLosses) + " consecutive losses");
   }
}

//+------------------------------------------------------------------+
//| Validate Trade Risk                                            |
//+------------------------------------------------------------------+
bool CRiskManager::ValidateTradeRisk(double lotSize, double stopLossPips)
{
   if(!m_riskManagementEnabled || !IsTradingAllowed())
      return false;
   
   // Calculate risk for this trade
   double tradeRisk = CalculateRiskForTrade(lotSize, stopLossPips);
   double riskPercent = (tradeRisk / m_riskStats.currentEquity) * 100.0;
   
   // Check if trade risk exceeds maximum allowed
   if(riskPercent > m_maxRiskPerTrade)
   {
      LogError("Trade risk exceeds maximum allowed: " + DoubleToString(riskPercent, 2) + "% > " + DoubleToString(m_maxRiskPerTrade, 2) + "%");
      return false;
   }
   
   // Check if total risk would exceed maximum
   double totalRiskAfterTrade = m_riskStats.totalRisk + tradeRisk;
   double totalRiskPercent = (totalRiskAfterTrade / m_riskStats.currentEquity) * 100.0;
   
   if(totalRiskPercent > m_maxTotalRisk)
   {
      LogError("Total risk would exceed maximum: " + DoubleToString(totalRiskPercent, 2) + "% > " + DoubleToString(m_maxTotalRisk, 2) + "%");
      return false;
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Calculate Risk for Trade                                       |
//+------------------------------------------------------------------+
double CRiskManager::CalculateRiskForTrade(double lotSize, double stopLossPips)
{
   // Simplified risk calculation
   // In a real implementation, this would consider:
   // - Symbol specifications
   // - Contract size
   // - Currency conversion
   // - Slippage estimates
   
   double pointValue = 10.0; // Simplified point value
   double riskAmount = lotSize * stopLossPips * pointValue;
   
   return riskAmount;
}

//+------------------------------------------------------------------+
//| Calculate Maximum Allowed Lot Size                             |
//+------------------------------------------------------------------+
double CRiskManager::CalculateMaxAllowedLotSize()
{
   if(!m_riskManagementEnabled)
      return 100.0; // Default maximum
   
   // Calculate based on maximum risk per trade
   double maxRiskAmount = (m_riskStats.currentEquity * m_maxRiskPerTrade) / 100.0;
   
   // Simplified calculation - in reality would consider stop loss distance
   double estimatedStopLoss = 50.0; // pips
   double pointValue = 10.0;
   
   double maxLotSize = maxRiskAmount / (estimatedStopLoss * pointValue);
   
   return MathMax(0.01, maxLotSize);
}

//+------------------------------------------------------------------+
//| Process Risk Alert                                             |
//+------------------------------------------------------------------+
void CRiskManager::ProcessRiskAlert(ENUM_RISK_ALERT alertType, const string message)
{
   m_currentAlert = alertType;
   m_alertMessage = message;
   m_lastAlertTime = TimeCurrent();
   
   LogRiskEvent("RISK_ALERT", GetRiskAlertString(alertType) + ": " + message);
}

//+------------------------------------------------------------------+
//| Force Emergency Stop                                           |
//+------------------------------------------------------------------+
void CRiskManager::ForceEmergencyStop(const string reason)
{
   m_emergencyStopActive = true;
   m_tradingAllowed = false;
   
   ProcessRiskAlert(RISK_ALERT_EMERGENCY, "EMERGENCY STOP: " + reason);
   
   LogRiskEvent("EMERGENCY_STOP", reason);
}

//+------------------------------------------------------------------+
//| Period Tracking Methods                                        |
//+------------------------------------------------------------------+
bool CRiskManager::IsNewTradingDay()
{
   MqlDateTime currentTime, lastTime;
   TimeToStruct(TimeCurrent(), currentTime);
   TimeToStruct(m_dayStartTime, lastTime);
   
   return (currentTime.day != lastTime.day);
}

void CRiskManager::ResetPeriodTracking()
{
   datetime currentTime = TimeCurrent();
   
   if(IsNewTradingDay())
   {
      m_dayStartBalance = m_accountInfo.Balance();
      m_dayStartTime = currentTime;
      m_goalReached = false; // Reset daily goal
   }
   
   if(IsNewTradingWeek())
   {
      m_weekStartBalance = m_accountInfo.Balance();
      m_weekStartTime = currentTime;
   }
   
   if(IsNewTradingMonth())
   {
      m_monthStartBalance = m_accountInfo.Balance();
      m_monthStartTime = currentTime;
   }
}

bool CRiskManager::IsNewTradingWeek()
{
   MqlDateTime currentTime, lastTime;
   TimeToStruct(TimeCurrent(), currentTime);
   TimeToStruct(m_weekStartTime, lastTime);
   
   return (currentTime.day_of_week == 1 && lastTime.day_of_week != 1); // Monday
}

bool CRiskManager::IsNewTradingMonth()
{
   MqlDateTime currentTime, lastTime;
   TimeToStruct(TimeCurrent(), currentTime);
   TimeToStruct(m_monthStartTime, lastTime);
   
   return (currentTime.mon != lastTime.mon);
}

//+------------------------------------------------------------------+
//| Configuration Methods                                          |
//+------------------------------------------------------------------+
void CRiskManager::SetMaxDrawdown(double percent) { m_maxDrawdownPercent = MathMax(1.0, percent); }
void CRiskManager::SetMaxDailyLoss(double percent) { m_maxDailyLossPercent = MathMax(0.1, percent); }
void CRiskManager::SetMaxWeeklyLoss(double percent) { m_maxWeeklyLossPercent = MathMax(0.1, percent); }
void CRiskManager::SetMaxMonthlyLoss(double percent) { m_maxMonthlyLossPercent = MathMax(0.1, percent); }
void CRiskManager::SetEquityProtection(double level) { m_equityProtectionLevel = MathMax(0.1, level); }
void CRiskManager::SetMarginLevelLimit(double level) { m_marginLevelLimit = MathMax(50.0, level); }
void CRiskManager::SetMaxRiskPerTrade(double percent) { m_maxRiskPerTrade = MathMax(0.1, MathMin(10.0, percent)); }
void CRiskManager::SetMaxTotalRisk(double percent) { m_maxTotalRisk = MathMax(1.0, MathMin(50.0, percent)); }

void CRiskManager::SetGoalManagement(bool enabled) { m_useGoalManagement = enabled; }
void CRiskManager::SetDailyProfitGoal(double amount) { m_dailyProfitGoal = MathMax(0.0, amount); }
void CRiskManager::SetWeeklyProfitGoal(double amount) { m_weeklyProfitGoal = MathMax(0.0, amount); }
void CRiskManager::SetMonthlyProfitGoal(double amount) { m_monthlyProfitGoal = MathMax(0.0, amount); }
void CRiskManager::SetStopOnGoalReached(bool stop) { m_stopOnGoalReached = stop; }

void CRiskManager::SetEmergencyStop(bool enabled, double level) 
{ 
   m_useEmergencyStop = enabled; 
   m_emergencyStopLevel = MathMax(1.0, level); 
}

void CRiskManager::SetCircuitBreaker(bool enabled, int maxLosses, double amount) 
{ 
   m_useCircuitBreaker = enabled; 
   m_maxConsecutiveLosses = MathMax(1, maxLosses); 
   m_circuitBreakerAmount = MathMax(0.0, amount); 
}

//+------------------------------------------------------------------+
//| Status Methods                                                 |
//+------------------------------------------------------------------+
bool CRiskManager::IsInitialized() { return (m_accountInfo != NULL && m_positionInfo != NULL); }
bool CRiskManager::IsTradingAllowed() { return (m_tradingAllowed && !m_emergencyStopActive); }
bool CRiskManager::IsNewPositionAllowed() { return IsTradingAllowed(); }
bool CRiskManager::IsLotSizeAllowed(double lotSize) { return (lotSize <= CalculateMaxAllowedLotSize()); }
ENUM_RISK_LEVEL CRiskManager::GetCurrentRiskLevel() { return m_riskStats.currentRiskLevel; }
ENUM_RISK_ALERT CRiskManager::GetCurrentAlert() { return m_currentAlert; }
string CRiskManager::GetAlertMessage() { return m_alertMessage; }
SRiskStatistics CRiskManager::GetRiskStatistics() { return m_riskStats; }
bool CRiskManager::IsEmergencyStopActive() { return m_emergencyStopActive; }
bool CRiskManager::IsGoalReached() { return m_goalReached; }

double CRiskManager::GetCurrentDrawdown() { return m_riskStats.currentDrawdown; }
double CRiskManager::GetCurrentDrawdownPercent() { return m_riskStats.drawdownPercent; }
double CRiskManager::GetDailyPnL() { return m_riskStats.dailyPnL; }
double CRiskManager::GetWeeklyPnL() { return m_riskStats.weeklyPnL; }
double CRiskManager::GetMonthlyPnL() { return m_riskStats.monthlyPnL; }
double CRiskManager::GetTotalRisk() { return m_riskStats.totalRisk; }
double CRiskManager::GetMarginLevel() { return m_riskStats.marginLevel; }
int CRiskManager::GetConsecutiveLosses() { return m_consecutiveLosses; }

bool CRiskManager::IsRiskManagementEnabled() { return m_riskManagementEnabled; }
void CRiskManager::SetRiskManagementEnabled(bool enabled) { m_riskManagementEnabled = enabled; }
string CRiskManager::GetLastError() { return m_lastError; }
int CRiskManager::GetErrorCount() { return m_errorCount; }

void CRiskManager::ClearErrors()
{
   m_lastError = "";
   m_errorCount = 0;
}

//+------------------------------------------------------------------+
//| Reset Methods                                                  |
//+------------------------------------------------------------------+
void CRiskManager::ResetEmergencyStop()
{
   m_emergencyStopActive = false;
   m_tradingAllowed = true;
   m_currentAlert = RISK_ALERT_NONE;
   m_alertMessage = "";
   
   LogRiskEvent("EMERGENCY_RESET", "Emergency stop reset manually");
}

void CRiskManager::ResetGoalTracking()
{
   m_goalReached = false;
   LogRiskEvent("GOAL_RESET", "Goal tracking reset manually");
}

void CRiskManager::ResetRiskTracking()
{
   m_consecutiveLosses = 0;
   m_riskStats.maxDrawdown = 0.0;
   m_riskStats.maxDrawdownPercent = 0.0;
   m_riskStats.peakEquity = m_riskStats.currentEquity;
   
   LogRiskEvent("RISK_RESET", "Risk tracking reset manually");
}

//+------------------------------------------------------------------+
//| Error Handling and Logging                                     |
//+------------------------------------------------------------------+
void CRiskManager::LogError(const string error)
{
   m_lastError = error;
   m_errorCount++;
   Print("[RISK_MANAGER] ERROR: ", error);
}

void CRiskManager::LogRiskEvent(const string event, const string details)
{
   string timestamp = TimeToString(TimeCurrent(), TIME_DATE | TIME_SECONDS);
   string message = "[RISK_MANAGER] " + timestamp + " - " + event + ": " + details;
   Print(message);
}

//+------------------------------------------------------------------+
//| Utility Methods                                               |
//+------------------------------------------------------------------+
string CRiskManager::GetRiskLevelString(ENUM_RISK_LEVEL level)
{
   switch(level)
   {
      case RISK_LEVEL_LOW: return "Low";
      case RISK_LEVEL_MODERATE: return "Moderate";
      case RISK_LEVEL_HIGH: return "High";
      case RISK_LEVEL_CRITICAL: return "Critical";
      case RISK_LEVEL_EMERGENCY: return "Emergency";
      default: return "Unknown";
   }
}

string CRiskManager::GetRiskAlertString(ENUM_RISK_ALERT alert)
{
   switch(alert)
   {
      case RISK_ALERT_NONE: return "None";
      case RISK_ALERT_WARNING: return "Warning";
      case RISK_ALERT_CRITICAL: return "Critical";
      case RISK_ALERT_EMERGENCY: return "Emergency";
      case RISK_ALERT_SHUTDOWN: return "Shutdown";
      default: return "Unknown";
   }
}

void CRiskManager::PrintRiskStatus()
{
   Print("=== RISK MANAGEMENT STATUS ===");
   Print("Risk Level: ", GetRiskLevelString(m_riskStats.currentRiskLevel));
   Print("Current Alert: ", GetRiskAlertString(m_currentAlert));
   Print("Trading Allowed: ", m_tradingAllowed ? "Yes" : "No");
   Print("Emergency Stop: ", m_emergencyStopActive ? "Active" : "Inactive");
   Print("Goal Reached: ", m_goalReached ? "Yes" : "No");
   Print("Current Drawdown: ", DoubleToString(m_riskStats.drawdownPercent, 2), "%");
   Print("Daily P&L: ", DoubleToString(m_riskStats.dailyPnL, 2));
   Print("Margin Level: ", DoubleToString(m_riskStats.marginLevel, 2), "%");
   Print("Open Positions: ", m_riskStats.openPositions);
   Print("==============================");
}

void CRiskManager::PrintRiskStatistics()
{
   Print("=== RISK STATISTICS ===");
   Print("Current Equity: ", DoubleToString(m_riskStats.currentEquity, 2));
   Print("Peak Equity: ", DoubleToString(m_riskStats.peakEquity, 2));
   Print("Current Drawdown: ", DoubleToString(m_riskStats.currentDrawdown, 2), " (", DoubleToString(m_riskStats.drawdownPercent, 2), "%)");
   Print("Max Drawdown: ", DoubleToString(m_riskStats.maxDrawdown, 2), " (", DoubleToString(m_riskStats.maxDrawdownPercent, 2), "%)");
   Print("Daily P&L: ", DoubleToString(m_riskStats.dailyPnL, 2));
   Print("Weekly P&L: ", DoubleToString(m_riskStats.weeklyPnL, 2));
   Print("Monthly P&L: ", DoubleToString(m_riskStats.monthlyPnL, 2));
   Print("Total Risk: ", DoubleToString(m_riskStats.totalRisk, 2));
   Print("Consecutive Losses: ", m_consecutiveLosses);
   Print("======================");
}

#endif // RISK_MANAGER_MQH

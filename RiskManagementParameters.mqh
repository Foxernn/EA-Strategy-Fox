//+------------------------------------------------------------------+
//|                                    RiskManagementParameters.mqh |
//|                                    Risk Management Parameter System |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

#ifndef RISK_MANAGEMENT_PARAMETERS_MQH
#define RISK_MANAGEMENT_PARAMETERS_MQH

/**
 * @file RiskManagementParameters.mqh
 * @brief Comprehensive risk management parameter system for EA Strategy Fox
 * 
 * This module provides risk management parameter functionality including:
 * - Dynamic risk parameter configuration and validation
 * - Risk level-based parameter adjustment
 * - Real-time risk parameter monitoring and alerts
 * - Risk parameter optimization and backtesting
 * - Emergency risk parameter override capabilities
 * - Risk parameter reporting and analysis
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

#include "GlobalDefinitions.mqh"
#include "LoggingFramework.mqh"
#include "ErrorHandlingSystem.mqh"

//+------------------------------------------------------------------+
//| Risk Parameter Type Enumeration                                |
//+------------------------------------------------------------------+
enum ENUM_RISK_PARAMETER_TYPE
{
   RISK_PARAM_PERCENTAGE,            // Percentage-based risk
   RISK_PARAM_FIXED_AMOUNT,          // Fixed amount risk
   RISK_PARAM_VOLATILITY_BASED,      // Volatility-based risk
   RISK_PARAM_EQUITY_BASED,          // Equity-based risk
   RISK_PARAM_BALANCE_BASED,         // Balance-based risk
   RISK_PARAM_DYNAMIC               // Dynamic risk calculation
};

//+------------------------------------------------------------------+
//| Risk Profile Enumeration                                       |
//+------------------------------------------------------------------+
enum ENUM_RISK_PROFILE
{
   RISK_PROFILE_CONSERVATIVE,        // Conservative risk profile
   RISK_PROFILE_MODERATE,            // Moderate risk profile
   RISK_PROFILE_AGGRESSIVE,          // Aggressive risk profile
   RISK_PROFILE_CUSTOM              // Custom risk profile
};

//+------------------------------------------------------------------+
//| Risk Parameter Structure                                        |
//+------------------------------------------------------------------+
struct SRiskParameter
{
   string               parameterName;           // Parameter name
   ENUM_RISK_PARAMETER_TYPE parameterType;      // Parameter type
   double               currentValue;            // Current parameter value
   double               defaultValue;            // Default parameter value
   double               minValue;                // Minimum allowed value
   double               maxValue;                // Maximum allowed value
   double               stepSize;                // Step size for adjustments
   bool                 isEnabled;               // Parameter enabled flag
   bool                 isDynamic;               // Dynamic adjustment flag
   datetime             lastUpdate;              // Last update timestamp
   string               description;             // Parameter description
   string               category;                // Parameter category
   int                  priority;                // Parameter priority (1-10)
};

//+------------------------------------------------------------------+
//| Risk Profile Configuration Structure                           |
//+------------------------------------------------------------------+
struct SRiskProfileConfig
{
   ENUM_RISK_PROFILE    profileType;             // Profile type
   string               profileName;             // Profile name
   string               description;             // Profile description
   
   // Core risk parameters
   double               maxRiskPerTrade;         // Maximum risk per trade (%)
   double               maxDailyRisk;            // Maximum daily risk (%)
   double               maxWeeklyRisk;           // Maximum weekly risk (%)
   double               maxMonthlyRisk;          // Maximum monthly risk (%)
   double               maxDrawdown;             // Maximum drawdown (%)
   
   // Position sizing parameters
   double               basePositionSize;        // Base position size
   double               maxPositionSize;         // Maximum position size
   double               positionSizeMultiplier;  // Position size multiplier
   
   // Stop loss parameters
   double               defaultStopLoss;         // Default stop loss (pips)
   double               minStopLoss;             // Minimum stop loss (pips)
   double               maxStopLoss;             // Maximum stop loss (pips)
   
   // Take profit parameters
   double               defaultTakeProfit;       // Default take profit (pips)
   double               minTakeProfit;           // Minimum take profit (pips)
   double               maxTakeProfit;           // Maximum take profit (pips)
   
   // Risk-reward parameters
   double               minRiskRewardRatio;      // Minimum risk-reward ratio
   double               targetRiskRewardRatio;   // Target risk-reward ratio
   
   // Correlation parameters
   double               maxCorrelationRisk;      // Maximum correlation risk
   double               correlationThreshold;    // Correlation threshold
   
   // Volatility parameters
   double               volatilityMultiplier;    // Volatility multiplier
   double               maxVolatilityRisk;       // Maximum volatility risk
   
   // Emergency parameters
   bool                 enableEmergencyStop;     // Enable emergency stop
   double               emergencyStopLevel;      // Emergency stop level (%)
   bool                 enableEquityProtection;  // Enable equity protection
   double               equityProtectionLevel;   // Equity protection level (%)
};

//+------------------------------------------------------------------+
//| Risk Monitoring Structure                                       |
//+------------------------------------------------------------------+
struct SRiskMonitoring
{
   // Current risk levels
   double               currentDailyRisk;        // Current daily risk
   double               currentWeeklyRisk;       // Current weekly risk
   double               currentMonthlyRisk;      // Current monthly risk
   double               currentDrawdown;         // Current drawdown
   
   // Risk utilization
   double               riskUtilization;         // Risk utilization percentage
   double               maxRiskUtilization;      // Maximum risk utilization
   
   // Risk alerts
   bool                 dailyRiskAlert;          // Daily risk alert flag
   bool                 weeklyRiskAlert;         // Weekly risk alert flag
   bool                 monthlyRiskAlert;        // Monthly risk alert flag
   bool                 drawdownAlert;           // Drawdown alert flag
   bool                 emergencyAlert;          // Emergency alert flag
   
   // Risk statistics
   int                  totalTrades;             // Total trades
   int                  riskViolations;          // Risk violations count
   datetime             lastRiskCheck;           // Last risk check time
   datetime             lastViolation;           // Last violation time
   
   // Performance metrics
   double               sharpeRatio;             // Sharpe ratio
   double               sortinoRatio;            // Sortino ratio
   double               calmarRatio;             // Calmar ratio
   double               maxDD;                   // Maximum drawdown
   double               recoveryFactor;          // Recovery factor
};

//+------------------------------------------------------------------+
//| Risk Management Parameters Class                               |
//+------------------------------------------------------------------+
class CRiskManagementParameters
{
private:
   // Parameter management
   SRiskParameter       m_riskParameters[];
   int                  m_parameterCount;
   
   // Profile management
   SRiskProfileConfig   m_riskProfiles[];
   int                  m_profileCount;
   ENUM_RISK_PROFILE    m_currentProfile;
   
   // Monitoring
   SRiskMonitoring      m_riskMonitoring;
   datetime             m_lastMonitoringUpdate;
   
   // Configuration
   bool                 m_isInitialized;
   bool                 m_dynamicAdjustment;
   bool                 m_realTimeMonitoring;
   bool                 m_alertsEnabled;
   int                  m_monitoringInterval;
   
   // Error handling
   string               m_lastError;
   int                  m_errorCount;
   
   // Internal methods
   bool                 AddRiskParameter(const SRiskParameter& parameter);
   SRiskParameter*      FindParameter(const string parameterName);
   bool                 ValidateParameter(const SRiskParameter& parameter);
   void                 InitializeDefaultProfiles();
   void                 InitializeDefaultParameters();
   bool                 ApplyRiskProfile(ENUM_RISK_PROFILE profileType);
   void                 UpdateRiskMonitoring();
   bool                 CheckRiskViolations();
   void                 TriggerRiskAlert(const string alertType, const string message);
   double               CalculateCurrentRisk(const string riskType);
   
public:
   // Constructor and Destructor
                        CRiskManagementParameters();
                       ~CRiskManagementParameters();
   
   // Initialization
   bool                 Initialize();
   void                 Deinitialize();
   bool                 IsInitialized();
   
   // Configuration
   void                 SetDynamicAdjustment(bool enabled);
   void                 SetRealTimeMonitoring(bool enabled);
   void                 SetAlertsEnabled(bool enabled);
   void                 SetMonitoringInterval(int seconds);
   
   // Profile management
   bool                 SetRiskProfile(ENUM_RISK_PROFILE profileType);
   ENUM_RISK_PROFILE    GetCurrentProfile();
   bool                 CreateCustomProfile(const SRiskProfileConfig& config);
   SRiskProfileConfig   GetProfileConfig(ENUM_RISK_PROFILE profileType);
   bool                 SaveProfileToFile(ENUM_RISK_PROFILE profileType, const string filename);
   bool                 LoadProfileFromFile(const string filename);
   
   // Parameter management
   bool                 SetParameter(const string parameterName, double value);
   double               GetParameter(const string parameterName);
   bool                 SetParameterRange(const string parameterName, double minValue, double maxValue);
   bool                 EnableParameter(const string parameterName, bool enabled);
   bool                 SetParameterDynamic(const string parameterName, bool dynamic);
   
   // Risk calculation methods
   double               CalculateMaxRiskPerTrade();
   double               CalculatePositionSize(double riskAmount, double stopLossPips);
   double               CalculateStopLoss(double entryPrice, double riskAmount, double positionSize);
   double               CalculateTakeProfit(double entryPrice, double stopLoss, double riskRewardRatio);
   double               ValidateTradeRisk(double positionSize, double stopLossPips);
   
   // Risk monitoring
   void                 UpdateRiskMetrics();
   bool                 IsRiskAcceptable(double proposedRisk);
   bool                 CheckDailyRiskLimit();
   bool                 CheckWeeklyRiskLimit();
   bool                 CheckMonthlyRiskLimit();
   bool                 CheckDrawdownLimit();
   SRiskMonitoring      GetRiskMonitoring();
   
   // Risk alerts and notifications
   void                 CheckRiskAlerts();
   bool                 HasActiveAlerts();
   void                 ClearRiskAlerts();
   void                 SendRiskNotification(const string message, ENUM_RISK_LEVEL severity);
   
   // Dynamic adjustment
   void                 AdjustParametersBasedOnPerformance();
   void                 AdjustParametersBasedOnVolatility();
   void                 AdjustParametersBasedOnDrawdown();
   void                 ResetParametersToDefault();
   
   // Emergency procedures
   void                 ActivateEmergencyRiskMode();
   void                 DeactivateEmergencyRiskMode();
   bool                 IsEmergencyRiskModeActive();
   void                 ApplyEmergencyRiskLimits();
   
   // Validation and compliance
   bool                 ValidateAllParameters();
   bool                 ValidateTradeCompliance(double positionSize, double stopLoss, double takeProfit);
   bool                 ValidateRiskCompliance();
   void                 GenerateComplianceReport();
   
   // Optimization and backtesting
   void                 OptimizeParameters(const string optimizationCriteria);
   bool                 BacktestParameters(datetime startDate, datetime endDate);
   void                 GenerateOptimizationReport();
   
   // Reporting and analysis
   void                 PrintRiskSummary();
   void                 PrintParameterStatus();
   void                 PrintRiskMonitoring();
   bool                 ExportRiskReport(const string filename);
   bool                 ExportParameterConfig(const string filename);
   
   // Utility methods
   string               GetRiskProfileString(ENUM_RISK_PROFILE profile);
   string               GetParameterTypeString(ENUM_RISK_PARAMETER_TYPE type);
   double               ConvertRiskToAmount(double riskPercentage);
   double               ConvertAmountToRisk(double amount);
   
   // Error handling
   string               GetLastError();
   int                  GetErrorCount();
   void                 ClearErrors();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CRiskManagementParameters::CRiskManagementParameters()
{
   // Initialize arrays
   ArrayResize(m_riskParameters, 0);
   ArrayResize(m_riskProfiles, 0);
   
   m_parameterCount = 0;
   m_profileCount = 0;
   m_currentProfile = RISK_PROFILE_CONSERVATIVE;
   
   // Initialize monitoring
   ZeroMemory(m_riskMonitoring);
   m_lastMonitoringUpdate = TimeCurrent();
   
   // Initialize configuration
   m_isInitialized = false;
   m_dynamicAdjustment = true;
   m_realTimeMonitoring = true;
   m_alertsEnabled = true;
   m_monitoringInterval = 60; // 1 minute
   
   // Initialize error handling
   m_lastError = "";
   m_errorCount = 0;
   
   LogInfo("Risk management parameters system created", "CRiskManagementParameters::CRiskManagementParameters");
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CRiskManagementParameters::~CRiskManagementParameters()
{
   Deinitialize();
   LogInfo("Risk management parameters system destroyed", "CRiskManagementParameters::~CRiskManagementParameters");
}

//+------------------------------------------------------------------+
//| Initialize Risk Management Parameters                           |
//+------------------------------------------------------------------+
bool CRiskManagementParameters::Initialize()
{
   if(m_isInitialized)
   {
      LogWarning("Risk management parameters already initialized", "CRiskManagementParameters::Initialize");
      return true;
   }
   
   // Initialize arrays
   if(ArrayResize(m_riskParameters, 100) != 100)
   {
      m_lastError = "Failed to allocate risk parameters array";
      LogError(m_lastError, "CRiskManagementParameters::Initialize");
      return false;
   }
   
   if(ArrayResize(m_riskProfiles, 10) != 10)
   {
      m_lastError = "Failed to allocate risk profiles array";
      LogError(m_lastError, "CRiskManagementParameters::Initialize");
      return false;
   }
   
   // Initialize default parameters
   InitializeDefaultParameters();
   
   // Initialize default profiles
   InitializeDefaultProfiles();
   
   // Apply default profile
   if(!ApplyRiskProfile(RISK_PROFILE_CONSERVATIVE))
   {
      LogError("Failed to apply default risk profile", "CRiskManagementParameters::Initialize");
      return false;
   }
   
   // Initialize monitoring
   m_riskMonitoring.lastRiskCheck = TimeCurrent();
   m_lastMonitoringUpdate = TimeCurrent();
   
   m_isInitialized = true;
   
   LogInfo("Risk management parameters initialized successfully", "CRiskManagementParameters::Initialize",
           "Profile: " + GetRiskProfileString(m_currentProfile) + 
           ", Parameters: " + IntegerToString(m_parameterCount));
   
   return true;
}

//+------------------------------------------------------------------+
//| Initialize Default Parameters                                   |
//+------------------------------------------------------------------+
void CRiskManagementParameters::InitializeDefaultParameters()
{
   // Core risk parameters
   SRiskParameter param;
   
   // Max risk per trade
   param.parameterName = "MaxRiskPerTrade";
   param.parameterType = RISK_PARAM_PERCENTAGE;
   param.currentValue = 2.0;
   param.defaultValue = 2.0;
   param.minValue = 0.1;
   param.maxValue = 10.0;
   param.stepSize = 0.1;
   param.isEnabled = true;
   param.isDynamic = true;
   param.lastUpdate = TimeCurrent();
   param.description = "Maximum risk per trade as percentage of account";
   param.category = "Core Risk";
   param.priority = 10;
   AddRiskParameter(param);
   
   // Max daily risk
   param.parameterName = "MaxDailyRisk";
   param.parameterType = RISK_PARAM_PERCENTAGE;
   param.currentValue = 5.0;
   param.defaultValue = 5.0;
   param.minValue = 1.0;
   param.maxValue = 20.0;
   param.stepSize = 0.5;
   param.description = "Maximum daily risk as percentage of account";
   AddRiskParameter(param);
   
   // Max drawdown
   param.parameterName = "MaxDrawdown";
   param.parameterType = RISK_PARAM_PERCENTAGE;
   param.currentValue = 25.0;
   param.defaultValue = 25.0;
   param.minValue = 5.0;
   param.maxValue = 50.0;
   param.stepSize = 1.0;
   param.description = "Maximum allowable drawdown";
   AddRiskParameter(param);
   
   // Position size multiplier
   param.parameterName = "PositionSizeMultiplier";
   param.parameterType = RISK_PARAM_FIXED_AMOUNT;
   param.currentValue = 1.0;
   param.defaultValue = 1.0;
   param.minValue = 0.1;
   param.maxValue = 5.0;
   param.stepSize = 0.1;
   param.description = "Position size multiplier";
   param.category = "Position Sizing";
   AddRiskParameter(param);
   
   // Risk-reward ratio
   param.parameterName = "MinRiskRewardRatio";
   param.parameterType = RISK_PARAM_FIXED_AMOUNT;
   param.currentValue = 1.5;
   param.defaultValue = 1.5;
   param.minValue = 1.0;
   param.maxValue = 5.0;
   param.stepSize = 0.1;
   param.description = "Minimum risk-reward ratio";
   param.category = "Risk-Reward";
   AddRiskParameter(param);
   
   LogInfo("Default risk parameters initialized", "CRiskManagementParameters::InitializeDefaultParameters",
           "Parameters: " + IntegerToString(m_parameterCount));
}

//+------------------------------------------------------------------+
//| Initialize Default Profiles                                     |
//+------------------------------------------------------------------+
void CRiskManagementParameters::InitializeDefaultProfiles()
{
   // Conservative profile
   SRiskProfileConfig conservative;
   conservative.profileType = RISK_PROFILE_CONSERVATIVE;
   conservative.profileName = "Conservative";
   conservative.description = "Low risk, capital preservation focused";
   conservative.maxRiskPerTrade = 1.0;
   conservative.maxDailyRisk = 3.0;
   conservative.maxWeeklyRisk = 8.0;
   conservative.maxMonthlyRisk = 15.0;
   conservative.maxDrawdown = 15.0;
   conservative.basePositionSize = 0.01;
   conservative.maxPositionSize = 0.1;
   conservative.positionSizeMultiplier = 0.5;
   conservative.defaultStopLoss = 50.0;
   conservative.minStopLoss = 20.0;
   conservative.maxStopLoss = 100.0;
   conservative.defaultTakeProfit = 100.0;
   conservative.minTakeProfit = 30.0;
   conservative.maxTakeProfit = 200.0;
   conservative.minRiskRewardRatio = 2.0;
   conservative.targetRiskRewardRatio = 3.0;
   conservative.maxCorrelationRisk = 30.0;
   conservative.correlationThreshold = 0.7;
   conservative.volatilityMultiplier = 0.5;
   conservative.maxVolatilityRisk = 20.0;
   conservative.enableEmergencyStop = true;
   conservative.emergencyStopLevel = 10.0;
   conservative.enableEquityProtection = true;
   conservative.equityProtectionLevel = 90.0;
   
   m_riskProfiles[m_profileCount] = conservative;
   m_profileCount++;
   
   // Moderate profile
   SRiskProfileConfig moderate;
   moderate.profileType = RISK_PROFILE_MODERATE;
   moderate.profileName = "Moderate";
   moderate.description = "Balanced risk and return";
   moderate.maxRiskPerTrade = 2.0;
   moderate.maxDailyRisk = 5.0;
   moderate.maxWeeklyRisk = 12.0;
   moderate.maxMonthlyRisk = 25.0;
   moderate.maxDrawdown = 25.0;
   moderate.basePositionSize = 0.01;
   moderate.maxPositionSize = 0.2;
   moderate.positionSizeMultiplier = 1.0;
   moderate.defaultStopLoss = 75.0;
   moderate.minStopLoss = 30.0;
   moderate.maxStopLoss = 150.0;
   moderate.defaultTakeProfit = 150.0;
   moderate.minTakeProfit = 50.0;
   moderate.maxTakeProfit = 300.0;
   moderate.minRiskRewardRatio = 1.5;
   moderate.targetRiskRewardRatio = 2.0;
   moderate.maxCorrelationRisk = 50.0;
   moderate.correlationThreshold = 0.8;
   moderate.volatilityMultiplier = 1.0;
   moderate.maxVolatilityRisk = 35.0;
   moderate.enableEmergencyStop = true;
   moderate.emergencyStopLevel = 20.0;
   moderate.enableEquityProtection = true;
   moderate.equityProtectionLevel = 85.0;
   
   m_riskProfiles[m_profileCount] = moderate;
   m_profileCount++;
   
   // Aggressive profile
   SRiskProfileConfig aggressive;
   aggressive.profileType = RISK_PROFILE_AGGRESSIVE;
   aggressive.profileName = "Aggressive";
   aggressive.description = "High risk, high return potential";
   aggressive.maxRiskPerTrade = 5.0;
   aggressive.maxDailyRisk = 10.0;
   aggressive.maxWeeklyRisk = 20.0;
   aggressive.maxMonthlyRisk = 40.0;
   aggressive.maxDrawdown = 40.0;
   aggressive.basePositionSize = 0.01;
   aggressive.maxPositionSize = 0.5;
   aggressive.positionSizeMultiplier = 2.0;
   aggressive.defaultStopLoss = 100.0;
   aggressive.minStopLoss = 50.0;
   aggressive.maxStopLoss = 200.0;
   aggressive.defaultTakeProfit = 200.0;
   aggressive.minTakeProfit = 75.0;
   aggressive.maxTakeProfit = 500.0;
   aggressive.minRiskRewardRatio = 1.0;
   aggressive.targetRiskRewardRatio = 1.5;
   aggressive.maxCorrelationRisk = 70.0;
   aggressive.correlationThreshold = 0.9;
   aggressive.volatilityMultiplier = 2.0;
   aggressive.maxVolatilityRisk = 50.0;
   aggressive.enableEmergencyStop = true;
   aggressive.emergencyStopLevel = 35.0;
   aggressive.enableEquityProtection = true;
   aggressive.equityProtectionLevel = 75.0;
   
   m_riskProfiles[m_profileCount] = aggressive;
   m_profileCount++;
   
   LogInfo("Default risk profiles initialized", "CRiskManagementParameters::InitializeDefaultProfiles",
           "Profiles: " + IntegerToString(m_profileCount));
}

//+------------------------------------------------------------------+
//| Set Risk Profile                                               |
//+------------------------------------------------------------------+
bool CRiskManagementParameters::SetRiskProfile(ENUM_RISK_PROFILE profileType)
{
   if(!ApplyRiskProfile(profileType))
   {
      m_lastError = "Failed to apply risk profile";
      LogError(m_lastError, "CRiskManagementParameters::SetRiskProfile");
      return false;
   }
   
   m_currentProfile = profileType;
   
   LogInfo("Risk profile changed", "CRiskManagementParameters::SetRiskProfile",
           "New profile: " + GetRiskProfileString(profileType));
   
   return true;
}

//+------------------------------------------------------------------+
//| Apply Risk Profile                                             |
//+------------------------------------------------------------------+
bool CRiskManagementParameters::ApplyRiskProfile(ENUM_RISK_PROFILE profileType)
{
   // Find profile configuration
   SRiskProfileConfig* profile = NULL;
   for(int i = 0; i < m_profileCount; i++)
   {
      if(m_riskProfiles[i].profileType == profileType)
      {
         profile = &m_riskProfiles[i];
         break;
      }
   }
   
   if(profile == NULL)
   {
      m_lastError = "Risk profile not found";
      return false;
   }
   
   // Apply profile parameters
   SetParameter("MaxRiskPerTrade", profile.maxRiskPerTrade);
   SetParameter("MaxDailyRisk", profile.maxDailyRisk);
   SetParameter("MaxDrawdown", profile.maxDrawdown);
   SetParameter("PositionSizeMultiplier", profile.positionSizeMultiplier);
   SetParameter("MinRiskRewardRatio", profile.minRiskRewardRatio);
   
   return true;
}

//+------------------------------------------------------------------+
//| Set Parameter                                                   |
//+------------------------------------------------------------------+
bool CRiskManagementParameters::SetParameter(const string parameterName, double value)
{
   SRiskParameter* param = FindParameter(parameterName);
   if(param == NULL)
   {
      m_lastError = "Parameter not found: " + parameterName;
      return false;
   }
   
   // Validate value range
   if(value < param.minValue || value > param.maxValue)
   {
      m_lastError = "Parameter value out of range: " + parameterName;
      LogError(m_lastError, "CRiskManagementParameters::SetParameter");
      return false;
   }
   
   param.currentValue = value;
   param.lastUpdate = TimeCurrent();
   
   LogDebug("Parameter updated: " + parameterName + " = " + DoubleToString(value, 4));
   
   return true;
}

//+------------------------------------------------------------------+
//| Get Parameter                                                   |
//+------------------------------------------------------------------+
double CRiskManagementParameters::GetParameter(const string parameterName)
{
   SRiskParameter* param = FindParameter(parameterName);
   if(param == NULL)
   {
      LogError("Parameter not found: " + parameterName, "CRiskManagementParameters::GetParameter");
      return 0.0;
   }
   
   return param.currentValue;
}

//+------------------------------------------------------------------+
//| Internal Helper Methods                                        |
//+------------------------------------------------------------------+
bool CRiskManagementParameters::AddRiskParameter(const SRiskParameter& parameter)
{
   if(m_parameterCount >= ArraySize(m_riskParameters))
   {
      int newSize = ArraySize(m_riskParameters) + 50;
      if(ArrayResize(m_riskParameters, newSize) != newSize)
      {
         LogError("Failed to resize risk parameters array", "CRiskManagementParameters::AddRiskParameter");
         return false;
      }
   }
   
   m_riskParameters[m_parameterCount] = parameter;
   m_parameterCount++;
   
   return true;
}

SRiskParameter* CRiskManagementParameters::FindParameter(const string parameterName)
{
   for(int i = 0; i < m_parameterCount; i++)
   {
      if(m_riskParameters[i].parameterName == parameterName)
      {
         return &m_riskParameters[i];
      }
   }
   return NULL;
}

//+------------------------------------------------------------------+
//| Risk Calculation Methods                                       |
//+------------------------------------------------------------------+
double CRiskManagementParameters::CalculateMaxRiskPerTrade()
{
   double maxRiskPercent = GetParameter("MaxRiskPerTrade");
   double accountBalance = AccountInfoDouble(ACCOUNT_BALANCE);
   
   return (accountBalance * maxRiskPercent) / 100.0;
}

double CRiskManagementParameters::CalculatePositionSize(double riskAmount, double stopLossPips)
{
   if(stopLossPips <= 0)
      return 0.0;
   
   double pipValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double positionSize = riskAmount / (stopLossPips * pipValue);
   
   // Apply position size multiplier
   double multiplier = GetParameter("PositionSizeMultiplier");
   positionSize *= multiplier;
   
   // Normalize to lot step
   double lotStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   positionSize = MathRound(positionSize / lotStep) * lotStep;
   
   // Check limits
   double minLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maxLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   
   return MathMax(minLot, MathMin(maxLot, positionSize));
}

//+------------------------------------------------------------------+
//| Status and Information Methods                                 |
//+------------------------------------------------------------------+
bool CRiskManagementParameters::IsInitialized() { return m_isInitialized; }
ENUM_RISK_PROFILE CRiskManagementParameters::GetCurrentProfile() { return m_currentProfile; }
SRiskMonitoring CRiskManagementParameters::GetRiskMonitoring() { return m_riskMonitoring; }
string CRiskManagementParameters::GetLastError() { return m_lastError; }
int CRiskManagementParameters::GetErrorCount() { return m_errorCount; }

void CRiskManagementParameters::ClearErrors()
{
   m_lastError = "";
   m_errorCount = 0;
}

string CRiskManagementParameters::GetRiskProfileString(ENUM_RISK_PROFILE profile)
{
   switch(profile)
   {
      case RISK_PROFILE_CONSERVATIVE: return "CONSERVATIVE";
      case RISK_PROFILE_MODERATE: return "MODERATE";
      case RISK_PROFILE_AGGRESSIVE: return "AGGRESSIVE";
      case RISK_PROFILE_CUSTOM: return "CUSTOM";
      default: return "UNKNOWN";
   }
}

void CRiskManagementParameters::PrintRiskSummary()
{
   Print("=== RISK MANAGEMENT SUMMARY ===");
   Print("Current Profile: ", GetRiskProfileString(m_currentProfile));
   Print("Max Risk Per Trade: ", DoubleToString(GetParameter("MaxRiskPerTrade"), 2), "%");
   Print("Max Daily Risk: ", DoubleToString(GetParameter("MaxDailyRisk"), 2), "%");
   Print("Max Drawdown: ", DoubleToString(GetParameter("MaxDrawdown"), 2), "%");
   Print("Current Drawdown: ", DoubleToString(m_riskMonitoring.currentDrawdown, 2), "%");
   Print("Risk Utilization: ", DoubleToString(m_riskMonitoring.riskUtilization, 2), "%");
   Print("Total Parameters: ", m_parameterCount);
   Print("===============================");
}

//+------------------------------------------------------------------+
//| Global Risk Management Parameters Instance                     |
//+------------------------------------------------------------------+
CRiskManagementParameters* g_riskParameters = NULL;

//+------------------------------------------------------------------+
//| Global Risk Management Functions                               |
//+------------------------------------------------------------------+
void InitializeRiskParameters()
{
   if(g_riskParameters == NULL)
   {
      g_riskParameters = new CRiskManagementParameters();
      g_riskParameters.Initialize();
   }
}

void DeinitializeRiskParameters()
{
   if(g_riskParameters != NULL)
   {
      delete g_riskParameters;
      g_riskParameters = NULL;
   }
}

// Convenience global risk parameter functions
bool SetRiskProfile(ENUM_RISK_PROFILE profileType)
{
   if(g_riskParameters != NULL)
      return g_riskParameters.SetRiskProfile(profileType);
   return false;
}

double GetRiskParameter(const string parameterName)
{
   if(g_riskParameters != NULL)
      return g_riskParameters.GetParameter(parameterName);
   return 0.0;
}

bool SetRiskParameter(const string parameterName, double value)
{
   if(g_riskParameters != NULL)
      return g_riskParameters.SetParameter(parameterName, value);
   return false;
}

double CalculateMaxRiskPerTrade()
{
   if(g_riskParameters != NULL)
      return g_riskParameters.CalculateMaxRiskPerTrade();
   return 0.0;
}

double CalculatePositionSize(double riskAmount, double stopLossPips)
{
   if(g_riskParameters != NULL)
      return g_riskParameters.CalculatePositionSize(riskAmount, stopLossPips);
   return 0.0;
}

#endif // RISK_MANAGEMENT_PARAMETERS_MQH

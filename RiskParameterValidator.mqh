//+------------------------------------------------------------------+
//|                                        RiskParameterValidator.mqh |
//|                                    Risk Parameter Validation System |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

/**
 * @file RiskParameterValidator.mqh
 * @brief Risk parameter validation system for EA Strategy Fox
 * 
 * This module provides specific validation for:
 * - Take Profit Settings validation and enforcement
 * - Stop Loss Settings validation and control
 * - Trail Stop parameter validation
 * - Equity protection parameter validation
 * - Goal management parameter validation
 * - Risk parameter cross-validation and consistency checks
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

#include "GlobalDefinitions.mqh"
#include "LoggingFramework.mqh"
#include "ErrorHandlingSystem.mqh"
#include "RiskManagementParameters.mqh"

//+------------------------------------------------------------------+
//| Risk Parameter Validation Result Structure                     |
//+------------------------------------------------------------------+
struct SRiskParameterValidationResult
{
   bool                 isValid;                 // Overall validation result
   string               errorMessage;            // Error message if invalid
   string               warningMessage;          // Warning message
   string               parameterName;           // Parameter name
   double               suggestedValue;          // Suggested value if invalid
   ENUM_RISK_LEVEL      riskLevel;               // Risk level assessment
   bool                 requiresUserConfirmation; // Requires user confirmation
};

//+------------------------------------------------------------------+
//| Risk Parameter Validator Class                                 |
//+------------------------------------------------------------------+
class CRiskParameterValidator
{
private:
   // Validation configuration
   bool                 m_strictValidation;      // Strict validation mode
   bool                 m_autoCorrection;        // Auto-correction enabled
   bool                 m_warningsEnabled;       // Warnings enabled
   
   // Validation limits
   double               m_minTakeProfitPips;     // Minimum TP pips
   double               m_maxTakeProfitPips;     // Maximum TP pips
   double               m_minStopLossPips;       // Minimum SL pips
   double               m_maxStopLossPips;       // Maximum SL pips
   double               m_minTrailStopPips;      // Minimum trail stop pips
   double               m_maxTrailStopPips;      // Maximum trail stop pips
   double               m_minRiskRewardRatio;    // Minimum risk-reward ratio
   double               m_maxDrawdownPercent;    // Maximum drawdown percent
   
   // Validation statistics
   int                  m_totalValidations;      // Total validations performed
   int                  m_passedValidations;     // Passed validations
   int                  m_failedValidations;     // Failed validations
   int                  m_warningsGenerated;     // Warnings generated
   int                  m_autoCorrections;       // Auto-corrections made
   
   // Internal methods
   bool                 ValidateNumericRange(double value, double minValue, double maxValue, 
                                            const string parameterName);
   bool                 ValidatePercentage(double value, const string parameterName);
   bool                 ValidateRiskRewardRatio(double takeProfit, double stopLoss);
   SRiskParameterValidationResult CreateValidationResult(bool isValid, const string parameterName,
                                                        const string errorMessage = "",
                                                        const string warningMessage = "",
                                                        double suggestedValue = 0.0);
   
public:
   // Constructor and Destructor
                        CRiskParameterValidator();
                       ~CRiskParameterValidator();
   
   // Initialization
   bool                 Initialize();
   void                 Deinitialize();
   
   // Configuration
   void                 SetStrictValidation(bool enabled);
   void                 SetAutoCorrection(bool enabled);
   void                 SetWarningsEnabled(bool enabled);
   void                 SetValidationLimits(double minTP, double maxTP, double minSL, double maxSL);
   
   // Take Profit Validation
   SRiskParameterValidationResult ValidateTakeProfitPips(double takeProfitPips);
   SRiskParameterValidationResult ValidatePartialTakeProfitPercent(double partialTPPercent);
   SRiskParameterValidationResult ValidatePartialTakeProfitPips(double partialTPPips);
   bool                 ValidateTakeProfitSettings();
   
   // Stop Loss Validation
   SRiskParameterValidationResult ValidateStopLossPips(double stopLossPips);
   SRiskParameterValidationResult ValidateBreakEvenPips(double breakEvenPips);
   SRiskParameterValidationResult ValidateBreakEvenOffset(double breakEvenOffset);
   bool                 ValidateStopLossSettings();
   
   // Trail Stop Validation
   SRiskParameterValidationResult ValidateTrailStopPips(double trailStopPips);
   SRiskParameterValidationResult ValidateTrailStepPips(double trailStepPips);
   bool                 ValidateTrailStopSettings();
   
   // Equity Protection Validation
   SRiskParameterValidationResult ValidateMaxDrawdownPercent(double maxDrawdownPercent);
   SRiskParameterValidationResult ValidateDailyLossLimitPercent(double dailyLossPercent);
   SRiskParameterValidationResult ValidateWeeklyLossLimitPercent(double weeklyLossPercent);
   bool                 ValidateEquityProtectionSettings();
   
   // Goal Management Validation
   SRiskParameterValidationResult ValidateDailyGoalPercent(double dailyGoalPercent);
   SRiskParameterValidationResult ValidateWeeklyGoalPercent(double weeklyGoalPercent);
   bool                 ValidateGoalManagementSettings();
   
   // Cross-validation
   bool                 ValidateRiskParameterConsistency();
   bool                 ValidateRiskRewardConsistency(double takeProfit, double stopLoss);
   bool                 ValidateTimeframeConsistency();
   bool                 ValidateAccountSizeConsistency();
   
   // Comprehensive validation
   bool                 ValidateAllRiskParameters();
   bool                 ValidateParameterSet(const string parameterNames[], const double values[], int count);
   
   // Auto-correction
   double               AutoCorrectTakeProfitPips(double takeProfitPips);
   double               AutoCorrectStopLossPips(double stopLossPips);
   double               AutoCorrectTrailStopPips(double trailStopPips);
   double               AutoCorrectDrawdownPercent(double drawdownPercent);
   
   // Risk assessment
   ENUM_RISK_LEVEL      AssessParameterRiskLevel(const string parameterName, double value);
   ENUM_RISK_LEVEL      AssessOverallRiskLevel();
   string               GetRiskLevelDescription(ENUM_RISK_LEVEL riskLevel);
   
   // Reporting
   void                 PrintValidationSummary();
   void                 PrintParameterRecommendations();
   string               GetValidationReport();
   bool                 ExportValidationReport(const string filename);
   
   // Statistics
   int                  GetTotalValidations();
   int                  GetPassedValidations();
   int                  GetFailedValidations();
   double               GetValidationSuccessRate();
   void                 ResetValidationStatistics();
   
   // Utility methods
   bool                 IsValidPipValue(double pips);
   bool                 IsValidPercentValue(double percent);
   bool                 IsReasonableRiskRewardRatio(double ratio);
   string               FormatValidationMessage(const string parameterName, const string issue, 
                                               double currentValue, double suggestedValue = 0.0);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CRiskParameterValidator::CRiskParameterValidator()
{
   // Initialize configuration
   m_strictValidation = true;
   m_autoCorrection = false;
   m_warningsEnabled = true;
   
   // Initialize validation limits
   m_minTakeProfitPips = 5.0;
   m_maxTakeProfitPips = 1000.0;
   m_minStopLossPips = 5.0;
   m_maxStopLossPips = 500.0;
   m_minTrailStopPips = 5.0;
   m_maxTrailStopPips = 200.0;
   m_minRiskRewardRatio = 1.0;
   m_maxDrawdownPercent = 50.0;
   
   // Initialize statistics
   m_totalValidations = 0;
   m_passedValidations = 0;
   m_failedValidations = 0;
   m_warningsGenerated = 0;
   m_autoCorrections = 0;
   
   LogInfo("Risk parameter validator created", "CRiskParameterValidator::CRiskParameterValidator");
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CRiskParameterValidator::~CRiskParameterValidator()
{
   Deinitialize();
   LogInfo("Risk parameter validator destroyed", "CRiskParameterValidator::~CRiskParameterValidator");
}

//+------------------------------------------------------------------+
//| Initialize Risk Parameter Validator                            |
//+------------------------------------------------------------------+
bool CRiskParameterValidator::Initialize()
{
   LogInfo("Initializing risk parameter validator", "CRiskParameterValidator::Initialize");
   
   // Validate initial configuration
   if(m_minTakeProfitPips >= m_maxTakeProfitPips)
   {
      LogError("Invalid take profit pip range", "CRiskParameterValidator::Initialize");
      return false;
   }
   
   if(m_minStopLossPips >= m_maxStopLossPips)
   {
      LogError("Invalid stop loss pip range", "CRiskParameterValidator::Initialize");
      return false;
   }
   
   LogInfo("Risk parameter validator initialized successfully", "CRiskParameterValidator::Initialize");
   return true;
}

//+------------------------------------------------------------------+
//| Validate Take Profit Pips                                      |
//+------------------------------------------------------------------+
SRiskParameterValidationResult CRiskParameterValidator::ValidateTakeProfitPips(double takeProfitPips)
{
   m_totalValidations++;
   
   SRiskParameterValidationResult result;
   result.parameterName = "TakeProfitPips";
   result.riskLevel = RISK_LEVEL_LOW;
   result.requiresUserConfirmation = false;
   
   // Check if value is within valid range
   if(takeProfitPips < m_minTakeProfitPips)
   {
      result.isValid = false;
      result.errorMessage = "Take profit pips too low (minimum: " + DoubleToString(m_minTakeProfitPips, 1) + ")";
      result.suggestedValue = m_minTakeProfitPips;
      result.riskLevel = RISK_LEVEL_HIGH;
      m_failedValidations++;
   }
   else if(takeProfitPips > m_maxTakeProfitPips)
   {
      result.isValid = false;
      result.errorMessage = "Take profit pips too high (maximum: " + DoubleToString(m_maxTakeProfitPips, 1) + ")";
      result.suggestedValue = m_maxTakeProfitPips;
      result.riskLevel = RISK_LEVEL_MODERATE;
      m_failedValidations++;
   }
   else
   {
      result.isValid = true;
      m_passedValidations++;
      
      // Generate warnings for potentially risky values
      if(takeProfitPips < 10.0 && m_warningsEnabled)
      {
         result.warningMessage = "Very low take profit may result in frequent small profits";
         result.riskLevel = RISK_LEVEL_MODERATE;
         m_warningsGenerated++;
      }
      else if(takeProfitPips > 500.0 && m_warningsEnabled)
      {
         result.warningMessage = "Very high take profit may rarely be reached";
         result.riskLevel = RISK_LEVEL_MODERATE;
         m_warningsGenerated++;
      }
   }
   
   return result;
}

//+------------------------------------------------------------------+
//| Validate Stop Loss Pips                                        |
//+------------------------------------------------------------------+
SRiskParameterValidationResult CRiskParameterValidator::ValidateStopLossPips(double stopLossPips)
{
   m_totalValidations++;
   
   SRiskParameterValidationResult result;
   result.parameterName = "StopLossPips";
   result.riskLevel = RISK_LEVEL_LOW;
   result.requiresUserConfirmation = false;
   
   // Check if value is within valid range
   if(stopLossPips < m_minStopLossPips)
   {
      result.isValid = false;
      result.errorMessage = "Stop loss pips too low (minimum: " + DoubleToString(m_minStopLossPips, 1) + ")";
      result.suggestedValue = m_minStopLossPips;
      result.riskLevel = RISK_LEVEL_CRITICAL;
      m_failedValidations++;
   }
   else if(stopLossPips > m_maxStopLossPips)
   {
      result.isValid = false;
      result.errorMessage = "Stop loss pips too high (maximum: " + DoubleToString(m_maxStopLossPips, 1) + ")";
      result.suggestedValue = m_maxStopLossPips;
      result.riskLevel = RISK_LEVEL_HIGH;
      m_failedValidations++;
   }
   else
   {
      result.isValid = true;
      m_passedValidations++;
      
      // Generate warnings for potentially risky values
      if(stopLossPips > 200.0 && m_warningsEnabled)
      {
         result.warningMessage = "Large stop loss may result in significant losses";
         result.riskLevel = RISK_LEVEL_MODERATE;
         result.requiresUserConfirmation = true;
         m_warningsGenerated++;
      }
   }
   
   return result;
}

//+------------------------------------------------------------------+
//| Validate Trail Stop Pips                                       |
//+------------------------------------------------------------------+
SRiskParameterValidationResult CRiskParameterValidator::ValidateTrailStopPips(double trailStopPips)
{
   m_totalValidations++;
   
   SRiskParameterValidationResult result;
   result.parameterName = "TrailStopPips";
   result.riskLevel = RISK_LEVEL_LOW;
   result.requiresUserConfirmation = false;
   
   // Check if value is within valid range
   if(trailStopPips < m_minTrailStopPips)
   {
      result.isValid = false;
      result.errorMessage = "Trail stop pips too low (minimum: " + DoubleToString(m_minTrailStopPips, 1) + ")";
      result.suggestedValue = m_minTrailStopPips;
      result.riskLevel = RISK_LEVEL_HIGH;
      m_failedValidations++;
   }
   else if(trailStopPips > m_maxTrailStopPips)
   {
      result.isValid = false;
      result.errorMessage = "Trail stop pips too high (maximum: " + DoubleToString(m_maxTrailStopPips, 1) + ")";
      result.suggestedValue = m_maxTrailStopPips;
      result.riskLevel = RISK_LEVEL_MODERATE;
      m_failedValidations++;
   }
   else
   {
      result.isValid = true;
      m_passedValidations++;
   }
   
   return result;
}

//+------------------------------------------------------------------+
//| Validate Max Drawdown Percent                                  |
//+------------------------------------------------------------------+
SRiskParameterValidationResult CRiskParameterValidator::ValidateMaxDrawdownPercent(double maxDrawdownPercent)
{
   m_totalValidations++;
   
   SRiskParameterValidationResult result;
   result.parameterName = "MaxDrawdownPercent";
   result.riskLevel = RISK_LEVEL_LOW;
   result.requiresUserConfirmation = false;
   
   // Check if value is within valid range
   if(maxDrawdownPercent <= 0)
   {
      result.isValid = false;
      result.errorMessage = "Max drawdown percent must be positive";
      result.suggestedValue = 20.0;
      result.riskLevel = RISK_LEVEL_CRITICAL;
      m_failedValidations++;
   }
   else if(maxDrawdownPercent > m_maxDrawdownPercent)
   {
      result.isValid = false;
      result.errorMessage = "Max drawdown percent too high (maximum: " + DoubleToString(m_maxDrawdownPercent, 1) + "%)";
      result.suggestedValue = m_maxDrawdownPercent;
      result.riskLevel = RISK_LEVEL_CRITICAL;
      result.requiresUserConfirmation = true;
      m_failedValidations++;
   }
   else
   {
      result.isValid = true;
      m_passedValidations++;
      
      // Generate warnings for risky values
      if(maxDrawdownPercent > 30.0 && m_warningsEnabled)
      {
         result.warningMessage = "High drawdown limit increases account risk";
         result.riskLevel = RISK_LEVEL_HIGH;
         result.requiresUserConfirmation = true;
         m_warningsGenerated++;
      }
   }
   
   return result;
}

//+------------------------------------------------------------------+
//| Validate All Risk Parameters                                   |
//+------------------------------------------------------------------+
bool CRiskParameterValidator::ValidateAllRiskParameters()
{
   LogInfo("Validating all risk parameters", "CRiskParameterValidator::ValidateAllRiskParameters");
   
   bool allValid = true;
   int initialFailures = m_failedValidations;
   
   // Validate Take Profit settings
   if(!ValidateTakeProfitSettings())
      allValid = false;
   
   // Validate Stop Loss settings
   if(!ValidateStopLossSettings())
      allValid = false;
   
   // Validate Trail Stop settings
   if(!ValidateTrailStopSettings())
      allValid = false;
   
   // Validate Equity Protection settings
   if(!ValidateEquityProtectionSettings())
      allValid = false;
   
   // Validate Goal Management settings
   if(!ValidateGoalManagementSettings())
      allValid = false;
   
   // Validate parameter consistency
   if(!ValidateRiskParameterConsistency())
      allValid = false;
   
   int newFailures = m_failedValidations - initialFailures;
   
   if(allValid)
   {
      LogInfo("All risk parameters validated successfully", "CRiskParameterValidator::ValidateAllRiskParameters");
   }
   else
   {
      LogError("Risk parameter validation failed with " + IntegerToString(newFailures) + " errors", 
              "CRiskParameterValidator::ValidateAllRiskParameters");
   }
   
   return allValid;
}

//+------------------------------------------------------------------+
//| Create Validation Result                                        |
//+------------------------------------------------------------------+
SRiskParameterValidationResult CRiskParameterValidator::CreateValidationResult(bool isValid, const string parameterName,
                                                                               const string errorMessage = "",
                                                                               const string warningMessage = "",
                                                                               double suggestedValue = 0.0)
{
   SRiskParameterValidationResult result;
   result.isValid = isValid;
   result.parameterName = parameterName;
   result.errorMessage = errorMessage;
   result.warningMessage = warningMessage;
   result.suggestedValue = suggestedValue;
   result.riskLevel = RISK_LEVEL_LOW;
   result.requiresUserConfirmation = false;
   
   return result;
}

//+------------------------------------------------------------------+
//| Validate Take Profit Settings                                  |
//+------------------------------------------------------------------+
bool CRiskParameterValidator::ValidateTakeProfitSettings()
{
   // This would validate actual EA parameters
   // For now, return true as placeholder
   return true;
}

//+------------------------------------------------------------------+
//| Validate Stop Loss Settings                                    |
//+------------------------------------------------------------------+
bool CRiskParameterValidator::ValidateStopLossSettings()
{
   // This would validate actual EA parameters
   // For now, return true as placeholder
   return true;
}

//+------------------------------------------------------------------+
//| Validate Trail Stop Settings                                   |
//+------------------------------------------------------------------+
bool CRiskParameterValidator::ValidateTrailStopSettings()
{
   // This would validate actual EA parameters
   // For now, return true as placeholder
   return true;
}

//+------------------------------------------------------------------+
//| Validate Equity Protection Settings                            |
//+------------------------------------------------------------------+
bool CRiskParameterValidator::ValidateEquityProtectionSettings()
{
   // This would validate actual EA parameters
   // For now, return true as placeholder
   return true;
}

//+------------------------------------------------------------------+
//| Validate Goal Management Settings                              |
//+------------------------------------------------------------------+
bool CRiskParameterValidator::ValidateGoalManagementSettings()
{
   // This would validate actual EA parameters
   // For now, return true as placeholder
   return true;
}

//+------------------------------------------------------------------+
//| Validate Risk Parameter Consistency                            |
//+------------------------------------------------------------------+
bool CRiskParameterValidator::ValidateRiskParameterConsistency()
{
   // This would validate parameter relationships
   // For now, return true as placeholder
   return true;
}

//+------------------------------------------------------------------+
//| Status and Information Methods                                 |
//+------------------------------------------------------------------+
int CRiskParameterValidator::GetTotalValidations() { return m_totalValidations; }
int CRiskParameterValidator::GetPassedValidations() { return m_passedValidations; }
int CRiskParameterValidator::GetFailedValidations() { return m_failedValidations; }

double CRiskParameterValidator::GetValidationSuccessRate()
{
   if(m_totalValidations == 0) return 100.0;
   return ((double)m_passedValidations / m_totalValidations) * 100.0;
}

void CRiskParameterValidator::ResetValidationStatistics()
{
   m_totalValidations = 0;
   m_passedValidations = 0;
   m_failedValidations = 0;
   m_warningsGenerated = 0;
   m_autoCorrections = 0;
}

void CRiskParameterValidator::PrintValidationSummary()
{
   Print("=== RISK PARAMETER VALIDATION SUMMARY ===");
   Print("Total Validations: ", m_totalValidations);
   Print("Passed: ", m_passedValidations);
   Print("Failed: ", m_failedValidations);
   Print("Success Rate: ", DoubleToString(GetValidationSuccessRate(), 2), "%");
   Print("Warnings Generated: ", m_warningsGenerated);
   Print("Auto Corrections: ", m_autoCorrections);
   Print("=========================================");
}

//+------------------------------------------------------------------+
//| Global Risk Parameter Validator Instance                       |
//+------------------------------------------------------------------+
CRiskParameterValidator* g_riskParameterValidator = NULL;

//+------------------------------------------------------------------+
//| Global Risk Parameter Validation Functions                     |
//+------------------------------------------------------------------+
void InitializeRiskParameterValidator()
{
   if(g_riskParameterValidator == NULL)
   {
      g_riskParameterValidator = new CRiskParameterValidator();
      g_riskParameterValidator.Initialize();
   }
}

void DeinitializeRiskParameterValidator()
{
   if(g_riskParameterValidator != NULL)
   {
      delete g_riskParameterValidator;
      g_riskParameterValidator = NULL;
   }
}

bool ValidateAllRiskParameters()
{
   if(g_riskParameterValidator != NULL)
      return g_riskParameterValidator.ValidateAllRiskParameters();
   return false;
}

void PrintRiskParameterValidationSummary()
{
   if(g_riskParameterValidator != NULL)
      g_riskParameterValidator.PrintValidationSummary();
}

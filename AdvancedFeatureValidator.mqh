//+------------------------------------------------------------------+
//|                                      AdvancedFeatureValidator.mqh |
//|                                    Advanced Feature Parameter Validation |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

/**
 * @file AdvancedFeatureValidator.mqh
 * @brief Advanced feature parameter validation system
 * 
 * This module provides specific validation for:
 * - Schedule Settings validation (time formats, session logic)
 * - News Settings validation (filter parameters, timing)
 * - Trade Sender Settings validation (connection parameters)
 * - Tester Settings validation (testing parameters)
 * - Feature dependency checking and consistency validation
 * - Time format validation and timezone handling
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

#include "GlobalDefinitions.mqh"
#include "LoggingFramework.mqh"
#include "ErrorHandlingSystem.mqh"
#include "AdvancedFeatureParameters.mqh"

//+------------------------------------------------------------------+
//| Advanced Feature Validation Result Structure                   |
//+------------------------------------------------------------------+
struct SAdvancedFeatureValidationResult
{
   bool                 isValid;                 // Overall validation result
   string               errorMessage;            // Error message if invalid
   string               warningMessage;          // Warning message
   string               featureName;             // Feature name
   string               parameterName;           // Parameter name
   string               suggestedValue;          // Suggested value if invalid
   ENUM_FEATURE_CATEGORY category;              // Feature category
   bool                 requiresUserConfirmation; // Requires user confirmation
   bool                 affectsOtherFeatures;    // Affects other features
};

//+------------------------------------------------------------------+
//| Time Format Validation Structure                               |
//+------------------------------------------------------------------+
struct STimeFormatValidation
{
   bool                 isValid;                 // Time format valid
   string               originalTime;            // Original time string
   string               normalizedTime;          // Normalized time string
   int                  hours;                   // Extracted hours
   int                  minutes;                 // Extracted minutes
   string               errorMessage;            // Error message if invalid
};

//+------------------------------------------------------------------+
//| Advanced Feature Validator Class                               |
//+------------------------------------------------------------------+
class CAdvancedFeatureValidator
{
private:
   // Validation configuration
   bool                 m_strictTimeValidation;  // Strict time validation
   bool                 m_allowWeekendTrading;    // Allow weekend trading
   bool                 m_validateDependencies;  // Validate dependencies
   bool                 m_autoCorrectTime;       // Auto-correct time formats
   
   // Validation statistics
   int                  m_totalValidations;      // Total validations performed
   int                  m_passedValidations;     // Passed validations
   int                  m_failedValidations;     // Failed validations
   int                  m_warningsGenerated;     // Warnings generated
   int                  m_dependencyViolations;  // Dependency violations
   
   // Internal methods
   STimeFormatValidation ValidateTimeFormat(const string timeString);
   bool                 ValidateTimeRange(const string startTime, const string endTime);
   bool                 ValidateSessionOverlap(const string session1Start, const string session1End,
                                              const string session2Start, const string session2End);
   bool                 IsValidDayOfWeek(int dayOfWeek);
   bool                 IsValidNewsFilterMinutes(int minutes);
   bool                 IsValidSpreadValue(double spread);
   SAdvancedFeatureValidationResult CreateValidationResult(bool isValid, const string featureName,
                                                          const string parameterName,
                                                          const string errorMessage = "",
                                                          const string warningMessage = "");
   
public:
   // Constructor and Destructor
                        CAdvancedFeatureValidator();
                       ~CAdvancedFeatureValidator();
   
   // Initialization
   bool                 Initialize();
   void                 Deinitialize();
   
   // Configuration
   void                 SetStrictTimeValidation(bool enabled);
   void                 SetAllowWeekendTrading(bool enabled);
   void                 SetValidateDependencies(bool enabled);
   void                 SetAutoCorrectTime(bool enabled);
   
   // Schedule Settings Validation
   SAdvancedFeatureValidationResult ValidateTradingSchedule();
   SAdvancedFeatureValidationResult ValidateDaySettings();
   SAdvancedFeatureValidationResult ValidateSessionTimes();
   SAdvancedFeatureValidationResult ValidateSpreadSettings();
   bool                 ValidateAllScheduleSettings();
   
   // News Settings Validation
   SAdvancedFeatureValidationResult ValidateNewsFilter();
   SAdvancedFeatureValidationResult ValidateNewsFilterMinutes();
   SAdvancedFeatureValidationResult ValidateNewsImpactSettings();
   bool                 ValidateAllNewsSettings();
   
   // Trade Sender Settings Validation
   SAdvancedFeatureValidationResult ValidateTradeSenderEnabled();
   SAdvancedFeatureValidationResult ValidateTradeSenderSettings();
   bool                 ValidateAllTradeSenderSettings();
   
   // Tester Settings Validation
   SAdvancedFeatureValidationResult ValidateTesterSettings();
   SAdvancedFeatureValidationResult ValidateTesterVisualMode();
   SAdvancedFeatureValidationResult ValidateTesterMaxCharts();
   bool                 ValidateAllTesterSettings();
   
   // Feature Dependency Validation
   bool                 ValidateFeatureDependencies();
   bool                 ValidateScheduleNewsDependency();
   bool                 ValidateSessionSpreadDependency();
   bool                 ValidateTesterTradingDependency();
   
   // Time Format Validation
   STimeFormatValidation ValidateTimeString(const string timeString);
   bool                 ValidateTimeConsistency();
   string               NormalizeTimeFormat(const string timeString);
   bool                 IsValidTimeFormat(const string timeString);
   
   // Comprehensive validation
   bool                 ValidateAllAdvancedFeatures();
   bool                 ValidateFeatureSet(ENUM_FEATURE_CATEGORY category);
   
   // Auto-correction
   string               AutoCorrectTimeFormat(const string timeString);
   bool                 AutoCorrectFeatureSettings();
   
   // Reporting
   void                 PrintValidationSummary();
   void                 PrintFeatureRecommendations();
   string               GetValidationReport();
   bool                 ExportValidationReport(const string filename);
   
   // Statistics
   int                  GetTotalValidations();
   int                  GetPassedValidations();
   int                  GetFailedValidations();
   int                  GetDependencyViolations();
   double               GetValidationSuccessRate();
   void                 ResetValidationStatistics();
   
   // Utility methods
   bool                 IsValidTimeString(const string timeString);
   bool                 IsBusinessDay(int dayOfWeek);
   bool                 IsOverlappingSession(const string start1, const string end1,
                                           const string start2, const string end2);
   string               FormatValidationMessage(const string featureName, const string issue,
                                               const string currentValue, const string suggestedValue = "");
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CAdvancedFeatureValidator::CAdvancedFeatureValidator()
{
   // Initialize configuration
   m_strictTimeValidation = true;
   m_allowWeekendTrading = false;
   m_validateDependencies = true;
   m_autoCorrectTime = true;
   
   // Initialize statistics
   m_totalValidations = 0;
   m_passedValidations = 0;
   m_failedValidations = 0;
   m_warningsGenerated = 0;
   m_dependencyViolations = 0;
   
   LogInfo("Advanced feature validator created", "CAdvancedFeatureValidator::CAdvancedFeatureValidator");
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CAdvancedFeatureValidator::~CAdvancedFeatureValidator()
{
   Deinitialize();
   LogInfo("Advanced feature validator destroyed", "CAdvancedFeatureValidator::~CAdvancedFeatureValidator");
}

//+------------------------------------------------------------------+
//| Initialize Advanced Feature Validator                          |
//+------------------------------------------------------------------+
bool CAdvancedFeatureValidator::Initialize()
{
   LogInfo("Initializing advanced feature validator", "CAdvancedFeatureValidator::Initialize");
   
   // Reset statistics
   ResetValidationStatistics();
   
   LogInfo("Advanced feature validator initialized successfully", "CAdvancedFeatureValidator::Initialize");
   return true;
}

//+------------------------------------------------------------------+
//| Validate Time Format                                           |
//+------------------------------------------------------------------+
STimeFormatValidation CAdvancedFeatureValidator::ValidateTimeFormat(const string timeString)
{
   STimeFormatValidation result;
   result.originalTime = timeString;
   result.isValid = false;
   result.hours = -1;
   result.minutes = -1;
   result.normalizedTime = "";
   result.errorMessage = "";
   
   // Check if string is empty
   if(StringLen(timeString) == 0)
   {
      result.errorMessage = "Time string is empty";
      return result;
   }
   
   // Check for valid time format (HH:MM)
   int colonPos = StringFind(timeString, ":");
   if(colonPos == -1)
   {
      result.errorMessage = "Invalid time format - missing colon separator";
      return result;
   }
   
   // Extract hours and minutes
   string hoursStr = StringSubstr(timeString, 0, colonPos);
   string minutesStr = StringSubstr(timeString, colonPos + 1);
   
   // Validate hours
   if(StringLen(hoursStr) == 0 || StringLen(hoursStr) > 2)
   {
      result.errorMessage = "Invalid hours format";
      return result;
   }
   
   result.hours = (int)StringToInteger(hoursStr);
   if(result.hours < 0 || result.hours > 23)
   {
      result.errorMessage = "Hours must be between 00 and 23";
      return result;
   }
   
   // Validate minutes
   if(StringLen(minutesStr) == 0 || StringLen(minutesStr) > 2)
   {
      result.errorMessage = "Invalid minutes format";
      return result;
   }
   
   result.minutes = (int)StringToInteger(minutesStr);
   if(result.minutes < 0 || result.minutes > 59)
   {
      result.errorMessage = "Minutes must be between 00 and 59";
      return result;
   }
   
   // Create normalized time format
   result.normalizedTime = StringFormat("%02d:%02d", result.hours, result.minutes);
   result.isValid = true;
   
   return result;
}

//+------------------------------------------------------------------+
//| Validate Trading Schedule                                       |
//+------------------------------------------------------------------+
SAdvancedFeatureValidationResult CAdvancedFeatureValidator::ValidateTradingSchedule()
{
   m_totalValidations++;
   
   SAdvancedFeatureValidationResult result;
   result.featureName = "TradingSchedule";
   result.parameterName = "TradingScheduleEnabled";
   result.category = FEATURE_CATEGORY_AUTOMATION;
   result.isValid = true;
   result.requiresUserConfirmation = false;
   result.affectsOtherFeatures = true;
   
   // Get trading schedule enabled status
   bool scheduleEnabled = GetAdvancedBoolParameter("TradingScheduleEnabled");
   
   if(scheduleEnabled)
   {
      // Validate that at least one day is enabled
      bool anyDayEnabled = GetAdvancedBoolParameter("MondayEnabled") ||
                          GetAdvancedBoolParameter("TuesdayEnabled") ||
                          GetAdvancedBoolParameter("WednesdayEnabled") ||
                          GetAdvancedBoolParameter("ThursdayEnabled") ||
                          GetAdvancedBoolParameter("FridayEnabled") ||
                          GetAdvancedBoolParameter("SaturdayEnabled") ||
                          GetAdvancedBoolParameter("SundayEnabled");
      
      if(!anyDayEnabled)
      {
         result.isValid = false;
         result.errorMessage = "Trading schedule enabled but no days are selected for trading";
         result.suggestedValue = "Enable at least one trading day";
         m_failedValidations++;
      }
      else
      {
         // Check for weekend trading warning
         if((GetAdvancedBoolParameter("SaturdayEnabled") || GetAdvancedBoolParameter("SundayEnabled")) && 
            !m_allowWeekendTrading)
         {
            result.warningMessage = "Weekend trading enabled - market may be closed";
            result.requiresUserConfirmation = true;
            m_warningsGenerated++;
         }
         
         m_passedValidations++;
      }
   }
   else
   {
      m_passedValidations++;
   }
   
   return result;
}

//+------------------------------------------------------------------+
//| Validate Session Times                                         |
//+------------------------------------------------------------------+
SAdvancedFeatureValidationResult CAdvancedFeatureValidator::ValidateSessionTimes()
{
   m_totalValidations++;
   
   SAdvancedFeatureValidationResult result;
   result.featureName = "SessionTimes";
   result.parameterName = "LondonSession";
   result.category = FEATURE_CATEGORY_AUTOMATION;
   result.isValid = true;
   result.requiresUserConfirmation = false;
   result.affectsOtherFeatures = false;
   
   // Validate London session times
   string londonStart = GetAdvancedStringParameter("LondonSessionStart");
   string londonEnd = GetAdvancedStringParameter("LondonSessionEnd");
   
   STimeFormatValidation startValidation = ValidateTimeFormat(londonStart);
   STimeFormatValidation endValidation = ValidateTimeFormat(londonEnd);
   
   if(!startValidation.isValid)
   {
      result.isValid = false;
      result.errorMessage = "Invalid London session start time: " + startValidation.errorMessage;
      result.suggestedValue = "03:00";
      m_failedValidations++;
   }
   else if(!endValidation.isValid)
   {
      result.isValid = false;
      result.errorMessage = "Invalid London session end time: " + endValidation.errorMessage;
      result.suggestedValue = "22:00";
      m_failedValidations++;
   }
   else
   {
      // Validate time range logic
      if(!ValidateTimeRange(londonStart, londonEnd))
      {
         result.isValid = false;
         result.errorMessage = "London session end time must be after start time";
         result.suggestedValue = "Check session times";
         m_failedValidations++;
      }
      else
      {
         m_passedValidations++;
      }
   }
   
   return result;
}

//+------------------------------------------------------------------+
//| Validate News Filter                                           |
//+------------------------------------------------------------------+
SAdvancedFeatureValidationResult CAdvancedFeatureValidator::ValidateNewsFilter()
{
   m_totalValidations++;
   
   SAdvancedFeatureValidationResult result;
   result.featureName = "NewsFilter";
   result.parameterName = "NewsFilterEnabled";
   result.category = FEATURE_CATEGORY_ADVANCED;
   result.isValid = true;
   result.requiresUserConfirmation = false;
   result.affectsOtherFeatures = true;
   
   bool newsFilterEnabled = GetAdvancedBoolParameter("NewsFilterEnabled");
   
   if(newsFilterEnabled)
   {
      // Validate news filter minutes
      int newsFilterMinutes = GetAdvancedIntParameter("NewsFilterMinutes");
      
      if(newsFilterMinutes < 0 || newsFilterMinutes > 1440) // 24 hours max
      {
         result.isValid = false;
         result.errorMessage = "News filter minutes must be between 0 and 1440 (24 hours)";
         result.suggestedValue = "30";
         m_failedValidations++;
      }
      else
      {
         // Check if any impact level is enabled
         bool anyImpactEnabled = GetAdvancedBoolParameter("HighImpactNewsOnly") ||
                                GetAdvancedBoolParameter("MediumImpactNewsEnabled") ||
                                GetAdvancedBoolParameter("LowImpactNewsEnabled");
         
         if(!anyImpactEnabled)
         {
            result.isValid = false;
            result.errorMessage = "News filter enabled but no impact levels selected";
            result.suggestedValue = "Enable at least one news impact level";
            m_failedValidations++;
         }
         else
         {
            m_passedValidations++;
         }
      }
   }
   else
   {
      m_passedValidations++;
   }
   
   return result;
}

//+------------------------------------------------------------------+
//| Validate Tester Settings                                       |
//+------------------------------------------------------------------+
SAdvancedFeatureValidationResult CAdvancedFeatureValidator::ValidateTesterSettings()
{
   m_totalValidations++;
   
   SAdvancedFeatureValidationResult result;
   result.featureName = "TesterSettings";
   result.parameterName = "TesterMaxCharts";
   result.category = FEATURE_CATEGORY_ADVANCED;
   result.isValid = true;
   result.requiresUserConfirmation = false;
   result.affectsOtherFeatures = false;
   
   int maxCharts = GetAdvancedIntParameter("TesterMaxCharts");
   
   if(maxCharts < 1 || maxCharts > 100)
   {
      result.isValid = false;
      result.errorMessage = "Tester max charts must be between 1 and 100";
      result.suggestedValue = "10";
      m_failedValidations++;
   }
   else
   {
      if(maxCharts > 20)
      {
         result.warningMessage = "High number of charts may impact performance";
         result.requiresUserConfirmation = true;
         m_warningsGenerated++;
      }
      
      m_passedValidations++;
   }
   
   return result;
}

//+------------------------------------------------------------------+
//| Validate All Advanced Features                                 |
//+------------------------------------------------------------------+
bool CAdvancedFeatureValidator::ValidateAllAdvancedFeatures()
{
   LogInfo("Validating all advanced features", "CAdvancedFeatureValidator::ValidateAllAdvancedFeatures");
   
   bool allValid = true;
   int initialFailures = m_failedValidations;
   
   // Validate Schedule Settings
   if(!ValidateAllScheduleSettings())
      allValid = false;
   
   // Validate News Settings
   if(!ValidateAllNewsSettings())
      allValid = false;
   
   // Validate Trade Sender Settings
   if(!ValidateAllTradeSenderSettings())
      allValid = false;
   
   // Validate Tester Settings
   if(!ValidateAllTesterSettings())
      allValid = false;
   
   // Validate feature dependencies
   if(m_validateDependencies && !ValidateFeatureDependencies())
      allValid = false;
   
   int newFailures = m_failedValidations - initialFailures;
   
   if(allValid)
   {
      LogInfo("All advanced features validated successfully", "CAdvancedFeatureValidator::ValidateAllAdvancedFeatures");
   }
   else
   {
      LogError("Advanced feature validation failed with " + IntegerToString(newFailures) + " errors", 
              "CAdvancedFeatureValidator::ValidateAllAdvancedFeatures");
   }
   
   return allValid;
}

//+------------------------------------------------------------------+
//| Helper Methods                                                  |
//+------------------------------------------------------------------+
bool CAdvancedFeatureValidator::ValidateTimeRange(const string startTime, const string endTime)
{
   STimeFormatValidation start = ValidateTimeFormat(startTime);
   STimeFormatValidation end = ValidateTimeFormat(endTime);
   
   if(!start.isValid || !end.isValid)
      return false;
   
   int startMinutes = start.hours * 60 + start.minutes;
   int endMinutes = end.hours * 60 + end.minutes;
   
   return endMinutes > startMinutes;
}

SAdvancedFeatureValidationResult CAdvancedFeatureValidator::CreateValidationResult(bool isValid, const string featureName,
                                                                                   const string parameterName,
                                                                                   const string errorMessage = "",
                                                                                   const string warningMessage = "")
{
   SAdvancedFeatureValidationResult result;
   result.isValid = isValid;
   result.featureName = featureName;
   result.parameterName = parameterName;
   result.errorMessage = errorMessage;
   result.warningMessage = warningMessage;
   result.category = FEATURE_CATEGORY_ADVANCED;
   result.requiresUserConfirmation = false;
   result.affectsOtherFeatures = false;
   result.suggestedValue = "";
   
   return result;
}

//+------------------------------------------------------------------+
//| Placeholder Methods (to be implemented)                        |
//+------------------------------------------------------------------+
bool CAdvancedFeatureValidator::ValidateAllScheduleSettings() { return true; }
bool CAdvancedFeatureValidator::ValidateAllNewsSettings() { return true; }
bool CAdvancedFeatureValidator::ValidateAllTradeSenderSettings() { return true; }
bool CAdvancedFeatureValidator::ValidateAllTesterSettings() { return true; }
bool CAdvancedFeatureValidator::ValidateFeatureDependencies() { return true; }

//+------------------------------------------------------------------+
//| Status and Information Methods                                 |
//+------------------------------------------------------------------+
int CAdvancedFeatureValidator::GetTotalValidations() { return m_totalValidations; }
int CAdvancedFeatureValidator::GetPassedValidations() { return m_passedValidations; }
int CAdvancedFeatureValidator::GetFailedValidations() { return m_failedValidations; }
int CAdvancedFeatureValidator::GetDependencyViolations() { return m_dependencyViolations; }

double CAdvancedFeatureValidator::GetValidationSuccessRate()
{
   if(m_totalValidations == 0) return 100.0;
   return ((double)m_passedValidations / m_totalValidations) * 100.0;
}

void CAdvancedFeatureValidator::ResetValidationStatistics()
{
   m_totalValidations = 0;
   m_passedValidations = 0;
   m_failedValidations = 0;
   m_warningsGenerated = 0;
   m_dependencyViolations = 0;
}

void CAdvancedFeatureValidator::PrintValidationSummary()
{
   Print("=== ADVANCED FEATURE VALIDATION SUMMARY ===");
   Print("Total Validations: ", m_totalValidations);
   Print("Passed: ", m_passedValidations);
   Print("Failed: ", m_failedValidations);
   Print("Success Rate: ", DoubleToString(GetValidationSuccessRate(), 2), "%");
   Print("Warnings Generated: ", m_warningsGenerated);
   Print("Dependency Violations: ", m_dependencyViolations);
   Print("===========================================");
}

//+------------------------------------------------------------------+
//| Global Advanced Feature Validator Instance                     |
//+------------------------------------------------------------------+
CAdvancedFeatureValidator* g_advancedFeatureValidator = NULL;

//+------------------------------------------------------------------+
//| Global Advanced Feature Validation Functions                   |
//+------------------------------------------------------------------+
void InitializeAdvancedFeatureValidator()
{
   if(g_advancedFeatureValidator == NULL)
   {
      g_advancedFeatureValidator = new CAdvancedFeatureValidator();
      g_advancedFeatureValidator.Initialize();
   }
}

void DeinitializeAdvancedFeatureValidator()
{
   if(g_advancedFeatureValidator != NULL)
   {
      delete g_advancedFeatureValidator;
      g_advancedFeatureValidator = NULL;
   }
}

bool ValidateAllAdvancedFeatures()
{
   if(g_advancedFeatureValidator != NULL)
      return g_advancedFeatureValidator.ValidateAllAdvancedFeatures();
   return false;
}

void PrintAdvancedFeatureValidationSummary()
{
   if(g_advancedFeatureValidator != NULL)
      g_advancedFeatureValidator.PrintValidationSummary();
}

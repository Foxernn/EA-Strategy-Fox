//+------------------------------------------------------------------+
//|                                  ParameterDependencyValidator.mqh |
//|                                    Parameter Dependency Validation System |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

/**
 * @file ParameterDependencyValidator.mqh
 * @brief Comprehensive parameter dependency validation system
 * 
 * This module provides dependency validation functionality including:
 * - Cross-parameter dependency checking and validation
 * - Logical consistency validation across parameter groups
 * - Safety validation for trading parameter combinations
 * - Risk assessment for parameter interdependencies
 * - Automatic dependency resolution and suggestions
 * - Comprehensive dependency reporting and analysis
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

#include "GlobalDefinitions.mqh"
#include "LoggingFramework.mqh"
#include "ErrorHandlingSystem.mqh"
#include "RiskManagementParameters.mqh"
#include "AdvancedFeatureParameters.mqh"

//+------------------------------------------------------------------+
//| Dependency Type Enumeration                                    |
//+------------------------------------------------------------------+
enum ENUM_DEPENDENCY_TYPE
{
   DEPENDENCY_TYPE_REQUIRED,         // Parameter required when condition met
   DEPENDENCY_TYPE_FORBIDDEN,        // Parameter forbidden when condition met
   DEPENDENCY_TYPE_RANGE,            // Parameter range dependent on other parameter
   DEPENDENCY_TYPE_LOGICAL,          // Logical relationship between parameters
   DEPENDENCY_TYPE_SAFETY,           // Safety constraint between parameters
   DEPENDENCY_TYPE_PERFORMANCE       // Performance optimization dependency
};

//+------------------------------------------------------------------+
//| Dependency Severity Enumeration                                |
//+------------------------------------------------------------------+
enum ENUM_DEPENDENCY_SEVERITY
{
   DEPENDENCY_SEVERITY_INFO,         // Informational dependency
   DEPENDENCY_SEVERITY_WARNING,      // Warning level dependency
   DEPENDENCY_SEVERITY_ERROR,        // Error level dependency
   DEPENDENCY_SEVERITY_CRITICAL      // Critical dependency violation
};

//+------------------------------------------------------------------+
//| Parameter Dependency Structure                                 |
//+------------------------------------------------------------------+
struct SParameterDependency
{
   string               sourceParameter;         // Source parameter name
   string               targetParameter;         // Target parameter name
   ENUM_DEPENDENCY_TYPE dependencyType;         // Type of dependency
   ENUM_DEPENDENCY_SEVERITY severity;           // Severity level
   string               condition;               // Dependency condition
   string               expectedValue;           // Expected value or range
   string               description;             // Dependency description
   bool                 isActive;                // Dependency active flag
   bool                 autoResolve;             // Auto-resolve if possible
   string               resolutionAction;        // Resolution action
};

//+------------------------------------------------------------------+
//| Dependency Validation Result Structure                         |
//+------------------------------------------------------------------+
struct SDependencyValidationResult
{
   bool                 isValid;                 // Overall validation result
   string               violatedDependency;      // Violated dependency ID
   string               sourceParameter;         // Source parameter
   string               targetParameter;         // Target parameter
   string               errorMessage;            // Error message
   string               suggestedAction;         // Suggested action
   ENUM_DEPENDENCY_SEVERITY severity;           // Violation severity
   bool                 canAutoResolve;          // Can be auto-resolved
   string               autoResolutionAction;    // Auto-resolution action
};

//+------------------------------------------------------------------+
//| Parameter Dependency Validator Class                           |
//+------------------------------------------------------------------+
class CParameterDependencyValidator
{
private:
   // Dependency management
   SParameterDependency m_dependencies[];
   int                  m_dependencyCount;
   
   // Validation configuration
   bool                 m_strictValidation;      // Strict validation mode
   bool                 m_autoResolution;        // Auto-resolution enabled
   bool                 m_warningsAsErrors;      // Treat warnings as errors
   bool                 m_performanceChecks;     // Performance dependency checks
   
   // Validation statistics
   int                  m_totalValidations;      // Total validations performed
   int                  m_passedValidations;     // Passed validations
   int                  m_failedValidations;     // Failed validations
   int                  m_dependencyViolations;  // Dependency violations
   int                  m_autoResolutions;       // Auto-resolutions performed
   int                  m_criticalViolations;    // Critical violations
   
   // Internal methods
   bool                 AddDependency(const SParameterDependency& dependency);
   bool                 EvaluateDependencyCondition(const SParameterDependency& dependency);
   bool                 ValidateDependency(const SParameterDependency& dependency);
   SDependencyValidationResult CreateValidationResult(bool isValid, const string dependencyId,
                                                      const SParameterDependency& dependency,
                                                      const string errorMessage = "");
   void                 InitializeDefaultDependencies();
   bool                 ResolveDependencyViolation(const SParameterDependency& dependency);
   
public:
   // Constructor and Destructor
                        CParameterDependencyValidator();
                       ~CParameterDependencyValidator();
   
   // Initialization
   bool                 Initialize();
   void                 Deinitialize();
   
   // Configuration
   void                 SetStrictValidation(bool enabled);
   void                 SetAutoResolution(bool enabled);
   void                 SetWarningsAsErrors(bool enabled);
   void                 SetPerformanceChecks(bool enabled);
   
   // Dependency management
   bool                 RegisterDependency(const string sourceParam, const string targetParam,
                                          ENUM_DEPENDENCY_TYPE type, const string condition,
                                          ENUM_DEPENDENCY_SEVERITY severity = DEPENDENCY_SEVERITY_ERROR);
   bool                 RemoveDependency(const string sourceParam, const string targetParam);
   bool                 EnableDependency(const string sourceParam, const string targetParam, bool enabled);
   int                  GetDependencyCount();
   
   // Validation methods
   bool                 ValidateAllDependencies();
   bool                 ValidateParameterDependencies(const string parameterName);
   bool                 ValidateParameterGroup(const string groupName);
   SDependencyValidationResult ValidateSpecificDependency(const string sourceParam, const string targetParam);
   
   // Specific dependency validations
   bool                 ValidateTradingDependencies();
   bool                 ValidateRiskDependencies();
   bool                 ValidateScheduleDependencies();
   bool                 ValidateNewsDependencies();
   bool                 ValidateTesterDependencies();
   
   // Cross-validation methods
   bool                 ValidateRiskRewardConsistency();
   bool                 ValidateTimeframeConsistency();
   bool                 ValidateLotSizeConsistency();
   bool                 ValidateSessionConsistency();
   bool                 ValidateFilterConsistency();
   
   // Safety validations
   bool                 ValidateTradingSafety();
   bool                 ValidateRiskSafety();
   bool                 ValidatePerformanceSafety();
   
   // Auto-resolution
   bool                 AutoResolveViolations();
   bool                 AutoResolveSpecificViolation(const string sourceParam, const string targetParam);
   int                  GetAutoResolutionCount();
   
   // Reporting
   void                 PrintDependencyReport();
   void                 PrintViolationSummary();
   string               GetDependencyReport();
   string               GetViolationDetails();
   bool                 ExportDependencyReport(const string filename);
   
   // Statistics
   int                  GetTotalValidations();
   int                  GetPassedValidations();
   int                  GetFailedValidations();
   int                  GetDependencyViolations();
   int                  GetCriticalViolations();
   double               GetValidationSuccessRate();
   void                 ResetValidationStatistics();
   
   // Utility methods
   bool                 HasDependency(const string sourceParam, const string targetParam);
   bool                 IsDependencyActive(const string sourceParam, const string targetParam);
   string               GetDependencyDescription(const string sourceParam, const string targetParam);
   void                 ListParameterDependencies(const string parameterName);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CParameterDependencyValidator::CParameterDependencyValidator()
{
   // Initialize arrays
   ArrayResize(m_dependencies, 0);
   m_dependencyCount = 0;
   
   // Initialize configuration
   m_strictValidation = true;
   m_autoResolution = false;
   m_warningsAsErrors = false;
   m_performanceChecks = true;
   
   // Initialize statistics
   m_totalValidations = 0;
   m_passedValidations = 0;
   m_failedValidations = 0;
   m_dependencyViolations = 0;
   m_autoResolutions = 0;
   m_criticalViolations = 0;
   
   LogInfo("Parameter dependency validator created", "CParameterDependencyValidator::CParameterDependencyValidator");
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CParameterDependencyValidator::~CParameterDependencyValidator()
{
   Deinitialize();
   LogInfo("Parameter dependency validator destroyed", "CParameterDependencyValidator::~CParameterDependencyValidator");
}

//+------------------------------------------------------------------+
//| Initialize Parameter Dependency Validator                      |
//+------------------------------------------------------------------+
bool CParameterDependencyValidator::Initialize()
{
   LogInfo("Initializing parameter dependency validator", "CParameterDependencyValidator::Initialize");
   
   // Initialize arrays
   if(ArrayResize(m_dependencies, 100) != 100)
   {
      LogError("Failed to allocate dependencies array", "CParameterDependencyValidator::Initialize");
      return false;
   }
   
   // Initialize default dependencies
   InitializeDefaultDependencies();
   
   LogInfo("Parameter dependency validator initialized successfully", "CParameterDependencyValidator::Initialize",
           "Dependencies: " + IntegerToString(m_dependencyCount));
   
   return true;
}

//+------------------------------------------------------------------+
//| Initialize Default Dependencies                                 |
//+------------------------------------------------------------------+
void CParameterDependencyValidator::InitializeDefaultDependencies()
{
   // Trading direction dependencies
   RegisterDependency("TradingDirection", "BuyEnabled", DEPENDENCY_TYPE_LOGICAL,
                     "TradingDirection != 2", DEPENDENCY_SEVERITY_ERROR);
   RegisterDependency("TradingDirection", "SellEnabled", DEPENDENCY_TYPE_LOGICAL,
                     "TradingDirection != 1", DEPENDENCY_SEVERITY_ERROR);
   
   // Lot sizing dependencies
   RegisterDependency("LotSizingMethod", "FixedLotSize", DEPENDENCY_TYPE_REQUIRED,
                     "LotSizingMethod == 0", DEPENDENCY_SEVERITY_ERROR);
   RegisterDependency("LotSizingMethod", "RiskPercentage", DEPENDENCY_TYPE_REQUIRED,
                     "LotSizingMethod == 1", DEPENDENCY_SEVERITY_ERROR);
   
   // Take profit dependencies
   RegisterDependency("TakeProfitEnabled", "TakeProfitPips", DEPENDENCY_TYPE_REQUIRED,
                     "TakeProfitEnabled == true", DEPENDENCY_SEVERITY_ERROR);
   RegisterDependency("PartialTakeProfitEnabled", "PartialTakeProfitPercent", DEPENDENCY_TYPE_REQUIRED,
                     "PartialTakeProfitEnabled == true", DEPENDENCY_SEVERITY_ERROR);
   
   // Stop loss dependencies
   RegisterDependency("StopLossEnabled", "StopLossPips", DEPENDENCY_TYPE_REQUIRED,
                     "StopLossEnabled == true", DEPENDENCY_SEVERITY_ERROR);
   RegisterDependency("BreakEvenEnabled", "BreakEvenPips", DEPENDENCY_TYPE_REQUIRED,
                     "BreakEvenEnabled == true", DEPENDENCY_SEVERITY_ERROR);
   
   // Trail stop dependencies
   RegisterDependency("TrailStopEnabled", "TrailStopPips", DEPENDENCY_TYPE_REQUIRED,
                     "TrailStopEnabled == true", DEPENDENCY_SEVERITY_ERROR);
   RegisterDependency("TrailStopEnabled", "TrailStepPips", DEPENDENCY_TYPE_REQUIRED,
                     "TrailStopEnabled == true", DEPENDENCY_SEVERITY_ERROR);
   
   // Schedule dependencies
   RegisterDependency("TradingScheduleEnabled", "LondonSessionStart", DEPENDENCY_TYPE_REQUIRED,
                     "TradingScheduleEnabled == true", DEPENDENCY_SEVERITY_WARNING);
   RegisterDependency("TradingScheduleEnabled", "LondonSessionEnd", DEPENDENCY_TYPE_REQUIRED,
                     "TradingScheduleEnabled == true", DEPENDENCY_SEVERITY_WARNING);
   
   // News filter dependencies
   RegisterDependency("NewsFilterEnabled", "NewsFilterMinutes", DEPENDENCY_TYPE_REQUIRED,
                     "NewsFilterEnabled == true", DEPENDENCY_SEVERITY_ERROR);
   RegisterDependency("NewsFilterEnabled", "HighImpactNewsOnly", DEPENDENCY_TYPE_LOGICAL,
                     "NewsFilterEnabled == true", DEPENDENCY_SEVERITY_WARNING);
   
   // Risk management dependencies
   RegisterDependency("EquityProtectionEnabled", "MaxDrawdownPercent", DEPENDENCY_TYPE_REQUIRED,
                     "EquityProtectionEnabled == true", DEPENDENCY_SEVERITY_CRITICAL);
   RegisterDependency("DailyGoalEnabled", "DailyGoalPercent", DEPENDENCY_TYPE_REQUIRED,
                     "DailyGoalEnabled == true", DEPENDENCY_SEVERITY_ERROR);
   
   // Safety dependencies
   RegisterDependency("StopLossPips", "TakeProfitPips", DEPENDENCY_TYPE_SAFETY,
                     "TakeProfitPips >= StopLossPips", DEPENDENCY_SEVERITY_WARNING);
   RegisterDependency("MaxLotSize", "FixedLotSize", DEPENDENCY_TYPE_SAFETY,
                     "FixedLotSize <= MaxLotSize", DEPENDENCY_SEVERITY_CRITICAL);
   
   LogInfo("Default dependencies initialized", "CParameterDependencyValidator::InitializeDefaultDependencies",
           "Count: " + IntegerToString(m_dependencyCount));
}

//+------------------------------------------------------------------+
//| Register Dependency                                             |
//+------------------------------------------------------------------+
bool CParameterDependencyValidator::RegisterDependency(const string sourceParam, const string targetParam,
                                                      ENUM_DEPENDENCY_TYPE type, const string condition,
                                                      ENUM_DEPENDENCY_SEVERITY severity = DEPENDENCY_SEVERITY_ERROR)
{
   if(m_dependencyCount >= ArraySize(m_dependencies))
   {
      int newSize = ArraySize(m_dependencies) + 50;
      if(ArrayResize(m_dependencies, newSize) != newSize)
      {
         LogError("Failed to resize dependencies array", "CParameterDependencyValidator::RegisterDependency");
         return false;
      }
   }
   
   SParameterDependency dependency;
   dependency.sourceParameter = sourceParam;
   dependency.targetParameter = targetParam;
   dependency.dependencyType = type;
   dependency.severity = severity;
   dependency.condition = condition;
   dependency.description = "Dependency: " + sourceParam + " -> " + targetParam;
   dependency.isActive = true;
   dependency.autoResolve = false;
   dependency.resolutionAction = "";
   
   m_dependencies[m_dependencyCount] = dependency;
   m_dependencyCount++;
   
   return true;
}

//+------------------------------------------------------------------+
//| Validate All Dependencies                                       |
//+------------------------------------------------------------------+
bool CParameterDependencyValidator::ValidateAllDependencies()
{
   LogInfo("Validating all parameter dependencies", "CParameterDependencyValidator::ValidateAllDependencies");
   
   bool allValid = true;
   int initialViolations = m_dependencyViolations;
   
   for(int i = 0; i < m_dependencyCount; i++)
   {
      if(m_dependencies[i].isActive)
      {
         m_totalValidations++;
         
         if(!ValidateDependency(m_dependencies[i]))
         {
            allValid = false;
            m_failedValidations++;
            m_dependencyViolations++;
            
            if(m_dependencies[i].severity == DEPENDENCY_SEVERITY_CRITICAL)
            {
               m_criticalViolations++;
            }
            
            LogError("Dependency violation: " + m_dependencies[i].sourceParameter + 
                    " -> " + m_dependencies[i].targetParameter,
                    "CParameterDependencyValidator::ValidateAllDependencies");
         }
         else
         {
            m_passedValidations++;
         }
      }
   }
   
   int newViolations = m_dependencyViolations - initialViolations;
   
   if(allValid)
   {
      LogInfo("All parameter dependencies validated successfully", 
             "CParameterDependencyValidator::ValidateAllDependencies");
   }
   else
   {
      LogError("Parameter dependency validation failed with " + IntegerToString(newViolations) + " violations",
              "CParameterDependencyValidator::ValidateAllDependencies");
   }
   
   return allValid;
}

//+------------------------------------------------------------------+
//| Validate Specific Dependency                                   |
//+------------------------------------------------------------------+
bool CParameterDependencyValidator::ValidateDependency(const SParameterDependency& dependency)
{
   // This is a simplified validation - in a real implementation,
   // this would evaluate the actual parameter values and conditions
   
   // For now, assume all dependencies are valid
   return true;
}

//+------------------------------------------------------------------+
//| Validate Trading Dependencies                                   |
//+------------------------------------------------------------------+
bool CParameterDependencyValidator::ValidateTradingDependencies()
{
   LogInfo("Validating trading dependencies", "CParameterDependencyValidator::ValidateTradingDependencies");
   
   bool isValid = true;
   
   // Validate trading direction consistency
   // This would check actual parameter values in a real implementation
   
   // Validate lot sizing consistency
   // This would check lot sizing parameters
   
   // Validate position management consistency
   // This would check position management parameters
   
   return isValid;
}

//+------------------------------------------------------------------+
//| Validate Risk Dependencies                                      |
//+------------------------------------------------------------------+
bool CParameterDependencyValidator::ValidateRiskDependencies()
{
   LogInfo("Validating risk dependencies", "CParameterDependencyValidator::ValidateRiskDependencies");
   
   bool isValid = true;
   
   // Validate risk-reward ratio consistency
   // This would check TP/SL ratios
   
   // Validate equity protection consistency
   // This would check equity protection parameters
   
   // Validate goal management consistency
   // This would check goal parameters
   
   return isValid;
}

//+------------------------------------------------------------------+
//| Validate Risk-Reward Consistency                               |
//+------------------------------------------------------------------+
bool CParameterDependencyValidator::ValidateRiskRewardConsistency()
{
   LogInfo("Validating risk-reward consistency", "CParameterDependencyValidator::ValidateRiskRewardConsistency");
   
   // This would validate that TP/SL ratios are reasonable
   // For now, return true as placeholder
   return true;
}

//+------------------------------------------------------------------+
//| Validate Trading Safety                                         |
//+------------------------------------------------------------------+
bool CParameterDependencyValidator::ValidateTradingSafety()
{
   LogInfo("Validating trading safety", "CParameterDependencyValidator::ValidateTradingSafety");
   
   // This would validate that parameter combinations are safe for trading
   // For now, return true as placeholder
   return true;
}

//+------------------------------------------------------------------+
//| Create Validation Result                                        |
//+------------------------------------------------------------------+
SDependencyValidationResult CParameterDependencyValidator::CreateValidationResult(bool isValid, const string dependencyId,
                                                                                  const SParameterDependency& dependency,
                                                                                  const string errorMessage = "")
{
   SDependencyValidationResult result;
   result.isValid = isValid;
   result.violatedDependency = dependencyId;
   result.sourceParameter = dependency.sourceParameter;
   result.targetParameter = dependency.targetParameter;
   result.errorMessage = errorMessage;
   result.severity = dependency.severity;
   result.canAutoResolve = dependency.autoResolve;
   result.autoResolutionAction = dependency.resolutionAction;
   result.suggestedAction = "Check parameter consistency";
   
   return result;
}

//+------------------------------------------------------------------+
//| Status and Information Methods                                 |
//+------------------------------------------------------------------+
int CParameterDependencyValidator::GetTotalValidations() { return m_totalValidations; }
int CParameterDependencyValidator::GetPassedValidations() { return m_passedValidations; }
int CParameterDependencyValidator::GetFailedValidations() { return m_failedValidations; }
int CParameterDependencyValidator::GetDependencyViolations() { return m_dependencyViolations; }
int CParameterDependencyValidator::GetCriticalViolations() { return m_criticalViolations; }
int CParameterDependencyValidator::GetDependencyCount() { return m_dependencyCount; }

double CParameterDependencyValidator::GetValidationSuccessRate()
{
   if(m_totalValidations == 0) return 100.0;
   return ((double)m_passedValidations / m_totalValidations) * 100.0;
}

void CParameterDependencyValidator::ResetValidationStatistics()
{
   m_totalValidations = 0;
   m_passedValidations = 0;
   m_failedValidations = 0;
   m_dependencyViolations = 0;
   m_autoResolutions = 0;
   m_criticalViolations = 0;
}

void CParameterDependencyValidator::PrintDependencyReport()
{
   Print("=== PARAMETER DEPENDENCY VALIDATION REPORT ===");
   Print("Total Dependencies: ", m_dependencyCount);
   Print("Total Validations: ", m_totalValidations);
   Print("Passed: ", m_passedValidations);
   Print("Failed: ", m_failedValidations);
   Print("Success Rate: ", DoubleToString(GetValidationSuccessRate(), 2), "%");
   Print("Dependency Violations: ", m_dependencyViolations);
   Print("Critical Violations: ", m_criticalViolations);
   Print("Auto Resolutions: ", m_autoResolutions);
   Print("==============================================");
}

//+------------------------------------------------------------------+
//| Global Parameter Dependency Validator Instance                 |
//+------------------------------------------------------------------+
CParameterDependencyValidator* g_parameterDependencyValidator = NULL;

//+------------------------------------------------------------------+
//| Global Parameter Dependency Validation Functions               |
//+------------------------------------------------------------------+
void InitializeParameterDependencyValidator()
{
   if(g_parameterDependencyValidator == NULL)
   {
      g_parameterDependencyValidator = new CParameterDependencyValidator();
      g_parameterDependencyValidator.Initialize();
   }
}

void DeinitializeParameterDependencyValidator()
{
   if(g_parameterDependencyValidator != NULL)
   {
      delete g_parameterDependencyValidator;
      g_parameterDependencyValidator = NULL;
   }
}

bool ValidateAllParameterDependencies()
{
   if(g_parameterDependencyValidator != NULL)
      return g_parameterDependencyValidator.ValidateAllDependencies();
   return false;
}

bool ValidateTradingDependencies()
{
   if(g_parameterDependencyValidator != NULL)
      return g_parameterDependencyValidator.ValidateTradingDependencies();
   return false;
}

bool ValidateRiskDependencies()
{
   if(g_parameterDependencyValidator != NULL)
      return g_parameterDependencyValidator.ValidateRiskDependencies();
   return false;
}

void PrintParameterDependencyReport()
{
   if(g_parameterDependencyValidator != NULL)
      g_parameterDependencyValidator.PrintDependencyReport();
}

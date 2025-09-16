//+------------------------------------------------------------------+
//|                                    AdvancedFeatureParameters.mqh |
//|                                    Advanced Feature Parameter System |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

#ifndef ADVANCED_FEATURE_PARAMETERS_MQH
#define ADVANCED_FEATURE_PARAMETERS_MQH

/**
 * @file AdvancedFeatureParameters.mqh
 * @brief Advanced feature parameter system for EA Strategy Fox
 * 
 * This module provides advanced feature parameter functionality including:
 * - Dynamic feature parameter configuration and management
 * - Feature-specific parameter validation and optimization
 * - Real-time parameter adjustment and monitoring
 * - Feature parameter dependency management
 * - Advanced parameter templates and presets
 * - Parameter performance tracking and analysis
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
//| Feature Category Enumeration                                   |
//+------------------------------------------------------------------+
enum ENUM_FEATURE_CATEGORY
{
   FEATURE_CATEGORY_TRADING,         // Trading features
   FEATURE_CATEGORY_TECHNICAL,       // Technical analysis features
   FEATURE_CATEGORY_RISK,            // Risk management features
   FEATURE_CATEGORY_PERFORMANCE,     // Performance optimization features
   FEATURE_CATEGORY_AUTOMATION,      // Automation features
   FEATURE_CATEGORY_NOTIFICATION,    // Notification features
   FEATURE_CATEGORY_ADVANCED,        // Advanced features
   FEATURE_CATEGORY_EXPERIMENTAL     // Experimental features
};

//+------------------------------------------------------------------+
//| Parameter Data Type Enumeration                                |
//+------------------------------------------------------------------+
enum ENUM_PARAMETER_DATA_TYPE
{
   PARAM_TYPE_BOOL,                  // Boolean parameter
   PARAM_TYPE_INT,                   // Integer parameter
   PARAM_TYPE_DOUBLE,                // Double parameter
   PARAM_TYPE_STRING,                // String parameter
   PARAM_TYPE_ENUM,                  // Enumeration parameter
   PARAM_TYPE_DATETIME,              // DateTime parameter
   PARAM_TYPE_COLOR,                 // Color parameter
   PARAM_TYPE_ARRAY                  // Array parameter
};

//+------------------------------------------------------------------+
//| Parameter Validation Type Enumeration                          |
//+------------------------------------------------------------------+
enum ENUM_PARAMETER_VALIDATION
{
   VALIDATION_NONE,                  // No validation
   VALIDATION_RANGE,                 // Range validation
   VALIDATION_LIST,                  // List validation
   VALIDATION_REGEX,                 // Regular expression validation
   VALIDATION_CUSTOM,                // Custom validation function
   VALIDATION_DEPENDENCY             // Dependency validation
};

//+------------------------------------------------------------------+
//| Advanced Feature Parameter Structure                           |
//+------------------------------------------------------------------+
struct SAdvancedFeatureParameter
{
   string               parameterName;           // Parameter name
   string               displayName;             // Display name
   string               description;             // Parameter description
   ENUM_FEATURE_CATEGORY category;              // Feature category
   ENUM_PARAMETER_DATA_TYPE dataType;           // Data type
   ENUM_PARAMETER_VALIDATION validationType;    // Validation type
   
   // Value storage (union-like approach)
   bool                 boolValue;               // Boolean value
   int                  intValue;                // Integer value
   double               doubleValue;             // Double value
   string               stringValue;             // String value
   datetime             datetimeValue;           // DateTime value
   color                colorValue;              // Color value
   
   // Default values
   bool                 defaultBoolValue;        // Default boolean value
   int                  defaultIntValue;         // Default integer value
   double               defaultDoubleValue;      // Default double value
   string               defaultStringValue;      // Default string value
   
   // Validation constraints
   double               minValue;                // Minimum value (numeric)
   double               maxValue;                // Maximum value (numeric)
   double               stepSize;                // Step size (numeric)
   string               validValues[];           // Valid values list
   string               validationPattern;       // Validation pattern
   
   // Dependencies
   string               dependsOn[];             // Parameter dependencies
   int                  dependencyCount;         // Number of dependencies
   
   // Metadata
   bool                 isEnabled;               // Parameter enabled flag
   bool                 isVisible;               // Parameter visible flag
   bool                 isReadOnly;              // Parameter read-only flag
   bool                 requiresRestart;         // Requires EA restart
   int                  priority;                // Parameter priority
   string               group;                   // Parameter group
   string               tooltip;                 // Tooltip text
   
   // Tracking
   datetime             lastModified;            // Last modification time
   string               modifiedBy;              // Modified by user/system
   int                  modificationCount;       // Number of modifications
   
   // Performance
   double               performanceImpact;       // Performance impact score
   bool                 isOptimizable;           // Can be optimized
   double               optimizationWeight;      // Optimization weight
};

//+------------------------------------------------------------------+
//| Feature Parameter Template Structure                           |
//+------------------------------------------------------------------+
struct SFeatureParameterTemplate
{
   string               templateName;            // Template name
   string               description;             // Template description
   ENUM_FEATURE_CATEGORY category;              // Target category
   string               version;                 // Template version
   datetime             createdDate;             // Creation date
   string               author;                  // Template author
   
   // Template parameters
   SAdvancedFeatureParameter parameters[];      // Template parameters
   int                  parameterCount;          // Number of parameters
   
   // Template metadata
   bool                 isActive;                // Template active flag
   bool                 isDefault;               // Default template flag
   int                  usageCount;              // Usage count
   double               successRate;             // Success rate
   string               tags[];                  // Template tags
   int                  tagCount;                // Number of tags
};

//+------------------------------------------------------------------+
//| Parameter Dependency Structure                                 |
//+------------------------------------------------------------------+
struct SParameterDependency
{
   string               sourceParameter;         // Source parameter name
   string               targetParameter;         // Target parameter name
   string               condition;               // Dependency condition
   string               action;                  // Action to take
   bool                 isActive;                // Dependency active flag
   int                  priority;                // Dependency priority
};

//+------------------------------------------------------------------+
//| Advanced Feature Parameters Class                              |
//+------------------------------------------------------------------+
class CAdvancedFeatureParameters
{
private:
   // Parameter management
   SAdvancedFeatureParameter m_parameters[];
   int                  m_parameterCount;
   
   // Template management
   SFeatureParameterTemplate m_templates[];
   int                  m_templateCount;
   
   // Dependency management
   SParameterDependency m_dependencies[];
   int                  m_dependencyCount;
   
   // Configuration
   bool                 m_isInitialized;
   bool                 m_autoValidation;
   bool                 m_dependencyChecking;
   bool                 m_performanceTracking;
   string               m_configDirectory;
   
   // Performance tracking
   datetime             m_lastPerformanceUpdate;
   double               m_totalPerformanceImpact;
   int                  m_optimizationCycles;
   
   // Error handling
   string               m_lastError;
   int                  m_errorCount;
   
   // Internal methods
   bool                 AddParameter(const SAdvancedFeatureParameter& parameter);
   SAdvancedFeatureParameter* FindParameter(const string parameterName);
   bool                 ValidateParameterValue(const SAdvancedFeatureParameter& parameter);
   bool                 CheckParameterDependencies(const string parameterName);
   void                 UpdateParameterDependencies(const string parameterName);
   bool                 LoadParameterTemplate(const string templateName);
   bool                 SaveParameterTemplate(const string templateName);
   void                 InitializeDefaultParameters();
   void                 InitializeDefaultTemplates();
   
public:
   // Constructor and Destructor
                        CAdvancedFeatureParameters();
                       ~CAdvancedFeatureParameters();
   
   // Initialization
   bool                 Initialize();
   void                 Deinitialize();
   bool                 IsInitialized();
   
   // Configuration
   void                 SetAutoValidation(bool enabled);
   void                 SetDependencyChecking(bool enabled);
   void                 SetPerformanceTracking(bool enabled);
   void                 SetConfigDirectory(const string directory);
   
   // Parameter management
   bool                 SetBoolParameter(const string parameterName, bool value);
   bool                 SetIntParameter(const string parameterName, int value);
   bool                 SetDoubleParameter(const string parameterName, double value);
   bool                 SetStringParameter(const string parameterName, const string value);
   bool                 SetDateTimeParameter(const string parameterName, datetime value);
   bool                 SetColorParameter(const string parameterName, color value);
   
   bool                 GetBoolParameter(const string parameterName);
   int                  GetIntParameter(const string parameterName);
   double               GetDoubleParameter(const string parameterName);
   string               GetStringParameter(const string parameterName);
   datetime             GetDateTimeParameter(const string parameterName);
   color                GetColorParameter(const string parameterName);
   
   // Parameter properties
   bool                 SetParameterEnabled(const string parameterName, bool enabled);
   bool                 SetParameterVisible(const string parameterName, bool visible);
   bool                 SetParameterReadOnly(const string parameterName, bool readOnly);
   bool                 IsParameterEnabled(const string parameterName);
   bool                 IsParameterVisible(const string parameterName);
   bool                 IsParameterReadOnly(const string parameterName);
   
   // Parameter validation
   bool                 ValidateParameter(const string parameterName);
   bool                 ValidateAllParameters();
   bool                 SetParameterValidation(const string parameterName, 
                                              ENUM_PARAMETER_VALIDATION validationType,
                                              const string validationData);
   
   // Parameter groups and categories
   bool                 SetParameterGroup(const string parameterName, const string group);
   string               GetParameterGroup(const string parameterName);
   int                  GetParametersByCategory(ENUM_FEATURE_CATEGORY category, 
                                               string& parameterNames[]);
   int                  GetParametersByGroup(const string group, string& parameterNames[]);
   
   // Template management
   bool                 CreateTemplate(const string templateName, const string description,
                                      ENUM_FEATURE_CATEGORY category);
   bool                 ApplyTemplate(const string templateName);
   bool                 SaveCurrentAsTemplate(const string templateName, const string description);
   bool                 DeleteTemplate(const string templateName);
   int                  GetAvailableTemplates(string& templateNames[]);
   
   // Dependency management
   bool                 AddParameterDependency(const string sourceParameter, 
                                              const string targetParameter,
                                              const string condition, const string action);
   bool                 RemoveParameterDependency(const string sourceParameter, 
                                                 const string targetParameter);
   bool                 CheckAllDependencies();
   void                 UpdateAllDependencies();
   
   // Parameter optimization
   void                 OptimizeParameters(const string optimizationCriteria);
   bool                 SetParameterOptimizable(const string parameterName, bool optimizable);
   bool                 SetParameterOptimizationWeight(const string parameterName, double weight);
   void                 ResetParametersToDefault();
   void                 ResetParametersToOptimal();
   
   // Performance tracking
   void                 UpdateParameterPerformance(const string parameterName, double impact);
   double               GetParameterPerformanceImpact(const string parameterName);
   void                 GeneratePerformanceReport();
   
   // Import/Export
   bool                 ExportParameters(const string filename);
   bool                 ImportParameters(const string filename);
   bool                 ExportTemplate(const string templateName, const string filename);
   bool                 ImportTemplate(const string filename);
   
   // Utility methods
   int                  GetParameterCount();
   int                  GetParameterCount(ENUM_FEATURE_CATEGORY category);
   bool                 ParameterExists(const string parameterName);
   string               GetParameterInfo(const string parameterName);
   void                 PrintParameterSummary();
   void                 PrintParametersByCategory(ENUM_FEATURE_CATEGORY category);
   
   // Error handling
   string               GetLastError();
   int                  GetErrorCount();
   void                 ClearErrors();
   
   // String conversion utilities
   string               GetFeatureCategoryString(ENUM_FEATURE_CATEGORY category);
   string               GetParameterDataTypeString(ENUM_PARAMETER_DATA_TYPE dataType);
   string               GetParameterValidationString(ENUM_PARAMETER_VALIDATION validation);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CAdvancedFeatureParameters::CAdvancedFeatureParameters()
{
   // Initialize arrays
   ArrayResize(m_parameters, 0);
   ArrayResize(m_templates, 0);
   ArrayResize(m_dependencies, 0);
   
   m_parameterCount = 0;
   m_templateCount = 0;
   m_dependencyCount = 0;
   
   // Initialize configuration
   m_isInitialized = false;
   m_autoValidation = true;
   m_dependencyChecking = true;
   m_performanceTracking = true;
   m_configDirectory = "Config";
   
   // Initialize performance tracking
   m_lastPerformanceUpdate = TimeCurrent();
   m_totalPerformanceImpact = 0.0;
   m_optimizationCycles = 0;
   
   // Initialize error handling
   m_lastError = "";
   m_errorCount = 0;
   
   LogInfo("Advanced feature parameters system created", "CAdvancedFeatureParameters::CAdvancedFeatureParameters");
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CAdvancedFeatureParameters::~CAdvancedFeatureParameters()
{
   Deinitialize();
   LogInfo("Advanced feature parameters system destroyed", "CAdvancedFeatureParameters::~CAdvancedFeatureParameters");
}

//+------------------------------------------------------------------+
//| Initialize Advanced Feature Parameters                         |
//+------------------------------------------------------------------+
bool CAdvancedFeatureParameters::Initialize()
{
   if(m_isInitialized)
   {
      LogWarning("Advanced feature parameters already initialized", "CAdvancedFeatureParameters::Initialize");
      return true;
   }
   
   // Create config directory
   if(!FolderCreate(m_configDirectory, FILE_COMMON))
   {
      if(!FolderCreate(m_configDirectory))
      {
         LogWarning("Failed to create config directory: " + m_configDirectory, 
                   "CAdvancedFeatureParameters::Initialize");
      }
   }
   
   // Initialize arrays
   if(ArrayResize(m_parameters, 200) != 200)
   {
      m_lastError = "Failed to allocate parameters array";
      LogError(m_lastError, "CAdvancedFeatureParameters::Initialize");
      return false;
   }
   
   if(ArrayResize(m_templates, 50) != 50)
   {
      m_lastError = "Failed to allocate templates array";
      LogError(m_lastError, "CAdvancedFeatureParameters::Initialize");
      return false;
   }
   
   if(ArrayResize(m_dependencies, 100) != 100)
   {
      m_lastError = "Failed to allocate dependencies array";
      LogError(m_lastError, "CAdvancedFeatureParameters::Initialize");
      return false;
   }
   
   // Initialize default parameters
   InitializeDefaultParameters();
   
   // Initialize default templates
   InitializeDefaultTemplates();
   
   m_isInitialized = true;
   
   LogInfo("Advanced feature parameters initialized successfully", "CAdvancedFeatureParameters::Initialize",
           "Parameters: " + IntegerToString(m_parameterCount) + 
           ", Templates: " + IntegerToString(m_templateCount));
   
   return true;
}

//+------------------------------------------------------------------+
//| Initialize Default Parameters                                   |
//+------------------------------------------------------------------+
void CAdvancedFeatureParameters::InitializeDefaultParameters()
{
   SAdvancedFeatureParameter param;
   
   // Trading feature parameters
   param.parameterName = "EnableGridTrading";
   param.displayName = "Enable Grid Trading";
   param.description = "Enable or disable grid trading functionality";
   param.category = FEATURE_CATEGORY_TRADING;
   param.dataType = PARAM_TYPE_BOOL;
   param.validationType = VALIDATION_NONE;
   param.boolValue = true;
   param.defaultBoolValue = true;
   param.isEnabled = true;
   param.isVisible = true;
   param.isReadOnly = false;
   param.requiresRestart = false;
   param.priority = 8;
   param.group = "Grid Trading";
   param.tooltip = "Enables grid trading strategy";
   param.lastModified = TimeCurrent();
   param.modifiedBy = "System";
   param.modificationCount = 0;
   param.performanceImpact = 0.0;
   param.isOptimizable = true;
   param.optimizationWeight = 1.0;
   AddParameter(param);
   
   // Grid levels parameter
   param.parameterName = "GridLevels";
   param.displayName = "Grid Levels";
   param.description = "Number of grid levels to use";
   param.category = FEATURE_CATEGORY_TRADING;
   param.dataType = PARAM_TYPE_INT;
   param.validationType = VALIDATION_RANGE;
   param.intValue = 6;
   param.defaultIntValue = 6;
   param.minValue = 1;
   param.maxValue = 20;
   param.stepSize = 1;
   param.group = "Grid Trading";
   param.tooltip = "Number of grid levels (1-20)";
   AddParameter(param);
   
   // Grid step size parameter
   param.parameterName = "GridStepSize";
   param.displayName = "Grid Step Size";
   param.description = "Step size between grid levels in pips";
   param.category = FEATURE_CATEGORY_TRADING;
   param.dataType = PARAM_TYPE_DOUBLE;
   param.validationType = VALIDATION_RANGE;
   param.doubleValue = 100.0;
   param.defaultDoubleValue = 100.0;
   param.minValue = 10.0;
   param.maxValue = 1000.0;
   param.stepSize = 10.0;
   param.group = "Grid Trading";
   param.tooltip = "Step size between grid levels (10-1000 pips)";
   AddParameter(param);
   
   // Technical analysis parameters
   param.parameterName = "EnableTechnicalFilters";
   param.displayName = "Enable Technical Filters";
   param.description = "Enable technical analysis filters";
   param.category = FEATURE_CATEGORY_TECHNICAL;
   param.dataType = PARAM_TYPE_BOOL;
   param.validationType = VALIDATION_NONE;
   param.boolValue = true;
   param.defaultBoolValue = true;
   param.group = "Technical Analysis";
   param.tooltip = "Enables technical analysis filters";
   AddParameter(param);
   
   // EMA period parameter
   param.parameterName = "EMAPeriod1";
   param.displayName = "EMA Period 1";
   param.description = "First EMA period for technical analysis";
   param.category = FEATURE_CATEGORY_TECHNICAL;
   param.dataType = PARAM_TYPE_INT;
   param.validationType = VALIDATION_RANGE;
   param.intValue = 28;
   param.defaultIntValue = 28;
   param.minValue = 5;
   param.maxValue = 500;
   param.stepSize = 1;
   param.group = "Technical Analysis";
   param.tooltip = "EMA period for trend analysis (5-500)";
   AddParameter(param);
   
   // Notification parameters
   param.parameterName = "EnableEmailNotifications";
   param.displayName = "Enable Email Notifications";
   param.description = "Enable email notifications for trading events";
   param.category = FEATURE_CATEGORY_NOTIFICATION;
   param.dataType = PARAM_TYPE_BOOL;
   param.validationType = VALIDATION_NONE;
   param.boolValue = false;
   param.defaultBoolValue = false;
   param.group = "Notifications";
   param.tooltip = "Enables email notifications";
   AddParameter(param);
   
   // Email address parameter
   param.parameterName = "NotificationEmail";
   param.displayName = "Notification Email";
   param.description = "Email address for notifications";
   param.category = FEATURE_CATEGORY_NOTIFICATION;
   param.dataType = PARAM_TYPE_STRING;
   param.validationType = VALIDATION_REGEX;
   param.stringValue = "";
   param.defaultStringValue = "";
   param.validationPattern = "^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$";
   param.group = "Notifications";
   param.tooltip = "Valid email address for notifications";
   ArrayResize(param.dependsOn, 1);
   param.dependsOn[0] = "EnableEmailNotifications";
   param.dependencyCount = 1;
   AddParameter(param);
   
   LogInfo("Default advanced feature parameters initialized", 
           "CAdvancedFeatureParameters::InitializeDefaultParameters",
           "Parameters: " + IntegerToString(m_parameterCount));
}

//+------------------------------------------------------------------+
//| Set Boolean Parameter                                          |
//+------------------------------------------------------------------+
bool CAdvancedFeatureParameters::SetBoolParameter(const string parameterName, bool value)
{
   SAdvancedFeatureParameter* param = FindParameter(parameterName);
   if(param == NULL)
   {
      m_lastError = "Parameter not found: " + parameterName;
      return false;
   }
   
   if(param.dataType != PARAM_TYPE_BOOL)
   {
      m_lastError = "Parameter is not boolean type: " + parameterName;
      return false;
   }
   
   if(param.isReadOnly)
   {
      m_lastError = "Parameter is read-only: " + parameterName;
      return false;
   }
   
   param.boolValue = value;
   param.lastModified = TimeCurrent();
   param.modificationCount++;
   
   // Check dependencies if enabled
   if(m_dependencyChecking)
   {
      UpdateParameterDependencies(parameterName);
   }
   
   LogDebug("Boolean parameter updated: " + parameterName + " = " + (value ? "true" : "false"));
   
   return true;
}

//+------------------------------------------------------------------+
//| Get Boolean Parameter                                          |
//+------------------------------------------------------------------+
bool CAdvancedFeatureParameters::GetBoolParameter(const string parameterName)
{
   SAdvancedFeatureParameter* param = FindParameter(parameterName);
   if(param == NULL)
   {
      LogError("Parameter not found: " + parameterName, "CAdvancedFeatureParameters::GetBoolParameter");
      return false;
   }
   
   if(param.dataType != PARAM_TYPE_BOOL)
   {
      LogError("Parameter is not boolean type: " + parameterName, "CAdvancedFeatureParameters::GetBoolParameter");
      return false;
   }
   
   return param.boolValue;
}

//+------------------------------------------------------------------+
//| Set Integer Parameter                                          |
//+------------------------------------------------------------------+
bool CAdvancedFeatureParameters::SetIntParameter(const string parameterName, int value)
{
   SAdvancedFeatureParameter* param = FindParameter(parameterName);
   if(param == NULL)
   {
      m_lastError = "Parameter not found: " + parameterName;
      return false;
   }
   
   if(param.dataType != PARAM_TYPE_INT)
   {
      m_lastError = "Parameter is not integer type: " + parameterName;
      return false;
   }
   
   if(param.isReadOnly)
   {
      m_lastError = "Parameter is read-only: " + parameterName;
      return false;
   }
   
   // Validate range if specified
   if(param.validationType == VALIDATION_RANGE)
   {
      if(value < param.minValue || value > param.maxValue)
      {
         m_lastError = "Parameter value out of range: " + parameterName;
         return false;
      }
   }
   
   param.intValue = value;
   param.lastModified = TimeCurrent();
   param.modificationCount++;
   
   // Check dependencies if enabled
   if(m_dependencyChecking)
   {
      UpdateParameterDependencies(parameterName);
   }
   
   LogDebug("Integer parameter updated: " + parameterName + " = " + IntegerToString(value));
   
   return true;
}

//+------------------------------------------------------------------+
//| Get Integer Parameter                                          |
//+------------------------------------------------------------------+
int CAdvancedFeatureParameters::GetIntParameter(const string parameterName)
{
   SAdvancedFeatureParameter* param = FindParameter(parameterName);
   if(param == NULL)
   {
      LogError("Parameter not found: " + parameterName, "CAdvancedFeatureParameters::GetIntParameter");
      return 0;
   }
   
   if(param.dataType != PARAM_TYPE_INT)
   {
      LogError("Parameter is not integer type: " + parameterName, "CAdvancedFeatureParameters::GetIntParameter");
      return 0;
   }
   
   return param.intValue;
}

//+------------------------------------------------------------------+
//| Set Double Parameter                                           |
//+------------------------------------------------------------------+
bool CAdvancedFeatureParameters::SetDoubleParameter(const string parameterName, double value)
{
   SAdvancedFeatureParameter* param = FindParameter(parameterName);
   if(param == NULL)
   {
      m_lastError = "Parameter not found: " + parameterName;
      return false;
   }
   
   if(param.dataType != PARAM_TYPE_DOUBLE)
   {
      m_lastError = "Parameter is not double type: " + parameterName;
      return false;
   }
   
   if(param.isReadOnly)
   {
      m_lastError = "Parameter is read-only: " + parameterName;
      return false;
   }
   
   // Validate range if specified
   if(param.validationType == VALIDATION_RANGE)
   {
      if(value < param.minValue || value > param.maxValue)
      {
         m_lastError = "Parameter value out of range: " + parameterName;
         return false;
      }
   }
   
   param.doubleValue = value;
   param.lastModified = TimeCurrent();
   param.modificationCount++;
   
   // Check dependencies if enabled
   if(m_dependencyChecking)
   {
      UpdateParameterDependencies(parameterName);
   }
   
   LogDebug("Double parameter updated: " + parameterName + " = " + DoubleToString(value, 4));
   
   return true;
}

//+------------------------------------------------------------------+
//| Get Double Parameter                                           |
//+------------------------------------------------------------------+
double CAdvancedFeatureParameters::GetDoubleParameter(const string parameterName)
{
   SAdvancedFeatureParameter* param = FindParameter(parameterName);
   if(param == NULL)
   {
      LogError("Parameter not found: " + parameterName, "CAdvancedFeatureParameters::GetDoubleParameter");
      return 0.0;
   }
   
   if(param.dataType != PARAM_TYPE_DOUBLE)
   {
      LogError("Parameter is not double type: " + parameterName, "CAdvancedFeatureParameters::GetDoubleParameter");
      return 0.0;
   }
   
   return param.doubleValue;
}

//+------------------------------------------------------------------+
//| Internal Helper Methods                                        |
//+------------------------------------------------------------------+
bool CAdvancedFeatureParameters::AddParameter(const SAdvancedFeatureParameter& parameter)
{
   if(m_parameterCount >= ArraySize(m_parameters))
   {
      int newSize = ArraySize(m_parameters) + 50;
      if(ArrayResize(m_parameters, newSize) != newSize)
      {
         LogError("Failed to resize parameters array", "CAdvancedFeatureParameters::AddParameter");
         return false;
      }
   }
   
   m_parameters[m_parameterCount] = parameter;
   m_parameterCount++;
   
   return true;
}

SAdvancedFeatureParameter* CAdvancedFeatureParameters::FindParameter(const string parameterName)
{
   for(int i = 0; i < m_parameterCount; i++)
   {
      if(m_parameters[i].parameterName == parameterName)
      {
         return &m_parameters[i];
      }
   }
   return NULL;
}

void CAdvancedFeatureParameters::UpdateParameterDependencies(const string parameterName)
{
   // Find parameters that depend on this parameter
   for(int i = 0; i < m_parameterCount; i++)
   {
      SAdvancedFeatureParameter& param = m_parameters[i];
      
      // Check if this parameter depends on the changed parameter
      for(int j = 0; j < param.dependencyCount; j++)
      {
         if(param.dependsOn[j] == parameterName)
         {
            // Update dependent parameter based on dependency logic
            if(parameterName == "EnableEmailNotifications")
            {
               // If email notifications are disabled, make email field read-only
               if(param.parameterName == "NotificationEmail")
               {
                  SAdvancedFeatureParameter* emailNotifParam = FindParameter("EnableEmailNotifications");
                  if(emailNotifParam != NULL)
                  {
                     param.isVisible = emailNotifParam.boolValue;
                     param.isReadOnly = !emailNotifParam.boolValue;
                  }
               }
            }
            break;
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Status and Information Methods                                 |
//+------------------------------------------------------------------+
bool CAdvancedFeatureParameters::IsInitialized() { return m_isInitialized; }
int CAdvancedFeatureParameters::GetParameterCount() { return m_parameterCount; }
string CAdvancedFeatureParameters::GetLastError() { return m_lastError; }
int CAdvancedFeatureParameters::GetErrorCount() { return m_errorCount; }

void CAdvancedFeatureParameters::ClearErrors()
{
   m_lastError = "";
   m_errorCount = 0;
}

bool CAdvancedFeatureParameters::ParameterExists(const string parameterName)
{
   return (FindParameter(parameterName) != NULL);
}

string CAdvancedFeatureParameters::GetFeatureCategoryString(ENUM_FEATURE_CATEGORY category)
{
   switch(category)
   {
      case FEATURE_CATEGORY_TRADING: return "TRADING";
      case FEATURE_CATEGORY_TECHNICAL: return "TECHNICAL";
      case FEATURE_CATEGORY_RISK: return "RISK";
      case FEATURE_CATEGORY_PERFORMANCE: return "PERFORMANCE";
      case FEATURE_CATEGORY_AUTOMATION: return "AUTOMATION";
      case FEATURE_CATEGORY_NOTIFICATION: return "NOTIFICATION";
      case FEATURE_CATEGORY_ADVANCED: return "ADVANCED";
      case FEATURE_CATEGORY_EXPERIMENTAL: return "EXPERIMENTAL";
      default: return "UNKNOWN";
   }
}

void CAdvancedFeatureParameters::PrintParameterSummary()
{
   Print("=== ADVANCED FEATURE PARAMETERS SUMMARY ===");
   Print("Total Parameters: ", m_parameterCount);
   Print("Auto Validation: ", m_autoValidation ? "ENABLED" : "DISABLED");
   Print("Dependency Checking: ", m_dependencyChecking ? "ENABLED" : "DISABLED");
   Print("Performance Tracking: ", m_performanceTracking ? "ENABLED" : "DISABLED");
   
   // Count parameters by category
   int categoryCount[8] = {0};
   for(int i = 0; i < m_parameterCount; i++)
   {
      categoryCount[m_parameters[i].category]++;
   }
   
   Print("Parameters by Category:");
   for(int i = 0; i < 8; i++)
   {
      if(categoryCount[i] > 0)
      {
         Print("  ", GetFeatureCategoryString((ENUM_FEATURE_CATEGORY)i), ": ", categoryCount[i]);
      }
   }
   
   Print("==========================================");
}

//+------------------------------------------------------------------+
//| Global Advanced Feature Parameters Instance                    |
//+------------------------------------------------------------------+
CAdvancedFeatureParameters* g_advancedFeatureParameters = NULL;

//+------------------------------------------------------------------+
//| Global Advanced Feature Parameters Functions                   |
//+------------------------------------------------------------------+
void InitializeAdvancedFeatureParameters()
{
   if(g_advancedFeatureParameters == NULL)
   {
      g_advancedFeatureParameters = new CAdvancedFeatureParameters();
      g_advancedFeatureParameters.Initialize();
   }
}

void DeinitializeAdvancedFeatureParameters()
{
   if(g_advancedFeatureParameters != NULL)
   {
      delete g_advancedFeatureParameters;
      g_advancedFeatureParameters = NULL;
   }
}

// Convenience global parameter functions
bool SetAdvancedBoolParameter(const string parameterName, bool value)
{
   if(g_advancedFeatureParameters != NULL)
      return g_advancedFeatureParameters.SetBoolParameter(parameterName, value);
   return false;
}

bool GetAdvancedBoolParameter(const string parameterName)
{
   if(g_advancedFeatureParameters != NULL)
      return g_advancedFeatureParameters.GetBoolParameter(parameterName);
   return false;
}

bool SetAdvancedIntParameter(const string parameterName, int value)
{
   if(g_advancedFeatureParameters != NULL)
      return g_advancedFeatureParameters.SetIntParameter(parameterName, value);
   return false;
}

int GetAdvancedIntParameter(const string parameterName)
{
   if(g_advancedFeatureParameters != NULL)
      return g_advancedFeatureParameters.GetIntParameter(parameterName);
   return 0;
}

bool SetAdvancedDoubleParameter(const string parameterName, double value)
{
   if(g_advancedFeatureParameters != NULL)
      return g_advancedFeatureParameters.SetDoubleParameter(parameterName, value);
   return false;
}

double GetAdvancedDoubleParameter(const string parameterName)
{
   if(g_advancedFeatureParameters != NULL)
      return g_advancedFeatureParameters.GetDoubleParameter(parameterName);
   return 0.0;
}

#endif // ADVANCED_FEATURE_PARAMETERS_MQH

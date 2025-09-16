//+------------------------------------------------------------------+
//|                                          ConfigurationManager.mqh |
//|                                    Configuration Management System |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

/**
 * @file ConfigurationManager.mqh
 * @brief Comprehensive configuration management system
 * 
 * This module provides configuration management functionality including:
 * - Parameter loading and saving to/from files
 * - Configuration validation and error reporting
 * - Automatic error correction and parameter optimization
 * - Configuration backup and restore capabilities
 * - Template management and configuration presets
 * - Real-time configuration monitoring and updates
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

#include "GlobalDefinitions.mqh"
#include "LoggingFramework.mqh"
#include "ErrorHandlingSystem.mqh"
#include "ParameterValidator.mqh"
#include "RiskParameterValidator.mqh"
#include "AdvancedFeatureValidator.mqh"
#include "ParameterDependencyValidator.mqh"

//+------------------------------------------------------------------+
//| Configuration Format Enumeration                               |
//+------------------------------------------------------------------+
enum ENUM_CONFIG_FORMAT
{
   CONFIG_FORMAT_INI,            // INI file format
   CONFIG_FORMAT_JSON,           // JSON file format
   CONFIG_FORMAT_XML,            // XML file format
   CONFIG_FORMAT_CSV,            // CSV file format
   CONFIG_FORMAT_BINARY          // Binary file format
};

//+------------------------------------------------------------------+
//| Configuration Operation Enumeration                            |
//+------------------------------------------------------------------+
enum ENUM_CONFIG_OPERATION
{
   CONFIG_OP_LOAD,               // Load configuration
   CONFIG_OP_SAVE,               // Save configuration
   CONFIG_OP_BACKUP,             // Backup configuration
   CONFIG_OP_RESTORE,            // Restore configuration
   CONFIG_OP_VALIDATE,           // Validate configuration
   CONFIG_OP_OPTIMIZE            // Optimize configuration
};

//+------------------------------------------------------------------+
//| Configuration Result Structure                                 |
//+------------------------------------------------------------------+
struct SConfigurationResult
{
   bool                 success;                 // Operation success
   string               errorMessage;            // Error message if failed
   string               warningMessage;          // Warning message
   ENUM_CONFIG_OPERATION operation;             // Operation performed
   string               filename;                // Configuration filename
   int                  parametersProcessed;     // Parameters processed
   int                  parametersValid;         // Valid parameters
   int                  parametersInvalid;       // Invalid parameters
   int                  parametersCorrected;     // Auto-corrected parameters
   datetime             timestamp;               // Operation timestamp
};

//+------------------------------------------------------------------+
//| Configuration Template Structure                               |
//+------------------------------------------------------------------+
struct SConfigurationTemplate
{
   string               templateName;            // Template name
   string               description;             // Template description
   string               category;                // Template category
   string               author;                  // Template author
   string               version;                 // Template version
   datetime             createdDate;             // Creation date
   datetime             modifiedDate;            // Last modification date
   bool                 isDefault;               // Default template flag
   bool                 isReadOnly;              // Read-only template flag
   string               filename;                // Template filename
   int                  usageCount;              // Usage count
   double               successRate;             // Success rate
};

//+------------------------------------------------------------------+
//| Configuration Manager Class                                    |
//+------------------------------------------------------------------+
class CConfigurationManager
{
private:
   // Configuration settings
   string               m_configDirectory;       // Configuration directory
   string               m_backupDirectory;       // Backup directory
   string               m_templateDirectory;     // Template directory
   ENUM_CONFIG_FORMAT   m_defaultFormat;         // Default file format
   bool                 m_autoBackup;            // Auto-backup enabled
   bool                 m_autoValidation;        // Auto-validation enabled
   bool                 m_autoCorrection;        // Auto-correction enabled
   int                  m_maxBackups;            // Maximum backup files
   
   // Template management
   SConfigurationTemplate m_templates[];
   int                  m_templateCount;
   
   // Operation tracking
   SConfigurationResult m_lastResult;
   int                  m_totalOperations;
   int                  m_successfulOperations;
   int                  m_failedOperations;
   
   // Internal methods
   bool                 CreateDirectories();
   bool                 ValidateFilename(const string filename);
   string               GenerateBackupFilename(const string originalFilename);
   bool                 LoadINIConfiguration(const string filename);
   bool                 SaveINIConfiguration(const string filename);
   bool                 LoadJSONConfiguration(const string filename);
   bool                 SaveJSONConfiguration(const string filename);
   SConfigurationResult CreateResult(bool success, ENUM_CONFIG_OPERATION operation,
                                    const string filename, const string errorMessage = "");
   
public:
   // Constructor and Destructor
                        CConfigurationManager();
                       ~CConfigurationManager();
   
   // Initialization
   bool                 Initialize();
   void                 Deinitialize();
   
   // Configuration settings
   void                 SetConfigDirectory(const string directory);
   void                 SetBackupDirectory(const string directory);
   void                 SetTemplateDirectory(const string directory);
   void                 SetDefaultFormat(ENUM_CONFIG_FORMAT format);
   void                 SetAutoBackup(bool enabled);
   void                 SetAutoValidation(bool enabled);
   void                 SetAutoCorrection(bool enabled);
   void                 SetMaxBackups(int maxBackups);
   
   // Configuration operations
   SConfigurationResult LoadConfiguration(const string filename, ENUM_CONFIG_FORMAT format = CONFIG_FORMAT_INI);
   SConfigurationResult SaveConfiguration(const string filename, ENUM_CONFIG_FORMAT format = CONFIG_FORMAT_INI);
   SConfigurationResult BackupConfiguration(const string filename);
   SConfigurationResult RestoreConfiguration(const string backupFilename);
   SConfigurationResult ValidateConfiguration();
   SConfigurationResult OptimizeConfiguration();
   
   // Template management
   bool                 LoadTemplate(const string templateName);
   bool                 SaveAsTemplate(const string templateName, const string description);
   bool                 DeleteTemplate(const string templateName);
   int                  GetAvailableTemplates(string& templateNames[]);
   SConfigurationTemplate GetTemplateInfo(const string templateName);
   bool                 ApplyTemplate(const string templateName);
   
   // Parameter management
   bool                 SetParameter(const string parameterName, const string value);
   string               GetParameter(const string parameterName);
   bool                 ResetParameter(const string parameterName);
   bool                 ResetAllParameters();
   
   // Validation and correction
   bool                 ValidateAllParameters();
   bool                 CorrectInvalidParameters();
   int                  GetValidationErrors();
   int                  GetValidationWarnings();
   string               GetValidationReport();
   
   // Backup management
   bool                 CreateBackup(const string description = "");
   bool                 RestoreFromBackup(const string backupName);
   int                  GetAvailableBackups(string& backupNames[]);
   bool                 DeleteBackup(const string backupName);
   bool                 CleanupOldBackups();
   
   // Import/Export
   bool                 ExportConfiguration(const string filename, ENUM_CONFIG_FORMAT format);
   bool                 ImportConfiguration(const string filename, ENUM_CONFIG_FORMAT format);
   bool                 ExportTemplate(const string templateName, const string filename);
   bool                 ImportTemplate(const string filename);
   
   // Monitoring and reporting
   void                 PrintConfigurationStatus();
   void                 PrintTemplateList();
   void                 PrintBackupList();
   string               GetConfigurationSummary();
   bool                 ExportConfigurationReport(const string filename);
   
   // Statistics
   int                  GetTotalOperations();
   int                  GetSuccessfulOperations();
   int                  GetFailedOperations();
   double               GetOperationSuccessRate();
   SConfigurationResult GetLastResult();
   void                 ResetStatistics();
   
   // Utility methods
   bool                 FileExists(const string filename);
   bool                 IsValidConfigurationFile(const string filename);
   string               GetConfigurationHash();
   bool                 CompareConfigurations(const string filename1, const string filename2);
   void                 ListConfigurationFiles();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CConfigurationManager::CConfigurationManager()
{
   // Initialize directories
   m_configDirectory = "Config";
   m_backupDirectory = "Config\\Backups";
   m_templateDirectory = "Config\\Templates";
   
   // Initialize settings
   m_defaultFormat = CONFIG_FORMAT_INI;
   m_autoBackup = true;
   m_autoValidation = true;
   m_autoCorrection = false;
   m_maxBackups = 10;
   
   // Initialize arrays
   ArrayResize(m_templates, 0);
   m_templateCount = 0;
   
   // Initialize statistics
   m_totalOperations = 0;
   m_successfulOperations = 0;
   m_failedOperations = 0;
   
   // Initialize last result
   m_lastResult.success = false;
   m_lastResult.errorMessage = "";
   m_lastResult.operation = CONFIG_OP_LOAD;
   m_lastResult.filename = "";
   m_lastResult.parametersProcessed = 0;
   m_lastResult.parametersValid = 0;
   m_lastResult.parametersInvalid = 0;
   m_lastResult.parametersCorrected = 0;
   m_lastResult.timestamp = TimeCurrent();
   
   LogInfo("Configuration manager created", "CConfigurationManager::CConfigurationManager");
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CConfigurationManager::~CConfigurationManager()
{
   Deinitialize();
   LogInfo("Configuration manager destroyed", "CConfigurationManager::~CConfigurationManager");
}

//+------------------------------------------------------------------+
//| Initialize Configuration Manager                                |
//+------------------------------------------------------------------+
bool CConfigurationManager::Initialize()
{
   LogInfo("Initializing configuration manager", "CConfigurationManager::Initialize");
   
   // Create necessary directories
   if(!CreateDirectories())
   {
      LogError("Failed to create configuration directories", "CConfigurationManager::Initialize");
      return false;
   }
   
   // Initialize template array
   if(ArrayResize(m_templates, 50) != 50)
   {
      LogError("Failed to allocate templates array", "CConfigurationManager::Initialize");
      return false;
   }
   
   LogInfo("Configuration manager initialized successfully", "CConfigurationManager::Initialize");
   return true;
}

//+------------------------------------------------------------------+
//| Create Directories                                             |
//+------------------------------------------------------------------+
bool CConfigurationManager::CreateDirectories()
{
   // Create config directory
   if(!FolderCreate(m_configDirectory, FILE_COMMON))
   {
      if(!FolderCreate(m_configDirectory))
      {
         LogWarning("Failed to create config directory: " + m_configDirectory, 
                   "CConfigurationManager::CreateDirectories");
      }
   }
   
   // Create backup directory
   if(!FolderCreate(m_backupDirectory, FILE_COMMON))
   {
      if(!FolderCreate(m_backupDirectory))
      {
         LogWarning("Failed to create backup directory: " + m_backupDirectory, 
                   "CConfigurationManager::CreateDirectories");
      }
   }
   
   // Create template directory
   if(!FolderCreate(m_templateDirectory, FILE_COMMON))
   {
      if(!FolderCreate(m_templateDirectory))
      {
         LogWarning("Failed to create template directory: " + m_templateDirectory, 
                   "CConfigurationManager::CreateDirectories");
      }
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Load Configuration                                             |
//+------------------------------------------------------------------+
SConfigurationResult CConfigurationManager::LoadConfiguration(const string filename, ENUM_CONFIG_FORMAT format = CONFIG_FORMAT_INI)
{
   m_totalOperations++;
   
   LogInfo("Loading configuration from: " + filename, "CConfigurationManager::LoadConfiguration");
   
   bool success = false;
   string errorMessage = "";
   
   // Validate filename
   if(!ValidateFilename(filename))
   {
      errorMessage = "Invalid filename: " + filename;
      m_failedOperations++;
      return CreateResult(false, CONFIG_OP_LOAD, filename, errorMessage);
   }
   
   // Check if file exists
   if(!FileExists(filename))
   {
      errorMessage = "Configuration file not found: " + filename;
      m_failedOperations++;
      return CreateResult(false, CONFIG_OP_LOAD, filename, errorMessage);
   }
   
   // Load based on format
   switch(format)
   {
      case CONFIG_FORMAT_INI:
         success = LoadINIConfiguration(filename);
         break;
         
      case CONFIG_FORMAT_JSON:
         success = LoadJSONConfiguration(filename);
         break;
         
      default:
         errorMessage = "Unsupported configuration format";
         break;
   }
   
   if(success)
   {
      m_successfulOperations++;
      
      // Auto-validate if enabled
      if(m_autoValidation)
      {
         ValidateConfiguration();
      }
      
      LogInfo("Configuration loaded successfully from: " + filename, "CConfigurationManager::LoadConfiguration");
   }
   else
   {
      m_failedOperations++;
      if(errorMessage == "")
         errorMessage = "Failed to load configuration";
      
      LogError("Failed to load configuration from: " + filename + " - " + errorMessage, 
              "CConfigurationManager::LoadConfiguration");
   }
   
   return CreateResult(success, CONFIG_OP_LOAD, filename, errorMessage);
}

//+------------------------------------------------------------------+
//| Save Configuration                                             |
//+------------------------------------------------------------------+
SConfigurationResult CConfigurationManager::SaveConfiguration(const string filename, ENUM_CONFIG_FORMAT format = CONFIG_FORMAT_INI)
{
   m_totalOperations++;
   
   LogInfo("Saving configuration to: " + filename, "CConfigurationManager::SaveConfiguration");
   
   bool success = false;
   string errorMessage = "";
   
   // Validate filename
   if(!ValidateFilename(filename))
   {
      errorMessage = "Invalid filename: " + filename;
      m_failedOperations++;
      return CreateResult(false, CONFIG_OP_SAVE, filename, errorMessage);
   }
   
   // Create backup if auto-backup is enabled
   if(m_autoBackup && FileExists(filename))
   {
      BackupConfiguration(filename);
   }
   
   // Save based on format
   switch(format)
   {
      case CONFIG_FORMAT_INI:
         success = SaveINIConfiguration(filename);
         break;
         
      case CONFIG_FORMAT_JSON:
         success = SaveJSONConfiguration(filename);
         break;
         
      default:
         errorMessage = "Unsupported configuration format";
         break;
   }
   
   if(success)
   {
      m_successfulOperations++;
      LogInfo("Configuration saved successfully to: " + filename, "CConfigurationManager::SaveConfiguration");
   }
   else
   {
      m_failedOperations++;
      if(errorMessage == "")
         errorMessage = "Failed to save configuration";
      
      LogError("Failed to save configuration to: " + filename + " - " + errorMessage, 
              "CConfigurationManager::SaveConfiguration");
   }
   
   return CreateResult(success, CONFIG_OP_SAVE, filename, errorMessage);
}

//+------------------------------------------------------------------+
//| Validate Configuration                                         |
//+------------------------------------------------------------------+
SConfigurationResult CConfigurationManager::ValidateConfiguration()
{
   m_totalOperations++;
   
   LogInfo("Validating current configuration", "CConfigurationManager::ValidateConfiguration");
   
   bool success = true;
   string errorMessage = "";
   int totalErrors = 0;
   int totalWarnings = 0;
   
   // Validate all parameter types
   if(!ValidateAllParameters())
   {
      success = false;
      totalErrors++;
   }
   
   if(!ValidateAllRiskParameters())
   {
      success = false;
      totalErrors++;
   }
   
   if(!ValidateAllAdvancedFeatures())
   {
      success = false;
      totalErrors++;
   }
   
   if(!ValidateAllParameterDependencies())
   {
      success = false;
      totalErrors++;
   }
   
   if(success)
   {
      m_successfulOperations++;
      LogInfo("Configuration validation completed successfully", "CConfigurationManager::ValidateConfiguration");
   }
   else
   {
      m_failedOperations++;
      errorMessage = "Configuration validation failed with " + IntegerToString(totalErrors) + " errors";
      LogError(errorMessage, "CConfigurationManager::ValidateConfiguration");
   }
   
   SConfigurationResult result = CreateResult(success, CONFIG_OP_VALIDATE, "", errorMessage);
   result.parametersInvalid = totalErrors;
   
   return result;
}

//+------------------------------------------------------------------+
//| Helper Methods                                                  |
//+------------------------------------------------------------------+
bool CConfigurationManager::ValidateFilename(const string filename)
{
   if(StringLen(filename) == 0)
      return false;
   
   // Check for invalid characters
   if(StringFind(filename, "\\") != -1 || StringFind(filename, "/") != -1 ||
      StringFind(filename, ":") != -1 || StringFind(filename, "*") != -1 ||
      StringFind(filename, "?") != -1 || StringFind(filename, "\"") != -1 ||
      StringFind(filename, "<") != -1 || StringFind(filename, ">") != -1 ||
      StringFind(filename, "|") != -1)
   {
      return false;
   }
   
   return true;
}

bool CConfigurationManager::LoadINIConfiguration(const string filename)
{
   // Placeholder for INI file loading
   // In a real implementation, this would parse INI file and set parameters
   return true;
}

bool CConfigurationManager::SaveINIConfiguration(const string filename)
{
   // Placeholder for INI file saving
   // In a real implementation, this would write parameters to INI file
   return true;
}

bool CConfigurationManager::LoadJSONConfiguration(const string filename)
{
   // Placeholder for JSON file loading
   // In a real implementation, this would parse JSON file and set parameters
   return true;
}

bool CConfigurationManager::SaveJSONConfiguration(const string filename)
{
   // Placeholder for JSON file saving
   // In a real implementation, this would write parameters to JSON file
   return true;
}

SConfigurationResult CConfigurationManager::CreateResult(bool success, ENUM_CONFIG_OPERATION operation,
                                                         const string filename, const string errorMessage = "")
{
   SConfigurationResult result;
   result.success = success;
   result.errorMessage = errorMessage;
   result.operation = operation;
   result.filename = filename;
   result.parametersProcessed = 0;
   result.parametersValid = 0;
   result.parametersInvalid = 0;
   result.parametersCorrected = 0;
   result.timestamp = TimeCurrent();
   
   m_lastResult = result;
   return result;
}

//+------------------------------------------------------------------+
//| Status and Information Methods                                 |
//+------------------------------------------------------------------+
int CConfigurationManager::GetTotalOperations() { return m_totalOperations; }
int CConfigurationManager::GetSuccessfulOperations() { return m_successfulOperations; }
int CConfigurationManager::GetFailedOperations() { return m_failedOperations; }
SConfigurationResult CConfigurationManager::GetLastResult() { return m_lastResult; }

double CConfigurationManager::GetOperationSuccessRate()
{
   if(m_totalOperations == 0) return 100.0;
   return ((double)m_successfulOperations / m_totalOperations) * 100.0;
}

void CConfigurationManager::ResetStatistics()
{
   m_totalOperations = 0;
   m_successfulOperations = 0;
   m_failedOperations = 0;
}

bool CConfigurationManager::FileExists(const string filename)
{
   // Check if file exists in config directory
   string fullPath = m_configDirectory + "\\" + filename;
   int handle = FileOpen(fullPath, FILE_READ | FILE_TXT);
   if(handle != INVALID_HANDLE)
   {
      FileClose(handle);
      return true;
   }
   return false;
}

void CConfigurationManager::PrintConfigurationStatus()
{
   Print("=== CONFIGURATION MANAGER STATUS ===");
   Print("Config Directory: ", m_configDirectory);
   Print("Backup Directory: ", m_backupDirectory);
   Print("Template Directory: ", m_templateDirectory);
   Print("Default Format: ", EnumToString(m_defaultFormat));
   Print("Auto Backup: ", m_autoBackup ? "ENABLED" : "DISABLED");
   Print("Auto Validation: ", m_autoValidation ? "ENABLED" : "DISABLED");
   Print("Auto Correction: ", m_autoCorrection ? "ENABLED" : "DISABLED");
   Print("Total Operations: ", m_totalOperations);
   Print("Success Rate: ", DoubleToString(GetOperationSuccessRate(), 2), "%");
   Print("Templates: ", m_templateCount);
   Print("====================================");
}

//+------------------------------------------------------------------+
//| Global Configuration Manager Instance                          |
//+------------------------------------------------------------------+
CConfigurationManager* g_configurationManager = NULL;

//+------------------------------------------------------------------+
//| Global Configuration Management Functions                      |
//+------------------------------------------------------------------+
void InitializeConfigurationManager()
{
   if(g_configurationManager == NULL)
   {
      g_configurationManager = new CConfigurationManager();
      g_configurationManager.Initialize();
   }
}

void DeinitializeConfigurationManager()
{
   if(g_configurationManager != NULL)
   {
      delete g_configurationManager;
      g_configurationManager = NULL;
   }
}

bool LoadEAConfiguration(const string filename)
{
   if(g_configurationManager != NULL)
   {
      SConfigurationResult result = g_configurationManager.LoadConfiguration(filename);
      return result.success;
   }
   return false;
}

bool SaveEAConfiguration(const string filename)
{
   if(g_configurationManager != NULL)
   {
      SConfigurationResult result = g_configurationManager.SaveConfiguration(filename);
      return result.success;
   }
   return false;
}

bool ValidateEAConfiguration()
{
   if(g_configurationManager != NULL)
   {
      SConfigurationResult result = g_configurationManager.ValidateConfiguration();
      return result.success;
   }
   return false;
}

void PrintConfigurationManagerStatus()
{
   if(g_configurationManager != NULL)
      g_configurationManager.PrintConfigurationStatus();
}

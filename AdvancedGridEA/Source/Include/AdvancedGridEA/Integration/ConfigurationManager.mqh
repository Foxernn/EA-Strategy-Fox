//+------------------------------------------------------------------+
//|                              ConfigurationManager.mqh          |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Unified configuration system managing settings across all components |
//+------------------------------------------------------------------+

#ifndef CONFIGURATION_MANAGER_MQH
#define CONFIGURATION_MANAGER_MQH

#include "..\Data\ConfigurationData.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Configuration Manager Class                                    |
//+------------------------------------------------------------------+
class CConfigurationManager
{
private:
    CLogger*              m_logger;
    SConfigurationManagementSettings m_settings;
    SConfigurationManagementStatistics m_statistics;
    
    // Configuration storage
    SConfigurationEntry  m_configurations[1000];
    int                   m_configCount;
    
    // Configuration profiles
    SConfigurationProfile m_profiles[50];
    int                   m_profileCount;
    
    // Configuration templates
    SConfigurationTemplate m_templates[20];
    int                   m_templateCount;
    
    // Change tracking
    SConfigurationChangeEvent m_changeEvents[500];
    int                   m_changeEventCount;
    
    // Synchronization
    SConfigurationSyncStatus m_syncStatus;
    
    // Cache
    string                m_configCache[1000][2]; // [key, value]
    int                   m_cacheCount;
    datetime              m_cacheExpiry;
    
public:
                         CConfigurationManager(CLogger* logger);
                        ~CConfigurationManager();
    
    bool                  Initialize();
    void                  Update();
    void                  Shutdown();
    
    // Configuration CRUD operations
    bool                  SetConfiguration(const string &key, const string &value, 
                                         ENUM_CONFIG_SCOPE scope = SCOPE_GLOBAL);
    bool                  SetConfiguration(const string &section, const string &key, const string &value, 
                                         ENUM_CONFIG_SCOPE scope = SCOPE_GLOBAL);
    string                GetConfiguration(const string &key, const string &defaultValue = "");
    string                GetConfiguration(const string &section, const string &key, const string &defaultValue = "");
    bool                  HasConfiguration(const string &key);
    bool                  RemoveConfiguration(const string &key);
    
    // Typed configuration methods
    bool                  SetBoolConfiguration(const string &key, bool value, ENUM_CONFIG_SCOPE scope = SCOPE_GLOBAL);
    bool                  GetBoolConfiguration(const string &key, bool defaultValue = false);
    bool                  SetIntConfiguration(const string &key, int value, ENUM_CONFIG_SCOPE scope = SCOPE_GLOBAL);
    int                   GetIntConfiguration(const string &key, int defaultValue = 0);
    bool                  SetDoubleConfiguration(const string &key, double value, ENUM_CONFIG_SCOPE scope = SCOPE_GLOBAL);
    double                GetDoubleConfiguration(const string &key, double defaultValue = 0.0);
    bool                  SetDateTimeConfiguration(const string &key, datetime value, ENUM_CONFIG_SCOPE scope = SCOPE_GLOBAL);
    datetime              GetDateTimeConfiguration(const string &key, datetime defaultValue = 0);
    
    // Array configuration methods
    bool                  SetIntArrayConfiguration(const string &key, const int values[], int count, ENUM_CONFIG_SCOPE scope = SCOPE_GLOBAL);
    int                   GetIntArrayConfiguration(const string &key, int values[], int maxCount);
    bool                  SetDoubleArrayConfiguration(const string &key, const double values[], int count, ENUM_CONFIG_SCOPE scope = SCOPE_GLOBAL);
    int                   GetDoubleArrayConfiguration(const string &key, double values[], int maxCount);
    bool                  SetStringArrayConfiguration(const string &key, const string values[], int count, ENUM_CONFIG_SCOPE scope = SCOPE_GLOBAL);
    int                   GetStringArrayConfiguration(const string &key, string values[], int maxCount);
    
    // Configuration validation
    bool                  ValidateConfiguration(const string &key, const string &value);
    bool                  ValidateAllConfigurations();
    string                GetValidationErrors();
    void                  AddValidationRule(const string &key, const string &rule);
    void                  SetConfigurationConstraints(const string &key, double minValue, double maxValue);
    void                  SetAllowedValues(const string &key, const string allowedValues[], int count);
    
    // Profile management
    string                CreateProfile(const string &profileName, const string &description);
    bool                  LoadProfile(const string &profileId);
    bool                  SaveProfile(const string &profileId);
    bool                  DeleteProfile(const string &profileId);
    bool                  SetDefaultProfile(const string &profileId);
    string                GetCurrentProfile();
    void                  ListProfiles(string profileIds[], string profileNames[], int &count);
    
    // Template management
    string                CreateTemplate(const string &templateName, const string &category);
    bool                  ApplyTemplate(const string &templateId);
    bool                  SaveAsTemplate(const string &templateName, const string &category);
    void                  ListTemplates(string templateIds[], string templateNames[], int &count);
    
    // Configuration sections
    void                  CreateSection(const string &sectionName, const string &description);
    void                  ListSections(string sections[], int &count);
    void                  GetSectionConfigurations(const string &section, string keys[], string values[], int &count);
    
    // Bulk operations
    bool                  LoadConfigurationsFromFile(const string &filePath);
    bool                  SaveConfigurationsToFile(const string &filePath);
    bool                  ImportConfigurations(const string &data, const string &format = "JSON");
    string                ExportConfigurations(const string &format = "JSON");
    void                  ResetToDefaults();
    void                  ResetSection(const string &section);
    
    // Synchronization
    void                  SynchronizeConfigurations();
    bool                  SynchronizeWithSource(const string &source);
    void                  ResolveConfigurationConflicts();
    bool                  HasPendingChanges();
    void                  CommitChanges();
    void                  RollbackChanges();
    
    // Change tracking and notifications
    void                  EnableChangeTracking(bool enable = true);
    void                  GetConfigurationHistory(const string &key, SConfigurationChangeEvent events[], int &count);
    void                  NotifyConfigurationChange(const string &key, const string &oldValue, const string &newValue);
    void                  RegisterChangeListener(const string &componentName, const string &pattern);
    void                  UnregisterChangeListener(const string &componentName);
    
    // Backup and restore
    bool                  CreateBackup(const string &backupName = "");
    bool                  RestoreFromBackup(const string &backupName);
    void                  ListBackups(string backupNames[], datetime backupDates[], int &count);
    bool                  DeleteBackup(const string &backupName);
    void                  AutoBackup();
    
    // Security and access control
    bool                  SetAccessLevel(const string &key, ENUM_CONFIG_ACCESS_LEVEL accessLevel);
    bool                  CheckAccess(const string &key, const string &user, const string &operation);
    void                  EncryptSensitiveConfigurations();
    void                  DecryptSensitiveConfigurations();
    
    // Performance and caching
    void                  EnableCaching(bool enable = true);
    void                  ClearCache();
    void                  PreloadConfigurations();
    void                  OptimizeStorage();
    
    // Diagnostics and monitoring
    void                  DiagnoseConfiguration();
    string                GetConfigurationReport();
    string                GetPerformanceReport();
    void                  MonitorConfigurationHealth();
    
    // Getters
    SConfigurationManagementStatistics GetStatistics() const { return m_statistics; }
    SConfigurationSyncStatus GetSyncStatus() const { return m_syncStatus; }
    int                   GetConfigurationCount() const { return m_configCount; }
    int                   GetProfileCount() const { return m_profileCount; }
    
    // Settings
    void                  SetSettings(const SConfigurationManagementSettings &settings);
    SConfigurationManagementSettings GetSettings() const { return m_settings; }
    
private:
    void                  InitializeSettings();
    void                  InitializeDefaultConfigurations();
    void                  InitializeDefaultProfiles();
    void                  InitializeDefaultTemplates();
    void                  UpdateStatistics();
    
    // Configuration storage helpers
    int                   FindConfigurationIndex(const string &key);
    int                   FindConfigurationIndex(const string &section, const string &key);
    SConfigurationEntry*  GetConfigurationEntry(const string &key);
    SConfigurationEntry*  GetConfigurationEntry(const string &section, const string &key);
    bool                  AddConfigurationEntry(const SConfigurationEntry &entry);
    bool                  UpdateConfigurationEntry(int index, const string &value);
    
    // Profile management helpers
    int                   FindProfileIndex(const string &profileId);
    SConfigurationProfile* GetProfile(const string &profileId);
    bool                  ValidateProfile(const SConfigurationProfile &profile);
    
    // Template management helpers
    int                   FindTemplateIndex(const string &templateId);
    SConfigurationTemplate* GetTemplate(const string &templateId);
    bool                  ValidateTemplate(const SConfigurationTemplate &template);
    
    // Validation helpers
    bool                  ValidateValueType(const string &value, ENUM_CONFIG_VALUE_TYPE type);
    bool                  ValidateValueRange(const string &value, double minValue, double maxValue);
    bool                  ValidateAllowedValues(const string &value, const string allowedValues[], int count);
    bool                  EvaluateValidationRule(const string &value, const string &rule);
    
    // Serialization helpers
    string                SerializeConfiguration(const SConfigurationEntry &entry);
    bool                  DeserializeConfiguration(const string &data, SConfigurationEntry &entry);
    string                SerializeProfile(const SConfigurationProfile &profile);
    bool                  DeserializeProfile(const string &data, SConfigurationProfile &profile);
    
    // File I/O helpers
    bool                  LoadFromFile(const string &filePath);
    bool                  SaveToFile(const string &filePath);
    string                ReadConfigurationFile(const string &filePath);
    bool                  WriteConfigurationFile(const string &filePath, const string &content);
    
    // Cache management
    void                  UpdateCache(const string &key, const string &value);
    string                GetFromCache(const string &key);
    bool                  IsCacheValid();
    void                  RefreshCache();
    
    // Change event helpers
    void                  RecordChangeEvent(const string &key, const string &oldValue, const string &newValue, const string &changeType);
    void                  ProcessChangeEvents();
    void                  NotifyChangeListeners(const SConfigurationChangeEvent &event);
    
    // Utility methods
    string                GenerateConfigurationId();
    string                GenerateProfileId();
    string                GenerateTemplateId();
    string                GetCurrentUser();
    string                FormatConfigurationKey(const string &section, const string &key);
    void                  LogConfigurationEvent(const string &event, const string &details);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CConfigurationManager::CConfigurationManager(CLogger* logger)
{
    m_logger = logger;
    m_configCount = 0;
    m_profileCount = 0;
    m_templateCount = 0;
    m_changeEventCount = 0;
    m_cacheCount = 0;
    m_cacheExpiry = 0;
    
    // Initialize structures
    ZeroMemory(m_statistics);
    ZeroMemory(m_syncStatus);
    
    InitializeSettings();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CConfigurationManager::~CConfigurationManager()
{
    Shutdown();
}

//+------------------------------------------------------------------+
//| Initialize Configuration Manager                               |
//+------------------------------------------------------------------+
bool CConfigurationManager::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Configuration Manager - Invalid logger");
        return false;
    }
    
    m_logger.Info("Initializing Configuration Manager...");
    
    // Initialize default configurations
    InitializeDefaultConfigurations();
    
    // Initialize default profiles
    InitializeDefaultProfiles();
    
    // Initialize default templates
    InitializeDefaultTemplates();
    
    // Load configurations from file if exists
    if(m_settings.configFilePath != "")
    {
        LoadFromFile(m_settings.configFilePath);
    }
    
    // Enable caching if configured
    if(m_settings.enableCaching)
    {
        EnableCaching(true);
    }
    
    // Reset statistics
    ZeroMemory(m_statistics);
    m_statistics.startTime = TimeCurrent();
    
    m_logger.Info(StringFormat("Configuration Manager initialized - Configs: %d, Profiles: %d, Templates: %d",
                              m_configCount, m_profileCount, m_templateCount));
    
    LogConfigurationEvent("MANAGER_INITIALIZED", "Configuration manager ready for operation");
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Settings                                            |
//+------------------------------------------------------------------+
void CConfigurationManager::InitializeSettings()
{
    m_settings.enableConfigManagement = true;
    m_settings.configStorageType = "FILE";
    m_settings.configFilePath = "AdvancedGridEA_Config.json";
    m_settings.backupPath = "Backups\\";
    m_settings.enableBackup = true;
    m_settings.backupRetentionDays = 30;
    m_settings.enableAutoSync = true;
    m_settings.syncIntervalMinutes = 60;
    m_settings.enableConflictResolution = true;
    m_settings.conflictResolutionStrategy = "LATEST_WINS";
    m_settings.enableValidation = true;
    m_settings.strictValidation = false;
    m_settings.validateOnLoad = true;
    m_settings.validateOnSave = true;
    m_settings.enableEncryption = false;
    m_settings.enableAccessControl = false;
    m_settings.auditConfigChanges = true;
    m_settings.enableCaching = true;
    m_settings.cacheExpiryMinutes = 30;
    m_settings.enableLazyLoading = false;
    m_settings.enableChangeNotifications = true;
    m_settings.notifyOnErrors = true;
    m_settings.enableDebugMode = false;
    m_settings.enableVerboseLogging = false;
    m_settings.logLevel = "INFO";
    m_settings.lastUpdate = TimeCurrent();
    m_settings.isValid = true;
}

//+------------------------------------------------------------------+
//| Set Configuration                                             |
//+------------------------------------------------------------------+
bool CConfigurationManager::SetConfiguration(const string &key, const string &value, ENUM_CONFIG_SCOPE scope)
{
    return SetConfiguration("", key, value, scope);
}

//+------------------------------------------------------------------+
//| Set Configuration with Section                                |
//+------------------------------------------------------------------+
bool CConfigurationManager::SetConfiguration(const string &section, const string &key, const string &value, ENUM_CONFIG_SCOPE scope)
{
    if(key == "")
    {
        m_logger.Warning("Cannot set configuration with empty key");
        return false;
    }
    
    // Find existing configuration
    int index = FindConfigurationIndex(section, key);
    string oldValue = "";
    
    if(index >= 0)
    {
        // Update existing configuration
        oldValue = m_configurations[index].stringValue;
        
        if(!UpdateConfigurationEntry(index, value))
        {
            return false;
        }
    }
    else
    {
        // Create new configuration entry
        SConfigurationEntry entry;
        ZeroMemory(entry);
        
        entry.key = key;
        entry.section = section;
        entry.valueType = CONFIG_TYPE_STRING;
        entry.scope = scope;
        entry.accessLevel = ACCESS_READ_WRITE;
        entry.stringValue = value;
        entry.isRequired = false;
        entry.isReadOnly = false;
        entry.requiresRestart = false;
        entry.isSensitive = false;
        entry.lastModified = TimeCurrent();
        entry.modifiedBy = GetCurrentUser();
        entry.changeCount = 1;
        entry.needsSync = true;
        entry.isValid = true;
        
        if(!AddConfigurationEntry(entry))
        {
            return false;
        }
    }
    
    // Update cache
    if(m_settings.enableCaching)
    {
        UpdateCache(FormatConfigurationKey(section, key), value);
    }
    
    // Record change event
    if(m_settings.auditConfigChanges)
    {
        RecordChangeEvent(FormatConfigurationKey(section, key), oldValue, value, 
                         (index >= 0) ? "UPDATE" : "CREATE");
    }
    
    // Notify change listeners
    if(m_settings.enableChangeNotifications)
    {
        NotifyConfigurationChange(FormatConfigurationKey(section, key), oldValue, value);
    }
    
    m_statistics.totalConfigurations = m_configCount;
    m_statistics.totalChanges++;
    
    LogConfigurationEvent("CONFIG_SET", 
                         StringFormat("Key: %s, Section: %s, Value: %s", 
                                    key, section, value));
    
    return true;
}

//+------------------------------------------------------------------+
//| Get Configuration                                             |
//+------------------------------------------------------------------+
string CConfigurationManager::GetConfiguration(const string &key, const string &defaultValue)
{
    return GetConfiguration("", key, defaultValue);
}

//+------------------------------------------------------------------+
//| Get Configuration with Section                                |
//+------------------------------------------------------------------+
string CConfigurationManager::GetConfiguration(const string &section, const string &key, const string &defaultValue)
{
    if(key == "")
        return defaultValue;
    
    // Check cache first
    if(m_settings.enableCaching && IsCacheValid())
    {
        string cachedValue = GetFromCache(FormatConfigurationKey(section, key));
        if(cachedValue != "")
            return cachedValue;
    }
    
    // Find configuration entry
    SConfigurationEntry* entry = GetConfigurationEntry(section, key);
    if(entry != NULL && entry.isValid)
    {
        // Update cache
        if(m_settings.enableCaching)
        {
            UpdateCache(FormatConfigurationKey(section, key), entry.stringValue);
        }
        
        return entry.stringValue;
    }
    
    return defaultValue;
}

//+------------------------------------------------------------------+
//| Set Boolean Configuration                                      |
//+------------------------------------------------------------------+
bool CConfigurationManager::SetBoolConfiguration(const string &key, bool value, ENUM_CONFIG_SCOPE scope)
{
    string stringValue = value ? "true" : "false";
    
    if(SetConfiguration(key, stringValue, scope))
    {
        // Update the value type
        int index = FindConfigurationIndex(key);
        if(index >= 0)
        {
            m_configurations[index].valueType = CONFIG_TYPE_BOOL;
            m_configurations[index].boolValue = value;
        }
        return true;
    }
    
    return false;
}

//+------------------------------------------------------------------+
//| Get Boolean Configuration                                      |
//+------------------------------------------------------------------+
bool CConfigurationManager::GetBoolConfiguration(const string &key, bool defaultValue)
{
    string value = GetConfiguration(key, defaultValue ? "true" : "false");
    return (value == "true" || value == "1" || value == "yes");
}

//+------------------------------------------------------------------+
//| Helper Methods                                                 |
//+------------------------------------------------------------------+

int CConfigurationManager::FindConfigurationIndex(const string &key)
{
    return FindConfigurationIndex("", key);
}

int CConfigurationManager::FindConfigurationIndex(const string &section, const string &key)
{
    string searchKey = FormatConfigurationKey(section, key);
    
    for(int i = 0; i < m_configCount; i++)
    {
        string entryKey = FormatConfigurationKey(m_configurations[i].section, m_configurations[i].key);
        if(entryKey == searchKey)
            return i;
    }
    
    return -1;
}

SConfigurationEntry* CConfigurationManager::GetConfigurationEntry(const string &key)
{
    return GetConfigurationEntry("", key);
}

SConfigurationEntry* CConfigurationManager::GetConfigurationEntry(const string &section, const string &key)
{
    int index = FindConfigurationIndex(section, key);
    if(index >= 0)
        return &m_configurations[index];
    
    return NULL;
}

bool CConfigurationManager::AddConfigurationEntry(const SConfigurationEntry &entry)
{
    if(m_configCount >= 1000)
    {
        m_logger.Error("Maximum configuration entries reached");
        return false;
    }
    
    m_configurations[m_configCount] = entry;
    m_configCount++;
    
    return true;
}

bool CConfigurationManager::UpdateConfigurationEntry(int index, const string &value)
{
    if(index < 0 || index >= m_configCount)
        return false;
    
    m_configurations[index].previousValue = m_configurations[index].stringValue;
    m_configurations[index].stringValue = value;
    m_configurations[index].lastModified = TimeCurrent();
    m_configurations[index].modifiedBy = GetCurrentUser();
    m_configurations[index].changeCount++;
    m_configurations[index].needsSync = true;
    
    return true;
}

string CConfigurationManager::FormatConfigurationKey(const string &section, const string &key)
{
    if(section == "")
        return key;
    else
        return section + "." + key;
}

string CConfigurationManager::GetCurrentUser()
{
    return "SYSTEM"; // Simplified - would get actual user in real implementation
}

void CConfigurationManager::UpdateCache(const string &key, const string &value)
{
    // Find existing cache entry
    for(int i = 0; i < m_cacheCount; i++)
    {
        if(m_configCache[i][0] == key)
        {
            m_configCache[i][1] = value;
            return;
        }
    }
    
    // Add new cache entry
    if(m_cacheCount < 1000)
    {
        m_configCache[m_cacheCount][0] = key;
        m_configCache[m_cacheCount][1] = value;
        m_cacheCount++;
    }
}

string CConfigurationManager::GetFromCache(const string &key)
{
    for(int i = 0; i < m_cacheCount; i++)
    {
        if(m_configCache[i][0] == key)
            return m_configCache[i][1];
    }
    
    return "";
}

bool CConfigurationManager::IsCacheValid()
{
    return (m_cacheExpiry == 0 || TimeCurrent() < m_cacheExpiry);
}

void CConfigurationManager::RecordChangeEvent(const string &key, const string &oldValue, const string &newValue, const string &changeType)
{
    if(m_changeEventCount >= 500)
        return; // Prevent overflow
    
    SConfigurationChangeEvent event;
    ZeroMemory(event);
    
    event.eventId = StringFormat("CHG_%d_%d", TimeCurrent(), m_changeEventCount);
    event.configKey = key;
    event.oldValue = oldValue;
    event.newValue = newValue;
    event.changeType = changeType;
    event.timestamp = TimeCurrent();
    event.changedBy = GetCurrentUser();
    event.sourceComponent = "ConfigurationManager";
    event.isValid = true;
    
    m_changeEvents[m_changeEventCount] = event;
    m_changeEventCount++;
}

void CConfigurationManager::NotifyConfigurationChange(const string &key, const string &oldValue, const string &newValue)
{
    // This would notify registered listeners about configuration changes
    LogConfigurationEvent("CONFIG_CHANGED", 
                         StringFormat("Key: %s, Old: %s, New: %s", key, oldValue, newValue));
}

void CConfigurationManager::LogConfigurationEvent(const string &event, const string &details)
{
    if(m_logger != NULL)
    {
        m_logger.Debug(StringFormat("[CONFIG] %s: %s", event, details));
    }
}

void CConfigurationManager::UpdateStatistics()
{
    m_statistics.lastUpdate = TimeCurrent();
    m_statistics.totalConfigurations = m_configCount;
    m_statistics.activeConfigurations = m_configCount; // Simplified
    m_statistics.totalProfiles = m_profileCount;
    m_statistics.isValid = true;
}

void CConfigurationManager::SetSettings(const SConfigurationManagementSettings &settings)
{
    m_settings = settings;
    if(m_logger != NULL)
        m_logger.Info("Configuration manager settings updated");
}

#endif // CONFIGURATION_MANAGER_MQH
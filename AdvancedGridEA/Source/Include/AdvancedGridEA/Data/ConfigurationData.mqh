//+------------------------------------------------------------------+
//|                                ConfigurationData.mqh           |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Configuration management data structures and definitions        |
//+------------------------------------------------------------------+

#ifndef CONFIGURATION_DATA_MQH
#define CONFIGURATION_DATA_MQH

//+------------------------------------------------------------------+
//| Configuration Value Type Enumeration                           |
//+------------------------------------------------------------------+
enum ENUM_CONFIG_VALUE_TYPE
{
    CONFIG_TYPE_BOOL,               // Boolean value
    CONFIG_TYPE_INT,                // Integer value
    CONFIG_TYPE_DOUBLE,             // Double value
    CONFIG_TYPE_STRING,             // String value
    CONFIG_TYPE_DATETIME,           // DateTime value
    CONFIG_TYPE_ENUM,               // Enumeration value
    CONFIG_TYPE_ARRAY_INT,          // Integer array
    CONFIG_TYPE_ARRAY_DOUBLE,       // Double array
    CONFIG_TYPE_ARRAY_STRING,       // String array
    CONFIG_TYPE_OBJECT              // Complex object
};

//+------------------------------------------------------------------+
//| Configuration Scope Enumeration                                |
//+------------------------------------------------------------------+
enum ENUM_CONFIG_SCOPE
{
    SCOPE_GLOBAL,                   // Global system configuration
    SCOPE_COMPONENT,                // Component-specific configuration
    SCOPE_USER,                     // User-specific configuration
    SCOPE_SESSION,                  // Session-specific configuration
    SCOPE_TEMPORARY                 // Temporary configuration
};

//+------------------------------------------------------------------+
//| Configuration Access Level Enumeration                         |
//+------------------------------------------------------------------+
enum ENUM_CONFIG_ACCESS_LEVEL
{
    ACCESS_READ_ONLY,               // Read-only access
    ACCESS_READ_WRITE,              // Read-write access
    ACCESS_ADMIN_ONLY,              // Administrator only
    ACCESS_SYSTEM_ONLY              // System internal only
};

//+------------------------------------------------------------------+
//| Configuration Entry                                            |
//+------------------------------------------------------------------+
struct SConfigurationEntry
{
    string                key;                  // Configuration key
    string                section;              // Configuration section
    string                description;          // Description of the setting
    ENUM_CONFIG_VALUE_TYPE valueType;          // Value type
    ENUM_CONFIG_SCOPE     scope;                // Configuration scope
    ENUM_CONFIG_ACCESS_LEVEL accessLevel;      // Access level
    
    // Value storage
    string                stringValue;          // String representation
    double                doubleValue;          // Double value
    int                   intValue;             // Integer value
    bool                  boolValue;            // Boolean value
    datetime              datetimeValue;        // DateTime value
    
    // Array values
    int                   intArray[100];        // Integer array
    double                doubleArray[100];     // Double array
    string                stringArray[100];     // String array
    int                   arraySize;            // Array size
    
    // Validation
    bool                  hasValidation;        // Has validation rules
    string                validationRule;       // Validation rule expression
    double                minValue;             // Minimum value (for numeric)
    double                maxValue;             // Maximum value (for numeric)
    string                allowedValues[50];    // Allowed values (for enum)
    int                   allowedValueCount;    // Number of allowed values
    
    // Default values
    string                defaultStringValue;   // Default string value
    double                defaultDoubleValue;   // Default double value
    int                   defaultIntValue;      // Default integer value
    bool                  defaultBoolValue;     // Default boolean value
    
    // Metadata
    bool                  isRequired;           // Required setting
    bool                  isReadOnly;           // Read-only setting
    bool                  requiresRestart;      // Requires system restart
    bool                  isSensitive;          // Sensitive data (passwords, etc.)
    string                category;             // Configuration category
    string                tags;                 // Tags for grouping
    
    // Change tracking
    datetime              lastModified;         // Last modification time
    string                modifiedBy;           // Modified by user/component
    string                previousValue;        // Previous value
    int                   changeCount;          // Number of changes
    
    // Synchronization
    bool                  needsSync;            // Needs synchronization
    datetime              lastSynced;           // Last synchronization time
    
    bool                  isValid;              // Entry validity flag
};

//+------------------------------------------------------------------+
//| Configuration Profile                                          |
//+------------------------------------------------------------------+
struct SConfigurationProfile
{
    string                profileId;            // Unique profile ID
    string                profileName;          // Profile name
    string                description;          // Profile description
    string                version;              // Profile version
    
    // Profile metadata
    string                author;               // Profile author
    datetime              createdTime;          // Creation time
    datetime              lastModified;         // Last modification time
    bool                  isDefault;            // Default profile
    bool                  isReadOnly;           // Read-only profile
    
    // Configuration entries
    string                configKeys[500];      // Configuration keys in profile
    int                   configCount;          // Number of configurations
    
    // Dependencies
    string                dependencies[20];     // Profile dependencies
    int                   dependencyCount;      // Number of dependencies
    
    // Validation
    bool                  isValid;              // Profile validity
    string                validationErrors;     // Validation error messages
    
    // Usage statistics
    int                   usageCount;           // Usage count
    datetime              lastUsed;             // Last used time
    
    bool                  isActive;             // Profile active
};

//+------------------------------------------------------------------+
//| Configuration Template                                         |
//+------------------------------------------------------------------+
struct SConfigurationTemplate
{
    string                templateId;           // Unique template ID
    string                templateName;         // Template name
    string                description;          // Template description
    string                category;             // Template category
    
    // Template structure
    string                sections[50];         // Configuration sections
    int                   sectionCount;         // Number of sections
    string                requiredKeys[200];    // Required configuration keys
    int                   requiredKeyCount;     // Number of required keys
    
    // Default values
    SConfigurationEntry  defaultEntries[200];  // Default configuration entries
    int                   defaultEntryCount;    // Number of default entries
    
    // Validation rules
    string                validationRules[100]; // Validation rules
    int                   validationRuleCount;  // Number of validation rules
    
    // Metadata
    string                version;              // Template version
    string                author;               // Template author
    datetime              createdTime;          // Creation time
    datetime              lastModified;         // Last modification time
    
    bool                  isValid;              // Template validity
};

//+------------------------------------------------------------------+
//| Configuration Change Event                                     |
//+------------------------------------------------------------------+
struct SConfigurationChangeEvent
{
    string                eventId;              // Unique event ID
    string                configKey;            // Configuration key changed
    string                section;              // Configuration section
    ENUM_CONFIG_SCOPE    scope;                // Configuration scope
    
    // Change details
    string                oldValue;             // Old value
    string                newValue;             // New value
    string                changeType;           // Change type (CREATE, UPDATE, DELETE)
    string                changeReason;         // Reason for change
    
    // Event metadata
    datetime              timestamp;            // Event timestamp
    string                changedBy;            // Changed by user/component
    string                sourceComponent;      // Source component
    
    // Impact assessment
    bool                  requiresRestart;      // Requires system restart
    bool                  affectsOtherComponents; // Affects other components
    string                affectedComponents[20]; // List of affected components
    int                   affectedComponentCount; // Number of affected components
    
    // Notification
    bool                  notificationSent;     // Notification sent
    datetime              notificationTime;     // Notification time
    
    bool                  isValid;              // Event validity
};

//+------------------------------------------------------------------+
//| Configuration Synchronization Status                          |
//+------------------------------------------------------------------+
struct SConfigurationSyncStatus
{
    string                syncId;               // Synchronization ID
    datetime              lastSyncTime;         // Last synchronization time
    datetime              nextSyncTime;         // Next synchronization time
    
    // Sync statistics
    int                   totalConfigs;         // Total configurations
    int                   syncedConfigs;        // Successfully synced
    int                   failedConfigs;        // Failed to sync
    int                   conflictConfigs;      // Conflicted configurations
    
    // Sync details
    string                syncSource;           // Synchronization source
    string                syncTarget;           // Synchronization target
    string                syncMethod;           // Synchronization method
    
    // Status
    bool                  isSyncing;            // Currently syncing
    bool                  hasErrors;            // Has synchronization errors
    string                errorMessage;         // Error message
    
    // Performance
    double                syncDuration;         // Sync duration (seconds)
    double                averageSyncTime;      // Average sync time
    
    bool                  isValid;              // Status validity
};

//+------------------------------------------------------------------+
//| Configuration Management Settings                              |
//+------------------------------------------------------------------+
struct SConfigurationManagementSettings
{
    bool                  enableConfigManagement; // Enable configuration management
    
    // Storage settings
    string                configStorageType;    // Storage type (FILE, DATABASE, REGISTRY)
    string                configFilePath;       // Configuration file path
    string                backupPath;           // Backup file path
    bool                  enableBackup;         // Enable automatic backup
    int                   backupRetentionDays;  // Backup retention period
    
    // Synchronization settings
    bool                  enableAutoSync;       // Enable automatic synchronization
    int                   syncIntervalMinutes;  // Synchronization interval
    bool                  enableConflictResolution; // Enable conflict resolution
    string                conflictResolutionStrategy; // Conflict resolution strategy
    
    // Validation settings
    bool                  enableValidation;     // Enable configuration validation
    bool                  strictValidation;     // Strict validation mode
    bool                  validateOnLoad;       // Validate on configuration load
    bool                  validateOnSave;       // Validate on configuration save
    
    // Security settings
    bool                  enableEncryption;     // Enable configuration encryption
    string                encryptionKey;        // Encryption key
    bool                  enableAccessControl;  // Enable access control
    bool                  auditConfigChanges;   // Audit configuration changes
    
    // Performance settings
    bool                  enableCaching;        // Enable configuration caching
    int                   cacheExpiryMinutes;   // Cache expiry time
    bool                  enableLazyLoading;    // Enable lazy loading
    
    // Notification settings
    bool                  enableChangeNotifications; // Enable change notifications
    bool                  notifyOnErrors;       // Notify on errors
    string                notificationChannels[10]; // Notification channels
    int                   notificationChannelCount; // Number of channels
    
    // Debugging settings
    bool                  enableDebugMode;      // Enable debug mode
    bool                  enableVerboseLogging; // Enable verbose logging
    string                logLevel;             // Log level
    
    datetime              lastUpdate;           // Last update time
    bool                  isValid;              // Settings validity
};

//+------------------------------------------------------------------+
//| Configuration Management Statistics                            |
//+------------------------------------------------------------------+
struct SConfigurationManagementStatistics
{
    // Configuration statistics
    int                   totalConfigurations;  // Total configurations
    int                   activeConfigurations; // Active configurations
    int                   defaultConfigurations; // Default configurations
    int                   customConfigurations; // Custom configurations
    
    // Profile statistics
    int                   totalProfiles;        // Total profiles
    int                   activeProfiles;       // Active profiles
    int                   defaultProfiles;      // Default profiles
    
    // Change statistics
    int                   totalChanges;         // Total configuration changes
    int                   changesLastHour;      // Changes in last hour
    int                   changesLastDay;       // Changes in last day
    int                   changesLastWeek;      // Changes in last week
    
    // Synchronization statistics
    int                   totalSyncs;           // Total synchronizations
    int                   successfulSyncs;      // Successful synchronizations
    int                   failedSyncs;          // Failed synchronizations
    double                averageSyncTime;      // Average sync time
    
    // Validation statistics
    int                   validationChecks;     // Total validation checks
    int                   validationErrors;     // Validation errors
    int                   validationWarnings;   // Validation warnings
    
    // Performance statistics
    double                averageLoadTime;      // Average load time
    double                averageSaveTime;      // Average save time
    int                   cacheHits;            // Cache hits
    int                   cacheMisses;          // Cache misses
    
    // Error statistics
    int                   totalErrors;          // Total errors
    int                   loadErrors;           // Load errors
    int                   saveErrors;           // Save errors
    int                   syncErrors;           // Synchronization errors
    
    datetime              lastUpdate;           // Last update time
    datetime              startTime;            // Statistics start time
    bool                  isValid;              // Statistics validity
};

#endif // CONFIGURATION_DATA_MQH
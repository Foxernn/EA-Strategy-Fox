//+------------------------------------------------------------------+
//|                                DeploymentData.mqh              |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Deployment and installation system data structures              |
//+------------------------------------------------------------------+

#ifndef DEPLOYMENT_DATA_MQH
#define DEPLOYMENT_DATA_MQH

//+------------------------------------------------------------------+
//| Deployment Status Enumeration                                  |
//+------------------------------------------------------------------+
enum ENUM_DEPLOYMENT_STATUS
{
    DEPLOY_NOT_STARTED,             // Deployment not started
    DEPLOY_PREPARING,               // Preparing deployment
    DEPLOY_DOWNLOADING,             // Downloading components
    DEPLOY_INSTALLING,              // Installing components
    DEPLOY_CONFIGURING,             // Configuring system
    DEPLOY_TESTING,                 // Testing deployment
    DEPLOY_FINALIZING,              // Finalizing deployment
    DEPLOY_COMPLETED,               // Deployment completed
    DEPLOY_FAILED,                  // Deployment failed
    DEPLOY_ROLLED_BACK,             // Deployment rolled back
    DEPLOY_CANCELLED                // Deployment cancelled
};

//+------------------------------------------------------------------+
//| Installation Type Enumeration                                  |
//+------------------------------------------------------------------+
enum ENUM_INSTALLATION_TYPE
{
    INSTALL_FRESH,                  // Fresh installation
    INSTALL_UPDATE,                 // Update existing installation
    INSTALL_REPAIR,                 // Repair installation
    INSTALL_UNINSTALL,              // Uninstall
    INSTALL_ROLLBACK                // Rollback to previous version
};

//+------------------------------------------------------------------+
//| Environment Type Enumeration                                   |
//+------------------------------------------------------------------+
enum ENUM_ENVIRONMENT_TYPE
{
    ENV_DEVELOPMENT,                // Development environment
    ENV_TESTING,                    // Testing environment
    ENV_STAGING,                    // Staging environment
    ENV_PRODUCTION,                 // Production environment
    ENV_DEMO                        // Demo environment
};

//+------------------------------------------------------------------+
//| Deployment Package                                             |
//+------------------------------------------------------------------+
struct SDeploymentPackage
{
    string                packageId;            // Unique package ID
    string                packageName;          // Package name
    string                version;              // Package version
    string                description;          // Package description
    
    // Package metadata
    string                author;               // Package author
    string                vendor;               // Package vendor
    datetime              buildDate;            // Build date
    string                buildNumber;          // Build number
    string                releaseNotes;         // Release notes
    
    // Package contents
    string                files[200];           // Package files
    int                   fileCount;            // Number of files
    string                dependencies[50];     // Package dependencies
    int                   dependencyCount;      // Number of dependencies
    
    // Installation requirements
    string                minMT4Version;        // Minimum MT4 version
    string                minMT5Version;        // Minimum MT5 version
    string                requiredLibraries[20]; // Required libraries
    int                   requiredLibraryCount; // Number of required libraries
    double                minDiskSpace;         // Minimum disk space (MB)
    double                minMemory;            // Minimum memory (MB)
    
    // Package integrity
    string                packageHash;          // Package hash
    string                signature;            // Digital signature
    bool                  isVerified;           // Package verified
    
    // Installation paths
    string                installPath;          // Installation path
    string                dataPath;             // Data path
    string                configPath;           // Configuration path
    string                logPath;              // Log path
    
    datetime              createdTime;          // Creation time
    bool                  isValid;              // Package validity
};

//+------------------------------------------------------------------+
//| Installation Configuration                                      |
//+------------------------------------------------------------------+
struct SInstallationConfig
{
    ENUM_INSTALLATION_TYPE installationType;   // Installation type
    ENUM_ENVIRONMENT_TYPE environmentType;     // Environment type
    
    // Installation paths
    string                basePath;             // Base installation path
    string                dataPath;             // Data directory path
    string                configPath;           // Configuration path
    string                logPath;              // Log directory path
    string                backupPath;           // Backup directory path
    string                tempPath;             // Temporary directory path
    
    // Installation options
    bool                  createDirectories;    // Create directories
    bool                  overwriteExisting;    // Overwrite existing files
    bool                  backupExisting;       // Backup existing files
    bool                  validateIntegrity;    // Validate file integrity
    bool                  runPostInstallTests;  // Run post-install tests
    
    // Service configuration
    bool                  installAsService;     // Install as Windows service
    string                serviceName;          // Service name
    string                serviceDisplayName;   // Service display name
    string                serviceDescription;   // Service description
    bool                  autoStartService;     // Auto-start service
    
    // User configuration
    string                runAsUser;            // Run as user
    string                userGroup;            // User group
    bool                  createUser;           // Create user if not exists
    
    // Security settings
    bool                  enableSecurity;       // Enable security features
    bool                  encryptConfig;        // Encrypt configuration
    bool                  requireAuthentication; // Require authentication
    string                certificatePath;      // Certificate path
    
    // Network configuration
    bool                  configureFirewall;    // Configure firewall
    string                allowedPorts[20];     // Allowed ports
    int                   allowedPortCount;     // Number of allowed ports
    
    // Database configuration
    bool                  setupDatabase;        // Setup database
    string                databaseType;         // Database type
    string                databaseHost;         // Database host
    int                   databasePort;         // Database port
    string                databaseName;         // Database name
    string                databaseUser;         // Database user
    string                databasePassword;     // Database password
    
    datetime              lastUpdate;           // Last update time
    bool                  isValid;              // Configuration validity
};

//+------------------------------------------------------------------+
//| Deployment Environment                                         |
//+------------------------------------------------------------------+
struct SDeploymentEnvironment
{
    string                environmentId;        // Environment ID
    string                environmentName;      // Environment name
    ENUM_ENVIRONMENT_TYPE environmentType;     // Environment type
    string                description;          // Environment description
    
    // Environment configuration
    string                targetPlatform;       // Target platform
    string                operatingSystem;      // Operating system
    string                architecture;         // System architecture
    string                brokerName;           // Broker name
    string                accountType;          // Account type
    
    // System requirements
    double                minCpuSpeed;          // Minimum CPU speed (GHz)
    double                minMemory;            // Minimum memory (GB)
    double                minDiskSpace;         // Minimum disk space (GB)
    string                requiredSoftware[20]; // Required software
    int                   requiredSoftwareCount; // Number of required software
    
    // Network configuration
    string                networkConfig;        // Network configuration
    string                proxySettings;        // Proxy settings
    string                firewallRules[20];    // Firewall rules
    int                   firewallRuleCount;    // Number of firewall rules
    
    // Environment variables
    string                envVariables[50][2];  // Environment variables [name, value]
    int                   envVariableCount;     // Number of environment variables
    
    // Deployment settings
    string                deploymentPath;       // Deployment path
    string                configurationFile;    // Configuration file
    bool                  enableLogging;        // Enable logging
    string                logLevel;             // Log level
    
    // Monitoring settings
    bool                  enableMonitoring;     // Enable monitoring
    string                monitoringEndpoint;   // Monitoring endpoint
    int                   healthCheckInterval;  // Health check interval
    
    datetime              createdTime;          // Creation time
    datetime              lastDeployment;       // Last deployment time
    bool                  isActive;             // Environment active
    bool                  isValid;              // Environment validity
};

//+------------------------------------------------------------------+
//| Deployment Step                                               |
//+------------------------------------------------------------------+
struct SDeploymentStep
{
    string                stepId;               // Step ID
    string                stepName;             // Step name
    string                description;          // Step description
    int                   stepOrder;            // Step execution order
    
    // Step configuration
    string                stepType;             // Step type
    string                command;              // Command to execute
    string                parameters;           // Command parameters
    string                workingDirectory;     // Working directory
    
    // Dependencies
    string                dependsOn[10];        // Dependent steps
    int                   dependencyCount;      // Number of dependencies
    bool                  canRunInParallel;     // Can run in parallel
    
    // Execution settings
    double                timeoutSeconds;       // Execution timeout
    int                   retryCount;           // Retry count on failure
    double                retryDelay;           // Retry delay (seconds)
    bool                  continueOnError;      // Continue on error
    
    // Validation
    string                successCriteria;      // Success criteria
    string                validationCommand;    // Validation command
    
    // Status
    ENUM_DEPLOYMENT_STATUS status;             // Step status
    datetime              startTime;            // Step start time
    datetime              endTime;              // Step end time
    double                executionTime;        // Execution time (seconds)
    string                output;               // Step output
    string                errorMessage;         // Error message
    
    bool                  isValid;              // Step validity
};

//+------------------------------------------------------------------+
//| Deployment Plan                                               |
//+------------------------------------------------------------------+
struct SDeploymentPlan
{
    string                planId;               // Plan ID
    string                planName;             // Plan name
    string                description;          // Plan description
    string                version;              // Plan version
    
    // Plan metadata
    string                targetEnvironment;    // Target environment
    string                packageId;            // Package to deploy
    string                author;               // Plan author
    datetime              createdTime;          // Creation time
    datetime              lastModified;         // Last modification time
    
    // Deployment steps
    SDeploymentStep      steps[100];           // Deployment steps
    int                   stepCount;            // Number of steps
    
    // Rollback plan
    SDeploymentStep      rollbackSteps[50];    // Rollback steps
    int                   rollbackStepCount;    // Number of rollback steps
    bool                  enableRollback;       // Enable automatic rollback
    
    // Execution settings
    bool                  enableParallelExecution; // Enable parallel execution
    int                   maxParallelSteps;     // Maximum parallel steps
    double                totalTimeout;         // Total timeout (seconds)
    bool                  stopOnFirstError;     // Stop on first error
    
    // Validation settings
    bool                  enablePreValidation;  // Enable pre-validation
    bool                  enablePostValidation; // Enable post-validation
    string                validationScript;     // Validation script
    
    // Notification settings
    bool                  enableNotifications;  // Enable notifications
    string                notificationChannels[10]; // Notification channels
    int                   notificationChannelCount; // Number of channels
    
    // Status
    ENUM_DEPLOYMENT_STATUS status;             // Plan status
    datetime              startTime;            // Execution start time
    datetime              endTime;              // Execution end time
    double                totalExecutionTime;   // Total execution time
    int                   completedSteps;       // Completed steps
    int                   failedSteps;          // Failed steps
    
    bool                  isValid;              // Plan validity
};

//+------------------------------------------------------------------+
//| Deployment History                                             |
//+------------------------------------------------------------------+
struct SDeploymentHistory
{
    string                deploymentId;         // Deployment ID
    string                planId;               // Plan ID
    string                packageId;            // Package ID
    string                environmentId;        // Environment ID
    
    // Deployment details
    ENUM_DEPLOYMENT_STATUS status;             // Deployment status
    ENUM_INSTALLATION_TYPE installationType;   // Installation type
    string                version;              // Deployed version
    string                previousVersion;      // Previous version
    
    // Timing
    datetime              startTime;            // Start time
    datetime              endTime;              // End time
    double                totalTime;            // Total time (seconds)
    
    // Results
    bool                  wasSuccessful;        // Deployment successful
    string                errorMessage;         // Error message
    int                   completedSteps;       // Completed steps
    int                   totalSteps;           // Total steps
    
    // User information
    string                deployedBy;           // Deployed by user
    string                approvedBy;           // Approved by user
    string                deploymentReason;     // Deployment reason
    
    // Rollback information
    bool                  wasRolledBack;        // Was rolled back
    datetime              rollbackTime;         // Rollback time
    string                rollbackReason;       // Rollback reason
    
    // Artifacts
    string                logFile;              // Log file path
    string                reportFile;           // Report file path
    string                backupLocation;       // Backup location
    
    bool                  isValid;              // History validity
};

//+------------------------------------------------------------------+
//| Deployment Statistics                                          |
//+------------------------------------------------------------------+
struct SDeploymentStatistics
{
    // Deployment counts
    int                   totalDeployments;     // Total deployments
    int                   successfulDeployments; // Successful deployments
    int                   failedDeployments;    // Failed deployments
    int                   rolledBackDeployments; // Rolled back deployments
    
    // Deployment types
    int                   freshInstalls;        // Fresh installations
    int                   updates;              // Updates
    int                   repairs;              // Repairs
    int                   uninstalls;           // Uninstalls
    
    // Environment statistics
    int                   productionDeployments; // Production deployments
    int                   stagingDeployments;   // Staging deployments
    int                   testingDeployments;   // Testing deployments
    int                   developmentDeployments; // Development deployments
    
    // Performance statistics
    double                averageDeploymentTime; // Average deployment time
    double                fastestDeployment;    // Fastest deployment time
    double                slowestDeployment;    // Slowest deployment time
    double                successRate;          // Success rate (%)
    
    // Error statistics
    int                   timeoutErrors;        // Timeout errors
    int                   dependencyErrors;     // Dependency errors
    int                   configurationErrors;  // Configuration errors
    int                   networkErrors;        // Network errors
    int                   permissionErrors;     // Permission errors
    
    // Recent activity
    datetime              lastDeployment;       // Last deployment time
    datetime              lastSuccessfulDeployment; // Last successful deployment
    datetime              lastFailedDeployment; // Last failed deployment
    
    datetime              statisticsStartTime;  // Statistics start time
    datetime              lastUpdate;           // Last update time
    bool                  isValid;              // Statistics validity
};

#endif // DEPLOYMENT_DATA_MQH
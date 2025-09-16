//+------------------------------------------------------------------+
//|                              DeploymentManager.mqh             |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Automated deployment system with installation and environment setup |
//+------------------------------------------------------------------+

#ifndef DEPLOYMENT_MANAGER_MQH
#define DEPLOYMENT_MANAGER_MQH

#include "..\Data\DeploymentData.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Deployment Manager Class                                       |
//+------------------------------------------------------------------+
class CDeploymentManager
{
private:
    CLogger*              m_logger;
    SInstallationConfig  m_installConfig;
    SDeploymentStatistics m_statistics;
    
    // Deployment packages
    SDeploymentPackage   m_packages[50];
    int                   m_packageCount;
    
    // Deployment environments
    SDeploymentEnvironment m_environments[20];
    int                   m_environmentCount;
    
    // Deployment plans
    SDeploymentPlan      m_plans[30];
    int                   m_planCount;
    
    // Deployment history
    SDeploymentHistory   m_history[200];
    int                   m_historyCount;
    
    // Current deployment state
    string                m_currentDeploymentId;
    ENUM_DEPLOYMENT_STATUS m_currentStatus;
    datetime              m_deploymentStartTime;
    
public:
                         CDeploymentManager(CLogger* logger);
                        ~CDeploymentManager();
    
    bool                  Initialize();
    void                  Update();
    void                  Shutdown();
    
    // Package management
    string                CreatePackage(const string &packageName, const string &version, const string &description);
    bool                  AddFileToPackage(const string &packageId, const string &filePath);
    bool                  AddDependencyToPackage(const string &packageId, const string &dependency);
    bool                  ValidatePackage(const string &packageId);
    bool                  SignPackage(const string &packageId, const string &certificatePath);
    bool                  VerifyPackage(const string &packageId);
    
    // Environment management
    string                CreateEnvironment(const string &environmentName, ENUM_ENVIRONMENT_TYPE envType);
    bool                  ConfigureEnvironment(const string &environmentId, const SDeploymentEnvironment &config);
    bool                  ValidateEnvironment(const string &environmentId);
    bool                  PrepareEnvironment(const string &environmentId);
    
    // Deployment plan management
    string                CreateDeploymentPlan(const string &planName, const string &packageId, const string &environmentId);
    bool                  AddStepToPlan(const string &planId, const SDeploymentStep &step);
    bool                  ValidateDeploymentPlan(const string &planId);
    bool                  OptimizeDeploymentPlan(const string &planId);
    
    // Deployment execution
    string                StartDeployment(const string &planId, const string &deployedBy);
    bool                  PauseDeployment(const string &deploymentId);
    bool                  ResumeDeployment(const string &deploymentId);
    bool                  CancelDeployment(const string &deploymentId);
    bool                  RollbackDeployment(const string &deploymentId);
    
    // Installation operations
    bool                  PerformFreshInstall(const string &packageId, const string &environmentId);
    bool                  PerformUpdate(const string &packageId, const string &environmentId);
    bool                  PerformRepair(const string &packageId, const string &environmentId);
    bool                  PerformUninstall(const string &packageId, const string &environmentId);
    
    // Step execution
    bool                  ExecuteDeploymentStep(const SDeploymentStep &step);
    bool                  ExecuteCommand(const string &command, const string &parameters, const string &workingDir);
    bool                  CopyFiles(const string &sourcePattern, const string &destinationPath);
    bool                  CreateDirectories(const string &directoryPath);
    bool                  SetPermissions(const string &path, const string &permissions);
    bool                  RegisterService(const string &serviceName, const string &executablePath);
    
    // Pre and post deployment operations
    bool                  RunPreDeploymentChecks(const string &environmentId);
    bool                  RunPostDeploymentTests(const string &environmentId);
    bool                  ValidateDeployment(const string &deploymentId);
    bool                  CreateBackup(const string &environmentId);
    bool                  RestoreFromBackup(const string &backupPath, const string &environmentId);
    
    // Dependency management
    bool                  ResolveDependencies(const string &packageId);
    bool                  InstallDependencies(const string &packageId, const string &environmentId);
    bool                  ValidateDependencies(const string &packageId, const string &environmentId);
    bool                  UpdateDependencies(const string &packageId, const string &environmentId);
    
    // Configuration management
    bool                  ApplyConfiguration(const string &environmentId, const string &configFile);
    bool                  UpdateConfiguration(const string &environmentId, const string &key, const string &value);
    bool                  ValidateConfiguration(const string &environmentId);
    bool                  BackupConfiguration(const string &environmentId);
    bool                  RestoreConfiguration(const string &environmentId, const string &backupPath);
    
    // System integration
    bool                  ConfigureDatabase(const string &environmentId);
    bool                  ConfigureNetwork(const string &environmentId);
    bool                  ConfigureFirewall(const string &environmentId);
    bool                  ConfigureSecurity(const string &environmentId);
    bool                  ConfigureLogging(const string &environmentId);
    bool                  ConfigureMonitoring(const string &environmentId);
    
    // Health checks and validation
    bool                  PerformHealthCheck(const string &environmentId);
    bool                  ValidateSystemRequirements(const string &environmentId);
    bool                  CheckDiskSpace(const string &path, double requiredSpaceMB);
    bool                  CheckMemory(double requiredMemoryMB);
    bool                  CheckNetworkConnectivity(const string &host, int port);
    bool                  CheckServiceStatus(const string &serviceName);
    
    // Rollback operations
    bool                  CreateRollbackPlan(const string &deploymentId);
    bool                  ExecuteRollback(const string &deploymentId);
    bool                  ValidateRollback(const string &deploymentId);
    
    // Monitoring and reporting
    void                  MonitorDeploymentProgress();
    string                GetDeploymentStatus(const string &deploymentId);
    string                GenerateDeploymentReport(const string &deploymentId);
    string                GenerateEnvironmentReport(const string &environmentId);
    string                GeneratePackageReport(const string &packageId);
    
    // Notification and alerting
    void                  SendDeploymentNotification(const string &deploymentId, const string &message);
    void                  SendDeploymentAlert(const string &deploymentId, const string &alertMessage);
    void                  NotifyDeploymentCompletion(const string &deploymentId, bool success);
    void                  NotifyDeploymentFailure(const string &deploymentId, const string &error);
    
    // Cleanup and maintenance
    void                  CleanupTempFiles();
    void                  ArchiveOldDeployments(int retentionDays = 90);
    void                  CleanupFailedDeployments();
    void                  OptimizeDeploymentStorage();
    
    // Import and export
    bool                  ExportPackage(const string &packageId, const string &exportPath);
    bool                  ImportPackage(const string &packagePath);
    bool                  ExportEnvironment(const string &environmentId, const string &exportPath);
    bool                  ImportEnvironment(const string &environmentPath);
    bool                  ExportDeploymentPlan(const string &planId, const string &exportPath);
    bool                  ImportDeploymentPlan(const string &planPath);
    
    // Getters
    SDeploymentStatistics GetStatistics() const { return m_statistics; }
    int                   GetPackageCount() const { return m_packageCount; }
    int                   GetEnvironmentCount() const { return m_environmentCount; }
    int                   GetPlanCount() const { return m_planCount; }
    string                GetCurrentDeploymentId() const { return m_currentDeploymentId; }
    ENUM_DEPLOYMENT_STATUS GetCurrentStatus() const { return m_currentStatus; }
    
    // Configuration
    void                  SetInstallationConfig(const SInstallationConfig &config);
    SInstallationConfig  GetInstallationConfig() const { return m_installConfig; }
    
private:
    void                  InitializeInstallationConfig();
    void                  InitializeDefaultEnvironments();
    void                  UpdateStatistics();
    
    // Package management helpers
    int                   FindPackageIndex(const string &packageId);
    SDeploymentPackage*  GetPackage(const string &packageId);
    bool                  ValidatePackageIntegrity(const SDeploymentPackage &package);
    string                CalculatePackageHash(const SDeploymentPackage &package);
    
    // Environment management helpers
    int                   FindEnvironmentIndex(const string &environmentId);
    SDeploymentEnvironment* GetEnvironment(const string &environmentId);
    bool                  IsEnvironmentReady(const string &environmentId);
    
    // Plan management helpers
    int                   FindPlanIndex(const string &planId);
    SDeploymentPlan*     GetPlan(const string &planId);
    bool                  ValidatePlanSteps(const SDeploymentPlan &plan);
    void                  OptimizePlanExecution(SDeploymentPlan &plan);
    
    // Deployment execution helpers
    void                  UpdateDeploymentStatus(const string &deploymentId, ENUM_DEPLOYMENT_STATUS status);
    void                  RecordDeploymentHistory(const string &deploymentId, bool success, const string &error);
    bool                  ExecuteStepsInParallel(const SDeploymentStep steps[], int stepCount);
    bool                  ExecuteStepsSequentially(const SDeploymentStep steps[], int stepCount);
    
    // File operations
    bool                  CopyFile(const string &sourcePath, const string &destinationPath);
    bool                  CreateDirectory(const string &directoryPath);
    bool                  DeleteFile(const string &filePath);
    bool                  FileExists(const string &filePath);
    bool                  DirectoryExists(const string &directoryPath);
    
    // System operations
    bool                  RunSystemCommand(const string &command, string &output);
    bool                  StartService(const string &serviceName);
    bool                  StopService(const string &serviceName);
    bool                  RestartService(const string &serviceName);
    
    // Utility methods
    string                GeneratePackageId();
    string                GenerateEnvironmentId();
    string                GeneratePlanId();
    string                GenerateDeploymentId();
    datetime              GetCurrentTimestamp();
    string                DeploymentStatusToString(ENUM_DEPLOYMENT_STATUS status);
    void                  LogDeploymentEvent(const string &event, const string &details);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CDeploymentManager::CDeploymentManager(CLogger* logger)
{
    m_logger = logger;
    m_packageCount = 0;
    m_environmentCount = 0;
    m_planCount = 0;
    m_historyCount = 0;
    m_currentDeploymentId = "";
    m_currentStatus = DEPLOY_NOT_STARTED;
    m_deploymentStartTime = 0;
    
    // Initialize structures
    ZeroMemory(m_statistics);
    
    InitializeInstallationConfig();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CDeploymentManager::~CDeploymentManager()
{
    Shutdown();
}

//+------------------------------------------------------------------+
//| Initialize Deployment Manager                                  |
//+------------------------------------------------------------------+
bool CDeploymentManager::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Deployment Manager - Invalid logger");
        return false;
    }
    
    m_logger.Info("Initializing Deployment Manager...");
    
    // Initialize default environments
    InitializeDefaultEnvironments();
    
    // Reset statistics
    ZeroMemory(m_statistics);
    m_statistics.statisticsStartTime = TimeCurrent();
    
    m_logger.Info(StringFormat("Deployment Manager initialized - Packages: %d, Environments: %d, Plans: %d",
                              m_packageCount, m_environmentCount, m_planCount));
    
    LogDeploymentEvent("MANAGER_INITIALIZED", "Deployment manager ready for operation");
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Installation Configuration                           |
//+------------------------------------------------------------------+
void CDeploymentManager::InitializeInstallationConfig()
{
    m_installConfig.installationType = INSTALL_FRESH;
    m_installConfig.environmentType = ENV_PRODUCTION;
    m_installConfig.basePath = "C:\\Program Files\\AdvancedGridEA\\";
    m_installConfig.dataPath = "C:\\ProgramData\\AdvancedGridEA\\Data\\";
    m_installConfig.configPath = "C:\\ProgramData\\AdvancedGridEA\\Config\\";
    m_installConfig.logPath = "C:\\ProgramData\\AdvancedGridEA\\Logs\\";
    m_installConfig.backupPath = "C:\\ProgramData\\AdvancedGridEA\\Backups\\";
    m_installConfig.tempPath = "C:\\Temp\\AdvancedGridEA\\";
    m_installConfig.createDirectories = true;
    m_installConfig.overwriteExisting = false;
    m_installConfig.backupExisting = true;
    m_installConfig.validateIntegrity = true;
    m_installConfig.runPostInstallTests = true;
    m_installConfig.installAsService = false;
    m_installConfig.serviceName = "AdvancedGridEA";
    m_installConfig.serviceDisplayName = "Advanced Grid EA Service";
    m_installConfig.serviceDescription = "Advanced Grid Expert Advisor Trading System";
    m_installConfig.autoStartService = true;
    m_installConfig.runAsUser = "SYSTEM";
    m_installConfig.userGroup = "Administrators";
    m_installConfig.createUser = false;
    m_installConfig.enableSecurity = true;
    m_installConfig.encryptConfig = false;
    m_installConfig.requireAuthentication = false;
    m_installConfig.configureFirewall = false;
    m_installConfig.setupDatabase = false;
    m_installConfig.databaseType = "SQLite";
    m_installConfig.databaseHost = "localhost";
    m_installConfig.databasePort = 1433;
    m_installConfig.databaseName = "AdvancedGridEA";
    m_installConfig.lastUpdate = TimeCurrent();
    m_installConfig.isValid = true;
}

//+------------------------------------------------------------------+
//| Create Package                                                |
//+------------------------------------------------------------------+
string CDeploymentManager::CreatePackage(const string &packageName, const string &version, const string &description)
{
    if(m_packageCount >= 50)
    {
        m_logger.Error("Maximum packages reached");
        return "";
    }
    
    SDeploymentPackage package;
    ZeroMemory(package);
    
    package.packageId = GeneratePackageId();
    package.packageName = packageName;
    package.version = version;
    package.description = description;
    package.author = "Advanced Trading Systems";
    package.vendor = "Advanced Trading Systems";
    package.buildDate = GetCurrentTimestamp();
    package.buildNumber = StringFormat("%d", TimeCurrent());
    package.releaseNotes = "Package created: " + packageName;
    package.minMT4Version = "4.0";
    package.minMT5Version = "5.0";
    package.minDiskSpace = 100.0; // 100 MB
    package.minMemory = 512.0; // 512 MB
    package.installPath = m_installConfig.basePath;
    package.dataPath = m_installConfig.dataPath;
    package.configPath = m_installConfig.configPath;
    package.logPath = m_installConfig.logPath;
    package.isVerified = false;
    package.createdTime = GetCurrentTimestamp();
    package.isValid = true;
    
    m_packages[m_packageCount] = package;
    m_packageCount++;
    
    LogDeploymentEvent("PACKAGE_CREATED", 
                      StringFormat("Name: %s, Version: %s, ID: %s", 
                                 packageName, version, package.packageId));
    
    return package.packageId;
}

//+------------------------------------------------------------------+
//| Create Environment                                            |
//+------------------------------------------------------------------+
string CDeploymentManager::CreateEnvironment(const string &environmentName, ENUM_ENVIRONMENT_TYPE envType)
{
    if(m_environmentCount >= 20)
    {
        m_logger.Error("Maximum environments reached");
        return "";
    }
    
    SDeploymentEnvironment environment;
    ZeroMemory(environment);
    
    environment.environmentId = GenerateEnvironmentId();
    environment.environmentName = environmentName;
    environment.environmentType = envType;
    environment.description = "Environment: " + environmentName;
    environment.targetPlatform = "MetaTrader";
    environment.operatingSystem = "Windows";
    environment.architecture = "x64";
    environment.brokerName = "Default";
    environment.accountType = "Demo";
    environment.minCpuSpeed = 2.0; // 2 GHz
    environment.minMemory = 4.0; // 4 GB
    environment.minDiskSpace = 10.0; // 10 GB
    environment.deploymentPath = m_installConfig.basePath;
    environment.configurationFile = "config.json";
    environment.enableLogging = true;
    environment.logLevel = "INFO";
    environment.enableMonitoring = true;
    environment.healthCheckInterval = 60; // 60 seconds
    environment.createdTime = GetCurrentTimestamp();
    environment.isActive = true;
    environment.isValid = true;
    
    m_environments[m_environmentCount] = environment;
    m_environmentCount++;
    
    LogDeploymentEvent("ENVIRONMENT_CREATED", 
                      StringFormat("Name: %s, Type: %d, ID: %s", 
                                 environmentName, envType, environment.environmentId));
    
    return environment.environmentId;
}

//+------------------------------------------------------------------+
//| Start Deployment                                              |
//+------------------------------------------------------------------+
string CDeploymentManager::StartDeployment(const string &planId, const string &deployedBy)
{
    SDeploymentPlan* plan = GetPlan(planId);
    if(plan == NULL)
    {
        m_logger.Error("Deployment plan not found: " + planId);
        return "";
    }
    
    if(!ValidateDeploymentPlan(planId))
    {
        m_logger.Error("Deployment plan validation failed: " + planId);
        return "";
    }
    
    string deploymentId = GenerateDeploymentId();
    m_currentDeploymentId = deploymentId;
    m_currentStatus = DEPLOY_PREPARING;
    m_deploymentStartTime = GetCurrentTimestamp();
    
    // Update plan status
    plan.status = DEPLOY_PREPARING;
    plan.startTime = m_deploymentStartTime;
    plan.completedSteps = 0;
    plan.failedSteps = 0;
    
    // Run pre-deployment checks
    if(plan.enablePreValidation)
    {
        if(!RunPreDeploymentChecks(plan.targetEnvironment))
        {
            m_currentStatus = DEPLOY_FAILED;
            plan.status = DEPLOY_FAILED;
            LogDeploymentEvent("DEPLOYMENT_FAILED", "Pre-deployment checks failed");
            return "";
        }
    }
    
    // Execute deployment steps
    bool deploymentSuccess = true;
    m_currentStatus = DEPLOY_INSTALLING;
    plan.status = DEPLOY_INSTALLING;
    
    for(int i = 0; i < plan.stepCount; i++)
    {
        if(!ExecuteDeploymentStep(plan.steps[i]))
        {
            deploymentSuccess = false;
            plan.failedSteps++;
            
            if(plan.stopOnFirstError)
            {
                break;
            }
        }
        else
        {
            plan.completedSteps++;
        }
    }
    
    // Finalize deployment
    if(deploymentSuccess)
    {
        m_currentStatus = DEPLOY_COMPLETED;
        plan.status = DEPLOY_COMPLETED;
        
        // Run post-deployment tests
        if(plan.enablePostValidation)
        {
            RunPostDeploymentTests(plan.targetEnvironment);
        }
        
        m_statistics.successfulDeployments++;
        LogDeploymentEvent("DEPLOYMENT_COMPLETED", StringFormat("ID: %s, Plan: %s", deploymentId, planId));
    }
    else
    {
        m_currentStatus = DEPLOY_FAILED;
        plan.status = DEPLOY_FAILED;
        m_statistics.failedDeployments++;
        
        // Attempt rollback if enabled
        if(plan.enableRollback)
        {
            RollbackDeployment(deploymentId);
        }
        
        LogDeploymentEvent("DEPLOYMENT_FAILED", StringFormat("ID: %s, Plan: %s", deploymentId, planId));
    }
    
    plan.endTime = GetCurrentTimestamp();
    plan.totalExecutionTime = plan.endTime - plan.startTime;
    
    // Record deployment history
    RecordDeploymentHistory(deploymentId, deploymentSuccess, deploymentSuccess ? "" : "Deployment failed");
    
    m_statistics.totalDeployments++;
    
    return deploymentId;
}

//+------------------------------------------------------------------+
//| Execute Deployment Step                                        |
//+------------------------------------------------------------------+
bool CDeploymentManager::ExecuteDeploymentStep(const SDeploymentStep &step)
{
    datetime startTime = GetCurrentTimestamp();
    
    LogDeploymentEvent("STEP_STARTED", StringFormat("Step: %s, Type: %s", step.stepName, step.stepType));
    
    bool success = false;
    string output = "";
    
    // Execute step based on type
    if(step.stepType == "COMMAND")
    {
        success = ExecuteCommand(step.command, step.parameters, step.workingDirectory);
    }
    else if(step.stepType == "COPY_FILES")
    {
        success = CopyFiles(step.parameters, step.workingDirectory);
    }
    else if(step.stepType == "CREATE_DIRECTORY")
    {
        success = CreateDirectories(step.parameters);
    }
    else if(step.stepType == "SET_PERMISSIONS")
    {
        success = SetPermissions(step.parameters, step.command);
    }
    else if(step.stepType == "REGISTER_SERVICE")
    {
        success = RegisterService(step.parameters, step.command);
    }
    else
    {
        m_logger.Warning("Unknown step type: " + step.stepType);
        success = false;
    }
    
    datetime endTime = GetCurrentTimestamp();
    double executionTime = endTime - startTime;
    
    if(success)
    {
        LogDeploymentEvent("STEP_COMPLETED", 
                          StringFormat("Step: %s, Time: %.2fs", step.stepName, executionTime));
    }
    else
    {
        LogDeploymentEvent("STEP_FAILED", 
                          StringFormat("Step: %s, Time: %.2fs", step.stepName, executionTime));
    }
    
    return success;
}

//+------------------------------------------------------------------+
//| Helper Methods                                                 |
//+------------------------------------------------------------------+

int CDeploymentManager::FindPackageIndex(const string &packageId)
{
    for(int i = 0; i < m_packageCount; i++)
    {
        if(m_packages[i].packageId == packageId)
            return i;
    }
    return -1;
}

SDeploymentPackage* CDeploymentManager::GetPackage(const string &packageId)
{
    int index = FindPackageIndex(packageId);
    if(index >= 0)
        return &m_packages[index];
    return NULL;
}

int CDeploymentManager::FindEnvironmentIndex(const string &environmentId)
{
    for(int i = 0; i < m_environmentCount; i++)
    {
        if(m_environments[i].environmentId == environmentId)
            return i;
    }
    return -1;
}

SDeploymentEnvironment* CDeploymentManager::GetEnvironment(const string &environmentId)
{
    int index = FindEnvironmentIndex(environmentId);
    if(index >= 0)
        return &m_environments[index];
    return NULL;
}

int CDeploymentManager::FindPlanIndex(const string &planId)
{
    for(int i = 0; i < m_planCount; i++)
    {
        if(m_plans[i].planId == planId)
            return i;
    }
    return -1;
}

SDeploymentPlan* CDeploymentManager::GetPlan(const string &planId)
{
    int index = FindPlanIndex(planId);
    if(index >= 0)
        return &m_plans[index];
    return NULL;
}

bool CDeploymentManager::ValidateDeploymentPlan(const string &planId)
{
    SDeploymentPlan* plan = GetPlan(planId);
    if(plan == NULL)
        return false;
    
    // Validate plan has steps
    if(plan.stepCount == 0)
    {
        m_logger.Error("Deployment plan has no steps");
        return false;
    }
    
    // Validate target environment exists
    if(GetEnvironment(plan.targetEnvironment) == NULL)
    {
        m_logger.Error("Target environment not found: " + plan.targetEnvironment);
        return false;
    }
    
    // Validate package exists
    if(GetPackage(plan.packageId) == NULL)
    {
        m_logger.Error("Package not found: " + plan.packageId);
        return false;
    }
    
    return true;
}

bool CDeploymentManager::ExecuteCommand(const string &command, const string &parameters, const string &workingDir)
{
    // Simplified command execution
    string fullCommand = command;
    if(parameters != "")
        fullCommand += " " + parameters;
    
    LogDeploymentEvent("EXECUTING_COMMAND", fullCommand);
    
    // In a real implementation, this would execute the actual command
    // For now, we'll simulate success
    return true;
}

bool CDeploymentManager::CopyFiles(const string &sourcePattern, const string &destinationPath)
{
    LogDeploymentEvent("COPYING_FILES", StringFormat("From: %s, To: %s", sourcePattern, destinationPath));
    
    // In a real implementation, this would copy the actual files
    // For now, we'll simulate success
    return true;
}

bool CDeploymentManager::CreateDirectories(const string &directoryPath)
{
    LogDeploymentEvent("CREATING_DIRECTORY", directoryPath);
    
    // In a real implementation, this would create the actual directory
    // For now, we'll simulate success
    return true;
}

void CDeploymentManager::RecordDeploymentHistory(const string &deploymentId, bool success, const string &error)
{
    if(m_historyCount >= 200)
    {
        // Remove oldest entry
        for(int i = 0; i < m_historyCount - 1; i++)
        {
            m_history[i] = m_history[i + 1];
        }
        m_historyCount--;
    }
    
    SDeploymentHistory history;
    ZeroMemory(history);
    
    history.deploymentId = deploymentId;
    history.status = m_currentStatus;
    history.installationType = m_installConfig.installationType;
    history.startTime = m_deploymentStartTime;
    history.endTime = GetCurrentTimestamp();
    history.totalTime = history.endTime - history.startTime;
    history.wasSuccessful = success;
    history.errorMessage = error;
    history.deployedBy = "System";
    history.deploymentReason = "Automated deployment";
    history.isValid = true;
    
    m_history[m_historyCount] = history;
    m_historyCount++;
}

string CDeploymentManager::GeneratePackageId()
{
    static int packageCounter = 0;
    packageCounter++;
    return StringFormat("PKG_%d_%d", TimeCurrent(), packageCounter);
}

string CDeploymentManager::GenerateEnvironmentId()
{
    static int environmentCounter = 0;
    environmentCounter++;
    return StringFormat("ENV_%d_%d", TimeCurrent(), environmentCounter);
}

string CDeploymentManager::GeneratePlanId()
{
    static int planCounter = 0;
    planCounter++;
    return StringFormat("PLN_%d_%d", TimeCurrent(), planCounter);
}

string CDeploymentManager::GenerateDeploymentId()
{
    static int deploymentCounter = 0;
    deploymentCounter++;
    return StringFormat("DEP_%d_%d", TimeCurrent(), deploymentCounter);
}

datetime CDeploymentManager::GetCurrentTimestamp()
{
    return TimeCurrent();
}

void CDeploymentManager::LogDeploymentEvent(const string &event, const string &details)
{
    if(m_logger != NULL)
    {
        m_logger.Info(StringFormat("[DEPLOY] %s: %s", event, details));
    }
}

void CDeploymentManager::UpdateStatistics()
{
    m_statistics.lastUpdate = GetCurrentTimestamp();
    
    // Calculate success rate
    if(m_statistics.totalDeployments > 0)
    {
        m_statistics.successRate = (double)m_statistics.successfulDeployments / m_statistics.totalDeployments * 100.0;
    }
    
    m_statistics.isValid = true;
}

void CDeploymentManager::SetInstallationConfig(const SInstallationConfig &config)
{
    m_installConfig = config;
    if(m_logger != NULL)
        m_logger.Info("Installation configuration updated");
}

#endif // DEPLOYMENT_MANAGER_MQH
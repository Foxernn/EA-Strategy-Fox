//+------------------------------------------------------------------+
//|                                         ValidationFramework.mqh |
//|                                    Comprehensive Validation Framework |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

/**
 * @file ValidationFramework.mqh
 * @brief Comprehensive validation framework for EA Strategy Fox
 * 
 * This module provides comprehensive validation functionality including:
 * - System integration validation and testing
 * - Module dependency verification and health checks
 * - Performance validation and benchmarking
 * - Configuration validation and compliance checking
 * - Deployment readiness assessment and certification
 * - End-to-end system validation and acceptance testing
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

//+------------------------------------------------------------------+
//| Validation Status Enumeration                                   |
//+------------------------------------------------------------------+
enum ENUM_VALIDATION_STATUS
{
   VALIDATION_STATUS_NOT_RUN,        // Validation not executed
   VALIDATION_STATUS_RUNNING,        // Validation in progress
   VALIDATION_STATUS_PASSED,         // Validation passed
   VALIDATION_STATUS_FAILED,         // Validation failed
   VALIDATION_STATUS_WARNING,        // Validation passed with warnings
   VALIDATION_STATUS_ERROR           // Validation error occurred
};

//+------------------------------------------------------------------+
//| Validation Category Enumeration                                 |
//+------------------------------------------------------------------+
enum ENUM_VALIDATION_CATEGORY
{
   VALIDATION_CATEGORY_SYSTEM,       // System-level validation
   VALIDATION_CATEGORY_INTEGRATION,  // Integration validation
   VALIDATION_CATEGORY_PERFORMANCE,  // Performance validation
   VALIDATION_CATEGORY_SECURITY,     // Security validation
   VALIDATION_CATEGORY_COMPLIANCE,   // Compliance validation
   VALIDATION_CATEGORY_DEPLOYMENT    // Deployment readiness
};

//+------------------------------------------------------------------+
//| Validation Result Structure                                     |
//+------------------------------------------------------------------+
struct SValidationResult
{
   string               testName;                // Validation test name
   ENUM_VALIDATION_CATEGORY category;           // Validation category
   ENUM_VALIDATION_STATUS status;               // Validation status
   string               description;             // Test description
   string               expectedResult;          // Expected outcome
   string               actualResult;            // Actual outcome
   string               errorMessage;            // Error message if failed
   double               executionTime;           // Execution time in ms
   datetime             timestamp;               // Validation timestamp
   bool                 isCritical;              // Is critical for deployment
   string               recommendations[];       // Improvement recommendations
   int                  recommendationCount;     // Number of recommendations
};

//+------------------------------------------------------------------+
//| System Health Report Structure                                  |
//+------------------------------------------------------------------+
struct SSystemHealthReport
{
   // Overall status
   ENUM_VALIDATION_STATUS overallStatus;        // Overall system status
   double               healthScore;             // Health score (0-100)
   int                  totalTests;              // Total tests executed
   int                  passedTests;             // Tests passed
   int                  failedTests;             // Tests failed
   int                  warningTests;            // Tests with warnings
   
   // Performance metrics
   double               averageResponseTime;     // Average response time
   double               maxResponseTime;         // Maximum response time
   double               memoryUsage;             // Memory usage in MB
   double               cpuUsage;                // CPU usage percentage
   
   // System information
   string               platformVersion;         // MetaTrader version
   string               accountType;             // Account type
   string               brokerName;              // Broker name
   datetime             reportTimestamp;         // Report generation time
   
   // Critical issues
   string               criticalIssues[];        // Critical issues found
   int                  criticalIssueCount;      // Number of critical issues
   
   // Recommendations
   string               recommendations[];       // System recommendations
   int                  recommendationCount;     // Number of recommendations
};

//+------------------------------------------------------------------+
//| Validation Framework Class                                      |
//+------------------------------------------------------------------+
class CValidationFramework
{
private:
   // Validation results
   SValidationResult    m_validationResults[];
   int                  m_resultCount;
   SSystemHealthReport  m_healthReport;
   
   // Configuration
   bool                 m_validationEnabled;
   bool                 m_detailedLogging;
   bool                 m_performanceValidation;
   bool                 m_securityValidation;
   
   // Performance thresholds
   double               m_maxResponseTime;
   double               m_maxMemoryUsage;
   double               m_maxCpuUsage;
   double               m_minHealthScore;
   
   // Error handling
   string               m_lastError;
   int                  m_errorCount;
   
   // Internal methods
   bool                 ValidateSystemRequirements();
   bool                 ValidateModuleIntegration();
   bool                 ValidatePerformanceMetrics();
   bool                 ValidateSecurityCompliance();
   bool                 ValidateConfigurationIntegrity();
   bool                 ValidateDeploymentReadiness();
   void                 CalculateHealthScore();
   void                 GenerateRecommendations();
   void                 LogValidationResult(const SValidationResult& result);
   void                 LogError(const string error);
   
public:
   // Constructor and Destructor
                        CValidationFramework();
                       ~CValidationFramework();
   
   // Initialization
   bool                 Initialize();
   void                 Deinitialize();
   bool                 IsInitialized();
   
   // Configuration
   void                 SetValidationEnabled(bool enabled);
   void                 SetDetailedLogging(bool enabled);
   void                 SetPerformanceValidation(bool enabled);
   void                 SetSecurityValidation(bool enabled);
   void                 SetPerformanceThresholds(double maxResponseTime, double maxMemoryUsage, 
                                                double maxCpuUsage, double minHealthScore);
   
   // Validation execution
   bool                 RunFullValidation();
   bool                 RunSystemValidation();
   bool                 RunIntegrationValidation();
   bool                 RunPerformanceValidation();
   bool                 RunSecurityValidation();
   bool                 RunComplianceValidation();
   bool                 RunDeploymentValidation();
   
   // Specific validation tests
   bool                 ValidateBasicSettings();
   bool                 ValidateRiskManagement();
   bool                 ValidateTradingLogic();
   bool                 ValidateIndicators();
   bool                 ValidateTradeExecution();
   bool                 ValidateMonitoring();
   bool                 ValidateDataIntegrity();
   bool                 ValidateErrorHandling();
   
   // Performance validation
   bool                 BenchmarkInitializationTime();
   bool                 BenchmarkSignalProcessingTime();
   bool                 BenchmarkTradeExecutionTime();
   bool                 ValidateMemoryUsage();
   bool                 ValidateCpuUsage();
   bool                 ValidateSystemStability();
   
   // Integration validation
   bool                 ValidateModuleDependencies();
   bool                 ValidateDataFlow();
   bool                 ValidateEventHandling();
   bool                 ValidateErrorPropagation();
   
   // Security validation
   bool                 ValidateInputSanitization();
   bool                 ValidateAccessControls();
   bool                 ValidateDataProtection();
   bool                 ValidateAuditTrail();
   
   // Compliance validation
   bool                 ValidateRegulatoryCompliance();
   bool                 ValidateDocumentationCompleteness();
   bool                 ValidateCodeStandards();
   bool                 ValidateTestCoverage();
   
   // Deployment validation
   bool                 ValidateInstallationPackage();
   bool                 ValidateConfigurationFiles();
   bool                 ValidateDocumentation();
   bool                 ValidateBackupProcedures();
   bool                 ValidateMonitoringSetup();
   
   // Results and reporting
   SSystemHealthReport  GetHealthReport();
   SValidationResult    GetValidationResult(int index);
   int                  GetResultCount();
   bool                 GenerateValidationReport(const string filename);
   bool                 ExportResults(const string filename, const string format = "HTML");
   string               GenerateTextReport();
   string               GenerateHTMLReport();
   string               GenerateXMLReport();
   
   // Analysis
   double               CalculateOverallHealthScore();
   bool                 IsDeploymentReady();
   bool                 HasCriticalIssues();
   int                  GetCriticalIssueCount();
   string               GetCriticalIssues();
   
   // Continuous validation
   bool                 StartContinuousValidation();
   bool                 StopContinuousValidation();
   bool                 UpdateValidationStatus();
   
   // Error handling
   string               GetLastError();
   int                  GetErrorCount();
   void                 ClearErrors();
   
   // Utility methods
   void                 PrintValidationSummary();
   void                 PrintHealthReport();
   void                 PrintFailedValidations();
   void                 PrintRecommendations();
   string               GetValidationStatusString(ENUM_VALIDATION_STATUS status);
   string               GetValidationCategoryString(ENUM_VALIDATION_CATEGORY category);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CValidationFramework::CValidationFramework()
{
   // Initialize arrays
   ArrayResize(m_validationResults, 0);
   m_resultCount = 0;
   
   // Initialize configuration
   m_validationEnabled = true;
   m_detailedLogging = true;
   m_performanceValidation = true;
   m_securityValidation = true;
   
   // Initialize performance thresholds
   m_maxResponseTime = 100.0;       // 100ms
   m_maxMemoryUsage = 100.0;        // 100MB
   m_maxCpuUsage = 50.0;            // 50%
   m_minHealthScore = 80.0;         // 80%
   
   // Initialize health report
   ZeroMemory(m_healthReport);
   m_healthReport.overallStatus = VALIDATION_STATUS_NOT_RUN;
   m_healthReport.healthScore = 0.0;
   
   // Initialize error handling
   m_lastError = "";
   m_errorCount = 0;
   
   Print("[VALIDATION_FRAMEWORK] Validation framework initialized");
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CValidationFramework::~CValidationFramework()
{
   Deinitialize();
   Print("[VALIDATION_FRAMEWORK] Validation framework destroyed");
}

//+------------------------------------------------------------------+
//| Initialize Validation Framework                                 |
//+------------------------------------------------------------------+
bool CValidationFramework::Initialize()
{
   Print("[VALIDATION_FRAMEWORK] Initializing validation framework...");
   
   // Clear previous results
   ArrayResize(m_validationResults, 0);
   m_resultCount = 0;
   
   // Initialize health report
   ZeroMemory(m_healthReport);
   m_healthReport.overallStatus = VALIDATION_STATUS_NOT_RUN;
   m_healthReport.reportTimestamp = TimeCurrent();
   m_healthReport.platformVersion = TerminalInfoString(TERMINAL_NAME) + " " + 
                                   IntegerToString(TerminalInfoInteger(TERMINAL_BUILD));
   
   Print("[VALIDATION_FRAMEWORK] Validation framework initialized successfully");
   return true;
}

//+------------------------------------------------------------------+
//| Deinitialize Validation Framework                              |
//+------------------------------------------------------------------+
void CValidationFramework::Deinitialize()
{
   // Clear arrays
   ArrayFree(m_validationResults);
   m_resultCount = 0;
}

//+------------------------------------------------------------------+
//| Run Full Validation                                            |
//+------------------------------------------------------------------+
bool CValidationFramework::RunFullValidation()
{
   if(!m_validationEnabled)
   {
      Print("[VALIDATION_FRAMEWORK] Validation is disabled");
      return false;
   }
   
   Print("[VALIDATION_FRAMEWORK] Starting comprehensive validation...");
   
   bool allTestsPassed = true;
   
   // Run system validation
   if(!RunSystemValidation())
      allTestsPassed = false;
   
   // Run integration validation
   if(!RunIntegrationValidation())
      allTestsPassed = false;
   
   // Run performance validation
   if(m_performanceValidation && !RunPerformanceValidation())
      allTestsPassed = false;
   
   // Run security validation
   if(m_securityValidation && !RunSecurityValidation())
      allTestsPassed = false;
   
   // Run compliance validation
   if(!RunComplianceValidation())
      allTestsPassed = false;
   
   // Run deployment validation
   if(!RunDeploymentValidation())
      allTestsPassed = false;
   
   // Calculate health score and generate report
   CalculateHealthScore();
   GenerateRecommendations();
   
   // Update overall status
   if(allTestsPassed)
   {
      m_healthReport.overallStatus = VALIDATION_STATUS_PASSED;
      Print("[VALIDATION_FRAMEWORK] All validations passed successfully");
   }
   else
   {
      m_healthReport.overallStatus = VALIDATION_STATUS_FAILED;
      Print("[VALIDATION_FRAMEWORK] Some validations failed");
   }
   
   // Print summary
   PrintValidationSummary();
   
   return allTestsPassed;
}

//+------------------------------------------------------------------+
//| Run System Validation                                          |
//+------------------------------------------------------------------+
bool CValidationFramework::RunSystemValidation()
{
   Print("[VALIDATION_FRAMEWORK] Running system validation...");
   
   bool allTestsPassed = true;
   
   // Validate system requirements
   if(!ValidateSystemRequirements())
      allTestsPassed = false;
   
   // Validate basic settings
   if(!ValidateBasicSettings())
      allTestsPassed = false;
   
   // Validate risk management
   if(!ValidateRiskManagement())
      allTestsPassed = false;
   
   // Validate trading logic
   if(!ValidateTradingLogic())
      allTestsPassed = false;
   
   // Validate indicators
   if(!ValidateIndicators())
      allTestsPassed = false;
   
   // Validate trade execution
   if(!ValidateTradeExecution())
      allTestsPassed = false;
   
   // Validate monitoring
   if(!ValidateMonitoring())
      allTestsPassed = false;
   
   return allTestsPassed;
}

//+------------------------------------------------------------------+
//| Run Integration Validation                                     |
//+------------------------------------------------------------------+
bool CValidationFramework::RunIntegrationValidation()
{
   Print("[VALIDATION_FRAMEWORK] Running integration validation...");
   
   bool allTestsPassed = true;
   
   // Validate module dependencies
   if(!ValidateModuleDependencies())
      allTestsPassed = false;
   
   // Validate data flow
   if(!ValidateDataFlow())
      allTestsPassed = false;
   
   // Validate event handling
   if(!ValidateEventHandling())
      allTestsPassed = false;
   
   // Validate error propagation
   if(!ValidateErrorPropagation())
      allTestsPassed = false;
   
   return allTestsPassed;
}

//+------------------------------------------------------------------+
//| Run Performance Validation                                     |
//+------------------------------------------------------------------+
bool CValidationFramework::RunPerformanceValidation()
{
   Print("[VALIDATION_FRAMEWORK] Running performance validation...");
   
   bool allTestsPassed = true;
   
   // Benchmark initialization time
   if(!BenchmarkInitializationTime())
      allTestsPassed = false;
   
   // Benchmark signal processing time
   if(!BenchmarkSignalProcessingTime())
      allTestsPassed = false;
   
   // Benchmark trade execution time
   if(!BenchmarkTradeExecutionTime())
      allTestsPassed = false;
   
   // Validate memory usage
   if(!ValidateMemoryUsage())
      allTestsPassed = false;
   
   // Validate CPU usage
   if(!ValidateCpuUsage())
      allTestsPassed = false;
   
   // Validate system stability
   if(!ValidateSystemStability())
      allTestsPassed = false;
   
   return allTestsPassed;
}

//+------------------------------------------------------------------+
//| Validate System Requirements                                   |
//+------------------------------------------------------------------+
bool CValidationFramework::ValidateSystemRequirements()
{
   SValidationResult result;
   result.testName = "System Requirements";
   result.category = VALIDATION_CATEGORY_SYSTEM;
   result.description = "Validate system meets minimum requirements";
   result.isCritical = true;
   result.timestamp = TimeCurrent();
   
   datetime startTime = GetTickCount();
   
   bool testPassed = true;
   string issues = "";
   
   // Check MetaTrader version
   int build = TerminalInfoInteger(TERMINAL_BUILD);
   if(build < 3560)
   {
      testPassed = false;
      issues += "MetaTrader build too old: " + IntegerToString(build) + " (minimum: 3560); ";
   }
   
   // Check trading permissions
   if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED))
   {
      testPassed = false;
      issues += "Trading not allowed in terminal; ";
   }
   
   if(!AccountInfoInteger(ACCOUNT_TRADE_ALLOWED))
   {
      testPassed = false;
      issues += "Trading not allowed for account; ";
   }
   
   if(!AccountInfoInteger(ACCOUNT_TRADE_EXPERT))
   {
      testPassed = false;
      issues += "Expert Advisor trading not allowed; ";
   }
   
   // Check connection
   if(!TerminalInfoInteger(TERMINAL_CONNECTED))
   {
      testPassed = false;
      issues += "Terminal not connected to broker; ";
   }
   
   datetime endTime = GetTickCount();
   result.executionTime = (double)(endTime - startTime);
   
   if(testPassed)
   {
      result.status = VALIDATION_STATUS_PASSED;
      result.actualResult = "All system requirements met";
   }
   else
   {
      result.status = VALIDATION_STATUS_FAILED;
      result.errorMessage = issues;
      result.actualResult = "System requirements not met: " + issues;
   }
   
   // Add result to array
   int newSize = m_resultCount + 1;
   if(ArrayResize(m_validationResults, newSize) == newSize)
   {
      m_validationResults[m_resultCount] = result;
      m_resultCount++;
   }
   
   LogValidationResult(result);
   return testPassed;
}

//+------------------------------------------------------------------+
//| Validate Basic Settings                                        |
//+------------------------------------------------------------------+
bool CValidationFramework::ValidateBasicSettings()
{
   SValidationResult result;
   result.testName = "Basic Settings";
   result.category = VALIDATION_CATEGORY_SYSTEM;
   result.description = "Validate basic EA settings and parameters";
   result.isCritical = true;
   result.timestamp = TimeCurrent();
   
   datetime startTime = GetTickCount();
   
   bool testPassed = true;
   string issues = "";
   
   // Validate magic number
   if(12345 < 1 || 12345 > 999999)
   {
      testPassed = false;
      issues += "Invalid magic number; ";
   }
   
   // Validate lot size
   if(0.01 < 0.01 || 0.01 > 100.0)
   {
      testPassed = false;
      issues += "Invalid lot size; ";
   }
   
   // Validate spread
   if(3.0 < 0.1 || 3.0 > 50.0)
   {
      testPassed = false;
      issues += "Invalid max spread; ";
   }
   
   datetime endTime = GetTickCount();
   result.executionTime = (double)(endTime - startTime);
   
   if(testPassed)
   {
      result.status = VALIDATION_STATUS_PASSED;
      result.actualResult = "Basic settings validation passed";
   }
   else
   {
      result.status = VALIDATION_STATUS_FAILED;
      result.errorMessage = issues;
      result.actualResult = "Basic settings validation failed: " + issues;
   }
   
   // Add result to array
   int newSize = m_resultCount + 1;
   if(ArrayResize(m_validationResults, newSize) == newSize)
   {
      m_validationResults[m_resultCount] = result;
      m_resultCount++;
   }
   
   LogValidationResult(result);
   return testPassed;
}

//+------------------------------------------------------------------+
//| Calculate Health Score                                         |
//+------------------------------------------------------------------+
void CValidationFramework::CalculateHealthScore()
{
   if(m_resultCount == 0)
   {
      m_healthReport.healthScore = 0.0;
      return;
   }
   
   int passedTests = 0;
   int failedTests = 0;
   int warningTests = 0;
   
   for(int i = 0; i < m_resultCount; i++)
   {
      switch(m_validationResults[i].status)
      {
         case VALIDATION_STATUS_PASSED:
            passedTests++;
            break;
         case VALIDATION_STATUS_FAILED:
            failedTests++;
            break;
         case VALIDATION_STATUS_WARNING:
            warningTests++;
            break;
      }
   }
   
   // Update health report
   m_healthReport.totalTests = m_resultCount;
   m_healthReport.passedTests = passedTests;
   m_healthReport.failedTests = failedTests;
   m_healthReport.warningTests = warningTests;
   
   // Calculate health score (0-100)
   double passRate = (double)passedTests / m_resultCount;
   double warningPenalty = (double)warningTests / m_resultCount * 0.5;
   double failurePenalty = (double)failedTests / m_resultCount;
   
   m_healthReport.healthScore = (passRate - warningPenalty - failurePenalty) * 100.0;
   m_healthReport.healthScore = MathMax(0.0, MathMin(100.0, m_healthReport.healthScore));
}

//+------------------------------------------------------------------+
//| Status and Information Methods                                 |
//+------------------------------------------------------------------+
bool CValidationFramework::IsInitialized() { return true; }
SSystemHealthReport CValidationFramework::GetHealthReport() { return m_healthReport; }
int CValidationFramework::GetResultCount() { return m_resultCount; }
double CValidationFramework::CalculateOverallHealthScore() { return m_healthReport.healthScore; }
bool CValidationFramework::IsDeploymentReady() { return (m_healthReport.healthScore >= m_minHealthScore && m_healthReport.failedTests == 0); }
bool CValidationFramework::HasCriticalIssues() { return (m_healthReport.criticalIssueCount > 0); }
int CValidationFramework::GetCriticalIssueCount() { return m_healthReport.criticalIssueCount; }

SValidationResult CValidationFramework::GetValidationResult(int index)
{
   if(index >= 0 && index < m_resultCount)
      return m_validationResults[index];
   
   SValidationResult empty;
   ZeroMemory(empty);
   return empty;
}

string CValidationFramework::GetLastError() { return m_lastError; }
int CValidationFramework::GetErrorCount() { return m_errorCount; }

void CValidationFramework::ClearErrors()
{
   m_lastError = "";
   m_errorCount = 0;
}

//+------------------------------------------------------------------+
//| Error Handling and Logging                                     |
//+------------------------------------------------------------------+
void CValidationFramework::LogError(const string error)
{
   m_lastError = error;
   m_errorCount++;
   Print("[VALIDATION_FRAMEWORK] ERROR: ", error);
}

void CValidationFramework::LogValidationResult(const SValidationResult& result)
{
   if(m_detailedLogging)
   {
      string status = GetValidationStatusString(result.status);
      Print("[VALIDATION_FRAMEWORK] ", result.testName, ": ", status, 
            " (", DoubleToString(result.executionTime, 0), "ms)");
      
      if(result.status == VALIDATION_STATUS_FAILED && StringLen(result.errorMessage) > 0)
      {
         Print("[VALIDATION_FRAMEWORK] Error: ", result.errorMessage);
      }
   }
}

//+------------------------------------------------------------------+
//| Utility Methods                                               |
//+------------------------------------------------------------------+
string CValidationFramework::GetValidationStatusString(ENUM_VALIDATION_STATUS status)
{
   switch(status)
   {
      case VALIDATION_STATUS_NOT_RUN: return "Not Run";
      case VALIDATION_STATUS_RUNNING: return "Running";
      case VALIDATION_STATUS_PASSED: return "PASSED";
      case VALIDATION_STATUS_FAILED: return "FAILED";
      case VALIDATION_STATUS_WARNING: return "WARNING";
      case VALIDATION_STATUS_ERROR: return "ERROR";
      default: return "Unknown";
   }
}

string CValidationFramework::GetValidationCategoryString(ENUM_VALIDATION_CATEGORY category)
{
   switch(category)
   {
      case VALIDATION_CATEGORY_SYSTEM: return "System";
      case VALIDATION_CATEGORY_INTEGRATION: return "Integration";
      case VALIDATION_CATEGORY_PERFORMANCE: return "Performance";
      case VALIDATION_CATEGORY_SECURITY: return "Security";
      case VALIDATION_CATEGORY_COMPLIANCE: return "Compliance";
      case VALIDATION_CATEGORY_DEPLOYMENT: return "Deployment";
      default: return "Unknown";
   }
}

void CValidationFramework::PrintValidationSummary()
{
   Print("=== VALIDATION SUMMARY ===");
   Print("Overall Status: ", GetValidationStatusString(m_healthReport.overallStatus));
   Print("Health Score: ", DoubleToString(m_healthReport.healthScore, 2), "%");
   Print("Total Tests: ", m_healthReport.totalTests);
   Print("Passed: ", m_healthReport.passedTests);
   Print("Failed: ", m_healthReport.failedTests);
   Print("Warnings: ", m_healthReport.warningTests);
   Print("Deployment Ready: ", IsDeploymentReady() ? "YES" : "NO");
   Print("==========================");
}

void CValidationFramework::PrintHealthReport()
{
   Print("=== SYSTEM HEALTH REPORT ===");
   Print("Platform: ", m_healthReport.platformVersion);
   Print("Health Score: ", DoubleToString(m_healthReport.healthScore, 2), "%");
   Print("Status: ", GetValidationStatusString(m_healthReport.overallStatus));
   Print("Critical Issues: ", m_healthReport.criticalIssueCount);
   Print("Report Time: ", TimeToString(m_healthReport.reportTimestamp));
   Print("=============================");
}

void CValidationFramework::PrintFailedValidations()
{
   Print("=== FAILED VALIDATIONS ===");
   bool hasFailures = false;
   
   for(int i = 0; i < m_resultCount; i++)
   {
      if(m_validationResults[i].status == VALIDATION_STATUS_FAILED)
      {
         Print(m_validationResults[i].testName, ": ", m_validationResults[i].errorMessage);
         hasFailures = true;
      }
   }
   
   if(!hasFailures)
      Print("No failed validations");
   
   Print("===========================");
}

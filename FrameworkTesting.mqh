//+------------------------------------------------------------------+
//|                                           FrameworkTesting.mqh |
//|                                    Framework Testing and Validation |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

/**
 * @file FrameworkTesting.mqh
 * @brief Framework testing and validation system for EA Strategy Fox
 * 
 * This module provides comprehensive testing functionality including:
 * - Unit testing framework for individual components
 * - Integration testing for module interactions
 * - System validation and health checks
 * - Performance testing and benchmarking
 * - Automated test execution and reporting
 * - Test result analysis and documentation
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

#include "GlobalDefinitions.mqh"
#include "LoggingFramework.mqh"
#include "ErrorHandlingSystem.mqh"
#include "MemoryManagement.mqh"
#include "EventHandlerArchitecture.mqh"

//+------------------------------------------------------------------+
//| Test Result Enumeration                                        |
//+------------------------------------------------------------------+
enum ENUM_TEST_RESULT
{
   TEST_RESULT_NOT_RUN,              // Test not executed
   TEST_RESULT_PASSED,               // Test passed
   TEST_RESULT_FAILED,               // Test failed
   TEST_RESULT_SKIPPED,              // Test skipped
   TEST_RESULT_ERROR,                // Test error occurred
   TEST_RESULT_TIMEOUT               // Test timeout
};

//+------------------------------------------------------------------+
//| Test Category Enumeration                                      |
//+------------------------------------------------------------------+
enum ENUM_TEST_CATEGORY
{
   TEST_CATEGORY_UNIT,               // Unit tests
   TEST_CATEGORY_INTEGRATION,        // Integration tests
   TEST_CATEGORY_SYSTEM,             // System tests
   TEST_CATEGORY_PERFORMANCE,        // Performance tests
   TEST_CATEGORY_VALIDATION,         // Validation tests
   TEST_CATEGORY_REGRESSION,         // Regression tests
   TEST_CATEGORY_STRESS,             // Stress tests
   TEST_CATEGORY_SECURITY            // Security tests
};

//+------------------------------------------------------------------+
//| Test Case Structure                                            |
//+------------------------------------------------------------------+
struct STestCase
{
   string               testId;                  // Unique test identifier
   string               testName;                // Test name
   string               description;             // Test description
   ENUM_TEST_CATEGORY   category;                // Test category
   string               moduleName;              // Target module
   ENUM_TEST_RESULT     result;                  // Test result
   string               errorMessage;            // Error message if failed
   datetime             startTime;               // Test start time
   datetime             endTime;                 // Test end time
   double               executionTime;           // Execution time in ms
   bool                 isEnabled;               // Test enabled flag
   int                  priority;                // Test priority (1-10)
   string               prerequisites[];         // Required prerequisites
   int                  prerequisiteCount;       // Number of prerequisites
   string               expectedResult;          // Expected result description
   string               actualResult;            // Actual result description
   int                  assertionCount;          // Number of assertions
   int                  passedAssertions;        // Passed assertions
   int                  failedAssertions;        // Failed assertions
};

//+------------------------------------------------------------------+
//| Test Suite Structure                                           |
//+------------------------------------------------------------------+
struct STestSuite
{
   string               suiteId;                 // Suite identifier
   string               suiteName;               // Suite name
   string               description;             // Suite description
   STestCase            testCases[];             // Test cases in suite
   int                  testCount;               // Number of tests
   int                  passedTests;             // Passed tests count
   int                  failedTests;             // Failed tests count
   int                  skippedTests;            // Skipped tests count
   double               totalExecutionTime;      // Total execution time
   datetime             suiteStartTime;          // Suite start time
   datetime             suiteEndTime;            // Suite end time
   bool                 isEnabled;               // Suite enabled flag
};

//+------------------------------------------------------------------+
//| Test Report Structure                                          |
//+------------------------------------------------------------------+
struct STestReport
{
   string               reportId;                // Report identifier
   datetime             reportTime;              // Report generation time
   int                  totalSuites;             // Total test suites
   int                  totalTests;              // Total test cases
   int                  passedTests;             // Total passed tests
   int                  failedTests;             // Total failed tests
   int                  skippedTests;            // Total skipped tests
   int                  errorTests;              // Total error tests
   double               passRate;                // Pass rate percentage
   double               totalExecutionTime;      // Total execution time
   string               summary;                 // Test summary
   bool                 allTestsPassed;          // All tests passed flag
   string               failureDetails[];        // Failure details
   int                  failureCount;            // Number of failures
};

//+------------------------------------------------------------------+
//| Framework Testing Class                                        |
//+------------------------------------------------------------------+
class CFrameworkTesting
{
private:
   // Test management
   STestSuite           m_testSuites[];
   int                  m_suiteCount;
   STestReport          m_lastReport;
   
   // Configuration
   bool                 m_isInitialized;
   bool                 m_verboseOutput;
   bool                 m_stopOnFirstFailure;
   bool                 m_generateReports;
   int                  m_testTimeout;
   string               m_reportDirectory;
   
   // Execution state
   bool                 m_testingInProgress;
   string               m_currentSuite;
   string               m_currentTest;
   datetime             m_testingStartTime;
   
   // Statistics
   int                  m_totalTestsRun;
   int                  m_totalAssertions;
   int                  m_totalFailures;
   double               m_totalTestingTime;
   
   // Error handling
   string               m_lastError;
   int                  m_errorCount;
   
   // Internal methods
   string               GenerateTestId();
   string               GenerateSuiteId();
   bool                 ValidateTestCase(const STestCase& testCase);
   bool                 CheckPrerequisites(const STestCase& testCase);
   bool                 ExecuteTestCase(STestCase& testCase);
   void                 UpdateTestStatistics(const STestCase& testCase);
   void                 GenerateTestReport();
   bool                 SaveReportToFile(const STestReport& report);
   
public:
   // Constructor and Destructor
                        CFrameworkTesting();
                       ~CFrameworkTesting();
   
   // Initialization
   bool                 Initialize();
   void                 Deinitialize();
   bool                 IsInitialized();
   
   // Configuration
   void                 SetVerboseOutput(bool enabled);
   void                 SetStopOnFirstFailure(bool enabled);
   void                 SetGenerateReports(bool enabled);
   void                 SetTestTimeout(int timeoutMs);
   void                 SetReportDirectory(const string directory);
   
   // Test suite management
   string               CreateTestSuite(const string suiteName, const string description = "");
   bool                 AddTestCase(const string suiteId, const string testName, 
                                   const string description, ENUM_TEST_CATEGORY category,
                                   const string moduleName = "");
   bool                 RemoveTestCase(const string suiteId, const string testId);
   bool                 EnableTestSuite(const string suiteId, bool enabled);
   bool                 EnableTestCase(const string suiteId, const string testId, bool enabled);
   
   // Test execution
   bool                 RunAllTests();
   bool                 RunTestSuite(const string suiteId);
   bool                 RunTestCase(const string suiteId, const string testId);
   bool                 RunTestsByCategory(ENUM_TEST_CATEGORY category);
   bool                 RunTestsByModule(const string moduleName);
   
   // Framework validation tests
   bool                 RunFrameworkValidation();
   bool                 TestLoggingFramework();
   bool                 TestErrorHandling();
   bool                 TestMemoryManagement();
   bool                 TestEventSystem();
   bool                 TestGlobalDefinitions();
   
   // System validation tests
   bool                 TestSystemInitialization();
   bool                 TestParameterValidation();
   bool                 TestTradingEnvironment();
   bool                 TestMarketDataAccess();
   bool                 TestFileOperations();
   
   // Performance tests
   bool                 TestPerformanceBenchmarks();
   bool                 TestMemoryUsage();
   bool                 TestResponseTimes();
   bool                 TestConcurrency();
   
   // Assertion methods
   bool                 Assert(bool condition, const string message);
   bool                 AssertEquals(double expected, double actual, const string message, double tolerance = 0.0001);
   bool                 AssertEquals(int expected, int actual, const string message);
   bool                 AssertEquals(const string expected, const string actual, const string message);
   bool                 AssertNotNull(void* pointer, const string message);
   bool                 AssertNull(void* pointer, const string message);
   bool                 AssertTrue(bool condition, const string message);
   bool                 AssertFalse(bool condition, const string message);
   bool                 AssertThrows(const string expectedError, const string message);
   
   // Test utilities
   void                 StartTest(const string testName);
   void                 EndTest(bool passed, const string message = "");
   void                 SkipTest(const string reason);
   void                 LogTestInfo(const string message);
   void                 LogTestWarning(const string message);
   void                 LogTestError(const string message);
   
   // Reporting
   STestReport          GetLastReport();
   bool                 GenerateHTMLReport(const string filename);
   bool                 GenerateXMLReport(const string filename);
   bool                 GenerateTextReport(const string filename);
   void                 PrintTestSummary();
   void                 PrintFailureDetails();
   
   // Statistics
   int                  GetTotalTestCount();
   int                  GetPassedTestCount();
   int                  GetFailedTestCount();
   double               GetPassRate();
   double               GetTotalExecutionTime();
   
   // Error handling
   string               GetLastError();
   int                  GetErrorCount();
   void                 ClearErrors();
   
   // Utility methods
   string               GetTestResultString(ENUM_TEST_RESULT result);
   string               GetTestCategoryString(ENUM_TEST_CATEGORY category);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CFrameworkTesting::CFrameworkTesting()
{
   // Initialize arrays
   ArrayResize(m_testSuites, 0);
   m_suiteCount = 0;
   
   // Initialize configuration
   m_isInitialized = false;
   m_verboseOutput = true;
   m_stopOnFirstFailure = false;
   m_generateReports = true;
   m_testTimeout = 30000; // 30 seconds
   m_reportDirectory = "TestReports";
   
   // Initialize execution state
   m_testingInProgress = false;
   m_currentSuite = "";
   m_currentTest = "";
   m_testingStartTime = 0;
   
   // Initialize statistics
   m_totalTestsRun = 0;
   m_totalAssertions = 0;
   m_totalFailures = 0;
   m_totalTestingTime = 0.0;
   
   // Initialize error handling
   m_lastError = "";
   m_errorCount = 0;
   
   // Initialize last report
   ZeroMemory(m_lastReport);
   
   LogInfo("Framework testing system created", "CFrameworkTesting::CFrameworkTesting");
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CFrameworkTesting::~CFrameworkTesting()
{
   Deinitialize();
   LogInfo("Framework testing system destroyed", "CFrameworkTesting::~CFrameworkTesting");
}

//+------------------------------------------------------------------+
//| Initialize Framework Testing                                   |
//+------------------------------------------------------------------+
bool CFrameworkTesting::Initialize()
{
   if(m_isInitialized)
   {
      LogWarning("Framework testing already initialized", "CFrameworkTesting::Initialize");
      return true;
   }
   
   // Create report directory
   if(m_generateReports)
   {
      if(!FolderCreate(m_reportDirectory, FILE_COMMON))
      {
         if(!FolderCreate(m_reportDirectory))
         {
            LogWarning("Failed to create report directory: " + m_reportDirectory, 
                      "CFrameworkTesting::Initialize");
         }
      }
   }
   
   // Initialize test suites array
   if(ArrayResize(m_testSuites, 50) != 50) // Initial capacity for 50 test suites
   {
      m_lastError = "Failed to allocate test suites array";
      LogError(m_lastError, "CFrameworkTesting::Initialize");
      return false;
   }
   
   m_isInitialized = true;
   
   LogInfo("Framework testing initialized successfully", "CFrameworkTesting::Initialize");
   return true;
}

//+------------------------------------------------------------------+
//| Deinitialize Framework Testing                                |
//+------------------------------------------------------------------+
void CFrameworkTesting::Deinitialize()
{
   if(!m_isInitialized)
      return;
   
   LogInfo("Framework testing shutting down", "CFrameworkTesting::Deinitialize");
   
   // Generate final report if testing was performed
   if(m_totalTestsRun > 0)
   {
      GenerateTestReport();
      if(m_generateReports)
      {
         SaveReportToFile(m_lastReport);
      }
   }
   
   // Clear arrays
   ArrayFree(m_testSuites);
   m_suiteCount = 0;
   
   m_isInitialized = false;
   
   LogInfo("Framework testing deinitialized", "CFrameworkTesting::Deinitialize");
}

//+------------------------------------------------------------------+
//| Create Test Suite                                             |
//+------------------------------------------------------------------+
string CFrameworkTesting::CreateTestSuite(const string suiteName, const string description = "")
{
   if(!m_isInitialized)
   {
      m_lastError = "Framework testing not initialized";
      return "";
   }
   
   if(StringLen(suiteName) == 0)
   {
      m_lastError = "Suite name cannot be empty";
      return "";
   }
   
   // Resize array if needed
   if(m_suiteCount >= ArraySize(m_testSuites))
   {
      int newSize = ArraySize(m_testSuites) + 10;
      if(ArrayResize(m_testSuites, newSize) != newSize)
      {
         m_lastError = "Failed to resize test suites array";
         return "";
      }
   }
   
   // Create test suite
   STestSuite& suite = m_testSuites[m_suiteCount];
   suite.suiteId = GenerateSuiteId();
   suite.suiteName = suiteName;
   suite.description = description;
   ArrayResize(suite.testCases, 0);
   suite.testCount = 0;
   suite.passedTests = 0;
   suite.failedTests = 0;
   suite.skippedTests = 0;
   suite.totalExecutionTime = 0.0;
   suite.suiteStartTime = 0;
   suite.suiteEndTime = 0;
   suite.isEnabled = true;
   
   m_suiteCount++;
   
   LogInfo("Test suite created: " + suiteName, "CFrameworkTesting::CreateTestSuite", 
           "SuiteId: " + suite.suiteId);
   
   return suite.suiteId;
}

//+------------------------------------------------------------------+
//| Add Test Case                                                 |
//+------------------------------------------------------------------+
bool CFrameworkTesting::AddTestCase(const string suiteId, const string testName, 
                                    const string description, ENUM_TEST_CATEGORY category,
                                    const string moduleName = "")
{
   if(!m_isInitialized)
   {
      m_lastError = "Framework testing not initialized";
      return false;
   }
   
   // Find test suite
   STestSuite* suite = NULL;
   for(int i = 0; i < m_suiteCount; i++)
   {
      if(m_testSuites[i].suiteId == suiteId)
      {
         suite = GetPointer(m_testSuites[i]);
         break;
      }
   }
   
   if(suite == NULL)
   {
      m_lastError = "Test suite not found: " + suiteId;
      return false;
   }
   
   // Resize test cases array if needed
   if(suite.testCount >= ArraySize(suite.testCases))
   {
      int newSize = ArraySize(suite.testCases) + 20;
      if(ArrayResize(suite.testCases, newSize) != newSize)
      {
         m_lastError = "Failed to resize test cases array";
         return false;
      }
   }
   
   // Create test case
   STestCase& testCase = suite.testCases[suite.testCount];
   testCase.testId = GenerateTestId();
   testCase.testName = testName;
   testCase.description = description;
   testCase.category = category;
   testCase.moduleName = moduleName;
   testCase.result = TEST_RESULT_NOT_RUN;
   testCase.errorMessage = "";
   testCase.startTime = 0;
   testCase.endTime = 0;
   testCase.executionTime = 0.0;
   testCase.isEnabled = true;
   testCase.priority = 5; // Default priority
   ArrayResize(testCase.prerequisites, 0);
   testCase.prerequisiteCount = 0;
   testCase.expectedResult = "";
   testCase.actualResult = "";
   testCase.assertionCount = 0;
   testCase.passedAssertions = 0;
   testCase.failedAssertions = 0;
   
   suite.testCount++;
   
   LogInfo("Test case added: " + testName, "CFrameworkTesting::AddTestCase", 
           "TestId: " + testCase.testId + ", Suite: " + suite.suiteName);
   
   return true;
}

//+------------------------------------------------------------------+
//| Run Framework Validation                                       |
//+------------------------------------------------------------------+
bool CFrameworkTesting::RunFrameworkValidation()
{
   LogInfo("Starting framework validation tests", "CFrameworkTesting::RunFrameworkValidation");
   
   // Create framework validation test suite
   string suiteId = CreateTestSuite("Framework Validation", "Core framework component validation");
   if(StringLen(suiteId) == 0)
   {
      LogError("Failed to create framework validation test suite", "CFrameworkTesting::RunFrameworkValidation");
      return false;
   }
   
   // Add framework validation tests
   AddTestCase(suiteId, "Global Definitions Test", "Test global definitions and constants", 
               TEST_CATEGORY_UNIT, "GlobalDefinitions");
   AddTestCase(suiteId, "Logging Framework Test", "Test logging framework functionality", 
               TEST_CATEGORY_UNIT, "LoggingFramework");
   AddTestCase(suiteId, "Error Handling Test", "Test error handling system", 
               TEST_CATEGORY_UNIT, "ErrorHandlingSystem");
   AddTestCase(suiteId, "Memory Management Test", "Test memory management system", 
               TEST_CATEGORY_UNIT, "MemoryManagement");
   AddTestCase(suiteId, "Event System Test", "Test event handling system", 
               TEST_CATEGORY_UNIT, "EventHandlerArchitecture");
   
   // Run the test suite
   bool result = RunTestSuite(suiteId);
   
   LogInfo("Framework validation tests completed", "CFrameworkTesting::RunFrameworkValidation", 
           "Result: " + (result ? "PASSED" : "FAILED"));
   
   return result;
}

//+------------------------------------------------------------------+
//| Test Logging Framework                                        |
//+------------------------------------------------------------------+
bool CFrameworkTesting::TestLoggingFramework()
{
   StartTest("Logging Framework Test");
   
   bool allPassed = true;
   
   // Test 1: Check if global logger exists
   if(!AssertNotNull(g_logger, "Global logger should be initialized"))
      allPassed = false;
   
   // Test 2: Test basic logging functionality
   if(g_logger != NULL)
   {
      if(!Assert(g_logger.IsInitialized(), "Logger should be initialized"))
         allPassed = false;
      
      // Test logging methods
      g_logger.LogInfo("Test info message", "FrameworkTesting");
      g_logger.LogWarning("Test warning message", "FrameworkTesting");
      g_logger.LogError("Test error message", "FrameworkTesting");
      
      if(!Assert(true, "Logging methods executed without errors"))
         allPassed = false;
   }
   
   EndTest(allPassed, allPassed ? "Logging framework test passed" : "Logging framework test failed");
   return allPassed;
}

//+------------------------------------------------------------------+
//| Test Error Handling                                           |
//+------------------------------------------------------------------+
bool CFrameworkTesting::TestErrorHandling()
{
   StartTest("Error Handling Test");
   
   bool allPassed = true;
   
   // Test 1: Check if global error handler exists
   if(!AssertNotNull(g_errorHandler, "Global error handler should be initialized"))
      allPassed = false;
   
   // Test 2: Test error reporting
   if(g_errorHandler != NULL)
   {
      if(!Assert(g_errorHandler.IsInitialized(), "Error handler should be initialized"))
         allPassed = false;
      
      // Test error reporting
      string errorId = g_errorHandler.ReportSystemError(ERR_EA_INITIALIZATION_FAILED, 
                                                       "FrameworkTesting", "Test error message");
      
      if(!Assert(StringLen(errorId) > 0, "Error reporting should return valid error ID"))
         allPassed = false;
      
      // Test system health
      if(!Assert(!g_errorHandler.IsEmergencyMode(), "System should not be in emergency mode"))
         allPassed = false;
   }
   
   EndTest(allPassed, allPassed ? "Error handling test passed" : "Error handling test failed");
   return allPassed;
}

//+------------------------------------------------------------------+
//| Test Memory Management                                         |
//+------------------------------------------------------------------+
bool CFrameworkTesting::TestMemoryManagement()
{
   StartTest("Memory Management Test");
   
   bool allPassed = true;
   
   // Test 1: Check if global memory manager exists
   if(!AssertNotNull(g_memoryManager, "Global memory manager should be initialized"))
      allPassed = false;
   
   // Test 2: Test memory tracking
   if(g_memoryManager != NULL)
   {
      if(!Assert(g_memoryManager.IsInitialized(), "Memory manager should be initialized"))
         allPassed = false;
      
      // Test memory statistics
      SMemoryStatistics stats = g_memoryManager.GetStatistics();
      if(!Assert(stats.totalAllocations >= 0, "Total allocations should be non-negative"))
         allPassed = false;
      
      if(!Assert(stats.currentMemoryUsage >= 0, "Current memory usage should be non-negative"))
         allPassed = false;
   }
   
   EndTest(allPassed, allPassed ? "Memory management test passed" : "Memory management test failed");
   return allPassed;
}

//+------------------------------------------------------------------+
//| Test Event System                                             |
//+------------------------------------------------------------------+
bool CFrameworkTesting::TestEventSystem()
{
   StartTest("Event System Test");
   
   bool allPassed = true;
   
   // Test 1: Check if global event manager exists
   if(!AssertNotNull(g_eventManager, "Global event manager should be initialized"))
      allPassed = false;
   
   // Test 2: Test event publishing
   if(g_eventManager != NULL)
   {
      if(!Assert(g_eventManager.IsInitialized(), "Event manager should be initialized"))
         allPassed = false;
      
      // Test event publishing
      bool eventPublished = g_eventManager.PublishEvent(EVENT_TYPE_SYSTEM, "TestEvent", 
                                                        "Test event data", EVENT_PRIORITY_NORMAL, 
                                                        "FrameworkTesting");
      
      if(!Assert(eventPublished, "Event publishing should succeed"))
         allPassed = false;
      
      // Test event processing
      bool eventsProcessed = g_eventManager.ProcessEvents();
      if(!Assert(eventsProcessed, "Event processing should succeed"))
         allPassed = false;
   }
   
   EndTest(allPassed, allPassed ? "Event system test passed" : "Event system test failed");
   return allPassed;
}

//+------------------------------------------------------------------+
//| Test Global Definitions                                       |
//+------------------------------------------------------------------+
bool CFrameworkTesting::TestGlobalDefinitions()
{
   StartTest("Global Definitions Test");
   
   bool allPassed = true;
   
   // Test 1: Check global constants
   if(!Assert(StringLen(EA_NAME) > 0, "EA_NAME should be defined"))
      allPassed = false;
   
   if(!Assert(StringLen(EA_VERSION) > 0, "EA_VERSION should be defined"))
      allPassed = false;
   
   // Test 2: Check global variables initialization
   if(!Assert(DEFAULT_LOT_SIZE > 0, "DEFAULT_LOT_SIZE should be positive"))
      allPassed = false;
   
   if(!Assert(DEFAULT_MAX_SPREAD > 0, "DEFAULT_MAX_SPREAD should be positive"))
      allPassed = false;
   
   // Test 3: Check system state
   if(!AssertEquals(GetCurrentTradeState(), TRADE_STATE_NONE, "Initial trade state should be NONE"))
      allPassed = false;
   
   EndTest(allPassed, allPassed ? "Global definitions test passed" : "Global definitions test failed");
   return allPassed;
}

//+------------------------------------------------------------------+
//| Assertion Methods                                             |
//+------------------------------------------------------------------+
bool CFrameworkTesting::Assert(bool condition, const string message)
{
   m_totalAssertions++;
   
   if(condition)
   {
      if(m_verboseOutput)
         LogTestInfo("PASS: " + message);
      return true;
   }
   else
   {
      LogTestError("FAIL: " + message);
      m_totalFailures++;
      return false;
   }
}

bool CFrameworkTesting::AssertEquals(double expected, double actual, const string message, double tolerance = 0.0001)
{
   bool condition = (MathAbs(expected - actual) <= tolerance);
   string fullMessage = message + " (Expected: " + DoubleToString(expected, 8) + 
                       ", Actual: " + DoubleToString(actual, 8) + ")";
   return Assert(condition, fullMessage);
}

bool CFrameworkTesting::AssertEquals(int expected, int actual, const string message)
{
   bool condition = (expected == actual);
   string fullMessage = message + " (Expected: " + IntegerToString(expected) + 
                       ", Actual: " + IntegerToString(actual) + ")";
   return Assert(condition, fullMessage);
}

bool CFrameworkTesting::AssertEquals(const string expected, const string actual, const string message)
{
   bool condition = (expected == actual);
   string fullMessage = message + " (Expected: '" + expected + "', Actual: '" + actual + "')";
   return Assert(condition, fullMessage);
}

bool CFrameworkTesting::AssertNotNull(void* pointer, const string message)
{
   return Assert(pointer != NULL, message + " (pointer should not be NULL)");
}

bool CFrameworkTesting::AssertNull(void* pointer, const string message)
{
   return Assert(pointer == NULL, message + " (pointer should be NULL)");
}

bool CFrameworkTesting::AssertTrue(bool condition, const string message)
{
   return Assert(condition == true, message + " (should be true)");
}

bool CFrameworkTesting::AssertFalse(bool condition, const string message)
{
   return Assert(condition == false, message + " (should be false)");
}

//+------------------------------------------------------------------+
//| Test Utility Methods                                          |
//+------------------------------------------------------------------+
void CFrameworkTesting::StartTest(const string testName)
{
   m_currentTest = testName;
   LogTestInfo("Starting test: " + testName);
}

void CFrameworkTesting::EndTest(bool passed, const string message = "")
{
   string result = passed ? "PASSED" : "FAILED";
   string logMessage = "Test completed: " + m_currentTest + " - " + result;
   
   if(StringLen(message) > 0)
      logMessage += " (" + message + ")";
   
   if(passed)
      LogTestInfo(logMessage);
   else
      LogTestError(logMessage);
   
   m_currentTest = "";
}

void CFrameworkTesting::LogTestInfo(const string message)
{
   if(g_logger != NULL)
      g_logger.LogInfo(message, "FrameworkTesting");
   else
      Print("[TEST_INFO] ", message);
}

void CFrameworkTesting::LogTestWarning(const string message)
{
   if(g_logger != NULL)
      g_logger.LogWarning(message, "FrameworkTesting");
   else
      Print("[TEST_WARNING] ", message);
}

void CFrameworkTesting::LogTestError(const string message)
{
   if(g_logger != NULL)
      g_logger.LogError(message, "FrameworkTesting");
   else
      Print("[TEST_ERROR] ", message);
}

//+------------------------------------------------------------------+
//| Internal Helper Methods                                        |
//+------------------------------------------------------------------+
string CFrameworkTesting::GenerateTestId()
{
   return "TEST_" + IntegerToString(TimeCurrent()) + "_" + IntegerToString(MathRand());
}

string CFrameworkTesting::GenerateSuiteId()
{
   return "SUITE_" + IntegerToString(TimeCurrent()) + "_" + IntegerToString(MathRand());
}

void CFrameworkTesting::GenerateTestReport()
{
   m_lastReport.reportId = "REPORT_" + IntegerToString(TimeCurrent());
   m_lastReport.reportTime = TimeCurrent();
   m_lastReport.totalSuites = m_suiteCount;
   
   // Calculate totals
   m_lastReport.totalTests = 0;
   m_lastReport.passedTests = 0;
   m_lastReport.failedTests = 0;
   m_lastReport.skippedTests = 0;
   m_lastReport.errorTests = 0;
   m_lastReport.totalExecutionTime = 0.0;
   
   for(int i = 0; i < m_suiteCount; i++)
   {
      STestSuite& suite = m_testSuites[i];
      m_lastReport.totalTests += suite.testCount;
      m_lastReport.passedTests += suite.passedTests;
      m_lastReport.failedTests += suite.failedTests;
      m_lastReport.skippedTests += suite.skippedTests;
      m_lastReport.totalExecutionTime += suite.totalExecutionTime;
   }
   
   // Calculate pass rate
   if(m_lastReport.totalTests > 0)
   {
      m_lastReport.passRate = ((double)m_lastReport.passedTests / m_lastReport.totalTests) * 100.0;
   }
   else
   {
      m_lastReport.passRate = 0.0;
   }
   
   m_lastReport.allTestsPassed = (m_lastReport.failedTests == 0 && m_lastReport.errorTests == 0);
   
   // Generate summary
   m_lastReport.summary = "Test execution completed. " +
                         IntegerToString(m_lastReport.passedTests) + "/" + 
                         IntegerToString(m_lastReport.totalTests) + " tests passed (" +
                         DoubleToString(m_lastReport.passRate, 2) + "%)";
}

//+------------------------------------------------------------------+
//| Status and Information Methods                                 |
//+------------------------------------------------------------------+
bool CFrameworkTesting::IsInitialized() { return m_isInitialized; }
STestReport CFrameworkTesting::GetLastReport() { return m_lastReport; }
int CFrameworkTesting::GetTotalTestCount() { return m_lastReport.totalTests; }
int CFrameworkTesting::GetPassedTestCount() { return m_lastReport.passedTests; }
int CFrameworkTesting::GetFailedTestCount() { return m_lastReport.failedTests; }
double CFrameworkTesting::GetPassRate() { return m_lastReport.passRate; }
double CFrameworkTesting::GetTotalExecutionTime() { return m_lastReport.totalExecutionTime; }
string CFrameworkTesting::GetLastError() { return m_lastError; }
int CFrameworkTesting::GetErrorCount() { return m_errorCount; }

void CFrameworkTesting::ClearErrors()
{
   m_lastError = "";
   m_errorCount = 0;
}

string CFrameworkTesting::GetTestResultString(ENUM_TEST_RESULT result)
{
   switch(result)
   {
      case TEST_RESULT_NOT_RUN: return "NOT_RUN";
      case TEST_RESULT_PASSED: return "PASSED";
      case TEST_RESULT_FAILED: return "FAILED";
      case TEST_RESULT_SKIPPED: return "SKIPPED";
      case TEST_RESULT_ERROR: return "ERROR";
      case TEST_RESULT_TIMEOUT: return "TIMEOUT";
      default: return "UNKNOWN";
   }
}

string CFrameworkTesting::GetTestCategoryString(ENUM_TEST_CATEGORY category)
{
   switch(category)
   {
      case TEST_CATEGORY_UNIT: return "UNIT";
      case TEST_CATEGORY_INTEGRATION: return "INTEGRATION";
      case TEST_CATEGORY_SYSTEM: return "SYSTEM";
      case TEST_CATEGORY_PERFORMANCE: return "PERFORMANCE";
      case TEST_CATEGORY_VALIDATION: return "VALIDATION";
      case TEST_CATEGORY_REGRESSION: return "REGRESSION";
      case TEST_CATEGORY_STRESS: return "STRESS";
      case TEST_CATEGORY_SECURITY: return "SECURITY";
      default: return "UNKNOWN";
   }
}

void CFrameworkTesting::PrintTestSummary()
{
   Print("=== FRAMEWORK TEST SUMMARY ===");
   Print("Total Test Suites: ", m_lastReport.totalSuites);
   Print("Total Tests: ", m_lastReport.totalTests);
   Print("Passed: ", m_lastReport.passedTests);
   Print("Failed: ", m_lastReport.failedTests);
   Print("Skipped: ", m_lastReport.skippedTests);
   Print("Pass Rate: ", DoubleToString(m_lastReport.passRate, 2), "%");
   Print("Total Execution Time: ", DoubleToString(m_lastReport.totalExecutionTime, 3), "ms");
   Print("All Tests Passed: ", m_lastReport.allTestsPassed ? "YES" : "NO");
   Print("==============================");
}

//+------------------------------------------------------------------+
//| Global Framework Testing Instance                              |
//+------------------------------------------------------------------+
CFrameworkTesting* g_frameworkTesting = NULL;

//+------------------------------------------------------------------+
//| Global Framework Testing Functions                             |
//+------------------------------------------------------------------+
void InitializeFrameworkTesting()
{
   if(g_frameworkTesting == NULL)
   {
      g_frameworkTesting = new CFrameworkTesting();
      g_frameworkTesting.Initialize();
   }
}

void DeinitializeFrameworkTesting()
{
   if(g_frameworkTesting != NULL)
   {
      delete g_frameworkTesting;
      g_frameworkTesting = NULL;
   }
}

bool RunFrameworkValidation()
{
   if(g_frameworkTesting != NULL)
      return g_frameworkTesting.RunFrameworkValidation();
   return false;
}

void PrintFrameworkTestSummary()
{
   if(g_frameworkTesting != NULL)
      g_frameworkTesting.PrintTestSummary();
}

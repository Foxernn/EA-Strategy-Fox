//+------------------------------------------------------------------+
//|                                           TestRunner.mqh       |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Basic testing framework for Advanced Grid EA                    |
//+------------------------------------------------------------------+

#ifndef TEST_RUNNER_MQH
#define TEST_RUNNER_MQH

//+------------------------------------------------------------------+
//| Test Result Structure                                            |
//+------------------------------------------------------------------+
struct STestResult
{
    string testName;
    bool   passed;
    string message;
    double executionTime;
};

//+------------------------------------------------------------------+
//| Test Runner Class                                                |
//+------------------------------------------------------------------+
class CTestRunner
{
private:
    STestResult m_results[];
    int         m_totalTests;
    int         m_passedTests;
    int         m_failedTests;
    
public:
                CTestRunner();
               ~CTestRunner();
    
    void        RunTest(string testName, bool result, string message = "");
    void        Assert(bool condition, string message);
    void        AssertEquals(double expected, double actual, string message, double tolerance = 0.00001);
    void        AssertEquals(int expected, int actual, string message);
    void        AssertEquals(string expected, string actual, string message);
    
    void        PrintResults();
    bool        AllTestsPassed();
    
private:
    void        AddResult(string testName, bool passed, string message);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CTestRunner::CTestRunner()
{
    ArrayResize(m_results, 0);
    m_totalTests = 0;
    m_passedTests = 0;
    m_failedTests = 0;
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CTestRunner::~CTestRunner()
{
    ArrayFree(m_results);
}

//+------------------------------------------------------------------+
//| Run Test                                                         |
//+------------------------------------------------------------------+
void CTestRunner::RunTest(string testName, bool result, string message = "")
{
    AddResult(testName, result, message);
}

//+------------------------------------------------------------------+
//| Assert Condition                                                 |
//+------------------------------------------------------------------+
void CTestRunner::Assert(bool condition, string message)
{
    if(!condition)
    {
        AddResult("Assert", false, message);
    }
}

//+------------------------------------------------------------------+
//| Assert Equals (double)                                          |
//+------------------------------------------------------------------+
void CTestRunner::AssertEquals(double expected, double actual, string message, double tolerance = 0.00001)
{
    bool result = MathAbs(expected - actual) <= tolerance;
    string resultMessage = StringFormat("%s - Expected: %.5f, Actual: %.5f", message, expected, actual);
    AddResult("AssertEquals", result, resultMessage);
}

//+------------------------------------------------------------------+
//| Assert Equals (int)                                             |
//+------------------------------------------------------------------+
void CTestRunner::AssertEquals(int expected, int actual, string message)
{
    bool result = (expected == actual);
    string resultMessage = StringFormat("%s - Expected: %d, Actual: %d", message, expected, actual);
    AddResult("AssertEquals", result, resultMessage);
}

//+------------------------------------------------------------------+
//| Assert Equals (string)                                          |
//+------------------------------------------------------------------+
void CTestRunner::AssertEquals(string expected, string actual, string message)
{
    bool result = (expected == actual);
    string resultMessage = StringFormat("%s - Expected: '%s', Actual: '%s'", message, expected, actual);
    AddResult("AssertEquals", result, resultMessage);
}

//+------------------------------------------------------------------+
//| Add Test Result                                                  |
//+------------------------------------------------------------------+
void CTestRunner::AddResult(string testName, bool passed, string message)
{
    ArrayResize(m_results, m_totalTests + 1);
    
    m_results[m_totalTests].testName = testName;
    m_results[m_totalTests].passed = passed;
    m_results[m_totalTests].message = message;
    m_results[m_totalTests].executionTime = 0.0;
    
    m_totalTests++;
    
    if(passed)
        m_passedTests++;
    else
        m_failedTests++;
}

//+------------------------------------------------------------------+
//| Print Test Results                                              |
//+------------------------------------------------------------------+
void CTestRunner::PrintResults()
{
    Print("=== TEST RESULTS ===");
    Print(StringFormat("Total Tests: %d | Passed: %d | Failed: %d", m_totalTests, m_passedTests, m_failedTests));
    Print("");
    
    for(int i = 0; i < m_totalTests; i++)
    {
        string status = m_results[i].passed ? "PASS" : "FAIL";
        Print(StringFormat("[%s] %s: %s", status, m_results[i].testName, m_results[i].message));
    }
    
    Print("");
    if(AllTestsPassed())
        Print("ALL TESTS PASSED!");
    else
        Print("SOME TESTS FAILED!");
}

//+------------------------------------------------------------------+
//| Check if all tests passed                                       |
//+------------------------------------------------------------------+
bool CTestRunner::AllTestsPassed()
{
    return (m_failedTests == 0);
}

#endif // TEST_RUNNER_MQH
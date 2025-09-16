//+------------------------------------------------------------------+
//|                                   ParameterValidatorTest.mq5   |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Unit tests for Parameter Validator                              |
//+------------------------------------------------------------------+

#property script_show_inputs

// Include test framework
#include "..\..\Tests\UnitTests\Framework\TestRunner.mqh"

// Include system under test
#include "..\..\Source\Include\AdvancedGridEA\Core\ParameterValidator.mqh"

// Test parameters (simplified for testing)
input int    TestMagicNumber = 1000;
input double TestLSAmount = 0.01;
input int    TestMaxLevels = 12;
input double TestPSAmount = 21.0;
input double TestLSMultiplier = 1.5;

//+------------------------------------------------------------------+
//| Script program start function                                   |
//+------------------------------------------------------------------+
void OnStart()
{
    CTestRunner* testRunner = new CTestRunner();
    
    Print("Starting Parameter Validator Tests...");
    
    // Run all tests
    TestMagicNumberValidation(testRunner);
    TestLotSizeValidation(testRunner);
    TestMaxLevelsValidation(testRunner);
    TestPSAmountValidation(testRunner);
    TestMultiplierValidation(testRunner);
    
    // Print results
    testRunner.PrintResults();
    
    delete testRunner;
}

//+------------------------------------------------------------------+
//| Test Magic Number Validation                                    |
//+------------------------------------------------------------------+
void TestMagicNumberValidation(CTestRunner* runner)
{
    CParameterValidator* validator = new CParameterValidator();
    
    // Test valid magic numbers
    runner.RunTest("ValidMagicNumber_1000", validator.ValidateMagicNumber(1000), "Should accept 1000");
    runner.RunTest("ValidMagicNumber_50000", validator.ValidateMagicNumber(50000), "Should accept 50000");
    runner.RunTest("ValidMagicNumber_99999", validator.ValidateMagicNumber(99999), "Should accept 99999");
    
    // Test invalid magic numbers
    runner.RunTest("InvalidMagicNumber_999", !validator.ValidateMagicNumber(999), "Should reject 999");
    runner.RunTest("InvalidMagicNumber_100000", !validator.ValidateMagicNumber(100000), "Should reject 100000");
    runner.RunTest("InvalidMagicNumber_0", !validator.ValidateMagicNumber(0), "Should reject 0");
    
    delete validator;
}

//+------------------------------------------------------------------+
//| Test Lot Size Validation                                        |
//+------------------------------------------------------------------+
void TestLotSizeValidation(CTestRunner* runner)
{
    CParameterValidator* validator = new CParameterValidator();
    
    // Get symbol lot specifications
    double minLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
    double maxLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
    
    // Test valid lot sizes
    runner.RunTest("ValidLotSize_Min", validator.ValidateLotSize(minLot), "Should accept minimum lot size");
    runner.RunTest("ValidLotSize_0.1", validator.ValidateLotSize(0.1), "Should accept 0.1 lots");
    runner.RunTest("ValidLotSize_1.0", validator.ValidateLotSize(1.0), "Should accept 1.0 lots");
    
    // Test invalid lot sizes
    runner.RunTest("InvalidLotSize_0", !validator.ValidateLotSize(0.0), "Should reject 0.0 lots");
    runner.RunTest("InvalidLotSize_Negative", !validator.ValidateLotSize(-0.1), "Should reject negative lots");
    
    if(maxLot < 1000) // Only test if max lot is reasonable
    {
        runner.RunTest("InvalidLotSize_TooLarge", !validator.ValidateLotSize(maxLot + 1.0), "Should reject oversized lots");
    }
    
    delete validator;
}

//+------------------------------------------------------------------+
//| Test Max Levels Validation                                      |
//+------------------------------------------------------------------+
void TestMaxLevelsValidation(CTestRunner* runner)
{
    CParameterValidator* validator = new CParameterValidator();
    
    // Test valid max levels
    runner.RunTest("ValidMaxLevels_1", validator.ValidateMaxLevels(1), "Should accept 1 level");
    runner.RunTest("ValidMaxLevels_12", validator.ValidateMaxLevels(12), "Should accept 12 levels");
    runner.RunTest("ValidMaxLevels_50", validator.ValidateMaxLevels(50), "Should accept 50 levels");
    runner.RunTest("ValidMaxLevels_100", validator.ValidateMaxLevels(100), "Should accept 100 levels");
    
    // Test invalid max levels
    runner.RunTest("InvalidMaxLevels_0", !validator.ValidateMaxLevels(0), "Should reject 0 levels");
    runner.RunTest("InvalidMaxLevels_Negative", !validator.ValidateMaxLevels(-1), "Should reject negative levels");
    runner.RunTest("InvalidMaxLevels_TooLarge", !validator.ValidateMaxLevels(101), "Should reject > 100 levels");
    
    delete validator;
}

//+------------------------------------------------------------------+
//| Test PS Amount Validation                                       |
//+------------------------------------------------------------------+
void TestPSAmountValidation(CTestRunner* runner)
{
    CParameterValidator* validator = new CParameterValidator();
    
    // Test valid PS amounts
    runner.RunTest("ValidPSAmount_1", validator.ValidatePSAmount(1.0), "Should accept 1.0 pips");
    runner.RunTest("ValidPSAmount_21", validator.ValidatePSAmount(21.0), "Should accept 21.0 pips");
    runner.RunTest("ValidPSAmount_100", validator.ValidatePSAmount(100.0), "Should accept 100.0 pips");
    
    // Test invalid PS amounts
    runner.RunTest("InvalidPSAmount_0", !validator.ValidatePSAmount(0.0), "Should reject 0.0 pips");
    runner.RunTest("InvalidPSAmount_Negative", !validator.ValidatePSAmount(-1.0), "Should reject negative pips");
    
    delete validator;
}

//+------------------------------------------------------------------+
//| Test Multiplier Validation                                      |
//+------------------------------------------------------------------+
void TestMultiplierValidation(CTestRunner* runner)
{
    CParameterValidator* validator = new CParameterValidator();
    
    // Test valid multipliers
    runner.RunTest("ValidMultiplier_1.0", validator.ValidateMultiplier(1.0), "Should accept 1.0 multiplier");
    runner.RunTest("ValidMultiplier_1.5", validator.ValidateMultiplier(1.5), "Should accept 1.5 multiplier");
    runner.RunTest("ValidMultiplier_2.0", validator.ValidateMultiplier(2.0), "Should accept 2.0 multiplier");
    runner.RunTest("ValidMultiplier_10.0", validator.ValidateMultiplier(10.0), "Should accept 10.0 multiplier");
    
    // Test invalid multipliers
    runner.RunTest("InvalidMultiplier_0.9", !validator.ValidateMultiplier(0.9), "Should reject < 1.0 multiplier");
    runner.RunTest("InvalidMultiplier_10.1", !validator.ValidateMultiplier(10.1), "Should reject > 10.0 multiplier");
    runner.RunTest("InvalidMultiplier_0", !validator.ValidateMultiplier(0.0), "Should reject 0.0 multiplier");
    
    delete validator;
}
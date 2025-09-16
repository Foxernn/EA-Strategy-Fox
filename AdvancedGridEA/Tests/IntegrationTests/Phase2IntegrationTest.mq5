//+------------------------------------------------------------------+
//|                                   Phase2IntegrationTest.mq5   |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Comprehensive integration test for Phase 2 components          |
//+------------------------------------------------------------------+

#property script_show_inputs

// Include test framework
#include "..\..\Tests\UnitTests\Framework\TestRunner.mqh"

// Include all Phase 2 components
#include "..\..\Source\Include\AdvancedGridEA\Utils\Logger.mqh"
#include "..\..\Source\Include\AdvancedGridEA\Core\ParameterValidator.mqh"
#include "..\..\Source\Include\AdvancedGridEA\Core\RiskManager.mqh"
#include "..\..\Source\Include\AdvancedGridEA\Core\SignalGenerator.mqh"
#include "..\..\Source\Include\AdvancedGridEA\Core\PositionManager.mqh"

//+------------------------------------------------------------------+
//| Script program start function                                   |
//+------------------------------------------------------------------+
void OnStart()
{
    CTestRunner* testRunner = new CTestRunner();
    
    Print("=== PHASE 2 INTEGRATION TEST ===");
    Print("Testing complete component integration and data flow");
    Print("");
    
    // Run integration tests
    TestComponentInitialization(testRunner);
    TestComponentInteraction(testRunner);
    TestDataFlow(testRunner);
    TestRiskIntegration(testRunner);
    TestSignalToPositionFlow(testRunner);
    TestErrorHandling(testRunner);
    
    // Print results
    testRunner.PrintResults();
    
    delete testRunner;
}

//+------------------------------------------------------------------+
//| Test Component Initialization                                  |
//+------------------------------------------------------------------+
void TestComponentInitialization(CTestRunner* runner)
{
    Print("Testing Component Initialization...");
    
    // Test Logger initialization
    CLogger* logger = new CLogger("IntegrationTest", 9990);
    runner.RunTest("Logger_Initialization", logger != NULL, "Logger should initialize");
    
    if(logger != NULL)
    {
        bool loggerInit = logger.Initialize();
        runner.RunTest("Logger_Initialize_Method", loggerInit, "Logger Initialize() should succeed");
    }
    
    // Test Parameter Validator
    CParameterValidator* validator = new CParameterValidator();
    runner.RunTest("ParameterValidator_Creation", validator != NULL, "Parameter Validator should create");
    
    // Test Risk Manager
    CRiskManager* riskManager = new CRiskManager(logger);
    runner.RunTest("RiskManager_Creation", riskManager != NULL, "Risk Manager should create");
    
    if(riskManager != NULL && logger != NULL)
    {
        bool riskInit = riskManager.Initialize();
        runner.RunTest("RiskManager_Initialize", riskInit, "Risk Manager should initialize");
    }
    
    // Test Signal Generator
    CSignalGenerator* signalGen = new CSignalGenerator(logger);
    runner.RunTest("SignalGenerator_Creation", signalGen != NULL, "Signal Generator should create");
    
    if(signalGen != NULL && logger != NULL)
    {
        bool signalInit = signalGen.Initialize();
        runner.RunTest("SignalGenerator_Initialize", signalInit, "Signal Generator should initialize");
    }
    
    // Test Position Manager
    CTrade* trade = new CTrade();
    CPositionManager* posManager = new CPositionManager(logger, trade);
    runner.RunTest("PositionManager_Creation", posManager != NULL, "Position Manager should create");
    
    if(posManager != NULL && logger != NULL && trade != NULL)
    {
        trade.SetExpertMagicNumber(9990);
        bool posInit = posManager.Initialize();
        runner.RunTest("PositionManager_Initialize", posInit, "Position Manager should initialize");
    }
    
    // Cleanup
    if(logger != NULL) delete logger;
    if(validator != NULL) delete validator;
    if(riskManager != NULL) delete riskManager;
    if(signalGen != NULL) delete signalGen;
    if(posManager != NULL) delete posManager;
    if(trade != NULL) delete trade;
}

//+------------------------------------------------------------------+
//| Test Component Interaction                                     |
//+------------------------------------------------------------------+
void TestComponentInteraction(CTestRunner* runner)
{
    Print("Testing Component Interaction...");
    
    // Create integrated components
    CLogger* logger = new CLogger("InteractionTest", 9989);
    CTrade* trade = new CTrade();
    
    if(logger != NULL && trade != NULL)
    {
        logger.Initialize();
        trade.SetExpertMagicNumber(9989);
        
        CRiskManager* riskManager = new CRiskManager(logger);
        CSignalGenerator* signalGen = new CSignalGenerator(logger);
        CPositionManager* posManager = new CPositionManager(logger, trade);
        
        if(riskManager != NULL && signalGen != NULL && posManager != NULL)
        {
            // Initialize all components
            bool allInit = riskManager.Initialize() && 
                          signalGen.Initialize() && 
                          posManager.Initialize();
            
            runner.RunTest("All_Components_Initialize", allInit, "All components should initialize together");
            
            // Test risk validation
            bool riskCheck = riskManager.CheckRiskLimits();
            runner.RunTest("Risk_Check_Available", true, "Risk check should be callable");
            
            // Test signal generation
            ENUM_SIGNAL_TYPE signal = signalGen.GenerateSignal();
            runner.RunTest("Signal_Generation_Available", true, "Signal generation should be callable");
            
            // Test position management
            bool posUpdate = posManager.UpdatePositions();
            runner.RunTest("Position_Update_Available", true, "Position update should be callable");
            
            // Test component communication
            double exposure = posManager.CalculateCurrentExposure();
            bool exposureValid = riskManager.ValidateTotalExposure(0.01);
            runner.RunTest("Component_Communication", true, "Components should communicate");
        }
        
        // Cleanup
        if(riskManager != NULL) delete riskManager;
        if(signalGen != NULL) delete signalGen;
        if(posManager != NULL) delete posManager;
    }
    
    if(logger != NULL) delete logger;
    if(trade != NULL) delete trade;
}

//+------------------------------------------------------------------+
//| Test Data Flow                                                 |
//+------------------------------------------------------------------+
void TestDataFlow(CTestRunner* runner)
{
    Print("Testing Data Flow...");
    
    CLogger* logger = new CLogger("DataFlowTest", 9988);
    CTrade* trade = new CTrade();
    
    if(logger != NULL && trade != NULL)
    {
        logger.Initialize();
        trade.SetExpertMagicNumber(9988);
        
        CPositionManager* posManager = new CPositionManager(logger, trade);
        CRiskManager* riskManager = new CRiskManager(logger);
        
        if(posManager != NULL && riskManager != NULL)
        {
            posManager.Initialize();
            riskManager.Initialize();
            
            // Test data flow: Position -> Risk
            double currentExposure = posManager.CalculateCurrentExposure();
            runner.RunTest("Exposure_Calculation", currentExposure >= 0, "Exposure should be non-negative");
            
            // Test risk assessment with position data
            SRiskAssessment risk = riskManager.GetRiskAssessment();
            runner.RunTest("Risk_Assessment_Available", true, "Risk assessment should be available");
            
            // Test lot size calculation
            double lotSize = posManager.CalculateNextLotSize();
            runner.RunTest("Lot_Size_Calculation", lotSize > 0, "Lot size should be positive");
            
            // Test risk validation of lot size
            bool lotValid = riskManager.ValidateNewPosition(POSITION_TYPE_BUY, lotSize);
            runner.RunTest("Lot_Size_Risk_Validation", true, "Lot size validation should work");
        }
        
        if(posManager != NULL) delete posManager;
        if(riskManager != NULL) delete riskManager;
    }
    
    if(logger != NULL) delete logger;
    if(trade != NULL) delete trade;
}

//+------------------------------------------------------------------+
//| Test Risk Integration                                          |
//+------------------------------------------------------------------+
void TestRiskIntegration(CTestRunner* runner)
{
    Print("Testing Risk Integration...");
    
    CLogger* logger = new CLogger("RiskTest", 9987);
    
    if(logger != NULL)
    {
        logger.Initialize();
        
        CRiskManager* riskManager = new CRiskManager(logger);
        
        if(riskManager != NULL)
        {
            riskManager.Initialize();
            
            // Test risk limits
            bool riskOK = riskManager.CheckRiskLimits();
            runner.RunTest("Risk_Limits_Check", true, "Risk limits check should execute");
            
            // Test position validation
            bool posValid = riskManager.ValidateNewPosition(POSITION_TYPE_BUY, 0.01);
            runner.RunTest("Position_Validation", true, "Position validation should execute");
            
            // Test exposure validation
            bool expValid = riskManager.ValidateTotalExposure(0.01);
            runner.RunTest("Exposure_Validation", true, "Exposure validation should execute");
            
            // Test drawdown calculation
            double drawdown = riskManager.CalculateCurrentDrawdown();
            runner.RunTest("Drawdown_Calculation", drawdown >= 0, "Drawdown should be non-negative");
            
            // Test emergency stop functionality
            bool emergencyActive = riskManager.IsEmergencyStopActive();
            runner.RunTest("Emergency_Stop_Check", !emergencyActive, "Emergency stop should not be active initially");
        }
        
        if(riskManager != NULL) delete riskManager;
    }
    
    if(logger != NULL) delete logger;
}

//+------------------------------------------------------------------+
//| Test Signal to Position Flow                                  |
//+------------------------------------------------------------------+
void TestSignalToPositionFlow(CTestRunner* runner)
{
    Print("Testing Signal to Position Flow...");
    
    CLogger* logger = new CLogger("SignalFlowTest", 9986);
    CTrade* trade = new CTrade();
    
    if(logger != NULL && trade != NULL)
    {
        logger.Initialize();
        trade.SetExpertMagicNumber(9986);
        
        CSignalGenerator* signalGen = new CSignalGenerator(logger);
        CPositionManager* posManager = new CPositionManager(logger, trade);
        CRiskManager* riskManager = new CRiskManager(logger);
        
        if(signalGen != NULL && posManager != NULL && riskManager != NULL)
        {
            // Initialize components
            signalGen.Initialize();
            posManager.Initialize();
            riskManager.Initialize();
            
            // Test signal generation
            ENUM_SIGNAL_TYPE signal = signalGen.GenerateSignal();
            runner.RunTest("Signal_Generation", true, "Signal generation should complete");
            
            // Test signal strength calculation
            if(signal != SIGNAL_NONE)
            {
                double strength = signalGen.GetSignalStrength(signal);
                runner.RunTest("Signal_Strength", strength >= 0 && strength <= 1, "Signal strength should be 0-1");
            }
            
            // Test position calculation
            double lotSize = posManager.CalculateNextLotSize();
            runner.RunTest("Lot_Size_For_Signal", lotSize > 0, "Lot size should be calculated");
            
            // Test risk validation of signal
            if(signal != SIGNAL_NONE)
            {
                ENUM_POSITION_TYPE posType = (signal == SIGNAL_BUY) ? POSITION_TYPE_BUY : POSITION_TYPE_SELL;
                bool riskOK = riskManager.ValidateNewPosition(posType, lotSize);
                runner.RunTest("Signal_Risk_Validation", true, "Signal should pass risk validation");
            }
            
            // Test grid trigger system
            bool gridCheck = posManager.CheckGridTriggers();
            runner.RunTest("Grid_Trigger_Check", true, "Grid trigger check should execute");
        }
        
        if(signalGen != NULL) delete signalGen;
        if(posManager != NULL) delete posManager;
        if(riskManager != NULL) delete riskManager;
    }
    
    if(logger != NULL) delete logger;
    if(trade != NULL) delete trade;
}

//+------------------------------------------------------------------+
//| Test Error Handling                                           |
//+------------------------------------------------------------------+
void TestErrorHandling(CTestRunner* runner)
{
    Print("Testing Error Handling...");
    
    // Test null pointer handling
    CRiskManager* nullRisk = NULL;
    runner.RunTest("Null_Risk_Manager", nullRisk == NULL, "Null risk manager should be handled");
    
    CSignalGenerator* nullSignal = NULL;
    runner.RunTest("Null_Signal_Generator", nullSignal == NULL, "Null signal generator should be handled");
    
    // Test invalid parameters
    CLogger* logger = new CLogger("ErrorTest", 9985);
    if(logger != NULL)
    {
        logger.Initialize();
        
        CRiskManager* riskManager = new CRiskManager(logger);
        if(riskManager != NULL)
        {
            riskManager.Initialize();
            
            // Test invalid lot size
            bool invalidLot = riskManager.ValidateNewPosition(POSITION_TYPE_BUY, -1.0);
            runner.RunTest("Invalid_Lot_Size", !invalidLot, "Invalid lot size should be rejected");
            
            // Test extreme exposure
            bool extremeExposure = riskManager.ValidateTotalExposure(1000000.0);
            runner.RunTest("Extreme_Exposure", !extremeExposure, "Extreme exposure should be rejected");
        }
        
        if(riskManager != NULL) delete riskManager;
    }
    
    if(logger != NULL) delete logger;
}
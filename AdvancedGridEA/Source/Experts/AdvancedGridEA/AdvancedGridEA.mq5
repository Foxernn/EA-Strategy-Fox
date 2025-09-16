//+------------------------------------------------------------------+
//|                                           AdvancedGridEA.mq5    |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, Advanced Trading Systems"
#property link      "https://advancedtrading.com"
#property version   "1.00"
#property description "Advanced Grid Trading EA with Martingale and Filtering"

// Include necessary libraries
#include <Trade\Trade.mqh>
#include <Trade\PositionInfo.mqh>
#include <Trade\OrderInfo.mqh>
#include <Arrays\ArrayObj.mqh>

// Include custom headers
#include "..\..\Include\AdvancedGridEA\Enums\TradingEnums.mqh"
#include "..\..\Include\AdvancedGridEA\Enums\ParameterEnums.mqh"
#include "..\..\Include\AdvancedGridEA\Core\PositionManager.mqh"
#include "..\..\Include\AdvancedGridEA\Core\SignalGenerator.mqh"
#include "..\..\Include\AdvancedGridEA\Core\RiskManager.mqh"
#include "..\..\Include\AdvancedGridEA\Core\ParameterValidator.mqh"
#include "..\..\Include\AdvancedGridEA\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| INPUT PARAMETERS - BASIC SETTINGS                              |
//+------------------------------------------------------------------+
input group "=== BASIC SETTINGS ==="
input bool                    RandomizeStrategy = false;           // Randomize Strategy
input string                  StrategyName = "AdvancedGrid";       // Strategy Name
input int                     MagicNumber = 1000;                  // Magic Number
input ENUM_TRADE_DIRECTION    AllowTradeDirection = TRADE_DIRECTION_BOTH; // Allow Trade Direction
input ENUM_LOT_TYPE          StartingLotSizeType = LOT_TYPE_FIXED; // Starting Lot Size Type
input double                  LSAmount = 0.01;                     // LS Amount
input bool                    RandomizeLSAmount = false;           // Randomize LS Amount
input int                     MaxLSOffset = 10;                    // Max LS Offset (%)
input bool                    AutoScale = false;                   // Auto-Scale
input double                  PerCashAmount = 1000.0;              // Per Cash Amount//+------------------------------------------------------------------+
//| INPUT PARAMETERS - POSITION MANAGEMENT                         |
//+------------------------------------------------------------------+
input group "=== POSITION MANAGEMENT ==="
input double                  LSMultiplier = 1.5;                  // LS Multiplier
input int                     LSMultiplierInterval = 1;            // LS Multiplier Interval
input double                  MaxLotSize = 1000.0;                 // Max Lot Size
input ENUM_PIP_SIZE          PipSizeType = PIP_SIZE_STACKED;      // Pip Size Type
input ENUM_PS_DIRECTION      PSDirection = PS_DIRECTION_BOTH;     // PS Direction
input double                  PSAmount = 21.0;                     // PS Amount
input double                  PSMultiplier = 1.0;                  // PS Multiplier
input int                     MaxLevels = 12;                      // Max Levels

//+------------------------------------------------------------------+
//| INPUT PARAMETERS - ENTRY SETTINGS                              |
//+------------------------------------------------------------------+
input group "=== ENTRY SETTINGS ==="
input bool                    InvertEntryDirection = false;        // Invert Entry Direction
input bool                    UseEntryDelay = false;               // Use Entry Delay
input bool                    RandomizeDelay = false;              // Randomize Delay
input int                     MaxDelay = 5;                        // Max Delay (sec)
input bool                    UseBiDirectionalMode = false;        // Use Bi-Directional Mode
input bool                    UseCandlestickFilter = false;        // Use Candlestick Filter
input int                     CSFStart = 1;                        // CSF Start (hour)
input ENUM_TIMEFRAMES        CSFTimeframe = PERIOD_CURRENT;       // CSF Timeframe
input ENUM_CSF_TYPE          CSFType = CSF_TYPE_ALL_TRADES;       // CSF Type
input int                     MinTimeBetweenCSTrades = 5;          // Min Time Between CS Trades (min)

//+------------------------------------------------------------------+
//| INPUT PARAMETERS - GHOST TRADING                               |
//+------------------------------------------------------------------+
input group "=== GHOST TRADING ==="
input bool                    UseGhostTrades = false;              // Use Ghost Trades
input int                     GTPipStep = 21;                      // GT Pip Step
input int                     GTTP = 34;                           // GT TP
input int                     GTLevels = 6;                        // GT Levels
input ENUM_GT_DIRECTION      GTEntryDirection = GT_DIRECTION_COUNTER_TREND; // GT Entry Direction

//+------------------------------------------------------------------+
//| INPUT PARAMETERS - MOVING AVERAGE FILTER                       |
//+------------------------------------------------------------------+
input group "=== MOVING AVERAGE FILTER ==="
input bool                    UseMAFilter = false;                 // Use MA Filter
input ENUM_MA_FILTER         MAFilterType = MA_FILTER_CROSSES;    // MA Filter Type
input bool                    MAEntryDelay = false;                // MA Entry Delay
input ENUM_MA_METHOD         MAMethod = MODE_EMA;                  // MA Method
input int                     MAPeriodFast = 10;                   // MA Period Fast
input int                     MAPeriodSlow = 50;                   // MA Period Slow
input ENUM_APPLIED_PRICE     MAAppliedPrice = PRICE_CLOSE;        // MA Applied Price//+------------------------------------------------------------------+
//| GLOBAL VARIABLES                                                |
//+------------------------------------------------------------------+
CAdvancedGridEA*             g_ea = NULL;

//+------------------------------------------------------------------+
//| Main Expert Advisor Class                                       |
//+------------------------------------------------------------------+
class CAdvancedGridEA
{
private:
    // Core Components
    CPositionManager*     m_positionManager;
    CSignalGenerator*     m_signalGenerator;
    CRiskManager*         m_riskManager;
    CParameterValidator*  m_paramValidator;
    CLogger*              m_logger;
    CTrade*               m_trade;
    
    // Trading State
    bool                  m_isInitialized;
    datetime              m_lastTradeTime;
    datetime              m_lastTickTime;
    double                m_currentDrawdown;
    int                   m_totalTrades;
    
    // Performance Tracking
    double                m_startingBalance;
    double                m_peakBalance;
    double                m_maxDrawdown;
    
public:
    // Constructor/Destructor
                         CAdvancedGridEA();
                        ~CAdvancedGridEA();
    
    // Lifecycle Methods
    int                   OnInit();
    void                  OnTick();
    void                  OnDeinit(const int reason);
    void                  OnTrade();
    
    // Core Trading Methods
    bool                  ProcessSignals();
    bool                  ManagePositions();
    bool                  CheckRiskLimits();
    bool                  ExecuteEntry(ENUM_SIGNAL_TYPE signal);
    
    // Utility Methods
    bool                  IsNewBar();
    double                GetCurrentSpread();
    bool                  IsTradingAllowed();
    void                  UpdatePerformanceMetrics();
    
    // Getters
    bool                  IsInitialized() const { return m_isInitialized; }
    double                GetCurrentDrawdown() const { return m_currentDrawdown; }
    int                   GetTotalTrades() const { return m_totalTrades; }
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CAdvancedGridEA::CAdvancedGridEA()
{
    m_positionManager = NULL;
    m_signalGenerator = NULL;
    m_riskManager = NULL;
    m_paramValidator = NULL;
    m_logger = NULL;
    m_trade = NULL;
    
    m_isInitialized = false;
    m_lastTradeTime = 0;
    m_lastTickTime = 0;
    m_currentDrawdown = 0.0;
    m_totalTrades = 0;
    
    m_startingBalance = 0.0;
    m_peakBalance = 0.0;
    m_maxDrawdown = 0.0;
}//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CAdvancedGridEA::~CAdvancedGridEA()
{
    if(m_positionManager != NULL) delete m_positionManager;
    if(m_signalGenerator != NULL) delete m_signalGenerator;
    if(m_riskManager != NULL) delete m_riskManager;
    if(m_paramValidator != NULL) delete m_paramValidator;
    if(m_logger != NULL) delete m_logger;
    if(m_trade != NULL) delete m_trade;
}

//+------------------------------------------------------------------+
//| Initialization                                                   |
//+------------------------------------------------------------------+
int CAdvancedGridEA::OnInit()
{
    // Initialize logger first
    m_logger = new CLogger("AdvancedGridEA", MagicNumber);
    if(m_logger == NULL)
    {
        Print("ERROR: Failed to create logger");
        return INIT_FAILED;
    }
    
    m_logger.Info("Initializing Advanced Grid EA...");
    
    // Validate parameters
    m_paramValidator = new CParameterValidator();
    if(m_paramValidator == NULL)
    {
        m_logger.Error("Failed to create parameter validator");
        return INIT_FAILED;
    }
    
    if(!m_paramValidator.ValidateAllParameters())
    {
        m_logger.Error("Parameter validation failed");
        return INIT_PARAMETERS_INCORRECT;
    }
    
    // Initialize trading components
    m_trade = new CTrade();
    if(m_trade == NULL)
    {
        m_logger.Error("Failed to create trade object");
        return INIT_FAILED;
    }
    m_trade.SetExpertMagicNumber(MagicNumber);
    
    // Initialize core components
    m_positionManager = new CPositionManager(m_logger, m_trade);
    m_signalGenerator = new CSignalGenerator(m_logger);
    m_riskManager = new CRiskManager(m_logger);
    
    if(m_positionManager == NULL || m_signalGenerator == NULL || m_riskManager == NULL)
    {
        m_logger.Error("Failed to create core components");
        return INIT_FAILED;
    }
    
    // Initialize components
    if(!m_positionManager.Initialize() || 
       !m_signalGenerator.Initialize() || 
       !m_riskManager.Initialize())
    {
        m_logger.Error("Failed to initialize core components");
        return INIT_FAILED;
    }
    
    // Set initial performance metrics
    m_startingBalance = AccountInfoDouble(ACCOUNT_BALANCE);
    m_peakBalance = m_startingBalance;
    
    m_isInitialized = true;
    m_logger.Info("Advanced Grid EA initialized successfully");
    
    return INIT_SUCCEEDED;
}//+------------------------------------------------------------------+
//| Main tick processing                                             |
//+------------------------------------------------------------------+
void CAdvancedGridEA::OnTick()
{
    if(!m_isInitialized || !IsTradingAllowed())
        return;
    
    // Update performance metrics
    UpdatePerformanceMetrics();
    
    // Check risk limits first
    if(!CheckRiskLimits())
    {
        m_logger.Warning("Risk limits exceeded, skipping tick");
        return;
    }
    
    // Manage existing positions
    if(!ManagePositions())
    {
        m_logger.Error("Position management failed");
        return;
    }
    
    // Process new signals
    if(!ProcessSignals())
    {
        m_logger.Debug("Signal processing completed");
    }
    
    m_lastTickTime = TimeCurrent();
}

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
    // Create main EA instance
    g_ea = new CAdvancedGridEA();
    if(g_ea == NULL)
    {
        Print("ERROR: Failed to create EA instance");
        return INIT_FAILED;
    }
    
    // Initialize EA
    int result = g_ea.OnInit();
    if(result != INIT_SUCCEEDED)
    {
        delete g_ea;
        g_ea = NULL;
        return result;
    }
    
    return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
    if(g_ea != NULL)
    {
        g_ea.OnDeinit(reason);
        delete g_ea;
        g_ea = NULL;
    }
}

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
{
    if(g_ea != NULL)
    {
        g_ea.OnTick();
    }
}

//+------------------------------------------------------------------+
//| Trade function                                                   |
//+------------------------------------------------------------------+
void OnTrade()
{
    if(g_ea != NULL)
    {
        g_ea.OnTrade();
    }
}//+------------------------------------------------------------------+
//| Deinitialization                                                |
//+------------------------------------------------------------------+
void CAdvancedGridEA::OnDeinit(const int reason)
{
    if(m_logger != NULL)
    {
        string reasonText = "";
        switch(reason)
        {
            case REASON_PROGRAM:     reasonText = "Program terminated"; break;
            case REASON_REMOVE:      reasonText = "EA removed from chart"; break;
            case REASON_RECOMPILE:   reasonText = "EA recompiled"; break;
            case REASON_CHARTCHANGE: reasonText = "Chart changed"; break;
            case REASON_CHARTCLOSE:  reasonText = "Chart closed"; break;
            case REASON_PARAMETERS:  reasonText = "Parameters changed"; break;
            case REASON_ACCOUNT:     reasonText = "Account changed"; break;
            default:                 reasonText = "Unknown reason"; break;
        }
        
        m_logger.Info(StringFormat("Advanced Grid EA deinitialized - Reason: %s", reasonText));
        
        // Log final performance metrics
        double finalBalance = AccountInfoDouble(ACCOUNT_BALANCE);
        double totalReturn = ((finalBalance - m_startingBalance) / m_startingBalance) * 100.0;
        
        m_logger.Info(StringFormat("FINAL PERFORMANCE - Starting: %.2f | Final: %.2f | Return: %.2f%% | Max DD: %.2f%% | Total Trades: %d",
                                  m_startingBalance, finalBalance, totalReturn, m_maxDrawdown, m_totalTrades));
    }
}

//+------------------------------------------------------------------+
//| Trade event handler                                             |
//+------------------------------------------------------------------+
void CAdvancedGridEA::OnTrade()
{
    if(!m_isInitialized)
        return;
    
    // Update position manager with latest trade information
    if(m_positionManager != NULL)
    {
        m_positionManager.UpdatePositions();
    }
    
    // Update performance metrics
    UpdatePerformanceMetrics();
    
    // Log trade event
    if(m_logger != NULL)
    {
        m_logger.Debug("Trade event processed");
    }
}

//+------------------------------------------------------------------+
//| Process trading signals                                         |
//+------------------------------------------------------------------+
bool CAdvancedGridEA::ProcessSignals()
{
    if(m_signalGenerator == NULL)
        return false;
    
    // Generate new signal
    ENUM_SIGNAL_TYPE signal = m_signalGenerator.GenerateSignal();
    
    if(signal == SIGNAL_NONE)
        return true; // No signal, but not an error
    
    // Execute signal
    return ExecuteEntry(signal);
}

//+------------------------------------------------------------------+
//| Manage existing positions                                       |
//+------------------------------------------------------------------+
bool CAdvancedGridEA::ManagePositions()
{
    if(m_positionManager == NULL)
        return false;
    
    // Update position information
    if(!m_positionManager.UpdatePositions())
    {
        m_logger.Error("Failed to update positions");
        return false;
    }
    
    // Check for grid triggers
    if(!m_positionManager.CheckGridTriggers())
    {
        m_logger.Debug("Grid trigger check completed");
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Check risk limits                                               |
//+------------------------------------------------------------------+
bool CAdvancedGridEA::CheckRiskLimits()
{
    if(m_riskManager == NULL)
        return true; // No risk manager, allow trading
    
    return m_riskManager.CheckRiskLimits();
}

//+------------------------------------------------------------------+
//| Execute entry signal                                            |
//+------------------------------------------------------------------+
bool CAdvancedGridEA::ExecuteEntry(ENUM_SIGNAL_TYPE signal)
{
    if(m_positionManager == NULL || m_riskManager == NULL)
        return false;
    
    // Determine position type
    ENUM_POSITION_TYPE posType;
    if(signal == SIGNAL_BUY)
        posType = POSITION_TYPE_BUY;
    else if(signal == SIGNAL_SELL)
        posType = POSITION_TYPE_SELL;
    else
        return false; // Invalid signal
    
    // Calculate lot size
    double lotSize = m_positionManager.CalculateNextLotSize();
    
    // Validate with risk manager
    if(!m_riskManager.ValidateNewPosition(posType, lotSize))
    {
        m_logger.Warning("Position rejected by risk manager");
        return false;
    }
    
    // Execute the trade
    bool result = m_positionManager.OpenPosition(posType, lotSize);
    
    if(result)
    {
        m_totalTrades++;
        m_lastTradeTime = TimeCurrent();
        m_logger.Info(StringFormat("Position opened successfully - Type: %s, Lot: %.2f", 
                                  posType == POSITION_TYPE_BUY ? "BUY" : "SELL", lotSize));
    }
    
    return result;
}

//+------------------------------------------------------------------+
//| Check if new bar formed                                         |
//+------------------------------------------------------------------+
bool CAdvancedGridEA::IsNewBar()
{
    static datetime lastBarTime = 0;
    datetime currentBarTime = iTime(_Symbol, PERIOD_CURRENT, 0);
    
    if(currentBarTime != lastBarTime)
    {
        lastBarTime = currentBarTime;
        return true;
    }
    
    return false;
}

//+------------------------------------------------------------------+
//| Get current spread                                              |
//+------------------------------------------------------------------+
double CAdvancedGridEA::GetCurrentSpread()
{
    double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
    double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
    double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
    
    return (ask - bid) / point;
}

//+------------------------------------------------------------------+
//| Check if trading is allowed                                     |
//+------------------------------------------------------------------+
bool CAdvancedGridEA::IsTradingAllowed()
{
    // Check if trading is allowed in general
    if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED))
    {
        m_logger.Warning("Trading not allowed in terminal");
        return false;
    }
    
    // Check if EA trading is allowed
    if(!MQLInfoInteger(MQL_TRADE_ALLOWED))
    {
        m_logger.Warning("EA trading not allowed");
        return false;
    }
    
    // Check market status
    if(!SymbolInfoInteger(_Symbol, SYMBOL_TRADE_MODE))
    {
        m_logger.Warning("Trading not allowed for symbol");
        return false;
    }
    
    // Check spread
    double currentSpread = GetCurrentSpread();
    double maxSpread = 50.0; // Maximum allowed spread in pips
    
    if(currentSpread > maxSpread)
    {
        m_logger.Warning(StringFormat("Spread too high: %.1f pips", currentSpread));
        return false;
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Update performance metrics                                      |
//+------------------------------------------------------------------+
void CAdvancedGridEA::UpdatePerformanceMetrics()
{
    double currentBalance = AccountInfoDouble(ACCOUNT_BALANCE);
    double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);
    
    // Update peak balance
    if(currentBalance > m_peakBalance)
        m_peakBalance = currentBalance;
    
    // Calculate current drawdown
    if(m_peakBalance > 0)
    {
        m_currentDrawdown = ((m_peakBalance - currentEquity) / m_peakBalance) * 100.0;
        
        // Update maximum drawdown
        if(m_currentDrawdown > m_maxDrawdown)
            m_maxDrawdown = m_currentDrawdown;
    }
    
    // Log performance periodically
    static datetime lastPerfLog = 0;
    if(TimeCurrent() - lastPerfLog > 3600) // Every hour
    {
        if(m_logger != NULL)
        {
            m_logger.LogPerformance(currentBalance, currentEquity, m_currentDrawdown);
        }
        lastPerfLog = TimeCurrent();
    }
}//+------------------------------------------------------------------+
//| Enhanced Component Integration                                 |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Enhanced OnTick with Complete Integration                      |
//+------------------------------------------------------------------+
void CAdvancedGridEA::OnTick()
{
    if(!m_isInitialized)
        return;
    
    // Update all components with current market data
    UpdateAllComponents();
    
    // Check if trading is allowed
    if(!IsTradingAllowed())
        return;
    
    // Check risk limits first
    if(!CheckRiskLimits())
    {
        m_logger.Warning("Trading suspended due to risk limits");
        return;
    }
    
    // Process signals and manage positions
    ProcessTradingLogic();
    
    // Update performance metrics
    UpdatePerformanceMetrics();
    
    // Log periodic status
    LogPeriodicStatus();
}

//+------------------------------------------------------------------+
//| Update All Components                                          |
//+------------------------------------------------------------------+
void CAdvancedGridEA::UpdateAllComponents()
{
    // Update position manager
    if(m_positionManager != NULL)
    {
        m_positionManager.UpdatePositions();
        m_positionManager.UpdatePositionManagement(); // Trailing stops, break-even, etc.
    }
    
    // Update signal generator
    if(m_signalGenerator != NULL)
    {
        m_signalGenerator.UpdateIndicators();
    }
    
    // Update risk manager
    if(m_riskManager != NULL)
    {
        m_riskManager.CheckRiskLimits();
    }
}

//+------------------------------------------------------------------+
//| Process Trading Logic                                          |
//+------------------------------------------------------------------+
void CAdvancedGridEA::ProcessTradingLogic()
{
    // Check for new bar (optional - can trade on every tick)
    static datetime lastBarTime = 0;
    datetime currentBarTime = iTime(_Symbol, PERIOD_CURRENT, 0);
    bool isNewBar = (currentBarTime != lastBarTime);
    
    if(isNewBar)
    {
        lastBarTime = currentBarTime;
        
        // Process signals on new bar
        if(!ProcessSignals())
        {
            m_logger.Debug("Signal processing completed - no action taken");
        }
    }
    
    // Manage existing positions (every tick)
    if(!ManagePositions())
    {
        m_logger.Debug("Position management completed");
    }
    
    // Check grid triggers (every tick for precise execution)
    if(m_positionManager != NULL)
    {
        m_positionManager.CheckGridTriggers();
    }
}

//+------------------------------------------------------------------+
//| Enhanced Process Signals with Full Integration                |
//+------------------------------------------------------------------+
bool CAdvancedGridEA::ProcessSignals()
{
    if(m_signalGenerator == NULL)
        return false;
    
    // Generate signal with all filters
    ENUM_SIGNAL_TYPE signal = m_signalGenerator.GenerateSignal();
    
    if(signal == SIGNAL_NONE)
        return true; // No signal, but not an error
    
    // Get signal strength and details
    SSignalStrengthComponents strengthComponents = m_signalGenerator.CalculateSignalStrengthComponents(signal);
    
    // Log signal details
    m_logger.Info(StringFormat("Signal Generated: %s | Strength: %.2f | Confidence: %.2f",
                              signal == SIGNAL_BUY ? "BUY" : "SELL",
                              strengthComponents.overallStrength,
                              strengthComponents.confidence));
    
    // Check signal quality thresholds
    if(strengthComponents.overallStrength < 0.6 || strengthComponents.confidence < 0.7)
    {
        m_logger.Debug("Signal rejected due to insufficient strength or confidence");
        return false;
    }
    
    // Apply signal randomization
    if(!m_signalGenerator.PassesSignalRandomization(signal))
    {
        return false;
    }
    
    // Execute signal
    return ExecuteEntry(signal);
}

//+------------------------------------------------------------------+
//| Enhanced Execute Entry with Risk Integration                  |
//+------------------------------------------------------------------+
bool CAdvancedGridEA::ExecuteEntry(ENUM_SIGNAL_TYPE signal)
{
    if(m_positionManager == NULL || m_riskManager == NULL)
        return false;
    
    // Determine position type
    ENUM_POSITION_TYPE posType;
    if(signal == SIGNAL_BUY)
        posType = POSITION_TYPE_BUY;
    else if(signal == SIGNAL_SELL)
        posType = POSITION_TYPE_SELL;
    else
        return false;
    
    // Calculate lot size with risk considerations
    double lotSize = m_positionManager.CalculateNextLotSize();
    
    // Validate with risk manager
    if(!m_riskManager.ValidateNewPosition(posType, lotSize))
    {
        m_logger.Warning("Position rejected by risk manager");
        return false;
    }
    
    // Check exposure limits
    SExposureAnalysis exposure = m_positionManager.AnalyzeExposure();
    if(!m_positionManager.CheckExposureLimits())
    {
        m_logger.Warning("Position rejected due to exposure limits");
        return false;
    }
    
    // Apply entry price randomization if enabled
    double entryPrice = 0; // Market price
    if(m_signalGenerator != NULL)
    {
        double currentPrice = (posType == POSITION_TYPE_BUY) ? 
                             SymbolInfoDouble(_Symbol, SYMBOL_ASK) : 
                             SymbolInfoDouble(_Symbol, SYMBOL_BID);
        entryPrice = m_signalGenerator.ApplyEntryPriceRandomization(currentPrice, signal);
    }
    
    // Execute the trade
    bool result = m_positionManager.OpenPosition(posType, lotSize, entryPrice);
    
    if(result)
    {
        m_totalTrades++;
        m_lastTradeTime = TimeCurrent();
        
        // Update signal generator timing
        if(m_signalGenerator != NULL)
        {
            m_signalGenerator.UpdateEntryExecutionStats();
        }
        
        // Log successful execution
        m_logger.Info(StringFormat("Position opened successfully - Type: %s, Lot: %.2f, Price: %.5f", 
                                  posType == POSITION_TYPE_BUY ? "BUY" : "SELL", lotSize, entryPrice));
        
        // Log current portfolio status
        LogPortfolioStatus();
    }
    else
    {
        m_logger.Error("Failed to execute entry signal");
    }
    
    return result;
}

//+------------------------------------------------------------------+
//| Enhanced Check Risk Limits with Full Integration              |
//+------------------------------------------------------------------+
bool CAdvancedGridEA::CheckRiskLimits()
{
    if(m_riskManager == NULL)
        return true;
    
    // Get comprehensive risk assessment
    SRiskAssessment riskAssessment = m_riskManager.GetRiskAssessment();
    
    // Check if emergency stop is active
    if(m_riskManager.IsEmergencyStopActive())
    {
        m_logger.Critical("Emergency stop is active - all trading suspended");
        return false;
    }
    
    // Check individual risk components
    bool riskOK = m_riskManager.CheckRiskLimits();
    
    if(!riskOK)
    {
        // Log detailed risk status
        m_logger.Warning("Risk limits exceeded:");
        m_logger.Warning(StringFormat("Current Drawdown: %.2f%% (Max: %.2f%%)", 
                                     riskAssessment.currentDrawdown, riskAssessment.maxAllowedDrawdown));
        m_logger.Warning(StringFormat("Current Exposure: %.2f (Max: %.2f)", 
                                     riskAssessment.currentExposure, riskAssessment.maxAllowedExposure));
        m_logger.Warning(StringFormat("Margin Level: %.1f%%", riskAssessment.marginLevel));
    }
    
    return riskOK;
}

//+------------------------------------------------------------------+
//| Log Portfolio Status                                           |
//+------------------------------------------------------------------+
void CAdvancedGridEA::LogPortfolioStatus()
{
    if(m_positionManager == NULL)
        return;
    
    // Get position statistics
    string positionStats = m_positionManager.GetProgressionStats();
    m_logger.Info("PORTFOLIO STATUS: " + positionStats);
    
    // Get exposure analysis
    string exposureStats = m_positionManager.GetExposureSummary();
    m_logger.Info(exposureStats);
    
    // Get risk assessment
    if(m_riskManager != NULL)
    {
        SRiskAssessment risk = m_riskManager.GetRiskAssessment();
        m_logger.Info(StringFormat("RISK STATUS - DD: %.2f%% | Exposure: %.2f | Margin: %.1f%%",
                                  risk.currentDrawdown, risk.currentExposure, risk.marginLevel));
    }
}

//+------------------------------------------------------------------+
//| Log Periodic Status                                           |
//+------------------------------------------------------------------+
void CAdvancedGridEA::LogPeriodicStatus()
{
    static datetime lastStatusLog = 0;
    datetime currentTime = TimeCurrent();
    
    // Log status every 15 minutes
    if(currentTime - lastStatusLog > 900)
    {
        // Log market condition
        if(m_signalGenerator != NULL)
        {
            string marketCondition = m_signalGenerator.GetMarketConditionSummary();
            m_logger.Info("MARKET: " + marketCondition);
        }
        
        // Log signal generator status
        if(m_signalGenerator != NULL)
        {
            string signalStats = m_signalGenerator.GetEntryTimingStats();
            m_logger.Debug("SIGNALS: " + signalStats);
        }
        
        // Log performance summary
        LogPerformanceSummary();
        
        lastStatusLog = currentTime;
    }
}

//+------------------------------------------------------------------+
//| Log Performance Summary                                        |
//+------------------------------------------------------------------+
void CAdvancedGridEA::LogPerformanceSummary()
{
    double currentBalance = AccountInfoDouble(ACCOUNT_BALANCE);
    double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);
    double totalReturn = 0.0;
    
    if(m_startingBalance > 0)
    {
        totalReturn = ((currentBalance - m_startingBalance) / m_startingBalance) * 100.0;
    }
    
    m_logger.Info(StringFormat("PERFORMANCE - Balance: %.2f | Equity: %.2f | Return: %.2f%% | Max DD: %.2f%% | Trades: %d",
                              currentBalance, currentEquity, totalReturn, m_maxDrawdown, m_totalTrades));
}

//+------------------------------------------------------------------+
//| Enhanced Manage Positions with Full Integration               |
//+------------------------------------------------------------------+
bool CAdvancedGridEA::ManagePositions()
{
    if(m_positionManager == NULL)
        return false;
    
    // Update position information
    if(!m_positionManager.UpdatePositions())
    {
        m_logger.Error("Failed to update positions");
        return false;
    }
    
    // Check for grid triggers
    m_positionManager.CheckGridTriggers();
    
    // Update position management (trailing stops, break-even, etc.)
    m_positionManager.UpdatePositionManagement();
    
    // Optimize allocation if needed
    m_positionManager.OptimizeAllocation();
    
    return true;
}

//+------------------------------------------------------------------+
//| Get Component Status Summary                                  |
//+------------------------------------------------------------------+
string CAdvancedGridEA::GetComponentStatusSummary()
{
    string status = "COMPONENT STATUS:\n";
    
    // Position Manager Status
    if(m_positionManager != NULL)
    {
        status += "Position Manager: Active\n";
        status += m_positionManager.GetProgressionStats() + "\n";
    }
    else
    {
        status += "Position Manager: INACTIVE\n";
    }
    
    // Signal Generator Status
    if(m_signalGenerator != NULL)
    {
        status += "Signal Generator: Active\n";
        if(UseMAFilter)
        {
            status += m_signalGenerator.GetMAFilterStats() + "\n";
        }
    }
    else
    {
        status += "Signal Generator: INACTIVE\n";
    }
    
    // Risk Manager Status
    if(m_riskManager != NULL)
    {
        status += "Risk Manager: Active\n";
        SRiskAssessment risk = m_riskManager.GetRiskAssessment();
        status += StringFormat("Risk Status: %s\n", risk.riskLimitExceeded ? "EXCEEDED" : "OK");
    }
    else
    {
        status += "Risk Manager: INACTIVE\n";
    }
    
    return status;
}

//+------------------------------------------------------------------+
//| Component Health Check                                        |
//+------------------------------------------------------------------+
bool CAdvancedGridEA::PerformComponentHealthCheck()
{
    bool allHealthy = true;
    
    // Check Position Manager
    if(m_positionManager == NULL)
    {
        m_logger.Error("Position Manager is not initialized");
        allHealthy = false;
    }
    
    // Check Signal Generator
    if(m_signalGenerator == NULL)
    {
        m_logger.Error("Signal Generator is not initialized");
        allHealthy = false;
    }
    
    // Check Risk Manager
    if(m_riskManager == NULL)
    {
        m_logger.Error("Risk Manager is not initialized");
        allHealthy = false;
    }
    
    // Check Logger
    if(m_logger == NULL)
    {
        Print("Logger is not initialized");
        allHealthy = false;
    }
    
    if(allHealthy)
    {
        m_logger.Info("All components are healthy");
    }
    else
    {
        m_logger.Critical("Component health check failed");
    }
    
    return allHealthy;
}
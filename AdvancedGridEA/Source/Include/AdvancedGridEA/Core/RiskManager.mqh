//+------------------------------------------------------------------+
//|                                           RiskManager.mqh      |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Risk management and exposure control system                     |
//+------------------------------------------------------------------+

#ifndef RISK_MANAGER_MQH
#define RISK_MANAGER_MQH

#include "..\Enums\TradingEnums.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Risk Assessment Structure                                        |
//+------------------------------------------------------------------+
struct SRiskAssessment
{
    double                currentExposure;
    double                maxAllowedExposure;
    double                currentDrawdown;
    double                maxAllowedDrawdown;
    double                marginLevel;
    double                freeMargin;
    bool                  riskLimitExceeded;
    string                riskMessage;
};

//+------------------------------------------------------------------+
//| Risk Manager Class                                               |
//+------------------------------------------------------------------+
class CRiskManager
{
private:
    CLogger*              m_logger;
    
    // Risk limits
    double                m_maxDrawdownPercent;
    double                m_maxExposurePercent;
    double                m_minMarginLevel;
    double                m_maxLotSizeTotal;
    
    // Current risk state
    SRiskAssessment       m_currentRisk;
    double                m_peakBalance;
    double                m_startingBalance;
    
    // Emergency controls
    bool                  m_emergencyStopActive;
    datetime              m_lastRiskCheck;
    
public:
                         CRiskManager(CLogger* logger);
                        ~CRiskManager();
    
    bool                  Initialize();
    bool                  CheckRiskLimits();
    SRiskAssessment       GetRiskAssessment() const { return m_currentRisk; }
    
    // Risk validation methods
    bool                  ValidateNewPosition(ENUM_POSITION_TYPE type, double lotSize);
    bool                  ValidateTotalExposure(double additionalLots);
    bool                  ValidateDrawdownLimit();
    bool                  ValidateMarginRequirement(double lotSize);
    
    // Risk calculation methods
    double                CalculateCurrentDrawdown();
    double                CalculateCurrentExposure();
    double                CalculatePositionRisk(double lotSize, double stopLoss);
    double                CalculateMaxAllowedLotSize();
    
    // Emergency controls
    void                  ActivateEmergencyStop(string reason);
    void                  DeactivateEmergencyStop();
    bool                  IsEmergencyStopActive() const { return m_emergencyStopActive; }
    
    // Setters for risk limits
    void                  SetMaxDrawdown(double percent) { m_maxDrawdownPercent = percent; }
    void                  SetMaxExposure(double percent) { m_maxExposurePercent = percent; }
    void                  SetMinMarginLevel(double level) { m_minMarginLevel = level; }
    
private:
    void                  UpdateRiskAssessment();
    bool                  CheckMarginLevel();
    bool                  CheckExposureLimit();
    bool                  CheckDrawdownLimit();
    void                  LogRiskStatus();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CRiskManager::CRiskManager(CLogger* logger)
{
    m_logger = logger;
    
    // Set default risk limits
    m_maxDrawdownPercent = 20.0;    // 20% max drawdown
    m_maxExposurePercent = 10.0;    // 10% of balance max exposure
    m_minMarginLevel = 200.0;       // 200% minimum margin level
    m_maxLotSizeTotal = 10.0;       // 10 lots maximum total
    
    // Initialize risk state
    m_currentRisk.currentExposure = 0.0;
    m_currentRisk.maxAllowedExposure = 0.0;
    m_currentRisk.currentDrawdown = 0.0;
    m_currentRisk.maxAllowedDrawdown = m_maxDrawdownPercent;
    m_currentRisk.marginLevel = 0.0;
    m_currentRisk.freeMargin = 0.0;
    m_currentRisk.riskLimitExceeded = false;
    m_currentRisk.riskMessage = "";
    
    m_peakBalance = 0.0;
    m_startingBalance = 0.0;
    m_emergencyStopActive = false;
    m_lastRiskCheck = 0;
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CRiskManager::~CRiskManager()
{
    // No cleanup needed
}

//+------------------------------------------------------------------+
//| Initialize Risk Manager                                          |
//+------------------------------------------------------------------+
bool CRiskManager::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Risk Manager - Invalid logger object");
        return false;
    }
    
    m_logger.Info("Initializing Risk Manager...");
    
    // Set initial balance values
    m_startingBalance = AccountInfoDouble(ACCOUNT_BALANCE);
    m_peakBalance = m_startingBalance;
    
    // Calculate initial risk limits
    m_currentRisk.maxAllowedExposure = m_startingBalance * (m_maxExposurePercent / 100.0);
    
    m_logger.Info(StringFormat("Risk Manager initialized - Starting balance: %.2f, Max exposure: %.2f", 
                              m_startingBalance, m_currentRisk.maxAllowedExposure));
    
    return true;
}

//+------------------------------------------------------------------+
//| Check All Risk Limits                                           |
//+------------------------------------------------------------------+
bool CRiskManager::CheckRiskLimits()
{
    // Update risk assessment
    UpdateRiskAssessment();
    
    // Check emergency stop
    if(m_emergencyStopActive)
    {
        m_logger.Warning("Emergency stop is active - trading suspended");
        return false;
    }
    
    // Check individual risk components
    bool marginOK = CheckMarginLevel();
    bool exposureOK = CheckExposureLimit();
    bool drawdownOK = CheckDrawdownLimit();
    
    // Overall risk status
    bool riskOK = marginOK && exposureOK && drawdownOK;
    
    if(!riskOK)
    {
        m_currentRisk.riskLimitExceeded = true;
        LogRiskStatus();
        
        // Activate emergency stop if critical limits exceeded
        if(!marginOK || m_currentRisk.currentDrawdown > m_maxDrawdownPercent * 1.5)
        {
            ActivateEmergencyStop("Critical risk limits exceeded");
        }
    }
    else
    {
        m_currentRisk.riskLimitExceeded = false;
    }
    
    // Log risk status periodically
    if(TimeCurrent() - m_lastRiskCheck > 300) // Every 5 minutes
    {
        LogRiskStatus();
        m_lastRiskCheck = TimeCurrent();
    }
    
    return riskOK;
}

//+------------------------------------------------------------------+
//| Validate New Position                                           |
//+------------------------------------------------------------------+
bool CRiskManager::ValidateNewPosition(ENUM_POSITION_TYPE type, double lotSize)
{
    // Check if position would exceed exposure limits
    if(!ValidateTotalExposure(lotSize))
    {
        m_logger.Warning(StringFormat("Position rejected - would exceed exposure limit: %.2f", lotSize));
        return false;
    }
    
    // Check margin requirement
    if(!ValidateMarginRequirement(lotSize))
    {
        m_logger.Warning(StringFormat("Position rejected - insufficient margin for: %.2f lots", lotSize));
        return false;
    }
    
    // Check if lot size exceeds maximum
    if(lotSize > CalculateMaxAllowedLotSize())
    {
        m_logger.Warning(StringFormat("Position rejected - lot size too large: %.2f", lotSize));
        return false;
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Validate Total Exposure                                         |
//+------------------------------------------------------------------+
bool CRiskManager::ValidateTotalExposure(double additionalLots)
{
    double currentExposure = CalculateCurrentExposure();
    double newExposure = currentExposure + (additionalLots * 100000); // Assuming standard lot
    
    return newExposure <= m_currentRisk.maxAllowedExposure;
}

//+------------------------------------------------------------------+
//| Validate Drawdown Limit                                         |
//+------------------------------------------------------------------+
bool CRiskManager::ValidateDrawdownLimit()
{
    double currentDrawdown = CalculateCurrentDrawdown();
    return currentDrawdown <= m_maxDrawdownPercent;
}

//+------------------------------------------------------------------+
//| Validate Margin Requirement                                     |
//+------------------------------------------------------------------+
bool CRiskManager::ValidateMarginRequirement(double lotSize)
{
    double requiredMargin = 0.0;
    
    // Calculate required margin for the position
    if(!OrderCalcMargin(ORDER_TYPE_BUY, _Symbol, lotSize, 
                       SymbolInfoDouble(_Symbol, SYMBOL_ASK), requiredMargin))
    {
        m_logger.Error("Failed to calculate margin requirement");
        return false;
    }
    
    double freeMargin = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
    
    return freeMargin >= requiredMargin * 2.0; // Require 2x margin as safety buffer
}

//+------------------------------------------------------------------+
//| Calculate Current Drawdown                                      |
//+------------------------------------------------------------------+
double CRiskManager::CalculateCurrentDrawdown()
{
    double currentBalance = AccountInfoDouble(ACCOUNT_BALANCE);
    double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);
    
    // Update peak balance
    if(currentBalance > m_peakBalance)
        m_peakBalance = currentBalance;
    
    // Calculate drawdown from peak
    double drawdown = 0.0;
    if(m_peakBalance > 0)
    {
        drawdown = ((m_peakBalance - currentEquity) / m_peakBalance) * 100.0;
    }
    
    return MathMax(0.0, drawdown);
}

//+------------------------------------------------------------------+
//| Calculate Current Exposure                                      |
//+------------------------------------------------------------------+
double CRiskManager::CalculateCurrentExposure()
{
    double totalExposure = 0.0;
    
    // Sum up all position volumes
    for(int i = PositionsTotal() - 1; i >= 0; i--)
    {
        if(PositionGetSymbol(i) == _Symbol && PositionGetInteger(POSITION_MAGIC) == MagicNumber)
        {
            double volume = PositionGetDouble(POSITION_VOLUME);
            totalExposure += volume * 100000; // Convert to base currency
        }
    }
    
    return totalExposure;
}

//+------------------------------------------------------------------+
//| Calculate Maximum Allowed Lot Size                             |
//+------------------------------------------------------------------+
double CRiskManager::CalculateMaxAllowedLotSize()
{
    double balance = AccountInfoDouble(ACCOUNT_BALANCE);
    double maxExposureAmount = balance * (m_maxExposurePercent / 100.0);
    double currentExposure = CalculateCurrentExposure();
    double availableExposure = maxExposureAmount - currentExposure;
    
    double maxLots = availableExposure / 100000; // Convert to lots
    
    // Apply absolute maximum
    maxLots = MathMin(maxLots, m_maxLotSizeTotal);
    
    // Ensure minimum lot size compliance
    double minLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
    double stepLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
    
    if(maxLots < minLot)
        return 0.0;
    
    return MathFloor(maxLots / stepLot) * stepLot;
}

//+------------------------------------------------------------------+
//| Update Risk Assessment                                          |
//+------------------------------------------------------------------+
void CRiskManager::UpdateRiskAssessment()
{
    m_currentRisk.currentExposure = CalculateCurrentExposure();
    m_currentRisk.currentDrawdown = CalculateCurrentDrawdown();
    m_currentRisk.marginLevel = AccountInfoDouble(ACCOUNT_MARGIN_LEVEL);
    m_currentRisk.freeMargin = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
    
    // Update maximum allowed exposure based on current balance
    double currentBalance = AccountInfoDouble(ACCOUNT_BALANCE);
    m_currentRisk.maxAllowedExposure = currentBalance * (m_maxExposurePercent / 100.0);
}

//+------------------------------------------------------------------+
//| Check Margin Level                                             |
//+------------------------------------------------------------------+
bool CRiskManager::CheckMarginLevel()
{
    if(m_currentRisk.marginLevel == 0) // No positions
        return true;
    
    if(m_currentRisk.marginLevel < m_minMarginLevel)
    {
        m_currentRisk.riskMessage = StringFormat("Margin level too low: %.1f%%", m_currentRisk.marginLevel);
        return false;
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Check Exposure Limit                                           |
//+------------------------------------------------------------------+
bool CRiskManager::CheckExposureLimit()
{
    if(m_currentRisk.currentExposure > m_currentRisk.maxAllowedExposure)
    {
        m_currentRisk.riskMessage = StringFormat("Exposure limit exceeded: %.2f > %.2f", 
                                                m_currentRisk.currentExposure, m_currentRisk.maxAllowedExposure);
        return false;
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Check Drawdown Limit                                           |
//+------------------------------------------------------------------+
bool CRiskManager::CheckDrawdownLimit()
{
    if(m_currentRisk.currentDrawdown > m_maxDrawdownPercent)
    {
        m_currentRisk.riskMessage = StringFormat("Drawdown limit exceeded: %.2f%% > %.2f%%", 
                                                m_currentRisk.currentDrawdown, m_maxDrawdownPercent);
        return false;
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Activate Emergency Stop                                         |
//+------------------------------------------------------------------+
void CRiskManager::ActivateEmergencyStop(string reason)
{
    if(!m_emergencyStopActive)
    {
        m_emergencyStopActive = true;
        m_logger.Critical(StringFormat("EMERGENCY STOP ACTIVATED: %s", reason));
        
        // Send alert
        Alert(StringFormat("AdvancedGridEA - EMERGENCY STOP: %s", reason));
    }
}

//+------------------------------------------------------------------+
//| Deactivate Emergency Stop                                       |
//+------------------------------------------------------------------+
void CRiskManager::DeactivateEmergencyStop()
{
    if(m_emergencyStopActive)
    {
        m_emergencyStopActive = false;
        m_logger.Info("Emergency stop deactivated");
    }
}

//+------------------------------------------------------------------+
//| Log Risk Status                                                 |
//+------------------------------------------------------------------+
void CRiskManager::LogRiskStatus()
{
    string status = StringFormat("RISK STATUS - Exposure: %.2f/%.2f | Drawdown: %.2f%% | Margin: %.1f%% | Free Margin: %.2f",
                                m_currentRisk.currentExposure, m_currentRisk.maxAllowedExposure,
                                m_currentRisk.currentDrawdown, m_currentRisk.marginLevel, m_currentRisk.freeMargin);
    
    if(m_currentRisk.riskLimitExceeded)
    {
        m_logger.Warning(status + " | " + m_currentRisk.riskMessage);
    }
    else
    {
        m_logger.Info(status);
    }
}

#endif // RISK_MANAGER_MQH//+------------------------------------------------------------------+
//| Dynamic Risk Assessment System                                 |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Advanced Risk Metrics Structure                               |
//+------------------------------------------------------------------+
struct SAdvancedRiskMetrics
{
    double                valueAtRisk;          // VaR calculation
    double                expectedShortfall;    // Conditional VaR
    double                sharpeRatio;          // Risk-adjusted return
    double                maxDrawdownRisk;      // Projected max drawdown
    double                correlationRisk;      // Portfolio correlation risk
    double                liquidityRisk;        // Market liquidity risk
    double                leverageRisk;         // Leverage utilization risk
    double                concentrationRisk;    // Position concentration risk
    datetime              lastCalculation;
};

//+------------------------------------------------------------------+
//| Risk Scenario Structure                                        |
//+------------------------------------------------------------------+
struct SRiskScenario
{
    string                scenarioName;
    double                priceMovement;        // Price movement in pips
    double                projectedLoss;        // Projected loss amount
    double                probabilityWeight;    // Scenario probability
    double                timeHorizon;          // Time horizon in hours
};

//+------------------------------------------------------------------+
//| Dynamic Risk Thresholds                                       |
//+------------------------------------------------------------------+
struct SDynamicRiskThresholds
{
    double                currentVaR;
    double                maxAllowedVaR;
    double                currentLeverage;
    double                maxAllowedLeverage;
    double                currentConcentration;
    double                maxAllowedConcentration;
    double                adaptiveMultiplier;
    datetime              lastUpdate;
};

//+------------------------------------------------------------------+
//| Advanced risk metrics and thresholds                          |
//+------------------------------------------------------------------+
SAdvancedRiskMetrics     m_advancedMetrics;
SDynamicRiskThresholds   m_dynamicThresholds;
SRiskScenario            m_riskScenarios[5];

//+------------------------------------------------------------------+
//| Initialize Dynamic Risk Assessment                            |
//+------------------------------------------------------------------+
void CRiskManager::InitializeDynamicRiskAssessment()
{
    // Initialize advanced metrics
    m_advancedMetrics.valueAtRisk = 0.0;
    m_advancedMetrics.expectedShortfall = 0.0;
    m_advancedMetrics.sharpeRatio = 0.0;
    m_advancedMetrics.maxDrawdownRisk = 0.0;
    m_advancedMetrics.correlationRisk = 0.0;
    m_advancedMetrics.liquidityRisk = 0.0;
    m_advancedMetrics.leverageRisk = 0.0;
    m_advancedMetrics.concentrationRisk = 0.0;
    m_advancedMetrics.lastCalculation = 0;
    
    // Initialize dynamic thresholds
    m_dynamicThresholds.maxAllowedVaR = 5.0;           // 5% of balance
    m_dynamicThresholds.maxAllowedLeverage = 10.0;     // 10:1 leverage
    m_dynamicThresholds.maxAllowedConcentration = 30.0; // 30% max concentration
    m_dynamicThresholds.adaptiveMultiplier = 1.0;
    m_dynamicThresholds.lastUpdate = 0;
    
    // Initialize risk scenarios
    InitializeRiskScenarios();
    
    m_logger.Info("Dynamic risk assessment initialized");
}

//+------------------------------------------------------------------+
//| Initialize Risk Scenarios                                     |
//+------------------------------------------------------------------+
void CRiskManager::InitializeRiskScenarios()
{
    // Scenario 1: Normal market movement
    m_riskScenarios[0].scenarioName = "Normal Movement";
    m_riskScenarios[0].priceMovement = 50.0;  // 50 pips
    m_riskScenarios[0].probabilityWeight = 0.6; // 60% probability
    m_riskScenarios[0].timeHorizon = 24.0;    // 24 hours
    
    // Scenario 2: High volatility
    m_riskScenarios[1].scenarioName = "High Volatility";
    m_riskScenarios[1].priceMovement = 150.0; // 150 pips
    m_riskScenarios[1].probabilityWeight = 0.25; // 25% probability
    m_riskScenarios[1].timeHorizon = 24.0;
    
    // Scenario 3: Market shock
    m_riskScenarios[2].scenarioName = "Market Shock";
    m_riskScenarios[2].priceMovement = 300.0; // 300 pips
    m_riskScenarios[2].probabilityWeight = 0.1; // 10% probability
    m_riskScenarios[2].timeHorizon = 24.0;
    
    // Scenario 4: Flash crash
    m_riskScenarios[3].scenarioName = "Flash Crash";
    m_riskScenarios[3].priceMovement = 500.0; // 500 pips
    m_riskScenarios[3].probabilityWeight = 0.04; // 4% probability
    m_riskScenarios[3].timeHorizon = 1.0;     // 1 hour
    
    // Scenario 5: Black swan event
    m_riskScenarios[4].scenarioName = "Black Swan";
    m_riskScenarios[4].priceMovement = 1000.0; // 1000 pips
    m_riskScenarios[4].probabilityWeight = 0.01; // 1% probability
    m_riskScenarios[4].timeHorizon = 1.0;
    
    // Calculate projected losses for each scenario
    for(int i = 0; i < 5; i++)
    {
        m_riskScenarios[i].projectedLoss = CalculateScenarioLoss(m_riskScenarios[i]);
    }
}

//+------------------------------------------------------------------+
//| Enhanced Update Risk Assessment                               |
//+------------------------------------------------------------------+
void CRiskManager::UpdateRiskAssessment()
{
    datetime currentTime = TimeCurrent();
    
    // Update basic risk assessment
    m_currentRisk.currentExposure = CalculateCurrentExposure();
    m_currentRisk.currentDrawdown = CalculateCurrentDrawdown();
    m_currentRisk.marginLevel = AccountInfoDouble(ACCOUNT_MARGIN_LEVEL);
    m_currentRisk.freeMargin = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
    
    // Update advanced metrics (every 5 minutes)
    if(currentTime - m_advancedMetrics.lastCalculation > 300)
    {
        UpdateAdvancedRiskMetrics();
    }
    
    // Update dynamic thresholds (every hour)
    if(currentTime - m_dynamicThresholds.lastUpdate > 3600)
    {
        UpdateDynamicThresholds();
    }
    
    // Update maximum allowed exposure based on current balance
    double currentBalance = AccountInfoDouble(ACCOUNT_BALANCE);
    m_currentRisk.maxAllowedExposure = currentBalance * (m_maxExposurePercent / 100.0);
}

//+------------------------------------------------------------------+
//| Update Advanced Risk Metrics                                  |
//+------------------------------------------------------------------+
void CRiskManager::UpdateAdvancedRiskMetrics()
{
    // Calculate Value at Risk (VaR)
    m_advancedMetrics.valueAtRisk = CalculateValueAtRisk();
    
    // Calculate Expected Shortfall (Conditional VaR)
    m_advancedMetrics.expectedShortfall = CalculateExpectedShortfall();
    
    // Calculate Sharpe Ratio
    m_advancedMetrics.sharpeRatio = CalculateSharpeRatio();
    
    // Calculate Maximum Drawdown Risk
    m_advancedMetrics.maxDrawdownRisk = CalculateMaxDrawdownRisk();
    
    // Calculate Correlation Risk
    m_advancedMetrics.correlationRisk = CalculateCorrelationRisk();
    
    // Calculate Liquidity Risk
    m_advancedMetrics.liquidityRisk = CalculateLiquidityRisk();
    
    // Calculate Leverage Risk
    m_advancedMetrics.leverageRisk = CalculateLeverageRisk();
    
    // Calculate Concentration Risk
    m_advancedMetrics.concentrationRisk = CalculateConcentrationRisk();
    
    m_advancedMetrics.lastCalculation = TimeCurrent();
    
    m_logger.Debug("Advanced risk metrics updated");
}

//+------------------------------------------------------------------+
//| Calculate Value at Risk (VaR)                                 |
//+------------------------------------------------------------------+
double CRiskManager::CalculateValueAtRisk()
{
    // Simple VaR calculation using historical simulation
    double returns[];
    if(!GetHistoricalReturns(returns, 30)) // 30 periods
        return 0.0;
    
    // Sort returns in ascending order
    ArraySort(returns);
    
    // 95% VaR (5th percentile)
    int varIndex = (int)(ArraySize(returns) * 0.05);
    if(varIndex >= ArraySize(returns))
        varIndex = ArraySize(returns) - 1;
    
    double varReturn = returns[varIndex];
    double currentBalance = AccountInfoDouble(ACCOUNT_BALANCE);
    
    // Convert to monetary amount
    return MathAbs(varReturn * currentBalance);
}

//+------------------------------------------------------------------+
//| Calculate Expected Shortfall                                  |
//+------------------------------------------------------------------+
double CRiskManager::CalculateExpectedShortfall()
{
    // Expected Shortfall is the average of losses beyond VaR
    double returns[];
    if(!GetHistoricalReturns(returns, 30))
        return 0.0;
    
    ArraySort(returns);
    
    int varIndex = (int)(ArraySize(returns) * 0.05);
    if(varIndex <= 0)
        return 0.0;
    
    double sumTailLosses = 0.0;
    for(int i = 0; i < varIndex; i++)
    {
        sumTailLosses += returns[i];
    }
    
    double avgTailLoss = sumTailLosses / varIndex;
    double currentBalance = AccountInfoDouble(ACCOUNT_BALANCE);
    
    return MathAbs(avgTailLoss * currentBalance);
}

//+------------------------------------------------------------------+
//| Calculate Sharpe Ratio                                        |
//+------------------------------------------------------------------+
double CRiskManager::CalculateSharpeRatio()
{
    double returns[];
    if(!GetHistoricalReturns(returns, 30))
        return 0.0;
    
    // Calculate mean return
    double sumReturns = 0.0;
    for(int i = 0; i < ArraySize(returns); i++)
    {
        sumReturns += returns[i];
    }
    double meanReturn = sumReturns / ArraySize(returns);
    
    // Calculate standard deviation
    double sumSquaredDeviations = 0.0;
    for(int i = 0; i < ArraySize(returns); i++)
    {
        double deviation = returns[i] - meanReturn;
        sumSquaredDeviations += deviation * deviation;
    }
    double stdDev = MathSqrt(sumSquaredDeviations / ArraySize(returns));
    
    // Sharpe ratio (assuming risk-free rate = 0)
    if(stdDev > 0)
        return meanReturn / stdDev;
    
    return 0.0;
}

//+------------------------------------------------------------------+
//| Calculate Maximum Drawdown Risk                               |
//+------------------------------------------------------------------+
double CRiskManager::CalculateMaxDrawdownRisk()
{
    // Project maximum drawdown based on current positions and scenarios
    double maxProjectedLoss = 0.0;
    
    for(int i = 0; i < 5; i++)
    {
        double scenarioLoss = CalculateScenarioLoss(m_riskScenarios[i]);
        if(scenarioLoss > maxProjectedLoss)
        {
            maxProjectedLoss = scenarioLoss;
        }
    }
    
    double currentBalance = AccountInfoDouble(ACCOUNT_BALANCE);
    if(currentBalance > 0)
    {
        return (maxProjectedLoss / currentBalance) * 100.0; // Return as percentage
    }
    
    return 0.0;
}

//+------------------------------------------------------------------+
//| Calculate Correlation Risk                                    |
//+------------------------------------------------------------------+
double CRiskManager::CalculateCorrelationRisk()
{
    // For grid trading, positions are highly correlated
    // Risk increases with number of positions in same direction
    
    int buyPositions = 0;
    int sellPositions = 0;
    double totalVolume = 0.0;
    
    for(int i = PositionsTotal() - 1; i >= 0; i--)
    {
        if(!PositionSelectByIndex(i))
            continue;
            
        if(PositionGetInteger(POSITION_MAGIC) != MagicNumber ||
           PositionGetString(POSITION_SYMBOL) != _Symbol)
            continue;
        
        double volume = PositionGetDouble(POSITION_VOLUME);
        totalVolume += volume;
        
        if(PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY)
            buyPositions++;
        else
            sellPositions++;
    }
    
    if(buyPositions + sellPositions <= 1)
        return 0.0; // No correlation risk with single position
    
    // Higher correlation risk when all positions are in same direction
    double directionConcentration = MathMax(buyPositions, sellPositions) / (double)(buyPositions + sellPositions);
    
    // Scale by total volume
    double volumeRisk = totalVolume / 10.0; // Normalize to reasonable scale
    
    return directionConcentration * volumeRisk;
}

//+------------------------------------------------------------------+
//| Calculate Liquidity Risk                                      |
//+------------------------------------------------------------------+
double CRiskManager::CalculateLiquidityRisk()
{
    // Simple liquidity risk based on spread and market hours
    double currentSpread = SymbolInfoDouble(_Symbol, SYMBOL_ASK) - SymbolInfoDouble(_Symbol, SYMBOL_BID);
    double avgSpread = 2.0 * SymbolInfoDouble(_Symbol, SYMBOL_POINT); // Assume 2 pip average
    
    double spreadRisk = currentSpread / avgSpread;
    
    // Increase risk during low liquidity hours
    MqlDateTime timeStruct;
    TimeToStruct(TimeCurrent(), timeStruct);
    
    double timeRisk = 1.0;
    if(timeStruct.hour >= 22 || timeStruct.hour <= 2) // Low liquidity hours
    {
        timeRisk = 2.0;
    }
    else if(timeStruct.day_of_week == 0 || timeStruct.day_of_week == 6) // Weekend
    {
        timeRisk = 3.0;
    }
    
    return spreadRisk * timeRisk;
}

//+------------------------------------------------------------------+
//| Calculate Leverage Risk                                       |
//+------------------------------------------------------------------+
double CRiskManager::CalculateLeverageRisk()
{
    double equity = AccountInfoDouble(ACCOUNT_EQUITY);
    double margin = AccountInfoDouble(ACCOUNT_MARGIN);
    
    if(margin <= 0)
        return 0.0;
    
    double currentLeverage = margin / equity;
    m_dynamicThresholds.currentLeverage = currentLeverage;
    
    // Risk increases exponentially with leverage
    double leverageRatio = currentLeverage / m_dynamicThresholds.maxAllowedLeverage;
    
    return MathPow(leverageRatio, 2.0); // Quadratic increase in risk
}

//+------------------------------------------------------------------+
//| Calculate Concentration Risk                                  |
//+------------------------------------------------------------------+
double CRiskManager::CalculateConcentrationRisk()
{
    // All positions are in same symbol, so concentration is always high
    // Risk based on position size distribution
    
    double positions[];
    int posCount = 0;
    
    for(int i = PositionsTotal() - 1; i >= 0; i--)
    {
        if(!PositionSelectByIndex(i))
            continue;
            
        if(PositionGetInteger(POSITION_MAGIC) != MagicNumber ||
           PositionGetString(POSITION_SYMBOL) != _Symbol)
            continue;
        
        ArrayResize(positions, posCount + 1);
        positions[posCount] = PositionGetDouble(POSITION_VOLUME);
        posCount++;
    }
    
    if(posCount <= 1)
        return 0.0;
    
    // Calculate Herfindahl-Hirschman Index for concentration
    double totalVolume = 0.0;
    for(int i = 0; i < posCount; i++)
    {
        totalVolume += positions[i];
    }
    
    double hhi = 0.0;
    for(int i = 0; i < posCount; i++)
    {
        double share = positions[i] / totalVolume;
        hhi += share * share;
    }
    
    m_dynamicThresholds.currentConcentration = hhi * 100.0;
    
    return hhi;
}

//+------------------------------------------------------------------+
//| Update Dynamic Thresholds                                     |
//+------------------------------------------------------------------+
void CRiskManager::UpdateDynamicThresholds()
{
    // Adapt thresholds based on market conditions and performance
    
    // Get market volatility
    double volatility = GetCurrentVolatility();
    
    // Adjust thresholds based on volatility
    if(volatility > 2.0) // High volatility
    {
        m_dynamicThresholds.adaptiveMultiplier = 0.7; // Reduce risk limits
    }
    else if(volatility < 0.5) // Low volatility
    {
        m_dynamicThresholds.adaptiveMultiplier = 1.3; // Increase risk limits
    }
    else
    {
        m_dynamicThresholds.adaptiveMultiplier = 1.0; // Normal limits
    }
    
    // Adjust based on recent performance
    double recentReturn = GetRecentPerformance();
    if(recentReturn < -5.0) // Recent losses > 5%
    {
        m_dynamicThresholds.adaptiveMultiplier *= 0.8; // Reduce risk
    }
    else if(recentReturn > 5.0) // Recent gains > 5%
    {
        m_dynamicThresholds.adaptiveMultiplier *= 1.1; // Slightly increase risk
    }
    
    // Update current thresholds
    m_dynamicThresholds.currentVaR = m_advancedMetrics.valueAtRisk;
    
    m_dynamicThresholds.lastUpdate = TimeCurrent();
    
    m_logger.Debug(StringFormat("Dynamic thresholds updated - Multiplier: %.2f", 
                                m_dynamicThresholds.adaptiveMultiplier));
}

//+------------------------------------------------------------------+
//| Get Historical Returns                                         |
//+------------------------------------------------------------------+
bool CRiskManager::GetHistoricalReturns(double &returns[], int periods)
{
    double balances[];
    
    // This would ideally get historical balance data
    // For now, simulate with recent equity changes
    double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);
    
    ArrayResize(returns, periods);
    
    // Simulate returns based on current positions and price movements
    for(int i = 0; i < periods; i++)
    {
        // Simple simulation - would be replaced with actual historical data
        double randomReturn = (MathRand() / 16383.5 - 1.0) * 0.02; // ±2% random return
        returns[i] = randomReturn;
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Calculate Scenario Loss                                       |
//+------------------------------------------------------------------+
double CRiskManager::CalculateScenarioLoss(const SRiskScenario &scenario)
{
    double totalLoss = 0.0;
    double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
    double priceMovement = scenario.priceMovement * point;
    
    // Calculate loss for each position under this scenario
    for(int i = PositionsTotal() - 1; i >= 0; i--)
    {
        if(!PositionSelectByIndex(i))
            continue;
            
        if(PositionGetInteger(POSITION_MAGIC) != MagicNumber ||
           PositionGetString(POSITION_SYMBOL) != _Symbol)
            continue;
        
        double volume = PositionGetDouble(POSITION_VOLUME);
        ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
        
        double positionLoss = 0.0;
        
        if(posType == POSITION_TYPE_BUY)
        {
            // Buy position loses when price goes down
            positionLoss = priceMovement * volume * (-1.0);
        }
        else
        {
            // Sell position loses when price goes up
            positionLoss = priceMovement * volume;
        }
        
        // Convert to account currency
        double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
        double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
        
        if(tickSize > 0)
        {
            double ticks = MathAbs(positionLoss) / tickSize;
            totalLoss += ticks * tickValue;
        }
    }
    
    return MathMax(0.0, totalLoss); // Return only positive losses
}

//+------------------------------------------------------------------+
//| Get Current Volatility                                        |
//+------------------------------------------------------------------+
double CRiskManager::GetCurrentVolatility()
{
    // Simple volatility using ATR
    int atrHandle = iATR(_Symbol, PERIOD_CURRENT, 14);
    if(atrHandle == INVALID_HANDLE)
        return 1.0;
    
    double atrValues[];
    if(CopyBuffer(atrHandle, 0, 0, 1, atrValues) != 1)
    {
        IndicatorRelease(atrHandle);
        return 1.0;
    }
    
    IndicatorRelease(atrHandle);
    
    // Normalize to percentage
    double avgPrice = (SymbolInfoDouble(_Symbol, SYMBOL_BID) + SymbolInfoDouble(_Symbol, SYMBOL_ASK)) / 2.0;
    return (atrValues[0] / avgPrice) * 100.0;
}

//+------------------------------------------------------------------+
//| Get Recent Performance                                         |
//+------------------------------------------------------------------+
double CRiskManager::GetRecentPerformance()
{
    // Calculate performance over last 24 hours
    double currentBalance = AccountInfoDouble(ACCOUNT_BALANCE);
    
    // This would ideally use historical balance data
    // For now, estimate based on current equity vs balance
    double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);
    double unrealizedPnL = currentEquity - currentBalance;
    
    if(currentBalance > 0)
    {
        return (unrealizedPnL / currentBalance) * 100.0;
    }
    
    return 0.0;
}
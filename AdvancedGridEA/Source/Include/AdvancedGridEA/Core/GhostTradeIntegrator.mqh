//+------------------------------------------------------------------+
//|                                   GhostTradeIntegrator.mqh     |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Ghost trade integration with real trading decisions             |
//+------------------------------------------------------------------+

#ifndef GHOST_TRADE_INTEGRATOR_MQH
#define GHOST_TRADE_INTEGRATOR_MQH

#include "..\Data\GhostTradeData.mqh"
#include "..\Core\GhostTradeEngine.mqh"
#include "..\Analytics\GhostTradeAnalytics.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Integration Strategy Enumeration                               |
//+------------------------------------------------------------------+
enum ENUM_GHOST_INTEGRATION_STRATEGY
{
    GHOST_STRATEGY_PARALLEL,     // Run ghost trades parallel to real trades
    GHOST_STRATEGY_VALIDATION,   // Use ghost trades to validate signals
    GHOST_STRATEGY_OPTIMIZATION, // Use ghost trades for parameter optimization
    GHOST_STRATEGY_RISK_FILTER   // Use ghost trades as risk filter
};

//+------------------------------------------------------------------+
//| Signal Validation Result                                       |
//+------------------------------------------------------------------+
struct SSignalValidationResult
{
    bool                  isValid;
    double                confidence;
    string                validationReason;
    double                expectedProfit;
    double                riskAssessment;
    datetime              validationTime;
};

//+------------------------------------------------------------------+
//| Ghost Trade Integration Configuration                          |
//+------------------------------------------------------------------+
struct SGhostIntegrationConfig
{
    ENUM_GHOST_INTEGRATION_STRATEGY strategy;
    bool                  enableSignalValidation;
    bool                  enableRiskFiltering;
    bool                  enableParameterOptimization;
    double                validationThreshold;
    double                riskFilterThreshold;
    int                   validationPeriod;
    bool                  logIntegrationDecisions;
};

//+------------------------------------------------------------------+
//| Ghost Trade Integrator Class                                   |
//+------------------------------------------------------------------+
class CGhostTradeIntegrator
{
private:
    CLogger*              m_logger;
    CGhostTradeEngine*    m_ghostEngine;
    CGhostTradeAnalytics* m_analytics;
    SGhostIntegrationConfig m_config;
    
    // Integration state
    datetime              m_lastValidation;
    int                   m_validatedSignals;
    int                   m_rejectedSignals;
    double                m_validationAccuracy;
    
public:
                         CGhostTradeIntegrator(CLogger* logger, CGhostTradeEngine* ghostEngine, 
                                              CGhostTradeAnalytics* analytics);
                        ~CGhostTradeIntegrator();
    
    bool                  Initialize();
    void                  UpdateIntegration();
    
    // Signal validation
    SSignalValidationResult ValidateSignal(ENUM_SIGNAL_TYPE signal, double signalStrength);
    bool                  ShouldExecuteRealTrade(ENUM_SIGNAL_TYPE signal, double lotSize);
    
    // Risk filtering
    bool                  PassesGhostRiskFilter(ENUM_POSITION_TYPE type, double volume);
    double                CalculateRiskAdjustedLotSize(double baseLotSize);
    
    // Parameter optimization
    void                  OptimizeParametersFromGhost();
    bool                  ShouldAdjustParameters();
    
    // Integration management
    void                  SynchronizeWithRealTrades();
    void                  ProcessGhostTradeResults();
    
    // Configuration
    void                  SetConfiguration(const SGhostIntegrationConfig &config);
    SGhostIntegrationConfig GetConfiguration() const { return m_config; }
    
    // Statistics
    double                GetValidationAccuracy() const { return m_validationAccuracy; }
    int                   GetValidatedSignalsCount() const { return m_validatedSignals; }
    int                   GetRejectedSignalsCount() const { return m_rejectedSignals; }
    
    // Reporting
    string                GetIntegrationReport();
    string                GetValidationSummary();
    
private:
    void                  InitializeConfiguration();
    double                CalculateSignalConfidence(ENUM_SIGNAL_TYPE signal);
    bool                  AnalyzeGhostPerformance();
    void                  UpdateValidationAccuracy();
    void                  LogValidationDecision(const SSignalValidationResult &result);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CGhostTradeIntegrator::CGhostTradeIntegrator(CLogger* logger, CGhostTradeEngine* ghostEngine, 
                                           CGhostTradeAnalytics* analytics)
{
    m_logger = logger;
    m_ghostEngine = ghostEngine;
    m_analytics = analytics;
    
    // Initialize state
    m_lastValidation = 0;
    m_validatedSignals = 0;
    m_rejectedSignals = 0;
    m_validationAccuracy = 0.0;
    
    InitializeConfiguration();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CGhostTradeIntegrator::~CGhostTradeIntegrator()
{
    // Cleanup if needed
}

//+------------------------------------------------------------------+
//| Initialize Integration                                          |
//+------------------------------------------------------------------+
bool CGhostTradeIntegrator::Initialize()
{
    if(m_logger == NULL || m_ghostEngine == NULL)
    {
        Print("ERROR: Ghost Trade Integrator - Invalid dependencies");
        return false;
    }
    
    m_logger.Info("Initializing Ghost Trade Integrator...");
    
    // Reset statistics
    m_validatedSignals = 0;
    m_rejectedSignals = 0;
    m_validationAccuracy = 0.0;
    m_lastValidation = 0;
    
    m_logger.Info(StringFormat("Ghost Trade Integrator initialized - Strategy: %d, Validation: %s",
                              m_config.strategy, m_config.enableSignalValidation ? "ON" : "OFF"));
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CGhostTradeIntegrator::InitializeConfiguration()
{
    m_config.strategy = GHOST_STRATEGY_VALIDATION;
    m_config.enableSignalValidation = true;
    m_config.enableRiskFiltering = true;
    m_config.enableParameterOptimization = false; // Advanced feature
    m_config.validationThreshold = 0.7; // 70% confidence required
    m_config.riskFilterThreshold = 0.8; // 80% risk threshold
    m_config.validationPeriod = 3600; // 1 hour
    m_config.logIntegrationDecisions = true;
}

//+------------------------------------------------------------------+
//| Update Integration                                             |
//+------------------------------------------------------------------+
void CGhostTradeIntegrator::UpdateIntegration()
{
    // Synchronize ghost trades with real trades
    SynchronizeWithRealTrades();
    
    // Process ghost trade results
    ProcessGhostTradeResults();
    
    // Update validation accuracy
    UpdateValidationAccuracy();
    
    // Check for parameter optimization
    if(m_config.enableParameterOptimization && ShouldAdjustParameters())
    {
        OptimizeParametersFromGhost();
    }
}

//+------------------------------------------------------------------+
//| Validate Signal                                                |
//+------------------------------------------------------------------+
SSignalValidationResult CGhostTradeIntegrator::ValidateSignal(ENUM_SIGNAL_TYPE signal, double signalStrength)
{
    SSignalValidationResult result;
    result.isValid = false;
    result.confidence = 0.0;
    result.validationReason = "No validation performed";
    result.expectedProfit = 0.0;
    result.riskAssessment = 0.0;
    result.validationTime = TimeCurrent();
    
    if(!m_config.enableSignalValidation || m_ghostEngine == NULL)
    {
        result.isValid = true; // Pass through if validation disabled
        result.validationReason = "Validation disabled";
        return result;
    }
    
    // Calculate confidence based on ghost trade performance
    result.confidence = CalculateSignalConfidence(signal);
    
    // Analyze ghost performance for this signal type
    bool ghostPerformanceGood = AnalyzeGhostPerformance();
    
    // Validation logic
    if(result.confidence >= m_config.validationThreshold && ghostPerformanceGood)
    {
        result.isValid = true;
        result.validationReason = StringFormat("Ghost validation passed - Confidence: %.2f", result.confidence);
        m_validatedSignals++;
    }
    else
    {
        result.isValid = false;
        result.validationReason = StringFormat("Ghost validation failed - Confidence: %.2f (Required: %.2f)", 
                                             result.confidence, m_config.validationThreshold);
        m_rejectedSignals++;
    }
    
    // Calculate expected profit based on ghost trades
    if(m_analytics != NULL)
    {
        SPerformanceComparison comparison = m_analytics.GetPerformanceComparison();
        result.expectedProfit = comparison.ghostNetProfit / MathMax(1, comparison.ghostTotalTrades);
    }
    
    // Risk assessment
    result.riskAssessment = 1.0 - result.confidence; // Simple inverse relationship
    
    if(m_config.logIntegrationDecisions)
    {
        LogValidationDecision(result);
    }
    
    m_lastValidation = TimeCurrent();
    
    return result;
}

//+------------------------------------------------------------------+
//| Should Execute Real Trade                                      |
//+------------------------------------------------------------------+
bool CGhostTradeIntegrator::ShouldExecuteRealTrade(ENUM_SIGNAL_TYPE signal, double lotSize)
{
    // Validate signal first
    SSignalValidationResult validation = ValidateSignal(signal, 0.8); // Assume 80% signal strength
    
    if(!validation.isValid)
    {
        m_logger.Debug("Real trade rejected by ghost validation");
        return false;
    }
    
    // Check risk filter
    ENUM_POSITION_TYPE posType = (signal == SIGNAL_BUY) ? POSITION_TYPE_BUY : POSITION_TYPE_SELL;
    if(!PassesGhostRiskFilter(posType, lotSize))
    {
        m_logger.Debug("Real trade rejected by ghost risk filter");
        return false;
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Passes Ghost Risk Filter                                       |
//+------------------------------------------------------------------+
bool CGhostTradeIntegrator::PassesGhostRiskFilter(ENUM_POSITION_TYPE type, double volume)
{
    if(!m_config.enableRiskFiltering || m_ghostEngine == NULL)
        return true;
    
    // Simulate opening this trade as ghost trade
    ulong ghostTicket = m_ghostEngine.OpenGhostTrade(type, volume, 0, 0, 0, "Risk Filter Test");
    
    if(ghostTicket == 0)
        return false; // Couldn't open ghost trade
    
    // Let it run for a short period (simulated)
    Sleep(100); // Brief pause for simulation
    
    // Check the immediate risk impact
    SGhostTrade* ghostTrade = m_ghostEngine.GetGhostTrade(ghostTicket);
    bool passesFilter = true;
    
    if(ghostTrade != NULL)
    {
        // Calculate risk metrics
        double riskScore = MathAbs(ghostTrade.profit) / (volume * 1000); // Simplified risk score
        
        if(riskScore > m_config.riskFilterThreshold)
        {
            passesFilter = false;
            m_logger.Debug(StringFormat("Risk filter failed - Score: %.3f > %.3f", 
                                       riskScore, m_config.riskFilterThreshold));
        }
    }
    
    // Close the test ghost trade
    m_ghostEngine.CloseGhostTrade(ghostTicket);
    
    return passesFilter;
}

//+------------------------------------------------------------------+
//| Calculate Risk Adjusted Lot Size                              |
//+------------------------------------------------------------------+
double CGhostTradeIntegrator::CalculateRiskAdjustedLotSize(double baseLotSize)
{
    if(m_analytics == NULL)
        return baseLotSize;
    
    // Get ghost trade performance
    SPerformanceComparison comparison = m_analytics.GetPerformanceComparison();
    
    // Adjust lot size based on ghost performance
    double adjustmentFactor = 1.0;
    
    if(comparison.ghostWinRate > 60.0) // Good performance
    {
        adjustmentFactor = 1.2; // Increase lot size by 20%
    }
    else if(comparison.ghostWinRate < 40.0) // Poor performance
    {
        adjustmentFactor = 0.8; // Decrease lot size by 20%
    }
    
    // Apply profit factor adjustment
    if(comparison.ghostProfitFactor > 1.5)
    {
        adjustmentFactor *= 1.1; // Additional 10% increase
    }
    else if(comparison.ghostProfitFactor < 1.0)
    {
        adjustmentFactor *= 0.9; // Additional 10% decrease
    }
    
    double adjustedLotSize = baseLotSize * adjustmentFactor;
    
    // Ensure within reasonable bounds
    adjustedLotSize = MathMax(adjustedLotSize, baseLotSize * 0.5); // Min 50% of base
    adjustedLotSize = MathMin(adjustedLotSize, baseLotSize * 2.0); // Max 200% of base
    
    if(MathAbs(adjustedLotSize - baseLotSize) > 0.01)
    {
        m_logger.Debug(StringFormat("Lot size adjusted by ghost performance: %.2f -> %.2f (Factor: %.2f)",
                                   baseLotSize, adjustedLotSize, adjustmentFactor));
    }
    
    return adjustedLotSize;
}

//+------------------------------------------------------------------+
//| Optimize Parameters From Ghost                                 |
//+------------------------------------------------------------------+
void CGhostTradeIntegrator::OptimizeParametersFromGhost()
{
    if(m_analytics == NULL)
        return;
    
    m_logger.Info("Starting parameter optimization based on ghost trade performance...");
    
    SPerformanceComparison comparison = m_analytics.GetPerformanceComparison();
    
    // Simple optimization logic
    if(comparison.ghostProfitFactor > comparison.realProfitFactor * 1.2)
    {
        m_logger.Info("Ghost trades significantly outperforming - consider parameter adjustment");
        // In a real implementation, this would adjust specific parameters
    }
    else if(comparison.realProfitFactor > comparison.ghostProfitFactor * 1.2)
    {
        m_logger.Info("Real trades outperforming ghost trades - current parameters optimal");
    }
    
    // This is a placeholder for more sophisticated optimization
    // Real implementation would use genetic algorithms, machine learning, etc.
}

//+------------------------------------------------------------------+
//| Should Adjust Parameters                                       |
//+------------------------------------------------------------------+
bool CGhostTradeIntegrator::ShouldAdjustParameters()
{
    // Check if enough time has passed since last optimization
    static datetime lastOptimization = 0;
    datetime currentTime = TimeCurrent();
    
    if(currentTime - lastOptimization < 86400) // 24 hours minimum
        return false;
    
    // Check if we have enough ghost trade data
    if(m_ghostEngine == NULL)
        return false;
    
    SGhostTradeStats stats = m_ghostEngine.GetStatistics();
    if(stats.totalTrades < 10) // Need at least 10 trades
        return false;
    
    lastOptimization = currentTime;
    return true;
}//+------------------------------------------------------------------+
//| Synchronize With Real Trades                                   |
//+------------------------------------------------------------------+
void CGhostTradeIntegrator::SynchronizeWithRealTrades()
{
    if(m_ghostEngine == NULL)
        return;
    
    // This method would synchronize ghost trades with real trades
    // For parallel strategy, ensure ghost trades mirror real trades
    
    if(m_config.strategy == GHOST_STRATEGY_PARALLEL)
    {
        // Check for new real positions and create corresponding ghost trades
        for(int i = 0; i < PositionsTotal(); i++)
        {
            if(!PositionSelectByIndex(i))
                continue;
                
            if(PositionGetInteger(POSITION_MAGIC) != MagicNumber ||
               PositionGetString(POSITION_SYMBOL) != _Symbol)
                continue;
            
            ulong realTicket = PositionGetInteger(POSITION_TICKET);
            ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
            double volume = PositionGetDouble(POSITION_VOLUME);
            double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
            
            // Check if we already have a corresponding ghost trade
            // This would require tracking real-to-ghost ticket mapping
            // For now, just log the synchronization
            m_logger.Debug(StringFormat("Synchronizing real position: %d", realTicket));
        }
    }
}

//+------------------------------------------------------------------+
//| Process Ghost Trade Results                                    |
//+------------------------------------------------------------------+
void CGhostTradeIntegrator::ProcessGhostTradeResults()
{
    if(m_ghostEngine == NULL)
        return;
    
    // Analyze recent ghost trade closures for learning
    SGhostTradeStats stats = m_ghostEngine.GetStatistics();
    
    static int lastProcessedTrades = 0;
    
    if(stats.totalTrades > lastProcessedTrades)
    {
        int newTrades = stats.totalTrades - lastProcessedTrades;
        m_logger.Debug(StringFormat("Processing %d new ghost trade results", newTrades));
        
        // Update learning algorithms based on results
        // This is where machine learning could be applied
        
        lastProcessedTrades = stats.totalTrades;
    }
}

//+------------------------------------------------------------------+
//| Calculate Signal Confidence                                    |
//+------------------------------------------------------------------+
double CGhostTradeIntegrator::CalculateSignalConfidence(ENUM_SIGNAL_TYPE signal)
{
    if(m_ghostEngine == NULL)
        return 0.5; // Neutral confidence
    
    SGhostTradeStats stats = m_ghostEngine.GetStatistics();
    
    // Base confidence on ghost trade performance
    double confidence = 0.5; // Start with neutral
    
    // Adjust based on win rate
    if(stats.totalTrades > 0)
    {
        confidence = stats.winRate / 100.0; // Convert percentage to 0-1
    }
    
    // Adjust based on profit factor
    if(stats.profitFactor > 1.0)
    {
        confidence *= (1.0 + (stats.profitFactor - 1.0) * 0.2); // Boost for good profit factor
    }
    else if(stats.profitFactor < 1.0 && stats.profitFactor > 0)
    {
        confidence *= stats.profitFactor; // Reduce for poor profit factor
    }
    
    // Ensure confidence stays within bounds
    confidence = MathMax(0.0, MathMin(1.0, confidence));
    
    return confidence;
}

//+------------------------------------------------------------------+
//| Analyze Ghost Performance                                      |
//+------------------------------------------------------------------+
bool CGhostTradeIntegrator::AnalyzeGhostPerformance()
{
    if(m_ghostEngine == NULL)
        return true; // Default to allowing trades
    
    SGhostTradeStats stats = m_ghostEngine.GetStatistics();
    
    // Require minimum number of trades for analysis
    if(stats.totalTrades < 5)
        return true;
    
    // Check basic performance criteria
    bool goodPerformance = true;
    
    // Win rate should be reasonable
    if(stats.winRate < 30.0) // Less than 30% win rate
    {
        goodPerformance = false;
        m_logger.Debug(StringFormat("Ghost performance poor - Win rate: %.1f%%", stats.winRate));
    }
    
    // Profit factor should be positive
    if(stats.profitFactor < 0.8) // Less than 0.8 profit factor
    {
        goodPerformance = false;
        m_logger.Debug(StringFormat("Ghost performance poor - Profit factor: %.2f", stats.profitFactor));
    }
    
    // Net profit should be positive or not too negative
    if(stats.netProfit < -1000.0) // More than $1000 loss
    {
        goodPerformance = false;
        m_logger.Debug(StringFormat("Ghost performance poor - Net profit: %.2f", stats.netProfit));
    }
    
    return goodPerformance;
}

//+------------------------------------------------------------------+
//| Update Validation Accuracy                                     |
//+------------------------------------------------------------------+
void CGhostTradeIntegrator::UpdateValidationAccuracy()
{
    int totalValidations = m_validatedSignals + m_rejectedSignals;
    
    if(totalValidations > 0)
    {
        // This is a simplified accuracy calculation
        // Real implementation would track actual outcomes
        m_validationAccuracy = (double)m_validatedSignals / totalValidations * 100.0;
    }
}

//+------------------------------------------------------------------+
//| Log Validation Decision                                        |
//+------------------------------------------------------------------+
void CGhostTradeIntegrator::LogValidationDecision(const SSignalValidationResult &result)
{
    if(m_logger == NULL)
        return;
    
    string logMessage = StringFormat("GHOST VALIDATION - Valid: %s, Confidence: %.2f, Reason: %s",
                                   result.isValid ? "YES" : "NO",
                                   result.confidence,
                                   result.validationReason);
    
    if(result.isValid)
    {
        m_logger.Info(logMessage);
    }
    else
    {
        m_logger.Debug(logMessage);
    }
}

//+------------------------------------------------------------------+
//| Set Configuration                                              |
//+------------------------------------------------------------------+
void CGhostTradeIntegrator::SetConfiguration(const SGhostIntegrationConfig &config)
{
    m_config = config;
    m_logger.Info("Ghost integration configuration updated");
}

//+------------------------------------------------------------------+
//| Get Integration Report                                         |
//+------------------------------------------------------------------+
string CGhostTradeIntegrator::GetIntegrationReport()
{
    string report = "=== GHOST TRADE INTEGRATION REPORT ===\n\n";
    
    report += StringFormat("Strategy: %d\n", m_config.strategy);
    report += StringFormat("Signal Validation: %s\n", m_config.enableSignalValidation ? "ENABLED" : "DISABLED");
    report += StringFormat("Risk Filtering: %s\n", m_config.enableRiskFiltering ? "ENABLED" : "DISABLED");
    report += StringFormat("Parameter Optimization: %s\n\n", m_config.enableParameterOptimization ? "ENABLED" : "DISABLED");
    
    report += GetValidationSummary();
    
    return report;
}

//+------------------------------------------------------------------+
//| Get Validation Summary                                         |
//+------------------------------------------------------------------+
string CGhostTradeIntegrator::GetValidationSummary()
{
    string summary = "VALIDATION SUMMARY:\n";
    summary += StringFormat("Validated Signals: %d\n", m_validatedSignals);
    summary += StringFormat("Rejected Signals: %d\n", m_rejectedSignals);
    summary += StringFormat("Validation Accuracy: %.1f%%\n", m_validationAccuracy);
    summary += StringFormat("Validation Threshold: %.1f%%\n", m_config.validationThreshold * 100.0);
    
    if(m_lastValidation > 0)
    {
        summary += StringFormat("Last Validation: %s\n", TimeToString(m_lastValidation));
    }
    
    return summary;
}

#endif // GHOST_TRADE_INTEGRATOR_MQH
//+------------------------------------------------------------------+
//|                              DynamicHedgingEngine.mqh          |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Dynamic hedging engine with delta-neutral and volatility hedging |
//+------------------------------------------------------------------+

#ifndef DYNAMIC_HEDGING_ENGINE_MQH
#define DYNAMIC_HEDGING_ENGINE_MQH

#include "..\Data\HedgingData.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Dynamic Hedging Engine Class                                   |
//+------------------------------------------------------------------+
class CDynamicHedgingEngine
{
private:
    CLogger*              m_logger;
    SDynamicHedgingConfig m_config;
    SHedgingStatistics    m_statistics;
    SHedgingPerformanceMetrics m_performance;
    
    // Active hedges
    SHedgePosition        m_activeHedges[];
    int                   m_hedgeCount;
    
    // Market data cache
    double                m_correlationMatrix[20][20];
    double                m_volatilities[20];
    double                m_prices[20];
    string                m_symbols[20];
    int                   m_symbolCount;
    
    // Greeks calculation cache
    double                m_portfolioDelta;
    double                m_portfolioGamma;
    double                m_portfolioVega;
    double                m_portfolioTheta;
    
public:
                         CDynamicHedgingEngine(CLogger* logger);
                        ~CDynamicHedgingEngine();
    
    bool                  Initialize();
    void                  UpdateHedging();
    
    // Main hedging methods
    void                  AnalyzeHedgingNeeds();
    void                  ExecuteHedgingStrategy();
    void                  RebalanceHedges();
    void                  MonitorHedgeEffectiveness();
    
    // Delta hedging
    string                CreateDeltaHedge(const string &primarySymbol, double primaryLotSize, ENUM_POSITION_TYPE direction);
    void                  UpdateDeltaHedge(const string &hedgeId);
    double                CalculatePortfolioDelta();
    double                CalculateInstrumentDelta(const string &symbol, double lotSize, ENUM_POSITION_TYPE direction);
    double                CalculateOptimalDeltaHedgeRatio(const string &primarySymbol, const string &hedgeSymbol);
    
    // Volatility hedging
    string                CreateVolatilityHedge(const string &primarySymbol, double targetVolatility);
    void                  UpdateVolatilityHedge(const string &hedgeId);
    double                CalculatePortfolioVolatility();
    double                CalculateVolatilityExposure(const string &symbol);
    double                CalculateVegaHedgeRatio(const string &primarySymbol, const string &hedgeSymbol);
    
    // Correlation hedging
    string                CreateCorrelationHedge(const string &primarySymbol, double targetCorrelation);
    void                  UpdateCorrelationHedge(const string &hedgeId);
    double                CalculateCorrelationRisk();
    double                FindBestCorrelationHedge(const string &primarySymbol);
    
    // Pairs trading hedging
    string                CreatePairsHedge(const string &symbol1, const string &symbol2);
    void                  UpdatePairsHedge(const string &hedgeId);
    double                CalculatePairsRatio(const string &symbol1, const string &symbol2);
    bool                  IsPairCointegrated(const string &symbol1, const string &symbol2);
    
    // Greeks calculation
    void                  CalculatePortfolioGreeks();
    double                CalculateDelta(const string &symbol, double lotSize, ENUM_POSITION_TYPE direction);
    double                CalculateGamma(const string &symbol, double lotSize);
    double                CalculateVega(const string &symbol, double lotSize);
    double                CalculateTheta(const string &symbol, double lotSize);
    
    // Hedge effectiveness analysis
    double                CalculateHedgeEffectiveness(const string &hedgeId);
    double                CalculateVarianceReduction(const string &hedgeId);
    double                CalculateRiskReduction(const string &hedgeId);
    void                  AnalyzeHedgePerformance(const string &hedgeId);
    
    // Risk management
    bool                  ShouldCreateHedge(const string &symbol, double riskExposure);
    bool                  ShouldRebalanceHedge(const string &hedgeId);
    bool                  ShouldCloseHedge(const string &hedgeId);
    void                  EmergencyHedging();
    
    // Market data management
    void                  UpdateMarketData();
    void                  UpdateCorrelationMatrix();
    void                  UpdateVolatilities();
    void                  UpdatePrices();
    
    // Hedge management
    string                GenerateHedgeId();
    SHedgePosition*       GetHedge(const string &hedgeId);
    void                  AddHedge(const SHedgePosition &hedge);
    void                  RemoveHedge(const string &hedgeId);
    void                  UpdateHedgeStatus(const string &hedgeId);
    
    // Optimization
    void                  OptimizeHedgeRatios();
    void                  OptimizeHedgeInstruments();
    double                CalculateOptimalHedgeSize(const string &hedgeId);
    void                  MinimizeHedgingCosts();
    
    // Performance tracking
    void                  UpdatePerformanceMetrics();
    void                  CalculateHedgingCosts();
    void                  AnalyzeCostEffectiveness();
    void                  TrackHedgeAccuracy();
    
    // Getters
    SHedgingStatistics    GetStatistics() const { return m_statistics; }
    SHedgingPerformanceMetrics GetPerformanceMetrics() const { return m_performance; }
    int                   GetActiveHedgeCount() const { return m_hedgeCount; }
    double                GetPortfolioDelta() const { return m_portfolioDelta; }
    
    // Configuration
    void                  SetConfiguration(const SDynamicHedgingConfig &config);
    SDynamicHedgingConfig GetConfiguration() const { return m_config; }
    
    // Reporting
    string                GetHedgingReport();
    string                GetDeltaHedgingReport();
    string                GetVolatilityHedgingReport();
    string                GetPerformanceReport();
    
private:
    void                  InitializeConfiguration();
    void                  InitializeMarketData();
    void                  UpdateStatistics();
    
    // Calculation helpers
    double                CalculateCorrelation(const string &symbol1, const string &symbol2, int period);
    double                CalculateVolatility(const string &symbol, int period);
    double                CalculateBeta(const string &symbol, const string &benchmark);
    
    // Hedge execution helpers
    bool                  ExecuteHedgeTrade(const string &symbol, double lotSize, ENUM_POSITION_TYPE direction);
    bool                  CloseHedgeTrade(const string &hedgeId);
    double                CalculateHedgeCost(const string &hedgeId);
    
    // Risk calculation helpers
    double                CalculateUnhedgedRisk(const string &symbol);
    double                CalculateHedgedRisk(const string &hedgeId);
    double                CalculateBasisRisk(const string &hedgeId);
    
    // Utility methods
    int                   FindHedgeIndex(const string &hedgeId);
    int                   FindSymbolIndex(const string &symbol);
    bool                  IsValidHedgeInstrument(const string &symbol);
    void                  LogHedgingAction(const string &action, const string &details);
    
    // Mathematical utilities
    double                CalculateStandardDeviation(const double data[], int count);
    double                CalculateCovariance(const double x[], const double y[], int count);
    void                  SolveLinearSystem(const double matrix[][20], const double vector[], double solution[], int size);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CDynamicHedgingEngine::CDynamicHedgingEngine(CLogger* logger)
{
    m_logger = logger;
    m_hedgeCount = 0;
    m_symbolCount = 0;
    m_portfolioDelta = 0.0;
    m_portfolioGamma = 0.0;
    m_portfolioVega = 0.0;
    m_portfolioTheta = 0.0;
    
    // Initialize arrays
    ArrayResize(m_activeHedges, 0);
    
    // Initialize structures
    ZeroMemory(m_statistics);
    ZeroMemory(m_performance);
    
    InitializeConfiguration();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CDynamicHedgingEngine::~CDynamicHedgingEngine()
{
    ArrayFree(m_activeHedges);
}

//+------------------------------------------------------------------+
//| Initialize Engine                                              |
//+------------------------------------------------------------------+
bool CDynamicHedgingEngine::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Dynamic Hedging Engine - Invalid logger");
        return false;
    }
    
    m_logger.Info("Initializing Dynamic Hedging Engine...");
    
    // Initialize market data
    InitializeMarketData();
    
    // Calculate initial portfolio Greeks
    CalculatePortfolioGreeks();
    
    // Analyze initial hedging needs
    if(m_config.enableDynamicHedging)
    {
        AnalyzeHedgingNeeds();
    }
    
    // Reset statistics
    ZeroMemory(m_statistics);
    m_statistics.firstHedge = TimeCurrent();
    
    m_logger.Info(StringFormat("Dynamic Hedging Engine initialized - Primary strategy: %s, Auto-rebalancing: %s",
                              EnumToString(m_config.primaryStrategy), 
                              m_config.enableAutoRebalancing ? "YES" : "NO"));
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CDynamicHedgingEngine::InitializeConfiguration()
{
    m_config.enableDynamicHedging = true;
    
    // Strategy selection
    m_config.primaryStrategy = HEDGE_DELTA_NEUTRAL;
    m_config.secondaryStrategy = HEDGE_VOLATILITY;
    m_config.enableMultiStrategy = true;
    
    // Delta hedging configuration
    m_config.deltaConfig.targetDelta = 0.0;        // Delta-neutral target
    m_config.deltaConfig.deltaThreshold = 0.1;     // 10% delta threshold
    m_config.deltaConfig.maxDelta = 0.5;           // Maximum 50% delta
    m_config.deltaConfig.rebalanceFrequency = 60;  // 1 hour
    m_config.deltaConfig.enableDynamicHedging = true;
    m_config.deltaConfig.maxHedgeRatio = 2.0;      // 200% max hedge ratio
    m_config.deltaConfig.minHedgeRatio = 0.1;      // 10% min hedge ratio
    
    // Volatility hedging configuration
    m_config.volatilityConfig.targetVolatility = 0.15;    // 15% target volatility
    m_config.volatilityConfig.maxVolatility = 0.25;       // 25% max volatility
    m_config.volatilityConfig.volatilityThreshold = 0.05; // 5% threshold
    m_config.volatilityConfig.volatilityPeriod = 20;      // 20-day volatility
    m_config.volatilityConfig.useRealizedVol = true;
    m_config.volatilityConfig.enableVolSurfaceHedging = false;
    
    // Correlation hedging configuration
    m_config.correlationConfig.targetCorrelation = 0.0;   // Uncorrelated target
    m_config.correlationConfig.maxCorrelation = 0.8;      // 80% max correlation
    m_config.correlationConfig.correlationThreshold = 0.2; // 20% threshold
    m_config.correlationConfig.correlationPeriod = 30;    // 30-day correlation
    m_config.correlationConfig.useRollingCorrelation = true;
    
    // Global parameters
    m_config.maxHedgeRatio = 1.5;               // 150% max hedge ratio
    m_config.minHedgeRatio = 0.1;               // 10% min hedge ratio
    m_config.hedgeEffectivenessThreshold = 0.7; // 70% effectiveness threshold
    
    // Risk management
    m_config.maxHedgingCost = 0.02;             // 2% max hedging cost
    m_config.maxRiskExposure = 0.10;            // 10% max risk exposure
    m_config.enableEmergencyHedging = true;
    
    // Rebalancing
    m_config.rebalanceFrequency = 60;           // 1 hour
    m_config.enableAutoRebalancing = true;
    m_config.rebalanceThreshold = 0.1;          // 10% threshold
    
    // Market conditions
    m_config.adjustForVolatility = true;
    m_config.adjustForCorrelation = true;
    m_config.adjustForTrend = true;
    
    // Performance settings
    m_config.enablePerformanceTracking = true;
    m_config.enableCostAnalysis = true;
    m_config.performanceWindow = 30;            // 30 days
    
    // Update frequency
    m_config.updateFrequencyMinutes = 15;       // 15 minutes
    m_config.updateOnTrade = true;
    m_config.updateOnNewBar = true;
    m_config.updateOnVolatilityChange = true;
}

//+------------------------------------------------------------------+
//| Update Hedging                                                |
//+------------------------------------------------------------------+
void CDynamicHedgingEngine::UpdateHedging()
{
    if(!m_config.enableDynamicHedging)
        return;
    
    static datetime lastUpdate = 0;
    datetime currentTime = TimeCurrent();
    
    // Check update frequency
    if(currentTime - lastUpdate < m_config.updateFrequencyMinutes * 60)
        return;
    
    try
    {
        // Update market data
        UpdateMarketData();
        
        // Calculate portfolio Greeks
        CalculatePortfolioGreeks();
        
        // Analyze hedging needs
        AnalyzeHedgingNeeds();
        
        // Execute hedging strategy
        ExecuteHedgingStrategy();
        
        // Rebalance existing hedges
        if(m_config.enableAutoRebalancing)
            RebalanceHedges();
        
        // Monitor hedge effectiveness
        MonitorHedgeEffectiveness();
        
        // Update performance metrics
        UpdatePerformanceMetrics();
        
        // Update statistics
        UpdateStatistics();
        
        lastUpdate = currentTime;
        
        m_logger.Debug(StringFormat("Dynamic hedging updated - Active hedges: %d, Portfolio delta: %.4f", 
                                   m_hedgeCount, m_portfolioDelta));
    }
    catch(...)
    {
        m_logger.Error("Exception in dynamic hedging update");
    }
}

//+------------------------------------------------------------------+
//| Analyze Hedging Needs                                         |
//+------------------------------------------------------------------+
void CDynamicHedgingEngine::AnalyzeHedgingNeeds()
{
    // Check delta hedging needs
    if(m_config.primaryStrategy == HEDGE_DELTA_NEUTRAL || m_config.enableMultiStrategy)
    {
        if(MathAbs(m_portfolioDelta) > m_config.deltaConfig.deltaThreshold)
        {
            m_logger.Info(StringFormat("Delta hedging needed - Current delta: %.4f, Threshold: %.4f", 
                                      m_portfolioDelta, m_config.deltaConfig.deltaThreshold));
        }
    }
    
    // Check volatility hedging needs
    if(m_config.primaryStrategy == HEDGE_VOLATILITY || m_config.enableMultiStrategy)
    {
        double currentVol = CalculatePortfolioVolatility();
        if(MathAbs(currentVol - m_config.volatilityConfig.targetVolatility) > m_config.volatilityConfig.volatilityThreshold)
        {
            m_logger.Info(StringFormat("Volatility hedging needed - Current vol: %.4f, Target: %.4f", 
                                      currentVol, m_config.volatilityConfig.targetVolatility));
        }
    }
    
    // Check correlation hedging needs
    if(m_config.primaryStrategy == HEDGE_CORRELATION || m_config.enableMultiStrategy)
    {
        double correlationRisk = CalculateCorrelationRisk();
        if(correlationRisk > m_config.correlationConfig.maxCorrelation)
        {
            m_logger.Info(StringFormat("Correlation hedging needed - Risk: %.4f, Max: %.4f", 
                                      correlationRisk, m_config.correlationConfig.maxCorrelation));
        }
    }
}

//+------------------------------------------------------------------+
//| Execute Hedging Strategy                                       |
//+------------------------------------------------------------------+
void CDynamicHedgingEngine::ExecuteHedgingStrategy()
{
    // Execute primary strategy
    switch(m_config.primaryStrategy)
    {
        case HEDGE_DELTA_NEUTRAL:
            if(MathAbs(m_portfolioDelta) > m_config.deltaConfig.deltaThreshold)
            {
                // Find the largest position to hedge
                string primarySymbol = _Symbol; // Simplified - would analyze all positions
                double primaryLotSize = 0.1;    // Simplified - would get actual size
                ENUM_POSITION_TYPE direction = POSITION_TYPE_BUY; // Simplified
                
                CreateDeltaHedge(primarySymbol, primaryLotSize, direction);
            }
            break;
            
        case HEDGE_VOLATILITY:
            double currentVol = CalculatePortfolioVolatility();
            if(MathAbs(currentVol - m_config.volatilityConfig.targetVolatility) > m_config.volatilityConfig.volatilityThreshold)
            {
                CreateVolatilityHedge(_Symbol, m_config.volatilityConfig.targetVolatility);
            }
            break;
            
        case HEDGE_CORRELATION:
            double correlationRisk = CalculateCorrelationRisk();
            if(correlationRisk > m_config.correlationConfig.maxCorrelation)
            {
                CreateCorrelationHedge(_Symbol, m_config.correlationConfig.targetCorrelation);
            }
            break;
    }
}

//+------------------------------------------------------------------+
//| Create Delta Hedge                                            |
//+------------------------------------------------------------------+
string CDynamicHedgingEngine::CreateDeltaHedge(const string &primarySymbol, double primaryLotSize, ENUM_POSITION_TYPE direction)
{
    // Find best hedge instrument
    string hedgeSymbol = "EURUSD"; // Simplified - would analyze available instruments
    
    // Calculate optimal hedge ratio
    double hedgeRatio = CalculateOptimalDeltaHedgeRatio(primarySymbol, hedgeSymbol);
    
    // Calculate hedge size
    double hedgeLotSize = primaryLotSize * hedgeRatio;
    
    // Determine hedge direction (opposite to primary)
    ENUM_POSITION_TYPE hedgeDirection = (direction == POSITION_TYPE_BUY) ? POSITION_TYPE_SELL : POSITION_TYPE_BUY;
    
    // Create hedge position
    SHedgePosition hedge;
    ZeroMemory(hedge);
    
    hedge.hedgeId = GenerateHedgeId();
    hedge.primarySymbol = primarySymbol;
    hedge.hedgeSymbol = hedgeSymbol;
    hedge.hedgeStrategy = HEDGE_DELTA_NEUTRAL;
    hedge.primaryLotSize = primaryLotSize;
    hedge.hedgeLotSize = hedgeLotSize;
    hedge.hedgeRatio = hedgeRatio;
    hedge.primaryDirection = direction;
    hedge.hedgeDirection = hedgeDirection;
    hedge.entryTime = TimeCurrent();
    hedge.primaryEntryPrice = SymbolInfoDouble(primarySymbol, SYMBOL_BID);
    hedge.hedgeEntryPrice = SymbolInfoDouble(hedgeSymbol, SYMBOL_BID);
    hedge.rebalanceThreshold = m_config.deltaConfig.deltaThreshold;
    hedge.isActive = true;
    hedge.autoRebalance = m_config.enableAutoRebalancing;
    hedge.lastUpdate = TimeCurrent();
    hedge.isValid = true;
    
    // Execute hedge trade
    if(ExecuteHedgeTrade(hedgeSymbol, hedgeLotSize, hedgeDirection))
    {
        AddHedge(hedge);
        m_statistics.totalHedges++;
        m_statistics.deltaHedges++;
        
        LogHedgingAction("DELTA_HEDGE_CREATED", 
                        StringFormat("Primary: %s %.2f lots, Hedge: %s %.2f lots, Ratio: %.4f", 
                                   primarySymbol, primaryLotSize, hedgeSymbol, hedgeLotSize, hedgeRatio));
        
        return hedge.hedgeId;
    }
    
    return "";
}

//+------------------------------------------------------------------+
//| Calculate Portfolio Delta                                      |
//+------------------------------------------------------------------+
double CDynamicHedgingEngine::CalculatePortfolioDelta()
{
    double totalDelta = 0.0;
    
    // Calculate delta for all open positions
    for(int i = 0; i < PositionsTotal(); i++)
    {
        if(PositionSelectByIndex(i))
        {
            string symbol = PositionGetString(POSITION_SYMBOL);
            double lotSize = PositionGetDouble(POSITION_VOLUME);
            ENUM_POSITION_TYPE direction = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
            
            double positionDelta = CalculateInstrumentDelta(symbol, lotSize, direction);
            totalDelta += positionDelta;
        }
    }
    
    return totalDelta;
}

//+------------------------------------------------------------------+
//| Calculate Instrument Delta                                     |
//+------------------------------------------------------------------+
double CDynamicHedgingEngine::CalculateInstrumentDelta(const string &symbol, double lotSize, ENUM_POSITION_TYPE direction)
{
    // Simplified delta calculation
    // In a real implementation, this would use option pricing models or empirical methods
    
    double delta = 1.0; // Assume linear instruments have delta of 1
    
    // Adjust for position direction
    if(direction == POSITION_TYPE_SELL)
        delta = -delta;
    
    // Scale by lot size
    delta *= lotSize;
    
    return delta;
}

//+------------------------------------------------------------------+
//| Calculate Optimal Delta Hedge Ratio                           |
//+------------------------------------------------------------------+
double CDynamicHedgingEngine::CalculateOptimalDeltaHedgeRatio(const string &primarySymbol, const string &hedgeSymbol)
{
    // Calculate correlation between instruments
    double correlation = CalculateCorrelation(primarySymbol, hedgeSymbol, 30);
    
    // Calculate volatility ratio
    double primaryVol = CalculateVolatility(primarySymbol, 20);
    double hedgeVol = CalculateVolatility(hedgeSymbol, 20);
    
    double volRatio = (hedgeVol > 0) ? primaryVol / hedgeVol : 1.0;
    
    // Calculate optimal hedge ratio
    double hedgeRatio = correlation * volRatio;
    
    // Apply limits
    hedgeRatio = MathMax(hedgeRatio, m_config.deltaConfig.minHedgeRatio);
    hedgeRatio = MathMin(hedgeRatio, m_config.deltaConfig.maxHedgeRatio);
    
    return hedgeRatio;
}

//+------------------------------------------------------------------+
//| Helper Methods                                                 |
//+------------------------------------------------------------------+

void CDynamicHedgingEngine::CalculatePortfolioGreeks()
{
    m_portfolioDelta = CalculatePortfolioDelta();
    // Other Greeks would be calculated similarly
    m_portfolioGamma = 0.0; // Simplified
    m_portfolioVega = 0.0;  // Simplified
    m_portfolioTheta = 0.0; // Simplified
}

double CDynamicHedgingEngine::CalculatePortfolioVolatility()
{
    // Simplified portfolio volatility calculation
    double totalValue = AccountInfoDouble(ACCOUNT_EQUITY);
    if(totalValue <= 0) return 0.0;
    
    double portfolioVariance = 0.0;
    
    // This would calculate the actual portfolio volatility using position weights and correlations
    // For now, return a simplified estimate
    return 0.15; // 15% annual volatility
}

double CDynamicHedgingEngine::CalculateCorrelationRisk()
{
    // Calculate average correlation between positions
    double totalCorrelation = 0.0;
    int correlationCount = 0;
    
    // This would calculate actual correlation risk
    // For now, return a simplified estimate
    return 0.5; // 50% average correlation
}

string CDynamicHedgingEngine::GenerateHedgeId()
{
    static int hedgeCounter = 0;
    hedgeCounter++;
    return StringFormat("HEDGE_%d_%d", TimeCurrent(), hedgeCounter);
}

void CDynamicHedgingEngine::AddHedge(const SHedgePosition &hedge)
{
    int newSize = ArraySize(m_activeHedges) + 1;
    ArrayResize(m_activeHedges, newSize);
    m_activeHedges[newSize - 1] = hedge;
    m_hedgeCount++;
}

bool CDynamicHedgingEngine::ExecuteHedgeTrade(const string &symbol, double lotSize, ENUM_POSITION_TYPE direction)
{
    // This would execute the actual hedge trade
    // For now, just simulate success
    m_logger.Info(StringFormat("Executing hedge trade: %s %.2f lots %s", 
                              symbol, lotSize, EnumToString(direction)));
    return true;
}

void CDynamicHedgingEngine::LogHedgingAction(const string &action, const string &details)
{
    if(m_logger != NULL)
    {
        m_logger.Info(StringFormat("[HEDGING] %s: %s", action, details));
    }
}

void CDynamicHedgingEngine::UpdateStatistics()
{
    m_statistics.lastUpdate = TimeCurrent();
    m_statistics.activeHedges = m_hedgeCount;
    
    // Calculate effectiveness statistics
    if(m_hedgeCount > 0)
    {
        double totalEffectiveness = 0.0;
        int effectiveCount = 0;
        
        for(int i = 0; i < m_hedgeCount; i++)
        {
            double effectiveness = CalculateHedgeEffectiveness(m_activeHedges[i].hedgeId);
            totalEffectiveness += effectiveness;
            
            if(effectiveness >= m_config.hedgeEffectivenessThreshold)
                effectiveCount++;
        }
        
        m_statistics.averageEffectiveness = totalEffectiveness / m_hedgeCount;
        m_statistics.effectiveHedges = effectiveCount;
        m_statistics.ineffectiveHedges = m_hedgeCount - effectiveCount;
    }
}

void CDynamicHedgingEngine::SetConfiguration(const SDynamicHedgingConfig &config)
{
    m_config = config;
    if(m_logger != NULL)
        m_logger.Info("Dynamic hedging configuration updated");
}

#endif // DYNAMIC_HEDGING_ENGINE_MQH
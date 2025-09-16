//+------------------------------------------------------------------+
//|                                 TradeAnalysisEngine.mqh        |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Comprehensive trade analysis with entry/exit and quality assessment |
//+------------------------------------------------------------------+

#ifndef TRADE_ANALYSIS_ENGINE_MQH
#define TRADE_ANALYSIS_ENGINE_MQH

#include "..\Data\TradeAnalysisData.mqh"
#include "..\Data\MarketRegimeData.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Trade Analysis Engine Class                                    |
//+------------------------------------------------------------------+
class CTradeAnalysisEngine
{
private:
    CLogger*              m_logger;
    STradeAnalysisConfig  m_config;
    STradeAnalysisStatistics m_statistics;
    
    // Trade analysis data
    STradeAnalysis        m_analyzedTrades[];
    STradeSequenceAnalysis m_sequences[];
    STradePatternAnalysis m_patterns[];
    
    // Analysis cache
    SMarketContextData    m_contextCache[];
    datetime              m_lastAnalysisTime;
    
public:
                         CTradeAnalysisEngine(CLogger* logger);
                        ~CTradeAnalysisEngine();
    
    bool                  Initialize();
    void                  UpdateAnalysis();
    
    // Main analysis methods
    void                  AnalyzeAllTrades();
    void                  AnalyzeTrade(ulong ticket);
    void                  AnalyzeTradeSequences();
    void                  IdentifyTradePatterns();
    
    // Individual trade analysis
    STradeAnalysis        PerformTradeAnalysis(ulong ticket);
    void                  AnalyzeEntryQuality(STradeAnalysis &trade);
    void                  AnalyzeExitQuality(STradeAnalysis &trade);
    void                  AnalyzeRiskMetrics(STradeAnalysis &trade);
    void                  AnalyzeMarketContext(STradeAnalysis &trade);
    
    // Trade classification
    ENUM_TRADE_CLASSIFICATION ClassifyTrade(const STradeAnalysis &trade);
    ENUM_TRADE_QUALITY   CalculateTradeQuality(const STradeAnalysis &trade);
    double                CalculateQualityScore(const STradeAnalysis &trade);
    
    // Entry/Exit analysis
    ENUM_ENTRY_EXIT_QUALITY AnalyzeEntryTiming(const STradeAnalysis &trade);
    ENUM_ENTRY_EXIT_QUALITY AnalyzeExitTiming(const STradeAnalysis &trade);
    double                CalculateEntryScore(const STradeAnalysis &trade);
    double                CalculateExitScore(const STradeAnalysis &trade);
    
    // Risk analysis
    void                  CalculateMFE_MAE(STradeAnalysis &trade);
    double                CalculateTradeEfficiency(const STradeAnalysis &trade);
    double                CalculateRiskRewardRatio(const STradeAnalysis &trade);
    
    // Sequence analysis
    void                  IdentifyTradeSequences();
    STradeSequenceAnalysis AnalyzeSequence(const ulong tickets[], int count);
    bool                  IsGridSequence(const ulong tickets[], int count);
    bool                  IsMartingaleSequence(const ulong tickets[], int count);
    
    // Pattern recognition
    void                  RecognizeTradePatterns();
    STradePatternAnalysis AnalyzePattern(const string &patternName, const STradeAnalysis trades[], int count);
    bool                  MatchesPattern(const STradeAnalysis &trade, const string &patternName);
    
    // Market context analysis
    SMarketContextData    GetMarketContext(datetime time, const string &symbol);
    void                  AnalyzeTechnicalContext(SMarketContextData &context, datetime time, const string &symbol);
    void                  AnalyzeSupportResistance(SMarketContextData &context, datetime time, const string &symbol);
    
    // Statistical analysis
    void                  CalculateTradeStatistics();
    void                  UpdateQualityDistribution();
    void                  AnalyzePerformanceByQuality();
    
    // Getters
    STradeAnalysis*       GetTradeAnalysis(ulong ticket);
    STradeAnalysisStatistics GetStatistics() const { return m_statistics; }
    int                   GetAnalyzedTradesCount() const { return ArraySize(m_analyzedTrades); }
    
    // Configuration
    void                  SetConfiguration(const STradeAnalysisConfig &config);
    STradeAnalysisConfig  GetConfiguration() const { return m_config; }
    
    // Reporting
    string                GetTradeAnalysisReport();
    string                GetQualityReport();
    string                GetPatternReport();
    string                GetSequenceReport();
    bool                  ExportAnalysisToCSV(const string &filename);
    
private:
    void                  InitializeConfiguration();
    void                  LoadHistoricalTrades();
    void                  UpdateStatistics();
    
    // Helper methods
    bool                  GetTradeInfo(ulong ticket, STradeAnalysis &trade);
    double                GetIndicatorValue(const string &symbol, ENUM_TIMEFRAMES timeframe, 
                                          const string &indicator, datetime time);
    void                  CacheMarketContext(datetime time, const string &symbol);
    
    // Quality scoring
    double                ScoreEntryQuality(const STradeAnalysis &trade);
    double                ScoreExitQuality(const STradeAnalysis &trade);
    double                ScoreRiskManagement(const STradeAnalysis &trade);
    double                ScoreProfitability(const STradeAnalysis &trade);
    double                ScoreEfficiency(const STradeAnalysis &trade);
    
    // Utility methods
    void                  AddTradeToAnalysis(const STradeAnalysis &trade);
    int                   FindTradeIndex(ulong ticket);
    void                  LogAnalysisResult(const STradeAnalysis &trade);
    bool                  IsTradeInTimeRange(const STradeAnalysis &trade, datetime start, datetime end);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CTradeAnalysisEngine::CTradeAnalysisEngine(CLogger* logger)
{
    m_logger = logger;
    m_lastAnalysisTime = 0;
    
    // Initialize arrays
    ArrayResize(m_analyzedTrades, 0);
    ArrayResize(m_sequences, 0);
    ArrayResize(m_patterns, 0);
    ArrayResize(m_contextCache, 0);
    
    // Initialize structures
    ZeroMemory(m_statistics);
    
    InitializeConfiguration();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CTradeAnalysisEngine::~CTradeAnalysisEngine()
{
    ArrayFree(m_analyzedTrades);
    ArrayFree(m_sequences);
    ArrayFree(m_patterns);
    ArrayFree(m_contextCache);
}

//+------------------------------------------------------------------+
//| Initialize Engine                                              |
//+------------------------------------------------------------------+
bool CTradeAnalysisEngine::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Trade Analysis Engine - Invalid logger");
        return false;
    }
    
    m_logger.Info("Initializing Trade Analysis Engine...");
    
    // Load historical trades for analysis
    LoadHistoricalTrades();
    
    // Perform initial analysis
    if(m_config.enableTradeAnalysis)
    {
        AnalyzeAllTrades();
    }
    
    // Reset statistics
    ZeroMemory(m_statistics);
    m_statistics.firstAnalysis = TimeCurrent();
    m_statistics.lastUpdate = TimeCurrent();
    
    m_logger.Info(StringFormat("Trade Analysis Engine initialized - Trades loaded: %d, Analysis enabled: %s",
                              ArraySize(m_analyzedTrades), m_config.enableTradeAnalysis ? "YES" : "NO"));
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CTradeAnalysisEngine::InitializeConfiguration()
{
    m_config.enableTradeAnalysis = true;
    m_config.enableRealTimeAnalysis = true;
    
    // Analysis scope
    m_config.analysisHistoryDays = 90; // 3 months
    m_config.minTradesForPattern = 5;
    m_config.analyzeClosedTradesOnly = true;
    m_config.analyzeOpenTrades = false;
    
    // Quality scoring weights
    m_config.entryQualityWeight = 0.25;
    m_config.exitQualityWeight = 0.25;
    m_config.riskManagementWeight = 0.20;
    m_config.profitabilityWeight = 0.20;
    m_config.efficiencyWeight = 0.10;
    
    // Classification thresholds
    m_config.scalpThresholdMinutes = 15;
    m_config.intradayThresholdHours = 24;
    m_config.swingThresholdDays = 7;
    
    // Risk analysis settings
    m_config.calculateMFE_MAE = true;
    m_config.analyzeSlippage = true;
    m_config.analyzeMarketContext = true;
    m_config.riskFreeRate = 0.02; // 2% annual
    
    // Pattern recognition
    m_config.enablePatternRecognition = true;
    m_config.minPatternOccurrences = 3;
    m_config.minPatternSuccessRate = 0.6; // 60%
    
    // Reporting settings
    m_config.generateDetailedReports = true;
    m_config.exportToCSV = true;
    m_config.createCharts = false;
    m_config.outputDirectory = "TradeAnalysis\\";
    
    // Performance settings
    m_config.maxTradesInMemory = 1000;
    m_config.useDatabase = false;
    m_config.enableCaching = true;
}

//+------------------------------------------------------------------+
//| Update Analysis                                                |
//+------------------------------------------------------------------+
void CTradeAnalysisEngine::UpdateAnalysis()
{
    if(!m_config.enableTradeAnalysis)
        return;
    
    datetime currentTime = TimeCurrent();
    
    // Check if enough time has passed for update
    if(currentTime - m_lastAnalysisTime < 3600) // 1 hour minimum
        return;
    
    // Analyze new trades
    AnalyzeAllTrades();
    
    // Update sequences and patterns
    if(m_config.enablePatternRecognition)
    {
        AnalyzeTradeSequences();
        IdentifyTradePatterns();
    }
    
    // Update statistics
    UpdateStatistics();
    
    m_lastAnalysisTime = currentTime;
    
    m_logger.Debug("Trade analysis updated");
}

//+------------------------------------------------------------------+
//| Analyze All Trades                                            |
//+------------------------------------------------------------------+
void CTradeAnalysisEngine::AnalyzeAllTrades()
{
    datetime startTime = TimeCurrent();
    int newTradesAnalyzed = 0;
    
    // Get all closed positions from history
    if(!HistorySelect(TimeCurrent() - m_config.analysisHistoryDays * 86400, TimeCurrent()))
    {
        m_logger.Warning("Failed to select trade history");
        return;
    }
    
    int totalDeals = HistoryDealsTotal();
    
    for(int i = 0; i < totalDeals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);
        if(ticket == 0)
            continue;
        
        // Check if this trade is already analyzed
        if(FindTradeIndex(ticket) >= 0)
            continue;
        
        // Check if it's a position close deal
        if(HistoryDealGetInteger(ticket, DEAL_TYPE) != DEAL_TYPE_BUY && 
           HistoryDealGetInteger(ticket, DEAL_TYPE) != DEAL_TYPE_SELL)
            continue;
        
        // Analyze the trade
        STradeAnalysis analysis = PerformTradeAnalysis(ticket);
        if(analysis.isAnalyzed)
        {
            AddTradeToAnalysis(analysis);
            newTradesAnalyzed++;
            
            if(newTradesAnalyzed >= 50) // Limit per update to prevent performance issues
                break;
        }
    }
    
    double analysisTime = TimeCurrent() - startTime;
    m_statistics.analysisTime = analysisTime;
    m_statistics.totalTradesAnalyzed += newTradesAnalyzed;
    
    if(newTradesAnalyzed > 0)
    {
        m_logger.Info(StringFormat("Analyzed %d new trades in %.2f seconds", newTradesAnalyzed, analysisTime));
    }
}

//+------------------------------------------------------------------+
//| Perform Trade Analysis                                         |
//+------------------------------------------------------------------+
STradeAnalysis CTradeAnalysisEngine::PerformTradeAnalysis(ulong ticket)
{
    STradeAnalysis trade;
    ZeroMemory(trade);
    
    // Get basic trade information
    if(!GetTradeInfo(ticket, trade))
    {
        trade.isAnalyzed = false;
        return trade;
    }
    
    try
    {
        // Classify the trade
        trade.classification = ClassifyTrade(trade);
        
        // Analyze entry quality
        AnalyzeEntryQuality(trade);
        
        // Analyze exit quality
        AnalyzeExitQuality(trade);
        
        // Analyze risk metrics
        AnalyzeRiskMetrics(trade);
        
        // Analyze market context
        if(m_config.analyzeMarketContext)
            AnalyzeMarketContext(trade);
        
        // Calculate overall quality
        trade.quality = CalculateTradeQuality(trade);
        trade.qualityScore = CalculateQualityScore(trade);
        
        trade.analysisTime = TimeCurrent();
        trade.isAnalyzed = true;
        
        LogAnalysisResult(trade);
    }
    catch(...)
    {
        m_logger.Error(StringFormat("Exception during trade analysis for ticket %d", ticket));
        trade.isAnalyzed = false;
        m_statistics.analysisErrors++;
    }
    
    return trade;
}

//+------------------------------------------------------------------+
//| Get Trade Information                                          |
//+------------------------------------------------------------------+
bool CTradeAnalysisEngine::GetTradeInfo(ulong ticket, STradeAnalysis &trade)
{
    if(!HistoryDealSelect(ticket))
        return false;
    
    trade.ticket = ticket;
    trade.symbol = HistoryDealGetString(ticket, DEAL_SYMBOL);
    trade.type = (ENUM_POSITION_TYPE)HistoryDealGetInteger(ticket, DEAL_TYPE);
    trade.volume = HistoryDealGetDouble(ticket, DEAL_VOLUME);
    trade.openTime = (datetime)HistoryDealGetInteger(ticket, DEAL_TIME);
    trade.openPrice = HistoryDealGetDouble(ticket, DEAL_PRICE);
    trade.profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);
    trade.commission = HistoryDealGetDouble(ticket, DEAL_COMMISSION);
    trade.swap = HistoryDealGetDouble(ticket, DEAL_SWAP);
    trade.comment = HistoryDealGetString(ticket, DEAL_COMMENT);
    
    // For closed positions, we need to find the corresponding opening deal
    // This is simplified - in reality, you'd need to match opening and closing deals
    trade.closeTime = trade.openTime + 3600; // Placeholder
    trade.closePrice = trade.openPrice + (trade.profit / trade.volume / 100000); // Simplified
    
    // Calculate duration
    int durationSeconds = (int)(trade.closeTime - trade.openTime);
    trade.durationMinutes = durationSeconds / 60;
    trade.durationHours = durationSeconds / 3600;
    trade.durationDays = durationSeconds / 86400;
    
    // Check for weekend/overnight trades
    MqlDateTime openStruct, closeStruct;
    TimeToStruct(trade.openTime, openStruct);
    TimeToStruct(trade.closeTime, closeStruct);
    
    trade.isWeekendTrade = (openStruct.day_of_week == 0 || openStruct.day_of_week == 6 ||
                           closeStruct.day_of_week == 0 || closeStruct.day_of_week == 6);
    trade.isOvernightTrade = (openStruct.day != closeStruct.day);
    
    return true;
}

//+------------------------------------------------------------------+
//| Classify Trade                                                 |
//+------------------------------------------------------------------+
ENUM_TRADE_CLASSIFICATION CTradeAnalysisEngine::ClassifyTrade(const STradeAnalysis &trade)
{
    // Classify based on duration
    if(trade.durationMinutes <= m_config.scalpThresholdMinutes)
        return TRADE_CLASS_SCALP;
    else if(trade.durationHours <= m_config.intradayThresholdHours)
        return TRADE_CLASS_INTRADAY;
    else if(trade.durationDays <= m_config.swingThresholdDays)
        return TRADE_CLASS_SWING;
    else
        return TRADE_CLASS_POSITION;
}

//+------------------------------------------------------------------+
//| Analyze Entry Quality                                          |
//+------------------------------------------------------------------+
void CTradeAnalysisEngine::AnalyzeEntryQuality(STradeAnalysis &trade)
{
    // Get market context at entry
    SMarketContextData context = GetMarketContext(trade.openTime, trade.symbol);
    
    trade.entryRSI = context.rsiAtEntry;
    trade.entryMACD = context.macdAtEntry;
    
    // Analyze entry timing
    trade.entryQuality = AnalyzeEntryTiming(trade);
    trade.entryScore = CalculateEntryScore(trade);
    
    // Check if entry was at support/resistance
    trade.entryAtSupport = (MathAbs(trade.openPrice - context.nearestSupport) < context.distanceToSupport * 0.1);
    trade.entryAtResistance = (MathAbs(trade.openPrice - context.nearestResistance) < context.distanceToResistance * 0.1);
    
    // Calculate entry slippage (simplified)
    trade.entrySlippage = 0.0; // Would need order data to calculate actual slippage
}

//+------------------------------------------------------------------+
//| Analyze Exit Quality                                           |
//+------------------------------------------------------------------+
void CTradeAnalysisEngine::AnalyzeExitQuality(STradeAnalysis &trade)
{
    // Get market context at exit
    SMarketContextData context = GetMarketContext(trade.closeTime, trade.symbol);
    
    trade.exitRSI = context.rsiAtExit;
    trade.exitMACD = context.macdAtExit;
    
    // Analyze exit timing
    trade.exitQuality = AnalyzeExitTiming(trade);
    trade.exitScore = CalculateExitScore(trade);
    
    // Determine exit type
    trade.exitAtTarget = (trade.profit > 0 && trade.comment.Find("tp") >= 0);
    trade.exitAtStop = (trade.profit < 0 && trade.comment.Find("sl") >= 0);
    trade.exitManual = (!trade.exitAtTarget && !trade.exitAtStop);
    
    // Calculate exit slippage (simplified)
    trade.exitSlippage = 0.0; // Would need order data to calculate actual slippage
}

//+------------------------------------------------------------------+
//| Analyze Risk Metrics                                          |
//+------------------------------------------------------------------+
void CTradeAnalysisEngine::AnalyzeRiskMetrics(STradeAnalysis &trade)
{
    // Calculate MFE/MAE if enabled
    if(m_config.calculateMFE_MAE)
        CalculateMFE_MAE(trade);
    
    // Calculate risk-reward ratio
    trade.riskRewardRatio = CalculateRiskRewardRatio(trade);
    
    // Calculate efficiency
    trade.efficiency = CalculateTradeEfficiency(trade);
    
    // Calculate return percentage
    if(trade.volume > 0 && trade.openPrice > 0)
    {
        double accountBalance = AccountInfoDouble(ACCOUNT_BALANCE);
        if(accountBalance > 0)
            trade.returnPercent = (trade.profit / accountBalance) * 100.0;
    }
    
    // Calculate annualized return
    if(trade.durationDays > 0)
        trade.annualizedReturn = trade.returnPercent * (365.0 / trade.durationDays);
}

//+------------------------------------------------------------------+
//| Calculate MFE/MAE                                             |
//+------------------------------------------------------------------+
void CTradeAnalysisEngine::CalculateMFE_MAE(STradeAnalysis &trade)
{
    // This would require tick data or minute data to calculate properly
    // For now, provide simplified calculation
    
    double priceRange = MathAbs(trade.closePrice - trade.openPrice);
    
    // Estimate MFE (Maximum Favorable Excursion)
    trade.maxFavorableExcursion = priceRange * 1.2; // Simplified estimate
    
    // Estimate MAE (Maximum Adverse Excursion)
    trade.maxAdverseExcursion = priceRange * 0.3; // Simplified estimate
}

//+------------------------------------------------------------------+
//| Calculate Trade Efficiency                                    |
//+------------------------------------------------------------------+
double CTradeAnalysisEngine::CalculateTradeEfficiency(const STradeAnalysis &trade)
{
    if(trade.maxFavorableExcursion == 0.0)
        return 0.0;
    
    double actualProfit = MathAbs(trade.profit);
    double potentialProfit = trade.maxFavorableExcursion * trade.volume;
    
    if(potentialProfit > 0)
        return actualProfit / potentialProfit;
    
    return 0.0;
}

//+------------------------------------------------------------------+
//| Calculate Quality Score                                        |
//+------------------------------------------------------------------+
double CTradeAnalysisEngine::CalculateQualityScore(const STradeAnalysis &trade)
{
    double score = 0.0;
    
    // Entry quality component
    score += ScoreEntryQuality(trade) * m_config.entryQualityWeight;
    
    // Exit quality component
    score += ScoreExitQuality(trade) * m_config.exitQualityWeight;
    
    // Risk management component
    score += ScoreRiskManagement(trade) * m_config.riskManagementWeight;
    
    // Profitability component
    score += ScoreProfitability(trade) * m_config.profitabilityWeight;
    
    // Efficiency component
    score += ScoreEfficiency(trade) * m_config.efficiencyWeight;
    
    return MathMax(0.0, MathMin(100.0, score));
}

//+------------------------------------------------------------------+
//| Score Entry Quality                                           |
//+------------------------------------------------------------------+
double CTradeAnalysisEngine::ScoreEntryQuality(const STradeAnalysis &trade)
{
    double score = 50.0; // Base score
    
    // RSI-based scoring
    if(trade.type == POSITION_TYPE_BUY && trade.entryRSI < 30)
        score += 20.0; // Good buy entry when oversold
    else if(trade.type == POSITION_TYPE_SELL && trade.entryRSI > 70)
        score += 20.0; // Good sell entry when overbought
    
    // Support/Resistance scoring
    if(trade.entryAtSupport && trade.type == POSITION_TYPE_BUY)
        score += 15.0;
    else if(trade.entryAtResistance && trade.type == POSITION_TYPE_SELL)
        score += 15.0;
    
    // Slippage penalty
    score -= MathAbs(trade.entrySlippage) * 1000.0; // Penalize slippage
    
    return MathMax(0.0, MathMin(100.0, score));
}

//+------------------------------------------------------------------+
//| Helper Methods                                                 |
//+------------------------------------------------------------------+

void CTradeAnalysisEngine::AddTradeToAnalysis(const STradeAnalysis &trade)
{
    int newSize = ArraySize(m_analyzedTrades) + 1;
    
    // Check memory limit
    if(newSize > m_config.maxTradesInMemory)
    {
        // Remove oldest trade
        for(int i = 0; i < ArraySize(m_analyzedTrades) - 1; i++)
        {
            m_analyzedTrades[i] = m_analyzedTrades[i + 1];
        }
        newSize = m_config.maxTradesInMemory;
    }
    
    ArrayResize(m_analyzedTrades, newSize);
    m_analyzedTrades[newSize - 1] = trade;
}

int CTradeAnalysisEngine::FindTradeIndex(ulong ticket)
{
    for(int i = 0; i < ArraySize(m_analyzedTrades); i++)
    {
        if(m_analyzedTrades[i].ticket == ticket)
            return i;
    }
    return -1;
}

void CTradeAnalysisEngine::LogAnalysisResult(const STradeAnalysis &trade)
{
    if(m_logger != NULL)
    {
        m_logger.Debug(StringFormat("Trade analyzed: %d, Quality: %s (%.1f), Profit: %.2f",
                                   trade.ticket,
                                   EnumToString(trade.quality),
                                   trade.qualityScore,
                                   trade.profit));
    }
}

void CTradeAnalysisEngine::SetConfiguration(const STradeAnalysisConfig &config)
{
    m_config = config;
    if(m_logger != NULL)
        m_logger.Info("Trade analysis configuration updated");
}

#endif // TRADE_ANALYSIS_ENGINE_MQH
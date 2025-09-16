//+------------------------------------------------------------------+
//|                                    TradeAnalysisData.mqh       |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Trade analysis data structures and definitions                 |
//+------------------------------------------------------------------+

#ifndef TRADE_ANALYSIS_DATA_MQH
#define TRADE_ANALYSIS_DATA_MQH

//+------------------------------------------------------------------+
//| Trade Classification Enumeration                               |
//+------------------------------------------------------------------+
enum ENUM_TRADE_CLASSIFICATION
{
    TRADE_CLASS_SCALP,          // Very short-term trades
    TRADE_CLASS_INTRADAY,       // Same-day trades
    TRADE_CLASS_SWING,          // Multi-day trades
    TRADE_CLASS_POSITION,       // Long-term trades
    TRADE_CLASS_GRID_LEVEL,     // Grid system trades
    TRADE_CLASS_HEDGE,          // Hedging trades
    TRADE_CLASS_RECOVERY        // Recovery trades
};

//+------------------------------------------------------------------+
//| Trade Quality Rating                                           |
//+------------------------------------------------------------------+
enum ENUM_TRADE_QUALITY
{
    TRADE_QUALITY_EXCELLENT,    // A+ trades
    TRADE_QUALITY_GOOD,         // A trades
    TRADE_QUALITY_AVERAGE,      // B trades
    TRADE_QUALITY_POOR,         // C trades
    TRADE_QUALITY_TERRIBLE      // D trades
};

//+------------------------------------------------------------------+
//| Entry/Exit Analysis                                            |
//+------------------------------------------------------------------+
enum ENUM_ENTRY_EXIT_QUALITY
{
    ENTRY_EXIT_PERFECT,         // Optimal timing
    ENTRY_EXIT_GOOD,            // Good timing
    ENTRY_EXIT_AVERAGE,         // Average timing
    ENTRY_EXIT_POOR,            // Poor timing
    ENTRY_EXIT_TERRIBLE         // Very poor timing
};

//+------------------------------------------------------------------+
//| Individual Trade Analysis Structure                            |
//+------------------------------------------------------------------+
struct STradeAnalysis
{
    // Basic trade information
    ulong                 ticket;
    string                symbol;
    ENUM_POSITION_TYPE   type;
    double                volume;
    datetime              openTime;
    datetime              closeTime;
    double                openPrice;
    double                closePrice;
    double                profit;
    double                commission;
    double                swap;
    string                comment;
    
    // Trade classification
    ENUM_TRADE_CLASSIFICATION classification;
    ENUM_TRADE_QUALITY   quality;
    double                qualityScore;
    
    // Duration analysis
    int                   durationMinutes;
    int                   durationHours;
    int                   durationDays;
    bool                  isWeekendTrade;
    bool                  isOvernightTrade;
    
    // Entry analysis
    ENUM_ENTRY_EXIT_QUALITY entryQuality;
    double                entryScore;
    double                entrySlippage;
    double                entryTiming;
    bool                  entryAtSupport;
    bool                  entryAtResistance;
    double                entryRSI;
    double                entryMACD;
    
    // Exit analysis
    ENUM_ENTRY_EXIT_QUALITY exitQuality;
    double                exitScore;
    double                exitSlippage;
    double                exitTiming;
    bool                  exitAtTarget;
    bool                  exitAtStop;
    bool                  exitManual;
    double                exitRSI;
    double                exitMACD;
    
    // Risk analysis
    double                initialRisk;
    double                maxRisk;
    double                riskRewardRatio;
    double                maxFavorableExcursion;
    double                maxAdverseExcursion;
    double                efficiency;
    
    // Market context
    double                marketVolatility;
    double                marketTrend;
    ENUM_MARKET_REGIME   marketRegime;
    double                correlationScore;
    
    // Performance metrics
    double                returnPercent;
    double                annualizedReturn;
    double                sharpeRatio;
    double                calmarRatio;
    
    datetime              analysisTime;
    bool                  isAnalyzed;
};

//+------------------------------------------------------------------+
//| Trade Sequence Analysis                                        |
//+------------------------------------------------------------------+
struct STradeSequenceAnalysis
{
    // Sequence identification
    int                   sequenceId;
    datetime              sequenceStart;
    datetime              sequenceEnd;
    int                   tradeCount;
    ulong                 tradeTickets[50];
    
    // Sequence performance
    double                sequenceProfit;
    double                sequenceVolume;
    double                sequenceDrawdown;
    double                sequenceRecovery;
    
    // Grid analysis (if applicable)
    bool                  isGridSequence;
    int                   gridLevels;
    double                gridSpacing;
    double                averageEntry;
    double                breakEvenPoint;
    
    // Martingale analysis
    bool                  isMartingaleSequence;
    double                martingaleMultiplier;
    double                maxLotSize;
    int                   martingaleLevels;
    
    // Risk analysis
    double                maxSequenceRisk;
    double                maxSequenceDrawdown;
    double                sequenceVaR;
    
    // Quality assessment
    ENUM_TRADE_QUALITY   sequenceQuality;
    double                sequenceScore;
    bool                  wasSuccessful;
    
    datetime              lastUpdate;
    bool                  isComplete;
};

//+------------------------------------------------------------------+
//| Trade Pattern Analysis                                         |
//+------------------------------------------------------------------+
struct STradePatternAnalysis
{
    // Pattern identification
    string                patternName;
    string                patternDescription;
    int                   patternOccurrences;
    double                patternSuccessRate;
    
    // Pattern characteristics
    double                averageProfit;
    double                averageLoss;
    double                averageDuration;
    double                averageVolume;
    
    // Market conditions
    ENUM_MARKET_REGIME   preferredRegime;
    double                volatilityRange[2];  // Min, Max
    double                trendStrengthRange[2];
    
    // Performance metrics
    double                patternProfitFactor;
    double                patternSharpe;
    double                patternMaxDD;
    
    // Optimization suggestions
    string                optimizationNotes;
    bool                  shouldAvoidPattern;
    bool                  shouldEnhancePattern;
    
    datetime              lastAnalysis;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Trade Analysis Configuration                                   |
//+------------------------------------------------------------------+
struct STradeAnalysisConfig
{
    bool                  enableTradeAnalysis;
    bool                  enableRealTimeAnalysis;
    
    // Analysis scope
    int                   analysisHistoryDays;
    int                   minTradesForPattern;
    bool                  analyzeClosedTradesOnly;
    bool                  analyzeOpenTrades;
    
    // Quality scoring weights
    double                entryQualityWeight;
    double                exitQualityWeight;
    double                riskManagementWeight;
    double                profitabilityWeight;
    double                efficiencyWeight;
    
    // Classification thresholds
    int                   scalpThresholdMinutes;
    int                   intradayThresholdHours;
    int                   swingThresholdDays;
    
    // Risk analysis settings
    bool                  calculateMFE_MAE;
    bool                  analyzeSlippage;
    bool                  analyzeMarketContext;
    double                riskFreeRate;
    
    // Pattern recognition
    bool                  enablePatternRecognition;
    int                   minPatternOccurrences;
    double                minPatternSuccessRate;
    
    // Reporting settings
    bool                  generateDetailedReports;
    bool                  exportToCSV;
    bool                  createCharts;
    string                outputDirectory;
    
    // Performance settings
    int                   maxTradesInMemory;
    bool                  useDatabase;
    bool                  enableCaching;
};

//+------------------------------------------------------------------+
//| Trade Analysis Statistics                                      |
//+------------------------------------------------------------------+
struct STradeAnalysisStatistics
{
    // Analysis coverage
    int                   totalTradesAnalyzed;
    int                   tradesWithFullAnalysis;
    int                   tradesWithPartialAnalysis;
    int                   tradesNotAnalyzed;
    
    // Quality distribution
    int                   excellentTrades;
    int                   goodTrades;
    int                   averageTrades;
    int                   poorTrades;
    int                   terribleTrades;
    
    // Entry/Exit quality
    double                averageEntryScore;
    double                averageExitScore;
    double                averageOverallScore;
    
    // Pattern statistics
    int                   patternsIdentified;
    int                   profitablePatterns;
    int                   unprofitablePatterns;
    
    // Sequence statistics
    int                   sequencesAnalyzed;
    int                   successfulSequences;
    int                   failedSequences;
    
    // Performance impact
    double                analysisTime;
    double                averageAnalysisTime;
    int                   analysisErrors;
    
    datetime              lastUpdate;
    datetime              firstAnalysis;
};

//+------------------------------------------------------------------+
//| Market Context Data                                            |
//+------------------------------------------------------------------+
struct SMarketContextData
{
    // Price action context
    double                priceAtEntry;
    double                priceAtExit;
    double                highDuringTrade;
    double                lowDuringTrade;
    double                volatilityAtEntry;
    double                volatilityAtExit;
    
    // Technical indicators
    double                rsiAtEntry;
    double                rsiAtExit;
    double                macdAtEntry;
    double                macdAtExit;
    double                adxAtEntry;
    double                adxAtExit;
    
    // Support/Resistance levels
    double                nearestSupport;
    double                nearestResistance;
    double                distanceToSupport;
    double                distanceToResistance;
    
    // Market regime
    ENUM_MARKET_REGIME   regimeAtEntry;
    ENUM_MARKET_REGIME   regimeAtExit;
    bool                  regimeChanged;
    
    // News and events
    bool                  newsAtEntry;
    bool                  newsAtExit;
    bool                  majorNewsImpact;
    string                newsDescription;
    
    datetime              contextTime;
    bool                  isValid;
};

#endif // TRADE_ANALYSIS_DATA_MQH
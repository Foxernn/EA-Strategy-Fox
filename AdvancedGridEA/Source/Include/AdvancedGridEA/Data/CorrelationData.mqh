//+------------------------------------------------------------------+
//|                                      CorrelationData.mqh       |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Correlation analysis data structures and definitions            |
//+------------------------------------------------------------------+

#ifndef CORRELATION_DATA_MQH
#define CORRELATION_DATA_MQH

//+------------------------------------------------------------------+
//| Correlation Strength Enumeration                               |
//+------------------------------------------------------------------+
enum ENUM_CORRELATION_STRENGTH
{
    CORRELATION_VERY_WEAK,      // |r| < 0.2
    CORRELATION_WEAK,           // 0.2 <= |r| < 0.4
    CORRELATION_MODERATE,       // 0.4 <= |r| < 0.6
    CORRELATION_STRONG,         // 0.6 <= |r| < 0.8
    CORRELATION_VERY_STRONG     // |r| >= 0.8
};

//+------------------------------------------------------------------+
//| Correlation Type Enumeration                                   |
//+------------------------------------------------------------------+
enum ENUM_CORRELATION_TYPE
{
    CORRELATION_POSITIVE,       // Positive correlation
    CORRELATION_NEGATIVE,       // Negative correlation
    CORRELATION_NEUTRAL         // No significant correlation
};

//+------------------------------------------------------------------+
//| Currency Pair Correlation Structure                            |
//+------------------------------------------------------------------+
struct SCurrencyCorrelation
{
    string                symbol1;
    string                symbol2;
    double                correlation;
    ENUM_CORRELATION_STRENGTH strength;
    ENUM_CORRELATION_TYPE type;
    double                pValue;           // Statistical significance
    int                   sampleSize;
    datetime              lastUpdate;
    bool                  isValid;
    
    // Historical correlation data
    double                correlationHistory[100];
    int                   historyIndex;
    bool                  historyFull;
    
    // Correlation statistics
    double                averageCorrelation;
    double                correlationVolatility;
    double                maxCorrelation;
    double                minCorrelation;
    
    // Time-based analysis
    double                shortTermCorrelation;   // 1-week
    double                mediumTermCorrelation;  // 1-month
    double                longTermCorrelation;    // 3-months
};

//+------------------------------------------------------------------+
//| Portfolio Correlation Matrix                                   |
//+------------------------------------------------------------------+
struct SCorrelationMatrix
{
    string                symbols[20];
    int                   symbolCount;
    double                matrix[20][20];
    datetime              lastUpdate;
    bool                  isValid;
    
    // Matrix statistics
    double                averageCorrelation;
    double                maxCorrelation;
    double                minCorrelation;
    int                   strongCorrelations;
    int                   weakCorrelations;
};

//+------------------------------------------------------------------+
//| Correlation Filter Configuration                               |
//+------------------------------------------------------------------+
struct SCorrelationFilterConfig
{
    bool                  enableCorrelationFiltering;
    
    // Analysis settings
    int                   correlationPeriod;
    int                   updateFrequency;      // Minutes
    bool                  useMultipleTimeframes;
    
    // Correlation thresholds
    double                strongCorrelationThreshold;
    double                weakCorrelationThreshold;
    double                significanceLevel;    // p-value threshold
    
    // Filtering rules
    bool                  blockHighlyCorrelated;
    bool                  preferLowCorrelation;
    bool                  diversifyPortfolio;
    double                maxPortfolioCorrelation;
    
    // Currency basket analysis
    bool                  analyzeCurrencyBaskets;
    bool                  filterByCurrencyStrength;
    bool                  avoidCurrencyOverexposure;
    
    // Signal filtering
    bool                  requireCorrelationConfirmation;
    bool                  useCorrelationWeighting;
    double                correlationFilterStrength;
    
    // Risk management
    bool                  limitCorrelatedPositions;
    int                   maxCorrelatedPositions;
    double                correlationRiskMultiplier;
};

//+------------------------------------------------------------------+
//| Currency Strength Analysis                                     |
//+------------------------------------------------------------------+
struct SCurrencyStrength
{
    string                currency;
    double                strength;
    double                momentum;
    double                volatility;
    int                   rank;
    datetime              lastUpdate;
    
    // Strength components
    double                trendStrength;
    double                momentumStrength;
    double                volatilityAdjustedStrength;
    
    // Historical data
    double                strengthHistory[50];
    int                   historyIndex;
    bool                  historyFull;
    
    // Statistics
    double                averageStrength;
    double                strengthVolatility;
    double                maxStrength;
    double                minStrength;
};

//+------------------------------------------------------------------+
//| Correlation Signal Structure                                   |
//+------------------------------------------------------------------+
struct SCorrelationSignal
{
    string                primarySymbol;
    ENUM_SIGNAL_TYPE     signal;
    double                signalStrength;
    double                correlationConfidence;
    
    // Supporting evidence
    string                supportingSymbols[10];
    double                supportingCorrelations[10];
    int                   supportingCount;
    
    // Conflicting evidence
    string                conflictingSymbols[10];
    double                conflictingCorrelations[10];
    int                   conflictingCount;
    
    // Overall assessment
    double                consensusStrength;
    bool                  isCorrelationConfirmed;
    datetime              signalTime;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Correlation Statistics                                         |
//+------------------------------------------------------------------+
struct SCorrelationStatistics
{
    int                   totalPairs;
    int                   strongPositiveCorrelations;
    int                   strongNegativeCorrelations;
    int                   weakCorrelations;
    
    double                averageCorrelation;
    double                correlationVolatility;
    double                portfolioDiversification;
    
    // Currency analysis
    int                   currenciesAnalyzed;
    string                strongestCurrency;
    string                weakestCurrency;
    double                currencySpread;
    
    // Signal filtering impact
    int                   signalsFiltered;
    int                   signalsConfirmed;
    double                filterEffectiveness;
    
    datetime              lastUpdate;
};

#endif // CORRELATION_DATA_MQH
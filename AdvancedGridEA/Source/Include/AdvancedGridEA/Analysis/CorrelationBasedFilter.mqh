//+------------------------------------------------------------------+
//|                              CorrelationBasedFilter.mqh        |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Cross-pair correlation analysis for enhanced signal filtering  |
//+------------------------------------------------------------------+

#ifndef CORRELATION_BASED_FILTER_MQH
#define CORRELATION_BASED_FILTER_MQH

#include "..\Data\CorrelationData.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Correlation-Based Filter Class                                 |
//+------------------------------------------------------------------+
class CCorrelationBasedFilter
{
private:
    CLogger*              m_logger;
    SCorrelationFilterConfig m_config;
    SCorrelationStatistics m_statistics;
    
    // Correlation data
    SCurrencyCorrelation  m_correlations[];
    SCorrelationMatrix    m_correlationMatrix;
    SCurrencyStrength     m_currencyStrengths[];
    
    // Symbol management
    string                m_watchedSymbols[];
    int                   m_symbolCount;
    
    // Price data cache
    double                m_priceData[][500]; // [symbol][bars]
    datetime              m_timeData[500];
    int                   m_dataSize;
    
public:
                         CCorrelationBasedFilter(CLogger* logger);
                        ~CCorrelationBasedFilter();
    
    bool                  Initialize();
    void                  UpdateCorrelationAnalysis();
    
    // Symbol management
    void                  AddSymbol(const string &symbol);
    void                  RemoveSymbol(const string &symbol);
    void                  SetWatchedSymbols(const string &symbols[]);
    
    // Correlation analysis
    void                  CalculateAllCorrelations();
    double                CalculateCorrelation(const string &symbol1, const string &symbol2);
    void                  UpdateCorrelationMatrix();
    void                  AnalyzeCurrencyStrengths();
    
    // Signal filtering
    bool                  FilterSignal(const string &symbol, ENUM_SIGNAL_TYPE signal);
    SCorrelationSignal   AnalyzeSignalCorrelation(const string &symbol, ENUM_SIGNAL_TYPE signal);
    double                CalculateSignalConsensus(const string &symbol, ENUM_SIGNAL_TYPE signal);
    
    // Portfolio analysis
    bool                  IsPortfolioDiversified();
    double                CalculatePortfolioCorrelation();
    bool                  ShouldLimitPosition(const string &symbol);
    
    // Currency strength analysis
    void                  UpdateCurrencyStrengths();
    double                GetCurrencyStrength(const string &currency);
    string                GetStrongestCurrency();
    string                GetWeakestCurrency();
    
    // Correlation utilities
    SCurrencyCorrelation* GetCorrelation(const string &symbol1, const string &symbol2);
    ENUM_CORRELATION_STRENGTH GetCorrelationStrength(double correlation);
    ENUM_CORRELATION_TYPE GetCorrelationType(double correlation);
    
    // Statistics and reporting
    SCorrelationStatistics GetStatistics() const { return m_statistics; }
    string                GetCorrelationReport();
    string                GetCurrencyStrengthReport();
    string                GetPortfolioAnalysisReport();
    
    // Configuration
    void                  SetConfiguration(const SCorrelationFilterConfig &config);
    SCorrelationFilterConfig GetConfiguration() const { return m_config; }
    
private:
    void                  InitializeConfiguration();
    void                  InitializeDefaultSymbols();
    void                  UpdatePriceData();
    void                  UpdateStatistics();
    
    // Correlation calculations
    double                CalculatePearsonCorrelation(const double &data1[], const double &data2[], int period);
    double                CalculateSpearmanCorrelation(const double &data1[], const double &data2[], int period);
    double                CalculateSignificance(double correlation, int sampleSize);
    
    // Currency analysis
    string                ExtractBaseCurrency(const string &symbol);
    string                ExtractQuoteCurrency(const string &symbol);
    void                  CalculateCurrencyStrength(const string &currency);
    
    // Helper methods
    int                   FindSymbolIndex(const string &symbol);
    int                   FindCorrelationIndex(const string &symbol1, const string &symbol2);
    void                  AddCorrelationPair(const string &symbol1, const string &symbol2);
    void                  UpdateCorrelationHistory(int index, double correlation);
    
    // Statistical utilities
    double                CalculateAverage(const double &data[], int size);
    double                CalculateStandardDeviation(const double &data[], int size);
    void                  LogCorrelationUpdate(const string &symbol1, const string &symbol2, double correlation);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CCorrelationBasedFilter::CCorrelationBasedFilter(CLogger* logger)
{
    m_logger = logger;
    m_symbolCount = 0;
    m_dataSize = 500;
    
    // Initialize arrays
    ArrayResize(m_correlations, 0);
    ArrayResize(m_currencyStrengths, 0);
    ArrayResize(m_watchedSymbols, 0);
    ArrayResize(m_priceData, 0);
    
    // Initialize structures
    ZeroMemory(m_statistics);
    ZeroMemory(m_correlationMatrix);
    
    InitializeConfiguration();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CCorrelationBasedFilter::~CCorrelationBasedFilter()
{
    ArrayFree(m_correlations);
    ArrayFree(m_currencyStrengths);
    ArrayFree(m_watchedSymbols);
    ArrayFree(m_priceData);
}

//+------------------------------------------------------------------+
//| Initialize Filter                                              |
//+------------------------------------------------------------------+
bool CCorrelationBasedFilter::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Correlation-Based Filter - Invalid logger");
        return false;
    }
    
    m_logger.Info("Initializing Correlation-Based Filter...");
    
    // Initialize default symbols
    InitializeDefaultSymbols();
    
    // Update price data
    UpdatePriceData();
    
    // Calculate initial correlations
    CalculateAllCorrelations();
    
    // Initialize currency strengths
    AnalyzeCurrencyStrengths();
    
    // Reset statistics
    ZeroMemory(m_statistics);
    m_statistics.lastUpdate = TimeCurrent();
    
    m_logger.Info(StringFormat("Correlation-Based Filter initialized - Symbols: %d, Pairs: %d",
                              m_symbolCount, ArraySize(m_correlations)));
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CCorrelationBasedFilter::InitializeConfiguration()
{
    m_config.enableCorrelationFiltering = true;
    
    // Analysis settings
    m_config.correlationPeriod = 100;
    m_config.updateFrequency = 60; // 1 hour
    m_config.useMultipleTimeframes = false;
    
    // Correlation thresholds
    m_config.strongCorrelationThreshold = 0.7;
    m_config.weakCorrelationThreshold = 0.3;
    m_config.significanceLevel = 0.05; // 5% significance level
    
    // Filtering rules
    m_config.blockHighlyCorrelated = true;
    m_config.preferLowCorrelation = true;
    m_config.diversifyPortfolio = true;
    m_config.maxPortfolioCorrelation = 0.6;
    
    // Currency basket analysis
    m_config.analyzeCurrencyBaskets = true;
    m_config.filterByCurrencyStrength = true;
    m_config.avoidCurrencyOverexposure = true;
    
    // Signal filtering
    m_config.requireCorrelationConfirmation = true;
    m_config.useCorrelationWeighting = true;
    m_config.correlationFilterStrength = 0.5;
    
    // Risk management
    m_config.limitCorrelatedPositions = true;
    m_config.maxCorrelatedPositions = 3;
    m_config.correlationRiskMultiplier = 1.5;
}

//+------------------------------------------------------------------+
//| Initialize Default Symbols                                     |
//+------------------------------------------------------------------+
void CCorrelationBasedFilter::InitializeDefaultSymbols()
{
    // Major currency pairs
    string defaultSymbols[] = {
        "EURUSD", "GBPUSD", "USDJPY", "USDCHF", "AUDUSD", "USDCAD", "NZDUSD",
        "EURJPY", "GBPJPY", "EURGBP", "EURAUD", "EURCHF", "GBPAUD", "GBPCHF"
    };
    
    int symbolCount = ArraySize(defaultSymbols);
    ArrayResize(m_watchedSymbols, symbolCount);
    
    for(int i = 0; i < symbolCount; i++)
    {
        m_watchedSymbols[i] = defaultSymbols[i];
    }
    
    m_symbolCount = symbolCount;
    
    // Resize price data array
    ArrayResize(m_priceData, m_symbolCount);
    for(int i = 0; i < m_symbolCount; i++)
    {
        ArrayResize(m_priceData[i], m_dataSize);
    }
    
    m_logger.Info(StringFormat("Initialized %d default symbols for correlation analysis", m_symbolCount));
}

//+------------------------------------------------------------------+
//| Update Correlation Analysis                                    |
//+------------------------------------------------------------------+
void CCorrelationBasedFilter::UpdateCorrelationAnalysis()
{
    if(!m_config.enableCorrelationFiltering)
        return;
    
    static datetime lastUpdate = 0;
    datetime currentTime = TimeCurrent();
    
    // Check update frequency
    if(currentTime - lastUpdate < m_config.updateFrequency * 60)
        return;
    
    // Update price data
    UpdatePriceData();
    
    // Calculate correlations
    CalculateAllCorrelations();
    
    // Update correlation matrix
    UpdateCorrelationMatrix();
    
    // Analyze currency strengths
    AnalyzeCurrencyStrengths();
    
    // Update statistics
    UpdateStatistics();
    
    lastUpdate = currentTime;
    
    m_logger.Debug("Correlation analysis updated");
}

//+------------------------------------------------------------------+
//| Calculate All Correlations                                    |
//+------------------------------------------------------------------+
void CCorrelationBasedFilter::CalculateAllCorrelations()
{
    // Clear existing correlations
    ArrayResize(m_correlations, 0);
    
    // Calculate correlations for all symbol pairs
    for(int i = 0; i < m_symbolCount; i++)
    {
        for(int j = i + 1; j < m_symbolCount; j++)
        {
            string symbol1 = m_watchedSymbols[i];
            string symbol2 = m_watchedSymbols[j];
            
            double correlation = CalculateCorrelation(symbol1, symbol2);
            
            if(correlation != 0.0) // Valid correlation calculated
            {
                AddCorrelationPair(symbol1, symbol2);
                int index = ArraySize(m_correlations) - 1;
                
                m_correlations[index].correlation = correlation;
                m_correlations[index].strength = GetCorrelationStrength(correlation);
                m_correlations[index].type = GetCorrelationType(correlation);
                m_correlations[index].sampleSize = m_config.correlationPeriod;
                m_correlations[index].pValue = CalculateSignificance(correlation, m_config.correlationPeriod);
                m_correlations[index].lastUpdate = TimeCurrent();
                m_correlations[index].isValid = true;
                
                UpdateCorrelationHistory(index, correlation);
            }
        }
    }
    
    m_logger.Debug(StringFormat("Calculated %d correlation pairs", ArraySize(m_correlations)));
}

//+------------------------------------------------------------------+
//| Calculate Correlation                                          |
//+------------------------------------------------------------------+
double CCorrelationBasedFilter::CalculateCorrelation(const string &symbol1, const string &symbol2)
{
    int index1 = FindSymbolIndex(symbol1);
    int index2 = FindSymbolIndex(symbol2);
    
    if(index1 < 0 || index2 < 0)
        return 0.0;
    
    // Use Pearson correlation
    return CalculatePearsonCorrelation(m_priceData[index1], m_priceData[index2], m_config.correlationPeriod);
}

//+------------------------------------------------------------------+
//| Calculate Pearson Correlation                                 |
//+------------------------------------------------------------------+
double CCorrelationBasedFilter::CalculatePearsonCorrelation(const double &data1[], const double &data2[], int period)
{
    if(period < 2 || ArraySize(data1) < period || ArraySize(data2) < period)
        return 0.0;
    
    double sum1 = 0.0, sum2 = 0.0, sum1Sq = 0.0, sum2Sq = 0.0, sumProduct = 0.0;
    
    for(int i = 0; i < period; i++)
    {
        sum1 += data1[i];
        sum2 += data2[i];
        sum1Sq += data1[i] * data1[i];
        sum2Sq += data2[i] * data2[i];
        sumProduct += data1[i] * data2[i];
    }
    
    double n = period;
    double numerator = n * sumProduct - sum1 * sum2;
    double denominator = MathSqrt((n * sum1Sq - sum1 * sum1) * (n * sum2Sq - sum2 * sum2));
    
    if(denominator == 0.0)
        return 0.0;
    
    return numerator / denominator;
}

//+------------------------------------------------------------------+
//| Filter Signal                                                 |
//+------------------------------------------------------------------+
bool CCorrelationBasedFilter::FilterSignal(const string &symbol, ENUM_SIGNAL_TYPE signal)
{
    if(!m_config.enableCorrelationFiltering)
        return true;
    
    // Analyze signal correlation
    SCorrelationSignal correlationSignal = AnalyzeSignalCorrelation(symbol, signal);
    
    if(!correlationSignal.isValid)
        return true; // Allow signal if correlation analysis fails
    
    // Apply filtering rules
    if(m_config.requireCorrelationConfirmation)
    {
        if(!correlationSignal.isCorrelationConfirmed)
        {
            m_logger.Debug(StringFormat("Signal filtered - No correlation confirmation for %s", symbol));
            m_statistics.signalsFiltered++;
            return false;
        }
    }
    
    // Check portfolio diversification
    if(m_config.diversifyPortfolio && !IsPortfolioDiversified())
    {
        m_logger.Debug(StringFormat("Signal filtered - Portfolio not diversified for %s", symbol));
        m_statistics.signalsFiltered++;
        return false;
    }
    
    // Check position limits
    if(m_config.limitCorrelatedPositions && ShouldLimitPosition(symbol))
    {
        m_logger.Debug(StringFormat("Signal filtered - Correlated position limit for %s", symbol));
        m_statistics.signalsFiltered++;
        return false;
    }
    
    m_statistics.signalsConfirmed++;
    return true;
}

//+------------------------------------------------------------------+
//| Analyze Signal Correlation                                    |
//+------------------------------------------------------------------+
SCorrelationSignal CCorrelationBasedFilter::AnalyzeSignalCorrelation(const string &symbol, ENUM_SIGNAL_TYPE signal)
{
    SCorrelationSignal correlationSignal;
    ZeroMemory(correlationSignal);
    
    correlationSignal.primarySymbol = symbol;
    correlationSignal.signal = signal;
    correlationSignal.signalTime = TimeCurrent();
    
    // Find correlations with other symbols
    for(int i = 0; i < ArraySize(m_correlations); i++)
    {
        bool isSymbol1 = (m_correlations[i].symbol1 == symbol);
        bool isSymbol2 = (m_correlations[i].symbol2 == symbol);
        
        if(!isSymbol1 && !isSymbol2)
            continue;
        
        string otherSymbol = isSymbol1 ? m_correlations[i].symbol2 : m_correlations[i].symbol1;
        double correlation = m_correlations[i].correlation;
        
        // Determine if correlation supports or conflicts with signal
        bool supportsSignal = false;
        
        if(signal == SIGNAL_BUY)
        {
            supportsSignal = (correlation > 0); // Positive correlation supports buy signal
        }
        else if(signal == SIGNAL_SELL)
        {
            supportsSignal = (correlation < 0); // Negative correlation supports sell signal
        }
        
        if(supportsSignal && correlationSignal.supportingCount < 10)
        {
            correlationSignal.supportingSymbols[correlationSignal.supportingCount] = otherSymbol;
            correlationSignal.supportingCorrelations[correlationSignal.supportingCount] = MathAbs(correlation);
            correlationSignal.supportingCount++;
        }
        else if(!supportsSignal && correlationSignal.conflictingCount < 10)
        {
            correlationSignal.conflictingSymbols[correlationSignal.conflictingCount] = otherSymbol;
            correlationSignal.conflictingCorrelations[correlationSignal.conflictingCount] = MathAbs(correlation);
            correlationSignal.conflictingCount++;
        }
    }
    
    // Calculate consensus strength
    correlationSignal.consensusStrength = CalculateSignalConsensus(symbol, signal);
    
    // Determine if correlation confirms signal
    correlationSignal.isCorrelationConfirmed = (correlationSignal.consensusStrength > m_config.correlationFilterStrength);
    
    correlationSignal.isValid = true;
    
    return correlationSignal;
}

//+------------------------------------------------------------------+
//| Calculate Signal Consensus                                     |
//+------------------------------------------------------------------+
double CCorrelationBasedFilter::CalculateSignalConsensus(const string &symbol, ENUM_SIGNAL_TYPE signal)
{
    double supportingWeight = 0.0;
    double conflictingWeight = 0.0;
    double totalWeight = 0.0;
    
    for(int i = 0; i < ArraySize(m_correlations); i++)
    {
        bool isSymbol1 = (m_correlations[i].symbol1 == symbol);
        bool isSymbol2 = (m_correlations[i].symbol2 == symbol);
        
        if(!isSymbol1 && !isSymbol2)
            continue;
        
        double correlation = m_correlations[i].correlation;
        double weight = MathAbs(correlation);
        
        totalWeight += weight;
        
        bool supportsSignal = false;
        if(signal == SIGNAL_BUY && correlation > 0)
            supportsSignal = true;
        else if(signal == SIGNAL_SELL && correlation < 0)
            supportsSignal = true;
        
        if(supportsSignal)
            supportingWeight += weight;
        else
            conflictingWeight += weight;
    }
    
    if(totalWeight == 0.0)
        return 0.5; // Neutral if no correlations
    
    return supportingWeight / totalWeight;
}

//+------------------------------------------------------------------+
//| Helper Methods                                                 |
//+------------------------------------------------------------------+

void CCorrelationBasedFilter::UpdatePriceData()
{
    for(int i = 0; i < m_symbolCount; i++)
    {
        string symbol = m_watchedSymbols[i];
        
        // Copy close prices
        if(CopyClose(symbol, PERIOD_CURRENT, 0, m_dataSize, m_priceData[i]) <= 0)
        {
            m_logger.Warning(StringFormat("Failed to copy price data for %s", symbol));
        }
    }
    
    // Copy time data
    CopyTime(_Symbol, PERIOD_CURRENT, 0, m_dataSize, m_timeData);
}

int CCorrelationBasedFilter::FindSymbolIndex(const string &symbol)
{
    for(int i = 0; i < m_symbolCount; i++)
    {
        if(m_watchedSymbols[i] == symbol)
            return i;
    }
    return -1;
}

void CCorrelationBasedFilter::AddCorrelationPair(const string &symbol1, const string &symbol2)
{
    int newSize = ArraySize(m_correlations) + 1;
    ArrayResize(m_correlations, newSize);
    
    SCurrencyCorrelation correlation;
    ZeroMemory(correlation);
    
    correlation.symbol1 = symbol1;
    correlation.symbol2 = symbol2;
    correlation.historyIndex = 0;
    correlation.historyFull = false;
    
    m_correlations[newSize - 1] = correlation;
}

ENUM_CORRELATION_STRENGTH CCorrelationBasedFilter::GetCorrelationStrength(double correlation)
{
    double absCorr = MathAbs(correlation);
    
    if(absCorr >= 0.8)
        return CORRELATION_VERY_STRONG;
    else if(absCorr >= 0.6)
        return CORRELATION_STRONG;
    else if(absCorr >= 0.4)
        return CORRELATION_MODERATE;
    else if(absCorr >= 0.2)
        return CORRELATION_WEAK;
    else
        return CORRELATION_VERY_WEAK;
}

ENUM_CORRELATION_TYPE CCorrelationBasedFilter::GetCorrelationType(double correlation)
{
    if(correlation > 0.1)
        return CORRELATION_POSITIVE;
    else if(correlation < -0.1)
        return CORRELATION_NEGATIVE;
    else
        return CORRELATION_NEUTRAL;
}

void CCorrelationBasedFilter::SetConfiguration(const SCorrelationFilterConfig &config)
{
    m_config = config;
    if(m_logger != NULL)
        m_logger.Info("Correlation filter configuration updated");
}

#endif // CORRELATION_BASED_FILTER_MQH
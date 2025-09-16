//+------------------------------------------------------------------+
//|                              AdvancedPositionSizing.mqh        |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Advanced position sizing with Kelly Criterion and risk models  |
//+------------------------------------------------------------------+

#ifndef ADVANCED_POSITION_SIZING_MQH
#define ADVANCED_POSITION_SIZING_MQH

#include "..\Data\PositionSizingData.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Advanced Position Sizing Engine Class                          |
//+------------------------------------------------------------------+
class CAdvancedPositionSizing
{
private:
    CLogger*              m_logger;
    SAdvancedPositionSizingConfig m_config;
    SPositionSizingStatistics m_statistics;
    SHistoricalSizingData m_historicalData;
    
    // Current calculations
    SKellyCriterionConfig m_kellyConfig;
    SVolatilityBasedConfig m_volatilityConfig;
    SRiskParityConfig     m_riskParityConfig;
    
    // Cache for performance
    SPositionSizingResult m_lastResult;
    datetime              m_lastCalculation;
    
public:
                         CAdvancedPositionSizing(CLogger* logger);
                        ~CAdvancedPositionSizing();
    
    bool                  Initialize();
    void                  UpdateSizing();
    
    // Main sizing methods
    SPositionSizingResult CalculatePositionSize(const string &symbol, ENUM_POSITION_TYPE direction, 
                                               double entryPrice, double stopLoss, double takeProfit);
    
    // Kelly Criterion implementation
    double                CalculateKellyFraction();
    double                CalculateKellyFraction(double winRate, double avgWin, double avgLoss);
    double                CalculateFractionalKelly(double kellyFraction, double fraction = 0.25);
    void                  UpdateKellyParameters();
    
    // Volatility-based sizing
    double                CalculateVolatilityBasedSize(const string &symbol, double targetRisk);
    double                CalculateVolatility(const string &symbol, ENUM_RISK_MODEL_TYPE model, int period);
    double                CalculateEWMAVolatility(const string &symbol, double lambda);
    double                CalculateGARCHVolatility(const string &symbol, int period);
    
    // Risk parity implementation
    double                CalculateRiskParityWeight(const string &symbol);
    void                  OptimizeRiskParityWeights();
    double                CalculateRiskContribution(const string &symbol, double weight);
    void                  RebalanceRiskParity();
    
    // Risk-adjusted sizing
    double                CalculateRiskAdjustedSize(double baseSize, double currentRisk, double targetRisk);
    double                CalculateDrawdownAdjustment();
    double                CalculateVolatilityAdjustment(const string &symbol);
    double                CalculateCorrelationAdjustment(const string &symbol);
    
    // Sharpe optimal sizing
    double                CalculateSharpeOptimalSize(const string &symbol, double expectedReturn, double riskFreeRate);
    double                CalculateExpectedReturn(const string &symbol, int lookbackPeriod);
    double                CalculateExpectedSharpe(double expectedReturn, double volatility, double riskFreeRate);
    
    // VaR-based sizing
    double                CalculateVaRBasedSize(const string &symbol, double confidenceLevel, double maxVaR);
    double                CalculatePortfolioVaR(double confidenceLevel);
    double                CalculateComponentVaR(const string &symbol, double confidenceLevel);
    
    // Historical analysis
    void                  UpdateHistoricalData();
    void                  AnalyzeSizingPerformance();
    double                CalculateSizingAccuracy();
    void                  OptimizeSizingParameters();
    
    // Risk management
    bool                  ValidatePositionSize(double lotSize, const string &symbol);
    double                ApplyRiskLimits(double calculatedSize, const string &symbol);
    bool                  CheckRiskConstraints(double additionalRisk);
    
    // Utility methods
    double                ConvertRiskToLotSize(double riskAmount, const string &symbol, double entryPrice, double stopLoss);
    double                ConvertLotSizeToRisk(double lotSize, const string &symbol, double entryPrice, double stopLoss);
    double                CalculatePositionValue(double lotSize, const string &symbol, double price);
    
    // Getters
    SPositionSizingResult GetLastResult() const { return m_lastResult; }
    SPositionSizingStatistics GetStatistics() const { return m_statistics; }
    SKellyCriterionConfig GetKellyConfig() const { return m_kellyConfig; }
    
    // Configuration
    void                  SetConfiguration(const SAdvancedPositionSizingConfig &config);
    SAdvancedPositionSizingConfig GetConfiguration() const { return m_config; }
    
    // Reporting
    string                GetSizingReport();
    string                GetKellyReport();
    string                GetRiskParityReport();
    
private:
    void                  InitializeConfiguration();
    void                  InitializeHistoricalData();
    void                  UpdateStatistics();
    
    // Kelly Criterion helpers
    void                  CollectTradeHistory();
    double                CalculateWinRate(int lookbackTrades);
    double                CalculateAverageWin(int lookbackTrades);
    double                CalculateAverageLoss(int lookbackTrades);
    
    // Volatility calculation helpers
    double                CalculateHistoricalVolatility(const string &symbol, int period);
    double                CalculateRealizedVolatility(const string &symbol, int period);
    void                  UpdateEWMAVolatility(const string &symbol);
    
    // Risk parity helpers
    void                  InitializeRiskParityWeights();
    double                CalculatePortfolioRisk(const double weights[], int count);
    void                  GradientDescentOptimization();
    
    // Mathematical utilities
    double                CalculateStandardDeviation(const double data[], int count);
    double                CalculateCovariance(const double x[], const double y[], int count);
    double                CalculateCorrelation(const double x[], const double y[], int count);
    void                  SolveQuadraticOptimization(const double returns[], const double covariance[][10], 
                                                   double weights[], int assetCount);
    
    // Validation helpers
    bool                  ValidateKellyInputs();
    bool                  ValidateVolatilityInputs();
    bool                  ValidateRiskParityInputs();
    void                  LogSizingDecision(const SPositionSizingResult &result);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CAdvancedPositionSizing::CAdvancedPositionSizing(CLogger* logger)
{
    m_logger = logger;
    m_lastCalculation = 0;
    
    // Initialize structures
    ZeroMemory(m_statistics);
    ZeroMemory(m_historicalData);
    ZeroMemory(m_kellyConfig);
    ZeroMemory(m_volatilityConfig);
    ZeroMemory(m_riskParityConfig);
    ZeroMemory(m_lastResult);
    
    InitializeConfiguration();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CAdvancedPositionSizing::~CAdvancedPositionSizing()
{
    // Cleanup if needed
}

//+------------------------------------------------------------------+
//| Initialize Engine                                              |
//+------------------------------------------------------------------+
bool CAdvancedPositionSizing::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Advanced Position Sizing - Invalid logger");
        return false;
    }
    
    m_logger.Info("Initializing Advanced Position Sizing Engine...");
    
    // Initialize historical data
    InitializeHistoricalData();
    
    // Initialize Kelly Criterion
    UpdateKellyParameters();
    
    // Initialize volatility models
    m_volatilityConfig.volatilityModel = RISK_MODEL_EWMA;
    m_volatilityConfig.volatilityPeriod = 20;
    m_volatilityConfig.targetVolatility = 0.15; // 15% annual
    m_volatilityConfig.ewmaLambda = 0.94;
    
    // Initialize risk parity
    InitializeRiskParityWeights();
    
    // Reset statistics
    ZeroMemory(m_statistics);
    m_statistics.firstCalculation = TimeCurrent();
    
    m_logger.Info(StringFormat("Advanced Position Sizing initialized - Primary method: %s",
                              EnumToString(m_config.primaryMethod)));
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CAdvancedPositionSizing::InitializeConfiguration()
{
    m_config.enableAdvancedSizing = true;
    
    // Primary method
    m_config.primaryMethod = SIZING_KELLY_CRITERION;
    m_config.fallbackMethod = SIZING_VOLATILITY_BASED;
    
    // Global constraints
    m_config.maxRiskPerTrade = 0.02;    // 2% max risk per trade
    m_config.maxTotalRisk = 0.10;       // 10% max total portfolio risk
    m_config.maxLeverageRatio = 3.0;    // 3:1 max leverage
    
    // Dynamic adjustments
    m_config.adjustForDrawdown = true;
    m_config.adjustForVolatility = true;
    m_config.adjustForCorrelation = true;
    
    // Risk management
    m_config.stopLossMultiplier = 2.0;  // 2x ATR stop loss
    m_config.takeProfitMultiplier = 3.0; // 3x ATR take profit
    m_config.useTrailingStops = true;
    
    // Update frequency
    m_config.updateFrequencyMinutes = 60; // 1 hour
    m_config.updateOnTrade = true;
    m_config.updateOnNewBar = true;
    
    // Performance settings
    m_config.enableCaching = true;
    m_config.enableOptimization = true;
    m_config.optimizationPeriod = 30; // 30 days
}

//+------------------------------------------------------------------+
//| Calculate Position Size                                        |
//+------------------------------------------------------------------+
SPositionSizingResult CAdvancedPositionSizing::CalculatePositionSize(const string &symbol, ENUM_POSITION_TYPE direction, 
                                                                    double entryPrice, double stopLoss, double takeProfit)
{
    SPositionSizingResult result;
    ZeroMemory(result);
    
    result.calculationTime = TimeCurrent();
    result.method = m_config.primaryMethod;
    
    try
    {
        double baseSize = 0.0;
        
        // Calculate base size using primary method
        switch(m_config.primaryMethod)
        {
            case SIZING_KELLY_CRITERION:
                if(ValidateKellyInputs())
                {
                    result.kellyFraction = CalculateKellyFraction();
                    baseSize = result.kellyFraction * AccountInfoDouble(ACCOUNT_EQUITY) / 100000.0; // Convert to lots
                    result.reasoning = StringFormat("Kelly Criterion: %.4f fraction", result.kellyFraction);
                }
                else
                {
                    // Fallback to volatility-based
                    baseSize = CalculateVolatilityBasedSize(symbol, m_config.maxRiskPerTrade);
                    result.method = SIZING_VOLATILITY_BASED;
                    result.reasoning = "Kelly fallback to volatility-based";
                }
                break;
                
            case SIZING_VOLATILITY_BASED:
                baseSize = CalculateVolatilityBasedSize(symbol, m_config.maxRiskPerTrade);
                result.volatilityAdjustment = CalculateVolatilityAdjustment(symbol);
                result.reasoning = StringFormat("Volatility-based: %.2f%% target risk", m_config.maxRiskPerTrade * 100);
                break;
                
            case SIZING_RISK_PARITY:
                baseSize = CalculateRiskParityWeight(symbol) * AccountInfoDouble(ACCOUNT_EQUITY) / 100000.0;
                result.riskParityWeight = CalculateRiskParityWeight(symbol);
                result.reasoning = StringFormat("Risk Parity: %.4f weight", result.riskParityWeight);
                break;
                
            case SIZING_SHARPE_OPTIMAL:
                double expectedReturn = CalculateExpectedReturn(symbol, 30);
                baseSize = CalculateSharpeOptimalSize(symbol, expectedReturn, 0.02);
                result.expectedReturn = expectedReturn;
                result.reasoning = StringFormat("Sharpe Optimal: %.2f%% expected return", expectedReturn * 100);
                break;
                
            case SIZING_VAR_BASED:
                baseSize = CalculateVaRBasedSize(symbol, 0.95, m_config.maxRiskPerTrade);
                result.reasoning = "VaR-based sizing at 95% confidence";
                break;
                
            default:
                baseSize = 0.01; // Default 0.01 lots
                result.reasoning = "Default fixed size";
                break;
        }
        
        // Apply risk adjustments
        if(m_config.adjustForDrawdown)
        {
            double drawdownAdj = CalculateDrawdownAdjustment();
            baseSize *= drawdownAdj;
            result.reasoning += StringFormat(" | DD Adj: %.2f", drawdownAdj);
        }
        
        if(m_config.adjustForVolatility)
        {
            double volAdj = CalculateVolatilityAdjustment(symbol);
            baseSize *= volAdj;
            result.reasoning += StringFormat(" | Vol Adj: %.2f", volAdj);
        }
        
        if(m_config.adjustForCorrelation)
        {
            double corrAdj = CalculateCorrelationAdjustment(symbol);
            baseSize *= corrAdj;
            result.reasoning += StringFormat(" | Corr Adj: %.2f", corrAdj);
        }
        
        // Apply risk limits
        double finalSize = ApplyRiskLimits(baseSize, symbol);
        
        // Calculate risk metrics
        result.recommendedLotSize = finalSize;
        result.estimatedRisk = ConvertLotSizeToRisk(finalSize, symbol, entryPrice, stopLoss);
        result.riskPercentage = result.estimatedRisk / AccountInfoDouble(ACCOUNT_EQUITY) * 100.0;
        
        // Set limits
        result.maxLotSize = m_config.maxRiskPerTrade * AccountInfoDouble(ACCOUNT_EQUITY) / 100000.0;
        result.minLotSize = 0.01; // Minimum lot size
        
        // Validation
        result.isWithinLimits = ValidatePositionSize(finalSize, symbol);
        result.isRecommended = (result.isWithinLimits && result.riskPercentage <= m_config.maxRiskPerTrade * 100.0);
        result.confidenceLevel = 0.85; // Base confidence level
        
        // Calculate expected Sharpe
        double volatility = CalculateVolatility(symbol, RISK_MODEL_EWMA, 20);
        if(volatility > 0)
            result.sharpeRatio = CalculateExpectedSharpe(result.expectedReturn, volatility, 0.02);
        
        result.isValid = true;
        
        // Cache result
        m_lastResult = result;
        m_lastCalculation = TimeCurrent();
        
        // Update statistics
        m_statistics.totalCalculations++;
        m_statistics.successfulCalculations++;
        m_statistics.averageLotSize = (m_statistics.averageLotSize * (m_statistics.totalCalculations - 1) + finalSize) / m_statistics.totalCalculations;
        
        LogSizingDecision(result);
    }
    catch(...)
    {
        m_logger.Error("Exception in position sizing calculation");
        result.isValid = false;
        m_statistics.failedCalculations++;
    }
    
    return result;
}

//+------------------------------------------------------------------+
//| Calculate Kelly Fraction                                       |
//+------------------------------------------------------------------+
double CAdvancedPositionSizing::CalculateKellyFraction()
{
    if(!ValidateKellyInputs())
        return 0.0;
    
    double winRate = m_kellyConfig.winRate;
    double avgWin = m_kellyConfig.averageWin;
    double avgLoss = MathAbs(m_kellyConfig.averageLoss);
    
    if(avgLoss == 0.0)
        return 0.0;
    
    // Kelly formula: f = (bp - q) / b
    // where b = odds received (avgWin/avgLoss), p = win probability, q = loss probability
    double b = avgWin / avgLoss;
    double p = winRate;
    double q = 1.0 - winRate;
    
    double kellyFraction = (b * p - q) / b;
    
    // Apply fractional Kelly
    kellyFraction *= m_kellyConfig.fractionalKelly;
    
    // Apply limits
    kellyFraction = MathMax(kellyFraction, m_kellyConfig.minKellyFraction);
    kellyFraction = MathMin(kellyFraction, m_kellyConfig.maxKellyFraction);
    
    return kellyFraction;
}

//+------------------------------------------------------------------+
//| Calculate Volatility-Based Size                               |
//+------------------------------------------------------------------+
double CAdvancedPositionSizing::CalculateVolatilityBasedSize(const string &symbol, double targetRisk)
{
    double volatility = CalculateVolatility(symbol, m_volatilityConfig.volatilityModel, m_volatilityConfig.volatilityPeriod);
    
    if(volatility == 0.0)
        return 0.01; // Default size
    
    // Calculate position size to achieve target risk
    double equity = AccountInfoDouble(ACCOUNT_EQUITY);
    double riskAmount = equity * targetRisk;
    
    // Adjust for volatility
    double targetVol = m_volatilityConfig.targetVolatility;
    double volAdjustment = targetVol / volatility;
    
    // Calculate lot size
    double lotSize = (riskAmount * volAdjustment) / 100000.0; // Convert to lots
    
    return MathMax(0.01, lotSize);
}

//+------------------------------------------------------------------+
//| Calculate EWMA Volatility                                     |
//+------------------------------------------------------------------+
double CAdvancedPositionSizing::CalculateEWMAVolatility(const string &symbol, double lambda)
{
    // Get recent price data
    double prices[100];
    int count = CopyClose(symbol, PERIOD_D1, 0, 100, prices);
    
    if(count < 2)
        return 0.0;
    
    // Calculate returns
    double returns[99];
    for(int i = 1; i < count; i++)
    {
        returns[i-1] = MathLog(prices[i] / prices[i-1]);
    }
    
    // Calculate EWMA variance
    double ewmaVariance = 0.0;
    double weight = 1.0 - lambda;
    
    for(int i = count-2; i >= 0; i--)
    {
        ewmaVariance = lambda * ewmaVariance + weight * returns[i] * returns[i];
    }
    
    // Annualize volatility
    return MathSqrt(ewmaVariance * 252);
}

//+------------------------------------------------------------------+
//| Calculate Risk Parity Weight                                  |
//+------------------------------------------------------------------+
double CAdvancedPositionSizing::CalculateRiskParityWeight(const string &symbol)
{
    // Find symbol in risk parity configuration
    for(int i = 0; i < m_riskParityConfig.assetCount; i++)
    {
        if(m_riskParityConfig.assetNames[i] == symbol)
        {
            return m_riskParityConfig.targetRiskContribution[i];
        }
    }
    
    // If not found, return equal weight
    return 1.0 / MathMax(1, m_riskParityConfig.assetCount);
}

//+------------------------------------------------------------------+
//| Helper Methods                                                 |
//+------------------------------------------------------------------+

void CAdvancedPositionSizing::UpdateKellyParameters()
{
    CollectTradeHistory();
    
    m_kellyConfig.winRate = CalculateWinRate(m_kellyConfig.lookbackTrades);
    m_kellyConfig.averageWin = CalculateAverageWin(m_kellyConfig.lookbackTrades);
    m_kellyConfig.averageLoss = CalculateAverageLoss(m_kellyConfig.lookbackTrades);
    m_kellyConfig.fractionalKelly = 0.25; // Use 25% of Kelly
    m_kellyConfig.maxKellyFraction = 0.20; // Max 20%
    m_kellyConfig.minKellyFraction = 0.01; // Min 1%
    m_kellyConfig.lookbackTrades = 50;
    m_kellyConfig.lastUpdate = TimeCurrent();
    m_kellyConfig.isValid = (m_kellyConfig.winRate > 0 && m_kellyConfig.averageWin > 0 && m_kellyConfig.averageLoss < 0);
}

double CAdvancedPositionSizing::CalculateVolatility(const string &symbol, ENUM_RISK_MODEL_TYPE model, int period)
{
    switch(model)
    {
        case RISK_MODEL_HISTORICAL:
            return CalculateHistoricalVolatility(symbol, period);
        case RISK_MODEL_EWMA:
            return CalculateEWMAVolatility(symbol, m_volatilityConfig.ewmaLambda);
        case RISK_MODEL_REALIZED:
            return CalculateRealizedVolatility(symbol, period);
        default:
            return CalculateHistoricalVolatility(symbol, period);
    }
}

double CAdvancedPositionSizing::CalculateHistoricalVolatility(const string &symbol, int period)
{
    double prices[252];
    int count = CopyClose(symbol, PERIOD_D1, 0, period, prices);
    
    if(count < 2)
        return 0.0;
    
    // Calculate returns
    double returns[251];
    for(int i = 1; i < count; i++)
    {
        returns[i-1] = MathLog(prices[i] / prices[i-1]);
    }
    
    // Calculate standard deviation
    double volatility = CalculateStandardDeviation(returns, count-1);
    
    // Annualize
    return volatility * MathSqrt(252);
}

double CAdvancedPositionSizing::CalculateStandardDeviation(const double data[], int count)
{
    if(count < 2)
        return 0.0;
    
    double sum = 0.0;
    for(int i = 0; i < count; i++)
        sum += data[i];
    
    double mean = sum / count;
    double sumSquaredDiff = 0.0;
    
    for(int i = 0; i < count; i++)
    {
        double diff = data[i] - mean;
        sumSquaredDiff += diff * diff;
    }
    
    return MathSqrt(sumSquaredDiff / (count - 1));
}

bool CAdvancedPositionSizing::ValidateKellyInputs()
{
    return (m_kellyConfig.isValid && 
            m_kellyConfig.winRate > 0 && m_kellyConfig.winRate < 1.0 &&
            m_kellyConfig.averageWin > 0 && 
            m_kellyConfig.averageLoss < 0);
}

double CAdvancedPositionSizing::ApplyRiskLimits(double calculatedSize, const string &symbol)
{
    // Apply maximum lot size limit
    double maxSize = m_config.maxRiskPerTrade * AccountInfoDouble(ACCOUNT_EQUITY) / 100000.0;
    calculatedSize = MathMin(calculatedSize, maxSize);
    
    // Apply minimum lot size
    calculatedSize = MathMax(calculatedSize, 0.01);
    
    // Round to valid lot size increments
    double lotStep = SymbolInfoDouble(symbol, SYMBOL_VOLUME_STEP);
    if(lotStep > 0)
        calculatedSize = MathRound(calculatedSize / lotStep) * lotStep;
    
    return calculatedSize;
}

void CAdvancedPositionSizing::LogSizingDecision(const SPositionSizingResult &result)
{
    if(m_logger != NULL && result.isValid)
    {
        m_logger.Info(StringFormat("Position sizing: %.2f lots | Risk: %.2f%% | Method: %s | %s",
                                  result.recommendedLotSize,
                                  result.riskPercentage,
                                  EnumToString(result.method),
                                  result.reasoning));
    }
}

void CAdvancedPositionSizing::SetConfiguration(const SAdvancedPositionSizingConfig &config)
{
    m_config = config;
    if(m_logger != NULL)
        m_logger.Info("Advanced position sizing configuration updated");
}

#endif // ADVANCED_POSITION_SIZING_MQH
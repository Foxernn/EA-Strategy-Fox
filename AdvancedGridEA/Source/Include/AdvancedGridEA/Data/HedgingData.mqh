//+------------------------------------------------------------------+
//|                                       HedgingData.mqh          |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Dynamic hedging system data structures and definitions          |
//+------------------------------------------------------------------+

#ifndef HEDGING_DATA_MQH
#define HEDGING_DATA_MQH

//+------------------------------------------------------------------+
//| Hedging Strategy Type Enumeration                              |
//+------------------------------------------------------------------+
enum ENUM_HEDGING_STRATEGY
{
    HEDGE_DELTA_NEUTRAL,        // Delta-neutral hedging
    HEDGE_VOLATILITY,           // Volatility hedging
    HEDGE_CORRELATION,          // Correlation-based hedging
    HEDGE_PAIRS_TRADING,        // Pairs trading hedge
    HEDGE_CURRENCY,             // Currency hedging
    HEDGE_SECTOR_NEUTRAL,       // Sector-neutral hedging
    HEDGE_MOMENTUM,             // Momentum hedging
    HEDGE_MEAN_REVERSION,       // Mean reversion hedging
    HEDGE_DYNAMIC_BETA,         // Dynamic beta hedging
    HEDGE_TAIL_RISK             // Tail risk hedging
};

//+------------------------------------------------------------------+
//| Hedge Position Structure                                        |
//+------------------------------------------------------------------+
struct SHedgePosition
{
    string                hedgeId;              // Unique hedge identifier
    string                primarySymbol;        // Primary position symbol
    string                hedgeSymbol;          // Hedge instrument symbol
    ENUM_HEDGING_STRATEGY hedgeStrategy;        // Hedging strategy type
    
    // Position details
    double                primaryLotSize;       // Primary position size
    double                hedgeLotSize;         // Hedge position size
    double                hedgeRatio;           // Hedge ratio
    ENUM_POSITION_TYPE   primaryDirection;     // Primary position direction
    ENUM_POSITION_TYPE   hedgeDirection;       // Hedge position direction
    
    // Entry information
    datetime              entryTime;            // Hedge entry time
    double                primaryEntryPrice;    // Primary entry price
    double                hedgeEntryPrice;      // Hedge entry price
    double                entryCorrelation;     // Correlation at entry
    double                entryVolatility;      // Volatility at entry
    
    // Current status
    double                currentPrimaryPrice;  // Current primary price
    double                currentHedgePrice;    // Current hedge price
    double                currentCorrelation;   // Current correlation
    double                currentVolatility;    // Current volatility
    double                currentDelta;         // Current delta
    double                currentGamma;         // Current gamma
    double                currentVega;          // Current vega
    double                currentTheta;         // Current theta
    
    // Performance metrics
    double                hedgeEffectiveness;   // Hedge effectiveness ratio
    double                totalPnL;             // Total P&L (primary + hedge)
    double                primaryPnL;           // Primary position P&L
    double                hedgePnL;             // Hedge position P&L
    double                hedgeCost;            // Cost of hedging
    double                riskReduction;        // Risk reduction achieved
    
    // Risk metrics
    double                unhedgedRisk;         // Risk without hedge
    double                hedgedRisk;           // Risk with hedge
    double                residualRisk;         // Remaining risk after hedge
    double                basisRisk;            // Basis risk
    
    // Rebalancing
    datetime              lastRebalance;        // Last rebalance time
    int                   rebalanceCount;       // Number of rebalances
    double                rebalanceThreshold;   // Rebalance threshold
    bool                  needsRebalancing;     // Rebalancing required flag
    
    // Status flags
    bool                  isActive;             // Hedge is active
    bool                  isEffective;          // Hedge is effective
    bool                  autoRebalance;        // Auto-rebalancing enabled
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Delta Hedging Configuration                                     |
//+------------------------------------------------------------------+
struct SDeltaHedgingConfig
{
    // Delta calculation
    double                targetDelta;          // Target portfolio delta
    double                deltaThreshold;       // Delta rebalance threshold
    double                maxDelta;             // Maximum allowed delta
    
    // Hedge instruments
    string                hedgeInstruments[10]; // Available hedge instruments
    int                   instrumentCount;      // Number of instruments
    
    // Rebalancing parameters
    int                   rebalanceFrequency;   // Rebalance frequency (minutes)
    double                minRebalanceSize;     // Minimum rebalance size
    double                maxRebalanceSize;     // Maximum rebalance size
    bool                  enableDynamicHedging; // Dynamic hedging enabled
    
    // Risk parameters
    double                maxHedgeRatio;        // Maximum hedge ratio
    double                minHedgeRatio;        // Minimum hedge ratio
    double                hedgeCostLimit;       // Maximum hedge cost
    
    // Greeks calculation
    bool                  calculateGamma;       // Calculate gamma
    bool                  calculateVega;        // Calculate vega
    bool                  calculateTheta;       // Calculate theta
    double                shockSize;            // Shock size for Greeks calculation
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Volatility Hedging Configuration                               |
//+------------------------------------------------------------------+
struct SVolatilityHedgingConfig
{
    // Volatility targets
    double                targetVolatility;     // Target portfolio volatility
    double                maxVolatility;        // Maximum allowed volatility
    double                minVolatility;        // Minimum volatility threshold
    double                volatilityThreshold;  // Rebalance threshold
    
    // Volatility calculation
    int                   volatilityPeriod;     // Volatility calculation period
    bool                  useRealizedVol;       // Use realized volatility
    bool                  useImpliedVol;        // Use implied volatility
    double                volOfVolThreshold;    // Volatility of volatility threshold
    
    // Hedge instruments
    string                volHedgeInstruments[5]; // Volatility hedge instruments
    int                   volInstrumentCount;   // Number of vol instruments
    
    // Dynamic adjustments
    bool                  enableVolSurfaceHedging; // Vol surface hedging
    bool                  enableSkewHedging;    // Volatility skew hedging
    bool                  enableTermStructureHedging; // Term structure hedging
    
    // Risk limits
    double                maxVegaExposure;      // Maximum vega exposure
    double                maxVolatilityRisk;    // Maximum volatility risk
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Correlation Hedging Configuration                              |
//+------------------------------------------------------------------+
struct SCorrelationHedgingConfig
{
    // Correlation targets
    double                targetCorrelation;    // Target correlation
    double                maxCorrelation;       // Maximum correlation
    double                minCorrelation;       // Minimum correlation
    double                correlationThreshold; // Rebalance threshold
    
    // Correlation calculation
    int                   correlationPeriod;    // Correlation period
    bool                  useRollingCorrelation; // Use rolling correlation
    bool                  enableCorrelationBreakdownDetection; // Detect breakdown
    
    // Hedge pairs
    string                hedgePairs[20][2];    // Hedge pairs [primary, hedge]
    double                hedgePairCorrelations[20]; // Historical correlations
    int                   hedgePairCount;       // Number of hedge pairs
    
    // Risk management
    double                maxCorrelationRisk;   // Maximum correlation risk
    double                correlationVaR;       // Correlation VaR
    bool                  enableTailCorrelationHedging; // Tail correlation hedging
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Hedging Performance Metrics                                    |
//+------------------------------------------------------------------+
struct SHedgingPerformanceMetrics
{
    // Effectiveness metrics
    double                overallEffectiveness; // Overall hedge effectiveness
    double                deltaEffectiveness;   // Delta hedge effectiveness
    double                volatilityEffectiveness; // Volatility hedge effectiveness
    double                correlationEffectiveness; // Correlation hedge effectiveness
    
    // Risk reduction
    double                riskReductionRatio;   // Risk reduction ratio
    double                varianceReduction;    // Variance reduction
    double                varReduction;         // VaR reduction
    double                maxDrawdownReduction; // Max drawdown reduction
    
    // Cost analysis
    double                totalHedgingCost;     // Total hedging cost
    double                averageHedgingCost;   // Average hedging cost
    double                hedgingCostRatio;     // Hedging cost as % of portfolio
    double                costEffectivenessRatio; // Cost-effectiveness ratio
    
    // Performance attribution
    double                hedgeContribution;    // Hedge contribution to returns
    double                hedgeAlpha;           // Hedge alpha
    double                hedgeBeta;            // Hedge beta
    double                hedgeSharpe;          // Hedge Sharpe ratio
    
    // Rebalancing statistics
    int                   totalRebalances;      // Total rebalances
    double                averageRebalanceSize; // Average rebalance size
    double                rebalancingCost;      // Total rebalancing cost
    double                rebalancingFrequency; // Rebalancing frequency
    
    // Accuracy metrics
    double                hedgeAccuracy;        // Hedge accuracy
    double                deltaAccuracy;        // Delta hedge accuracy
    double                volatilityAccuracy;   // Volatility hedge accuracy
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Dynamic Hedging Configuration                                  |
//+------------------------------------------------------------------+
struct SDynamicHedgingConfig
{
    bool                  enableDynamicHedging;
    
    // Strategy selection
    ENUM_HEDGING_STRATEGY primaryStrategy;      // Primary hedging strategy
    ENUM_HEDGING_STRATEGY secondaryStrategy;    // Secondary strategy
    bool                  enableMultiStrategy;  // Multiple strategies
    
    // Strategy configurations
    SDeltaHedgingConfig  deltaConfig;
    SVolatilityHedgingConfig volatilityConfig;
    SCorrelationHedgingConfig correlationConfig;
    
    // Global hedging parameters
    double                maxHedgeRatio;        // Maximum hedge ratio
    double                minHedgeRatio;        // Minimum hedge ratio
    double                hedgeEffectivenessThreshold; // Effectiveness threshold
    
    // Risk management
    double                maxHedgingCost;       // Maximum hedging cost
    double                maxRiskExposure;      // Maximum risk exposure
    bool                  enableEmergencyHedging; // Emergency hedging
    
    // Rebalancing
    int                   rebalanceFrequency;   // Rebalance frequency (minutes)
    bool                  enableAutoRebalancing; // Auto-rebalancing
    double                rebalanceThreshold;   // Rebalance threshold
    
    // Market conditions
    bool                  adjustForVolatility;  // Adjust for volatility regime
    bool                  adjustForCorrelation; // Adjust for correlation regime
    bool                  adjustForTrend;       // Adjust for trend
    
    // Performance settings
    bool                  enablePerformanceTracking; // Track performance
    bool                  enableCostAnalysis;   // Analyze costs
    int                   performanceWindow;    // Performance window (days)
    
    // Update frequency
    int                   updateFrequencyMinutes;
    bool                  updateOnTrade;
    bool                  updateOnNewBar;
    bool                  updateOnVolatilityChange;
};

//+------------------------------------------------------------------+
//| Hedging Statistics                                             |
//+------------------------------------------------------------------+
struct SHedgingStatistics
{
    // Hedge count statistics
    int                   totalHedges;          // Total hedges created
    int                   activeHedges;         // Currently active hedges
    int                   effectiveHedges;      // Effective hedges
    int                   ineffectiveHedges;    // Ineffective hedges
    
    // Strategy usage
    int                   deltaHedges;          // Delta hedges
    int                   volatilityHedges;     // Volatility hedges
    int                   correlationHedges;    // Correlation hedges
    int                   pairsHedges;          // Pairs trading hedges
    
    // Performance statistics
    double                averageEffectiveness; // Average effectiveness
    double                bestEffectiveness;    // Best effectiveness
    double                worstEffectiveness;   // Worst effectiveness
    
    // Cost statistics
    double                totalCosts;           // Total hedging costs
    double                averageCost;          // Average cost per hedge
    double                costAsPercentage;     // Cost as % of portfolio
    
    // Risk statistics
    double                averageRiskReduction; // Average risk reduction
    double                maxRiskReduction;     // Maximum risk reduction
    double                totalRiskReduced;     // Total risk reduced
    
    // Timing statistics
    double                averageHedgeDuration; // Average hedge duration
    double                longestHedgeDuration; // Longest hedge duration
    double                shortestHedgeDuration; // Shortest hedge duration
    
    datetime              lastUpdate;
    datetime              firstHedge;
};

#endif // HEDGING_DATA_MQH
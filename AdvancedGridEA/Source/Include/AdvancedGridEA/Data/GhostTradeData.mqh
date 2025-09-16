//+------------------------------------------------------------------+
//|                                         GhostTradeData.mqh     |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Ghost trading data structures and definitions                   |
//+------------------------------------------------------------------+

#ifndef GHOST_TRADE_DATA_MQH
#define GHOST_TRADE_DATA_MQH

//+------------------------------------------------------------------+
//| Ghost Trade Status Enumeration                                  |
//+------------------------------------------------------------------+
enum ENUM_GHOST_TRADE_STATUS
{
    GHOST_TRADE_PENDING,         // Waiting for execution
    GHOST_TRADE_ACTIVE,          // Currently active
    GHOST_TRADE_CLOSED_PROFIT,   // Closed with profit
    GHOST_TRADE_CLOSED_LOSS,     // Closed with loss
    GHOST_TRADE_CANCELLED        // Cancelled before execution
};

//+------------------------------------------------------------------+
//| Ghost Trade Structure                                           |
//+------------------------------------------------------------------+
struct SGhostTrade
{
    ulong                 ghostTicket;       // Unique ghost trade ID
    ENUM_POSITION_TYPE   type;              // Buy or Sell
    double                volume;            // Trade volume
    double                openPrice;         // Entry price
    double                closePrice;        // Exit price (0 if still open)
    double                stopLoss;          // Stop loss level
    double                takeProfit;        // Take profit level
    datetime              openTime;          // Entry time
    datetime              closeTime;         // Exit time (0 if still open)
    double                profit;            // Current/final profit
    double                commission;        // Simulated commission
    double                swap;              // Simulated swap
    ENUM_GHOST_TRADE_STATUS status;         // Current status
    string                comment;           // Trade comment
    int                   gridLevel;         // Grid level (if applicable)
    double                maxProfit;         // Maximum profit reached
    double                maxLoss;           // Maximum loss reached
    double                currentPrice;      // Current market price
};

//+------------------------------------------------------------------+
//| Ghost Trade Statistics                                          |
//+------------------------------------------------------------------+
struct SGhostTradeStats
{
    int                   totalTrades;
    int                   winningTrades;
    int                   losingTrades;
    double                totalProfit;
    double                totalLoss;
    double                netProfit;
    double                winRate;
    double                profitFactor;
    double                averageWin;
    double                averageLoss;
    double                largestWin;
    double                largestLoss;
    double                maxDrawdown;
    double                maxRunup;
    datetime              lastUpdate;
};

//+------------------------------------------------------------------+
//| Ghost Trade Configuration                                       |
//+------------------------------------------------------------------+
struct SGhostTradeConfig
{
    bool                  enableGhostTrading;
    bool                  useRealSpread;
    bool                  useRealCommission;
    bool                  useRealSwap;
    double                simulatedSpread;   // Pips
    double                simulatedCommission; // Per lot
    double                simulatedSwap;     // Per lot per day
    int                   maxGhostTrades;
    bool                  logGhostTrades;
    bool                  compareWithReal;
};

#endif // GHOST_TRADE_DATA_MQH
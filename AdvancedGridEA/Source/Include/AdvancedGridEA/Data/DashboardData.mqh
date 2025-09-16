//+------------------------------------------------------------------+
//|                                         DashboardData.mqh      |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Real-time performance dashboard data structures and definitions |
//+------------------------------------------------------------------+

#ifndef DASHBOARD_DATA_MQH
#define DASHBOARD_DATA_MQH

//+------------------------------------------------------------------+
//| Dashboard Widget Type Enumeration                              |
//+------------------------------------------------------------------+
enum ENUM_DASHBOARD_WIDGET_TYPE
{
    WIDGET_ACCOUNT_INFO,        // Account balance, equity, margin
    WIDGET_PERFORMANCE_SUMMARY, // P&L, win rate, profit factor
    WIDGET_POSITION_STATUS,     // Open positions, grid levels
    WIDGET_RISK_METRICS,        // Drawdown, exposure, risk ratios
    WIDGET_TRADE_STATISTICS,    // Trade count, average profit/loss
    WIDGET_EQUITY_CURVE,        // Real-time equity chart
    WIDGET_DRAWDOWN_CHART,      // Drawdown visualization
    WIDGET_SIGNAL_STATUS,       // Current signals and filters
    WIDGET_MARKET_CONDITIONS,   // Market regime, volatility
    WIDGET_SYSTEM_STATUS        // EA status, errors, warnings
};

//+------------------------------------------------------------------+
//| Dashboard Update Frequency                                     |
//+------------------------------------------------------------------+
enum ENUM_DASHBOARD_UPDATE_FREQUENCY
{
    UPDATE_TICK,               // Every tick (high frequency)
    UPDATE_SECOND,             // Every second
    UPDATE_MINUTE,             // Every minute
    UPDATE_HOUR,               // Every hour
    UPDATE_MANUAL              // Manual update only
};

//+------------------------------------------------------------------+
//| Real-Time Metrics Structure                                    |
//+------------------------------------------------------------------+
struct SRealTimeMetrics
{
    // Account metrics
    double                balance;
    double                equity;
    double                margin;
    double                freeMargin;
    double                marginLevel;
    
    // Performance metrics
    double                totalProfit;
    double                todayProfit;
    double                weekProfit;
    double                monthProfit;
    double                unrealizedPL;
    
    // Trade statistics
    int                   totalTrades;
    int                   winningTrades;
    int                   losingTrades;
    double                winRate;
    double                profitFactor;
    double                averageWin;
    double                averageLoss;
    
    // Risk metrics
    double                currentDrawdown;
    double                maxDrawdown;
    double                riskExposure;
    double                sharpeRatio;
    double                calmarRatio;
    
    // Position information
    int                   openPositions;
    double                totalVolume;
    int                   gridLevels;
    double                averageEntry;
    
    datetime              lastUpdate;
    bool                  isValid;
};

//+------------------------------------------------------------------+
//| Dashboard Widget Structure                                     |
//+------------------------------------------------------------------+
struct SDashboardWidget
{
    ENUM_DASHBOARD_WIDGET_TYPE type;
    string                name;
    string                title;
    int                   x;
    int                   y;
    int                   width;
    int                   height;
    color                 backgroundColor;
    color                 textColor;
    color                 borderColor;
    bool                  isVisible;
    bool                  isEnabled;
    ENUM_DASHBOARD_UPDATE_FREQUENCY updateFrequency;
    datetime              lastUpdate;
    
    // Widget-specific data
    string                displayText;
    double                numericValue;
    color                 valueColor;
    string                formatString;
    
    // Chart data (for chart widgets)
    double                chartData[100];
    datetime              chartTimes[100];
    int                   chartDataCount;
    double                chartMin;
    double                chartMax;
};

//+------------------------------------------------------------------+
//| Dashboard Configuration                                        |
//+------------------------------------------------------------------+
struct SDashboardConfig
{
    bool                  enableDashboard;
    bool                  enableRealTimeUpdates;
    
    // Display settings
    int                   dashboardX;
    int                   dashboardY;
    int                   dashboardWidth;
    int                   dashboardHeight;
    color                 backgroundColor;
    color                 borderColor;
    string                fontName;
    int                   fontSize;
    
    // Update settings
    ENUM_DASHBOARD_UPDATE_FREQUENCY defaultUpdateFrequency;
    int                   maxUpdateFrequency;  // Milliseconds
    bool                  updateOnTick;
    bool                  updateOnTrade;
    
    // Widget settings
    bool                  showAccountInfo;
    bool                  showPerformanceMetrics;
    bool                  showRiskMetrics;
    bool                  showPositionInfo;
    bool                  showCharts;
    bool                  showSystemStatus;
    
    // Alert settings
    bool                  enableAlerts;
    double                drawdownAlertLevel;
    double                profitAlertLevel;
    double                marginAlertLevel;
    
    // Data retention
    int                   historyRetentionDays;
    bool                  saveToFile;
    string                dataDirectory;
};

//+------------------------------------------------------------------+
//| Performance Alert Structure                                    |
//+------------------------------------------------------------------+
struct SPerformanceAlert
{
    string                alertType;
    string                message;
    double                value;
    double                threshold;
    datetime              alertTime;
    bool                  isActive;
    bool                  isAcknowledged;
    color                 alertColor;
    int                   priority;  // 1=Low, 2=Medium, 3=High, 4=Critical
};

//+------------------------------------------------------------------+
//| Dashboard Statistics                                           |
//+------------------------------------------------------------------+
struct SDashboardStatistics
{
    int                   totalUpdates;
    int                   successfulUpdates;
    int                   failedUpdates;
    double                averageUpdateTime;
    double                maxUpdateTime;
    
    // Widget statistics
    int                   activeWidgets;
    int                   visibleWidgets;
    int                   chartWidgets;
    
    // Alert statistics
    int                   totalAlerts;
    int                   activeAlerts;
    int                   acknowledgedAlerts;
    
    datetime              firstUpdate;
    datetime              lastUpdate;
    double                uptimePercentage;
};

//+------------------------------------------------------------------+
//| Chart Data Point Structure                                     |
//+------------------------------------------------------------------+
struct SChartDataPoint
{
    datetime              time;
    double                value;
    color                 pointColor;
    string                label;
    bool                  isHighlight;
};

//+------------------------------------------------------------------+
//| Dashboard Theme Structure                                      |
//+------------------------------------------------------------------+
struct SDashboardTheme
{
    string                themeName;
    
    // Colors
    color                 backgroundColor;
    color                 foregroundColor;
    color                 borderColor;
    color                 textColor;
    color                 headerColor;
    color                 positiveColor;
    color                 negativeColor;
    color                 neutralColor;
    color                 warningColor;
    color                 errorColor;
    
    // Fonts
    string                headerFont;
    string                bodyFont;
    string                monospaceFont;
    int                   headerFontSize;
    int                   bodyFontSize;
    int                   smallFontSize;
    
    // Spacing
    int                   marginSize;
    int                   paddingSize;
    int                   borderWidth;
    int                   cornerRadius;
};

#endif // DASHBOARD_DATA_MQH
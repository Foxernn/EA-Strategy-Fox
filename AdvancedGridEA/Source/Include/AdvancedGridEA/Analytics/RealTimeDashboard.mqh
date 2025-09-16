//+------------------------------------------------------------------+
//|                                   RealTimeDashboard.mqh        |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Real-time performance monitoring dashboard with key metrics    |
//+------------------------------------------------------------------+

#ifndef REAL_TIME_DASHBOARD_MQH
#define REAL_TIME_DASHBOARD_MQH

#include "..\Data\DashboardData.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Real-Time Dashboard Class                                      |
//+------------------------------------------------------------------+
class CRealTimeDashboard
{
private:
    CLogger*              m_logger;
    SDashboardConfig      m_config;
    SDashboardStatistics  m_statistics;
    SRealTimeMetrics      m_currentMetrics;
    SDashboardTheme       m_theme;
    
    // Dashboard widgets
    SDashboardWidget      m_widgets[];
    int                   m_widgetCount;
    
    // Performance alerts
    SPerformanceAlert     m_alerts[];
    int                   m_alertCount;
    
    // Historical data
    SRealTimeMetrics      m_metricsHistory[];
    int                   m_historySize;
    int                   m_historyIndex;
    
    // Update control
    datetime              m_lastUpdate;
    datetime              m_lastTickUpdate;
    bool                  m_isDashboardVisible;
    
public:
                         CRealTimeDashboard(CLogger* logger);
                        ~CRealTimeDashboard();
    
    bool                  Initialize();
    void                  UpdateDashboard();
    void                  OnTick();
    void                  OnTrade();
    
    // Dashboard management
    void                  ShowDashboard();
    void                  HideDashboard();
    void                  RefreshDashboard();
    void                  ClearDashboard();
    
    // Widget management
    void                  AddWidget(ENUM_DASHBOARD_WIDGET_TYPE type, int x, int y, int width, int height);
    void                  RemoveWidget(ENUM_DASHBOARD_WIDGET_TYPE type);
    void                  UpdateWidget(ENUM_DASHBOARD_WIDGET_TYPE type);
    void                  SetWidgetVisibility(ENUM_DASHBOARD_WIDGET_TYPE type, bool visible);
    
    // Metrics collection
    void                  CollectRealTimeMetrics();
    void                  UpdateAccountMetrics();
    void                  UpdatePerformanceMetrics();
    void                  UpdateRiskMetrics();
    void                  UpdatePositionMetrics();
    
    // Alert management
    void                  CheckAlerts();
    void                  AddAlert(const string &type, const string &message, double value, double threshold, int priority);
    void                  AcknowledgeAlert(int alertIndex);
    void                  ClearAlerts();
    
    // Data visualization
    void                  UpdateEquityCurve();
    void                  UpdateDrawdownChart();
    void                  UpdatePerformanceChart();
    void                  DrawWidget(const SDashboardWidget &widget);
    
    // Getters
    SRealTimeMetrics      GetCurrentMetrics() const { return m_currentMetrics; }
    SDashboardStatistics  GetStatistics() const { return m_statistics; }
    int                   GetActiveAlertsCount();
    
    // Configuration
    void                  SetConfiguration(const SDashboardConfig &config);
    void                  SetTheme(const SDashboardTheme &theme);
    SDashboardConfig      GetConfiguration() const { return m_config; }
    
    // Export and reporting
    string                GetDashboardSnapshot();
    bool                  ExportMetricsToCSV(const string &filename);
    string                GetPerformanceSummary();
    
private:
    void                  InitializeConfiguration();
    void                  InitializeTheme();
    void                  InitializeWidgets();
    void                  InitializeAlerts();
    
    // Widget creation
    void                  CreateAccountInfoWidget();
    void                  CreatePerformanceSummaryWidget();
    void                  CreatePositionStatusWidget();
    void                  CreateRiskMetricsWidget();
    void                  CreateTradeStatisticsWidget();
    void                  CreateEquityCurveWidget();
    void                  CreateSystemStatusWidget();
    
    // Drawing utilities
    void                  DrawText(int x, int y, const string &text, color textColor, int fontSize = 0);
    void                  DrawRectangle(int x, int y, int width, int height, color fillColor, color borderColor);
    void                  DrawLine(int x1, int y1, int x2, int y2, color lineColor, int lineWidth = 1);
    void                  DrawChart(const SDashboardWidget &widget);
    
    // Utility methods
    string                FormatCurrency(double amount);
    string                FormatPercentage(double percentage);
    string                FormatNumber(double number, int decimals = 2);
    color                 GetValueColor(double value, bool higherIsBetter = true);
    void                  UpdateStatistics();
    void                  SaveMetricsHistory();
    
    // Alert utilities
    bool                  ShouldTriggerAlert(const string &alertType, double value, double threshold);
    void                  ProcessAlert(const SPerformanceAlert &alert);
    void                  LogAlert(const SPerformanceAlert &alert);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CRealTimeDashboard::CRealTimeDashboard(CLogger* logger)
{
    m_logger = logger;
    m_widgetCount = 0;
    m_alertCount = 0;
    m_historySize = 1000;
    m_historyIndex = 0;
    m_lastUpdate = 0;
    m_lastTickUpdate = 0;
    m_isDashboardVisible = false;
    
    // Initialize arrays
    ArrayResize(m_widgets, 0);
    ArrayResize(m_alerts, 0);
    ArrayResize(m_metricsHistory, m_historySize);
    
    // Initialize structures
    ZeroMemory(m_statistics);
    ZeroMemory(m_currentMetrics);
    
    InitializeConfiguration();
    InitializeTheme();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CRealTimeDashboard::~CRealTimeDashboard()
{
    if(m_isDashboardVisible)
        HideDashboard();
    
    ArrayFree(m_widgets);
    ArrayFree(m_alerts);
    ArrayFree(m_metricsHistory);
}

//+------------------------------------------------------------------+
//| Initialize Dashboard                                           |
//+------------------------------------------------------------------+
bool CRealTimeDashboard::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Real-Time Dashboard - Invalid logger");
        return false;
    }
    
    m_logger.Info("Initializing Real-Time Dashboard...");
    
    // Initialize widgets
    InitializeWidgets();
    
    // Initialize alerts
    InitializeAlerts();
    
    // Collect initial metrics
    CollectRealTimeMetrics();
    
    // Reset statistics
    ZeroMemory(m_statistics);
    m_statistics.firstUpdate = TimeCurrent();
    m_statistics.lastUpdate = TimeCurrent();
    
    // Show dashboard if enabled
    if(m_config.enableDashboard)
    {
        ShowDashboard();
    }
    
    m_logger.Info(StringFormat("Real-Time Dashboard initialized - Widgets: %d, Enabled: %s",
                              m_widgetCount, m_config.enableDashboard ? "YES" : "NO"));
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CRealTimeDashboard::InitializeConfiguration()
{
    m_config.enableDashboard = true;
    m_config.enableRealTimeUpdates = true;
    
    // Display settings
    m_config.dashboardX = 10;
    m_config.dashboardY = 30;
    m_config.dashboardWidth = 400;
    m_config.dashboardHeight = 600;
    m_config.backgroundColor = clrDarkSlateGray;
    m_config.borderColor = clrSilver;
    m_config.fontName = "Arial";
    m_config.fontSize = 9;
    
    // Update settings
    m_config.defaultUpdateFrequency = UPDATE_SECOND;
    m_config.maxUpdateFrequency = 1000; // 1 second
    m_config.updateOnTick = true;
    m_config.updateOnTrade = true;
    
    // Widget settings
    m_config.showAccountInfo = true;
    m_config.showPerformanceMetrics = true;
    m_config.showRiskMetrics = true;
    m_config.showPositionInfo = true;
    m_config.showCharts = true;
    m_config.showSystemStatus = true;
    
    // Alert settings
    m_config.enableAlerts = true;
    m_config.drawdownAlertLevel = 0.1; // 10%
    m_config.profitAlertLevel = 1000.0; // $1000
    m_config.marginAlertLevel = 0.2; // 20%
    
    // Data retention
    m_config.historyRetentionDays = 30;
    m_config.saveToFile = true;
    m_config.dataDirectory = "Dashboard\\";
}

//+------------------------------------------------------------------+
//| Initialize Theme                                               |
//+------------------------------------------------------------------+
void CRealTimeDashboard::InitializeTheme()
{
    m_theme.themeName = "Professional Dark";
    
    // Colors
    m_theme.backgroundColor = clrDarkSlateGray;
    m_theme.foregroundColor = clrWhite;
    m_theme.borderColor = clrSilver;
    m_theme.textColor = clrWhite;
    m_theme.headerColor = clrLightSteelBlue;
    m_theme.positiveColor = clrLimeGreen;
    m_theme.negativeColor = clrTomato;
    m_theme.neutralColor = clrLightGray;
    m_theme.warningColor = clrOrange;
    m_theme.errorColor = clrRed;
    
    // Fonts
    m_theme.headerFont = "Arial Bold";
    m_theme.bodyFont = "Arial";
    m_theme.monospaceFont = "Courier New";
    m_theme.headerFontSize = 10;
    m_theme.bodyFontSize = 9;
    m_theme.smallFontSize = 8;
    
    // Spacing
    m_theme.marginSize = 5;
    m_theme.paddingSize = 3;
    m_theme.borderWidth = 1;
    m_theme.cornerRadius = 3;
}

//+------------------------------------------------------------------+
//| Initialize Widgets                                            |
//+------------------------------------------------------------------+
void CRealTimeDashboard::InitializeWidgets()
{
    if(m_config.showAccountInfo)
        CreateAccountInfoWidget();
    
    if(m_config.showPerformanceMetrics)
        CreatePerformanceSummaryWidget();
    
    if(m_config.showPositionInfo)
        CreatePositionStatusWidget();
    
    if(m_config.showRiskMetrics)
        CreateRiskMetricsWidget();
    
    if(m_config.showCharts)
        CreateEquityCurveWidget();
    
    if(m_config.showSystemStatus)
        CreateSystemStatusWidget();
    
    m_logger.Info(StringFormat("Initialized %d dashboard widgets", m_widgetCount));
}

//+------------------------------------------------------------------+
//| Update Dashboard                                               |
//+------------------------------------------------------------------+
void CRealTimeDashboard::UpdateDashboard()
{
    if(!m_config.enableDashboard || !m_isDashboardVisible)
        return;
    
    datetime currentTime = TimeCurrent();
    
    // Check update frequency
    if(currentTime - m_lastUpdate < m_config.maxUpdateFrequency / 1000)
        return;
    
    // Collect current metrics
    CollectRealTimeMetrics();
    
    // Update all widgets
    for(int i = 0; i < m_widgetCount; i++)
    {
        if(m_widgets[i].isVisible && m_widgets[i].isEnabled)
        {
            UpdateWidget(m_widgets[i].type);
        }
    }
    
    // Check alerts
    if(m_config.enableAlerts)
        CheckAlerts();
    
    // Update statistics
    UpdateStatistics();
    
    // Save metrics history
    SaveMetricsHistory();
    
    m_lastUpdate = currentTime;
    m_statistics.totalUpdates++;
    m_statistics.successfulUpdates++;
    
    m_logger.Debug("Dashboard updated successfully");
}

//+------------------------------------------------------------------+
//| On Tick Event                                                 |
//+------------------------------------------------------------------+
void CRealTimeDashboard::OnTick()
{
    if(!m_config.updateOnTick)
        return;
    
    datetime currentTime = TimeCurrent();
    
    // Limit tick updates to prevent excessive processing
    if(currentTime - m_lastTickUpdate < 1) // Max once per second
        return;
    
    // Quick update of critical metrics
    UpdateAccountMetrics();
    UpdatePositionMetrics();
    
    // Update specific widgets that need tick updates
    UpdateWidget(WIDGET_ACCOUNT_INFO);
    UpdateWidget(WIDGET_POSITION_STATUS);
    
    m_lastTickUpdate = currentTime;
}

//+------------------------------------------------------------------+
//| On Trade Event                                                |
//+------------------------------------------------------------------+
void CRealTimeDashboard::OnTrade()
{
    if(!m_config.updateOnTrade)
        return;
    
    // Full metrics update on trade events
    CollectRealTimeMetrics();
    
    // Update all performance-related widgets
    UpdateWidget(WIDGET_PERFORMANCE_SUMMARY);
    UpdateWidget(WIDGET_TRADE_STATISTICS);
    UpdateWidget(WIDGET_RISK_METRICS);
    UpdateWidget(WIDGET_EQUITY_CURVE);
    
    m_logger.Debug("Dashboard updated on trade event");
}

//+------------------------------------------------------------------+
//| Collect Real-Time Metrics                                     |
//+------------------------------------------------------------------+
void CRealTimeDashboard::CollectRealTimeMetrics()
{
    UpdateAccountMetrics();
    UpdatePerformanceMetrics();
    UpdateRiskMetrics();
    UpdatePositionMetrics();
    
    m_currentMetrics.lastUpdate = TimeCurrent();
    m_currentMetrics.isValid = true;
}

//+------------------------------------------------------------------+
//| Update Account Metrics                                        |
//+------------------------------------------------------------------+
void CRealTimeDashboard::UpdateAccountMetrics()
{
    m_currentMetrics.balance = AccountInfoDouble(ACCOUNT_BALANCE);
    m_currentMetrics.equity = AccountInfoDouble(ACCOUNT_EQUITY);
    m_currentMetrics.margin = AccountInfoDouble(ACCOUNT_MARGIN);
    m_currentMetrics.freeMargin = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
    
    if(m_currentMetrics.margin > 0)
        m_currentMetrics.marginLevel = m_currentMetrics.equity / m_currentMetrics.margin * 100.0;
    else
        m_currentMetrics.marginLevel = 0.0;
}

//+------------------------------------------------------------------+
//| Update Performance Metrics                                    |
//+------------------------------------------------------------------+
void CRealTimeDashboard::UpdatePerformanceMetrics()
{
    // Calculate total profit from closed positions
    m_currentMetrics.totalProfit = m_currentMetrics.equity - m_currentMetrics.balance;
    
    // Calculate unrealized P&L
    m_currentMetrics.unrealizedPL = 0.0;
    for(int i = 0; i < PositionsTotal(); i++)
    {
        if(PositionSelectByIndex(i))
        {
            if(PositionGetString(POSITION_SYMBOL) == _Symbol)
            {
                m_currentMetrics.unrealizedPL += PositionGetDouble(POSITION_PROFIT);
            }
        }
    }
    
    // Calculate time-based profits (simplified)
    datetime currentTime = TimeCurrent();
    MqlDateTime timeStruct;
    TimeToStruct(currentTime, timeStruct);
    
    // Today's profit (simplified calculation)
    m_currentMetrics.todayProfit = m_currentMetrics.unrealizedPL; // Placeholder
    
    // Week and month profits would require historical data
    m_currentMetrics.weekProfit = m_currentMetrics.totalProfit * 0.7; // Placeholder
    m_currentMetrics.monthProfit = m_currentMetrics.totalProfit; // Placeholder
}

//+------------------------------------------------------------------+
//| Update Position Metrics                                       |
//+------------------------------------------------------------------+
void CRealTimeDashboard::UpdatePositionMetrics()
{
    m_currentMetrics.openPositions = 0;
    m_currentMetrics.totalVolume = 0.0;
    double totalEntry = 0.0;
    double totalVolume = 0.0;
    
    for(int i = 0; i < PositionsTotal(); i++)
    {
        if(PositionSelectByIndex(i))
        {
            if(PositionGetString(POSITION_SYMBOL) == _Symbol)
            {
                m_currentMetrics.openPositions++;
                double volume = PositionGetDouble(POSITION_VOLUME);
                double entry = PositionGetDouble(POSITION_PRICE_OPEN);
                
                m_currentMetrics.totalVolume += volume;
                totalEntry += entry * volume;
                totalVolume += volume;
            }
        }
    }
    
    if(totalVolume > 0)
        m_currentMetrics.averageEntry = totalEntry / totalVolume;
    else
        m_currentMetrics.averageEntry = 0.0;
    
    // Grid levels calculation (simplified)
    m_currentMetrics.gridLevels = m_currentMetrics.openPositions; // Placeholder
}

#endif // REAL_TIME_DASHBOARD_MQH//+------------------------------------------------------------------+
//| Widget Creation Methods                                        |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Create Account Info Widget                                    |
//+------------------------------------------------------------------+
void CRealTimeDashboard::CreateAccountInfoWidget()
{
    int newSize = ArraySize(m_widgets) + 1;
    ArrayResize(m_widgets, newSize);
    
    SDashboardWidget widget;
    ZeroMemory(widget);
    
    widget.type = WIDGET_ACCOUNT_INFO;
    widget.name = "AccountInfo";
    widget.title = "Account Information";
    widget.x = 10;
    widget.y = 30;
    widget.width = 180;
    widget.height = 120;
    widget.backgroundColor = m_theme.backgroundColor;
    widget.textColor = m_theme.textColor;
    widget.borderColor = m_theme.borderColor;
    widget.isVisible = true;
    widget.isEnabled = true;
    widget.updateFrequency = UPDATE_SECOND;
    widget.formatString = "%.2f";
    
    m_widgets[newSize - 1] = widget;
    m_widgetCount++;
}

//+------------------------------------------------------------------+
//| Create Performance Summary Widget                             |
//+------------------------------------------------------------------+
void CRealTimeDashboard::CreatePerformanceSummaryWidget()
{
    int newSize = ArraySize(m_widgets) + 1;
    ArrayResize(m_widgets, newSize);
    
    SDashboardWidget widget;
    ZeroMemory(widget);
    
    widget.type = WIDGET_PERFORMANCE_SUMMARY;
    widget.name = "PerformanceSummary";
    widget.title = "Performance Summary";
    widget.x = 200;
    widget.y = 30;
    widget.width = 180;
    widget.height = 120;
    widget.backgroundColor = m_theme.backgroundColor;
    widget.textColor = m_theme.textColor;
    widget.borderColor = m_theme.borderColor;
    widget.isVisible = true;
    widget.isEnabled = true;
    widget.updateFrequency = UPDATE_MINUTE;
    widget.formatString = "%.2f";
    
    m_widgets[newSize - 1] = widget;
    m_widgetCount++;
}

//+------------------------------------------------------------------+
//| Create Position Status Widget                                 |
//+------------------------------------------------------------------+
void CRealTimeDashboard::CreatePositionStatusWidget()
{
    int newSize = ArraySize(m_widgets) + 1;
    ArrayResize(m_widgets, newSize);
    
    SDashboardWidget widget;
    ZeroMemory(widget);
    
    widget.type = WIDGET_POSITION_STATUS;
    widget.name = "PositionStatus";
    widget.title = "Position Status";
    widget.x = 10;
    widget.y = 160;
    widget.width = 180;
    widget.height = 100;
    widget.backgroundColor = m_theme.backgroundColor;
    widget.textColor = m_theme.textColor;
    widget.borderColor = m_theme.borderColor;
    widget.isVisible = true;
    widget.isEnabled = true;
    widget.updateFrequency = UPDATE_TICK;
    widget.formatString = "%.0f";
    
    m_widgets[newSize - 1] = widget;
    m_widgetCount++;
}

//+------------------------------------------------------------------+
//| Create Risk Metrics Widget                                    |
//+------------------------------------------------------------------+
void CRealTimeDashboard::CreateRiskMetricsWidget()
{
    int newSize = ArraySize(m_widgets) + 1;
    ArrayResize(m_widgets, newSize);
    
    SDashboardWidget widget;
    ZeroMemory(widget);
    
    widget.type = WIDGET_RISK_METRICS;
    widget.name = "RiskMetrics";
    widget.title = "Risk Metrics";
    widget.x = 200;
    widget.y = 160;
    widget.width = 180;
    widget.height = 100;
    widget.backgroundColor = m_theme.backgroundColor;
    widget.textColor = m_theme.textColor;
    widget.borderColor = m_theme.borderColor;
    widget.isVisible = true;
    widget.isEnabled = true;
    widget.updateFrequency = UPDATE_MINUTE;
    widget.formatString = "%.2f%%";
    
    m_widgets[newSize - 1] = widget;
    m_widgetCount++;
}

//+------------------------------------------------------------------+
//| Create Equity Curve Widget                                    |
//+------------------------------------------------------------------+
void CRealTimeDashboard::CreateEquityCurveWidget()
{
    int newSize = ArraySize(m_widgets) + 1;
    ArrayResize(m_widgets, newSize);
    
    SDashboardWidget widget;
    ZeroMemory(widget);
    
    widget.type = WIDGET_EQUITY_CURVE;
    widget.name = "EquityCurve";
    widget.title = "Equity Curve";
    widget.x = 10;
    widget.y = 270;
    widget.width = 370;
    widget.height = 150;
    widget.backgroundColor = m_theme.backgroundColor;
    widget.textColor = m_theme.textColor;
    widget.borderColor = m_theme.borderColor;
    widget.isVisible = true;
    widget.isEnabled = true;
    widget.updateFrequency = UPDATE_MINUTE;
    widget.chartDataCount = 0;
    
    m_widgets[newSize - 1] = widget;
    m_widgetCount++;
}

//+------------------------------------------------------------------+
//| Create System Status Widget                                   |
//+------------------------------------------------------------------+
void CRealTimeDashboard::CreateSystemStatusWidget()
{
    int newSize = ArraySize(m_widgets) + 1;
    ArrayResize(m_widgets, newSize);
    
    SDashboardWidget widget;
    ZeroMemory(widget);
    
    widget.type = WIDGET_SYSTEM_STATUS;
    widget.name = "SystemStatus";
    widget.title = "System Status";
    widget.x = 10;
    widget.y = 430;
    widget.width = 370;
    widget.height = 80;
    widget.backgroundColor = m_theme.backgroundColor;
    widget.textColor = m_theme.textColor;
    widget.borderColor = m_theme.borderColor;
    widget.isVisible = true;
    widget.isEnabled = true;
    widget.updateFrequency = UPDATE_SECOND;
    
    m_widgets[newSize - 1] = widget;
    m_widgetCount++;
}

//+------------------------------------------------------------------+
//| Update Widget                                                 |
//+------------------------------------------------------------------+
void CRealTimeDashboard::UpdateWidget(ENUM_DASHBOARD_WIDGET_TYPE type)
{
    for(int i = 0; i < m_widgetCount; i++)
    {
        if(m_widgets[i].type == type)
        {
            switch(type)
            {
                case WIDGET_ACCOUNT_INFO:
                    m_widgets[i].displayText = StringFormat("Balance: %s\nEquity: %s\nMargin: %s\nFree Margin: %s\nMargin Level: %.1f%%",
                                                           FormatCurrency(m_currentMetrics.balance),
                                                           FormatCurrency(m_currentMetrics.equity),
                                                           FormatCurrency(m_currentMetrics.margin),
                                                           FormatCurrency(m_currentMetrics.freeMargin),
                                                           m_currentMetrics.marginLevel);
                    break;
                    
                case WIDGET_PERFORMANCE_SUMMARY:
                    m_widgets[i].displayText = StringFormat("Total P&L: %s\nToday: %s\nUnrealized: %s\nWin Rate: %.1f%%\nProfit Factor: %.2f",
                                                           FormatCurrency(m_currentMetrics.totalProfit),
                                                           FormatCurrency(m_currentMetrics.todayProfit),
                                                           FormatCurrency(m_currentMetrics.unrealizedPL),
                                                           m_currentMetrics.winRate,
                                                           m_currentMetrics.profitFactor);
                    break;
                    
                case WIDGET_POSITION_STATUS:
                    m_widgets[i].displayText = StringFormat("Open Positions: %d\nTotal Volume: %.2f\nGrid Levels: %d\nAvg Entry: %.5f",
                                                           m_currentMetrics.openPositions,
                                                           m_currentMetrics.totalVolume,
                                                           m_currentMetrics.gridLevels,
                                                           m_currentMetrics.averageEntry);
                    break;
                    
                case WIDGET_RISK_METRICS:
                    m_widgets[i].displayText = StringFormat("Current DD: %.2f%%\nMax DD: %.2f%%\nRisk Exposure: %.2f%%\nSharpe Ratio: %.2f",
                                                           m_currentMetrics.currentDrawdown * 100,
                                                           m_currentMetrics.maxDrawdown * 100,
                                                           m_currentMetrics.riskExposure * 100,
                                                           m_currentMetrics.sharpeRatio);
                    break;
                    
                case WIDGET_SYSTEM_STATUS:
                    m_widgets[i].displayText = StringFormat("Status: ACTIVE | Updates: %d | Alerts: %d | Uptime: %.1f%%",
                                                           m_statistics.totalUpdates,
                                                           GetActiveAlertsCount(),
                                                           m_statistics.uptimePercentage);
                    break;
                    
                case WIDGET_EQUITY_CURVE:
                    UpdateEquityCurve();
                    break;
            }
            
            m_widgets[i].lastUpdate = TimeCurrent();
            DrawWidget(m_widgets[i]);
            break;
        }
    }
}

//+------------------------------------------------------------------+
//| Update Equity Curve                                           |
//+------------------------------------------------------------------+
void CRealTimeDashboard::UpdateEquityCurve()
{
    for(int i = 0; i < m_widgetCount; i++)
    {
        if(m_widgets[i].type == WIDGET_EQUITY_CURVE)
        {
            // Add current equity to chart data
            if(m_widgets[i].chartDataCount < 100)
            {
                m_widgets[i].chartData[m_widgets[i].chartDataCount] = m_currentMetrics.equity;
                m_widgets[i].chartTimes[m_widgets[i].chartDataCount] = TimeCurrent();
                m_widgets[i].chartDataCount++;
            }
            else
            {
                // Shift data left and add new point
                for(int j = 0; j < 99; j++)
                {
                    m_widgets[i].chartData[j] = m_widgets[i].chartData[j + 1];
                    m_widgets[i].chartTimes[j] = m_widgets[i].chartTimes[j + 1];
                }
                m_widgets[i].chartData[99] = m_currentMetrics.equity;
                m_widgets[i].chartTimes[99] = TimeCurrent();
            }
            
            // Update chart min/max
            if(m_widgets[i].chartDataCount > 0)
            {
                m_widgets[i].chartMin = m_widgets[i].chartData[0];
                m_widgets[i].chartMax = m_widgets[i].chartData[0];
                
                for(int j = 1; j < m_widgets[i].chartDataCount; j++)
                {
                    if(m_widgets[i].chartData[j] < m_widgets[i].chartMin)
                        m_widgets[i].chartMin = m_widgets[i].chartData[j];
                    if(m_widgets[i].chartData[j] > m_widgets[i].chartMax)
                        m_widgets[i].chartMax = m_widgets[i].chartData[j];
                }
            }
            break;
        }
    }
}

//+------------------------------------------------------------------+
//| Utility Methods                                               |
//+------------------------------------------------------------------+

string CRealTimeDashboard::FormatCurrency(double amount)
{
    return StringFormat("$%.2f", amount);
}

string CRealTimeDashboard::FormatPercentage(double percentage)
{
    return StringFormat("%.2f%%", percentage);
}

string CRealTimeDashboard::FormatNumber(double number, int decimals = 2)
{
    return StringFormat("%.*f", decimals, number);
}

color CRealTimeDashboard::GetValueColor(double value, bool higherIsBetter = true)
{
    if(value > 0)
        return higherIsBetter ? m_theme.positiveColor : m_theme.negativeColor;
    else if(value < 0)
        return higherIsBetter ? m_theme.negativeColor : m_theme.positiveColor;
    else
        return m_theme.neutralColor;
}

int CRealTimeDashboard::GetActiveAlertsCount()
{
    int count = 0;
    for(int i = 0; i < m_alertCount; i++)
    {
        if(m_alerts[i].isActive && !m_alerts[i].isAcknowledged)
            count++;
    }
    return count;
}

void CRealTimeDashboard::ShowDashboard()
{
    m_isDashboardVisible = true;
    RefreshDashboard();
    m_logger.Info("Dashboard shown");
}

void CRealTimeDashboard::HideDashboard()
{
    m_isDashboardVisible = false;
    ClearDashboard();
    m_logger.Info("Dashboard hidden");
}

void CRealTimeDashboard::RefreshDashboard()
{
    if(!m_isDashboardVisible)
        return;
    
    for(int i = 0; i < m_widgetCount; i++)
    {
        if(m_widgets[i].isVisible)
            UpdateWidget(m_widgets[i].type);
    }
}

void CRealTimeDashboard::DrawWidget(const SDashboardWidget &widget)
{
    // This would implement actual drawing using MetaTrader's graphic functions
    // For now, just log the widget update
    m_logger.Debug(StringFormat("Drawing widget: %s - %s", widget.name, widget.displayText));
}

void CRealTimeDashboard::UpdateStatistics()
{
    m_statistics.lastUpdate = TimeCurrent();
    m_statistics.activeWidgets = m_widgetCount;
    
    int visibleCount = 0;
    for(int i = 0; i < m_widgetCount; i++)
    {
        if(m_widgets[i].isVisible)
            visibleCount++;
    }
    m_statistics.visibleWidgets = visibleCount;
    
    // Calculate uptime percentage
    if(m_statistics.firstUpdate > 0)
    {
        double totalTime = TimeCurrent() - m_statistics.firstUpdate;
        if(totalTime > 0)
            m_statistics.uptimePercentage = 100.0; // Simplified
    }
}

void CRealTimeDashboard::SetConfiguration(const SDashboardConfig &config)
{
    m_config = config;
    if(m_logger != NULL)
        m_logger.Info("Dashboard configuration updated");
}

void CRealTimeDashboard::SetTheme(const SDashboardTheme &theme)
{
    m_theme = theme;
    if(m_logger != NULL)
        m_logger.Info("Dashboard theme updated");
}

string CRealTimeDashboard::GetDashboardSnapshot()
{
    string snapshot = "=== DASHBOARD SNAPSHOT ===\n";
    snapshot += StringFormat("Time: %s\n", TimeToString(TimeCurrent()));
    snapshot += StringFormat("Balance: %s\n", FormatCurrency(m_currentMetrics.balance));
    snapshot += StringFormat("Equity: %s\n", FormatCurrency(m_currentMetrics.equity));
    snapshot += StringFormat("P&L: %s\n", FormatCurrency(m_currentMetrics.totalProfit));
    snapshot += StringFormat("Positions: %d\n", m_currentMetrics.openPositions);
    snapshot += StringFormat("Drawdown: %.2f%%\n", m_currentMetrics.currentDrawdown * 100);
    
    return snapshot;
}

#endif // REAL_TIME_DASHBOARD_MQH
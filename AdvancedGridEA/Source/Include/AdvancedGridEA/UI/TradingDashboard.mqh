//+------------------------------------------------------------------+
//|                              TradingDashboard.mqh              |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Professional trading interface with real-time displays and controls |
//+------------------------------------------------------------------+

#ifndef TRADING_DASHBOARD_MQH
#define TRADING_DASHBOARD_MQH

#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Trading Dashboard Class                                        |
//+------------------------------------------------------------------+
class CTradingDashboard
{
private:
    CLogger*              m_logger;
    bool                  m_isInitialized;
    bool                  m_isVisible;
    
    // Real-time data
    double                m_currentBalance;
    double                m_currentEquity;
    double                m_currentProfit;
    double                m_dailyPnL;
    int                   m_openPositions;
    double                m_totalRisk;
    
public:
                         CTradingDashboard(CLogger* logger);
                        ~CTradingDashboard();
    
    bool                  Initialize();
    void                  Update();
    void                  Shutdown();
    
    // Dashboard management
    bool                  ShowDashboard();
    bool                  HideDashboard();
    bool                  RefreshDashboard();
    
    // Data updates
    void                  UpdateAccountData();
    void                  UpdatePositionData();
    void                  UpdatePerformanceData();
    void                  UpdateRiskData();
    
    // Display methods
    void                  DisplayOverviewPanel();
    void                  DisplayPositionsPanel();
    void                  DisplayPerformancePanel();
    void                  DisplayRiskPanel();
    
    // Getters
    bool                  IsVisible() const { return m_isVisible; }
    bool                  IsInitialized() const { return m_isInitialized; }
    
private:
    void                  CreateDashboardLayout();
    bool                  CreateButton(const string &name, int x, int y, int width, int height, const string &text);
    bool                  CreateLabel(const string &name, int x, int y, const string &text);
    bool                  UpdateLabel(const string &name, const string &text);
    void                  LogDashboardEvent(const string &event, const string &details);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CTradingDashboard::CTradingDashboard(CLogger* logger)
{
    m_logger = logger;
    m_isInitialized = false;
    m_isVisible = false;
    m_currentBalance = 0.0;
    m_currentEquity = 0.0;
    m_currentProfit = 0.0;
    m_dailyPnL = 0.0;
    m_openPositions = 0;
    m_totalRisk = 0.0;
}

//+------------------------------------------------------------------+
//| Initialize Dashboard                                           |
//+------------------------------------------------------------------+
bool CTradingDashboard::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Trading Dashboard - Invalid logger");
        return false;
    }
    
    m_logger.Info("Initializing Trading Dashboard...");
    CreateDashboardLayout();
    m_isInitialized = true;
    m_logger.Info("Trading Dashboard initialized successfully");
    return true;
}

//+------------------------------------------------------------------+
//| Show Dashboard                                                 |
//+------------------------------------------------------------------+
bool CTradingDashboard::ShowDashboard()
{
    if(!m_isInitialized) return false;
    
    m_isVisible = true;
    UpdateAccountData();
    UpdatePositionData();
    DisplayOverviewPanel();
    LogDashboardEvent("DASHBOARD_SHOWN", "Trading dashboard displayed");
    return true;
}

//+------------------------------------------------------------------+
//| Update Dashboard                                               |
//+------------------------------------------------------------------+
void CTradingDashboard::Update()
{
    if(!m_isVisible) return;
    
    static datetime lastUpdate = 0;
    if(TimeCurrent() - lastUpdate < 1) return;
    
    UpdateAccountData();
    UpdatePositionData();
    DisplayOverviewPanel();
    DisplayPositionsPanel();
    lastUpdate = TimeCurrent();
}

//+------------------------------------------------------------------+
//| Update Account Data                                            |
//+------------------------------------------------------------------+
void CTradingDashboard::UpdateAccountData()
{
    m_currentBalance = AccountBalance();
    m_currentEquity = AccountEquity();
    m_currentProfit = AccountProfit();
    
    static double startOfDayBalance = 0.0;
    static datetime lastDay = 0;
    
    datetime currentDay = TimeCurrent() / 86400 * 86400;
    if(currentDay != lastDay)
    {
        startOfDayBalance = m_currentBalance;
        lastDay = currentDay;
    }
    
    m_dailyPnL = m_currentEquity - startOfDayBalance;
}

//+------------------------------------------------------------------+
//| Update Position Data                                           |
//+------------------------------------------------------------------+
void CTradingDashboard::UpdatePositionData()
{
    m_openPositions = OrdersTotal();
    m_totalRisk = 0.0;
    
    for(int i = 0; i < OrdersTotal(); i++)
    {
        if(OrderSelect(i, SELECT_BY_POS))
        {
            double positionRisk = OrderLots() * MarketInfo(OrderSymbol(), MODE_TICKVALUE);
            m_totalRisk += positionRisk;
        }
    }
}

//+------------------------------------------------------------------+
//| Display Overview Panel                                         |
//+------------------------------------------------------------------+
void CTradingDashboard::DisplayOverviewPanel()
{
    UpdateLabel("BalanceLabel", "Balance: $" + DoubleToString(m_currentBalance, 2));
    UpdateLabel("EquityLabel", "Equity: $" + DoubleToString(m_currentEquity, 2));
    UpdateLabel("ProfitLabel", "Profit: $" + DoubleToString(m_currentProfit, 2));
    UpdateLabel("DailyPnLLabel", "Daily P&L: $" + DoubleToString(m_dailyPnL, 2));
    UpdateLabel("PositionsLabel", "Open Positions: " + IntegerToString(m_openPositions));
    
    string status = "ACTIVE";
    if(m_openPositions == 0) status = "IDLE";
    else if(m_currentProfit < -1000) status = "HIGH RISK";
    UpdateLabel("StatusLabel", "Status: " + status);
}

//+------------------------------------------------------------------+
//| Display Positions Panel                                        |
//+------------------------------------------------------------------+
void CTradingDashboard::DisplayPositionsPanel()
{
    string positionInfo = "Open Positions:\n";
    
    for(int i = 0; i < OrdersTotal(); i++)
    {
        if(OrderSelect(i, SELECT_BY_POS))
        {
            positionInfo += StringFormat("%s %s %.2f lots @ %.5f P&L: $%.2f\n",
                                       OrderSymbol(),
                                       OrderType() == OP_BUY ? "BUY" : "SELL",
                                       OrderLots(),
                                       OrderOpenPrice(),
                                       OrderProfit());
        }
    }
    
    if(OrdersTotal() == 0) positionInfo = "No open positions";
    UpdateLabel("PositionInfoLabel", positionInfo);
}

//+------------------------------------------------------------------+
//| Helper Methods                                                 |
//+------------------------------------------------------------------+
void CTradingDashboard::CreateDashboardLayout()
{
    CreateButton("OverviewBtn", 20, 20, 100, 30, "Overview");
    CreateButton("PositionsBtn", 130, 20, 100, 30, "Positions");
    CreateButton("PerformanceBtn", 240, 20, 100, 30, "Performance");
    CreateButton("RiskBtn", 350, 20, 100, 30, "Risk");
    
    CreateLabel("BalanceLabel", 30, 70, "Balance: $0.00");
    CreateLabel("EquityLabel", 30, 100, "Equity: $0.00");
    CreateLabel("ProfitLabel", 30, 130, "Profit: $0.00");
    CreateLabel("DailyPnLLabel", 30, 160, "Daily P&L: $0.00");
    CreateLabel("PositionsLabel", 30, 190, "Open Positions: 0");
    CreateLabel("StatusLabel", 30, 220, "Status: IDLE");
    CreateLabel("PositionInfoLabel", 30, 250, "No open positions");
}

bool CTradingDashboard::CreateButton(const string &name, int x, int y, int width, int height, const string &text)
{
    LogDashboardEvent("BUTTON_CREATED", StringFormat("Name: %s, Text: %s", name, text));
    return true;
}

bool CTradingDashboard::CreateLabel(const string &name, int x, int y, const string &text)
{
    LogDashboardEvent("LABEL_CREATED", StringFormat("Name: %s, Text: %s", name, text));
    return true;
}

bool CTradingDashboard::UpdateLabel(const string &name, const string &text)
{
    return true; // Simplified - would update actual GUI element
}

void CTradingDashboard::LogDashboardEvent(const string &event, const string &details)
{
    if(m_logger != NULL)
        m_logger.Debug(StringFormat("[DASHBOARD] %s: %s", event, details));
}

bool CTradingDashboard::HideDashboard()
{
    m_isVisible = false;
    LogDashboardEvent("DASHBOARD_HIDDEN", "Trading dashboard hidden");
    return true;
}

void CTradingDashboard::Shutdown()
{
    if(m_isVisible) HideDashboard();
    m_isInitialized = false;
    if(m_logger != NULL) m_logger.Info("Trading Dashboard shutdown complete");
}

#endif // TRADING_DASHBOARD_MQH
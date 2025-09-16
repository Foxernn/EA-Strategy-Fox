//+------------------------------------------------------------------+
//|                                            TestingFramework.mqh |
//|                                    Testing & Optimization Framework Module |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox - Testing Framework Module"
#property link      "https://www.mql5.com"
#property version   "1.00"

//+------------------------------------------------------------------+
//| Testing and Optimization Framework Class                        |
//+------------------------------------------------------------------+
class CTestingFramework
{
private:
   // Performance tracking
   struct PerformanceMetrics
   {
      int            totalTrades;
      int            winningTrades;
      int            losingTrades;
      double         totalProfit;
      double         totalLoss;
      double         grossProfit;
      double         grossLoss;
      double         maxDrawdown;
      double         maxDrawdownPercent;
      double         profitFactor;
      double         winRate;
      double         averageWin;
      double         averageLoss;
      double         largestWin;
      double         largestLoss;
      double         sharpeRatio;
      double         sortinoRatio;
      datetime       startTime;
      datetime       endTime;
      double         startBalance;
      double         endBalance;
   };
   
   PerformanceMetrics m_metrics;
   
   // Trade history tracking
   struct TradeRecord
   {
      ulong          ticket;
      datetime       openTime;
      datetime       closeTime;
      int            type;
      double         volume;
      double         openPrice;
      double         closePrice;
      double         profit;
      double         swap;
      double         commission;
      string         comment;
      bool           isWinner;
   };
   
   TradeRecord       m_tradeHistory[];
   int               m_tradeCount;
   
   // Drawdown tracking
   struct DrawdownData
   {
      datetime       time;
      double         equity;
      double         balance;
      double         drawdown;
      double         drawdownPercent;
   };
   
   DrawdownData      m_drawdownHistory[];
   int               m_drawdownCount;
   
   // Optimization data
   double            m_currentEquityPeak;
   double            m_currentDrawdown;
   datetime          m_lastUpdateTime;
   
   // Testing configuration
   bool              m_isBacktesting;
   bool              m_isOptimization;
   bool              m_detailedLogging;
   bool              m_realTimeMonitoring;
   
   // Internal methods
   void              UpdatePerformanceMetrics();
   void              CalculateDrawdown();
   void              UpdateTradeStatistics();
   double            CalculateSharpeRatio();
   double            CalculateSortinoRatio();
   void              RecordDrawdownPoint();
   
public:
   // Constructor and Destructor
                     CTestingFramework();
                    ~CTestingFramework();
   
   // Initialization
   bool              Initialize();
   void              Reset();
   
   // Trade recording
   void              RecordTrade(ulong ticket, datetime openTime, datetime closeTime,
                                int type, double volume, double openPrice, double closePrice,
                                double profit, double swap, double commission, string comment);
   void              RecordOpenTrade(ulong ticket, datetime openTime, int type,
                                   double volume, double openPrice, string comment);
   void              RecordCloseTrade(ulong ticket, datetime closeTime, double closePrice,
                                    double profit, double swap, double commission);
   
   // Performance analysis
   PerformanceMetrics GetPerformanceMetrics();
   double            GetProfitFactor();
   double            GetWinRate();
   double            GetMaxDrawdown();
   double            GetMaxDrawdownPercent();
   double            GetSharpeRatio();
   double            GetSortinoRatio();
   
   // Real-time monitoring
   void              UpdateRealTimeMetrics();
   void              MonitorEquityDrawdown();
   bool              IsDrawdownExcessive();
   
   // Reporting
   string            GeneratePerformanceReport();
   string            GenerateTradeReport();
   string            GenerateDrawdownReport();
   string            GenerateOptimizationReport();
   void              ExportPerformanceData(string filename);
   
   // Backtesting support
   void              SetBacktestingMode(bool enabled);
   void              SetOptimizationMode(bool enabled);
   void              SetDetailedLogging(bool enabled);
   bool              IsBacktesting();
   bool              IsOptimization();
   
   // Strategy validation
   bool              ValidateStrategy();
   bool              CheckMinimumTrades();
   bool              CheckProfitability();
   bool              CheckDrawdownLimits();
   bool              CheckConsistency();
   
   // Optimization helpers
   double            GetOptimizationScore();
   string            GetOptimizationCriteria();
   void              LogOptimizationResult(double score, string parameters);
   
   // Utility methods
   void              LogTestingActivity(string activity, string message);
   int               GetTotalTrades();
   double            GetCurrentEquity();
   double            GetCurrentBalance();
   datetime          GetTestingStartTime();
   datetime          GetTestingEndTime();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CTestingFramework::CTestingFramework()
{
   // Initialize performance metrics
   ZeroMemory(m_metrics);
   
   // Initialize arrays
   m_tradeCount = 0;
   m_drawdownCount = 0;
   ArrayResize(m_tradeHistory, 0);
   ArrayResize(m_drawdownHistory, 0);
   
   // Initialize tracking variables
   m_currentEquityPeak = 0;
   m_currentDrawdown = 0;
   m_lastUpdateTime = 0;
   
   // Initialize configuration
   m_isBacktesting = false;
   m_isOptimization = false;
   m_detailedLogging = TesterDetailedLog;
   m_realTimeMonitoring = true;
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CTestingFramework::~CTestingFramework()
{
   ArrayFree(m_tradeHistory);
   ArrayFree(m_drawdownHistory);
}

//+------------------------------------------------------------------+
//| Initialize Testing Framework                                    |
//+------------------------------------------------------------------+
bool CTestingFramework::Initialize()
{
   Print("[TESTING_FRAMEWORK] Initializing testing and optimization framework...");
   
   // Detect testing environment
   m_isBacktesting = MQLInfoInteger(MQL_TESTER);
   m_isOptimization = MQLInfoInteger(MQL_OPTIMIZATION);
   
   // Initialize metrics
   m_metrics.startTime = TimeCurrent();
   m_metrics.startBalance = AccountInfoDouble(ACCOUNT_BALANCE);
   m_currentEquityPeak = AccountInfoDouble(ACCOUNT_EQUITY);
   
   // Set up arrays
   if(m_isBacktesting || m_isOptimization)
   {
      ArrayResize(m_tradeHistory, 10000); // Pre-allocate for performance
      ArrayResize(m_drawdownHistory, 1000);
   }
   else
   {
      ArrayResize(m_tradeHistory, 1000);
      ArrayResize(m_drawdownHistory, 500);
   }
   
   LogTestingActivity("INIT", "Testing framework initialized - Mode: " + 
                     (m_isBacktesting ? "Backtest" : (m_isOptimization ? "Optimization" : "Live")));
   
   return true;
}

//+------------------------------------------------------------------+
//| Record Trade                                                    |
//+------------------------------------------------------------------+
void CTestingFramework::RecordTrade(ulong ticket, datetime openTime, datetime closeTime,
                                   int type, double volume, double openPrice, double closePrice,
                                   double profit, double swap, double commission, string comment)
{
   // Resize array if needed
   if(m_tradeCount >= ArraySize(m_tradeHistory))
   {
      ArrayResize(m_tradeHistory, ArraySize(m_tradeHistory) + 1000);
   }
   
   // Record trade data
   m_tradeHistory[m_tradeCount].ticket = ticket;
   m_tradeHistory[m_tradeCount].openTime = openTime;
   m_tradeHistory[m_tradeCount].closeTime = closeTime;
   m_tradeHistory[m_tradeCount].type = type;
   m_tradeHistory[m_tradeCount].volume = volume;
   m_tradeHistory[m_tradeCount].openPrice = openPrice;
   m_tradeHistory[m_tradeCount].closePrice = closePrice;
   m_tradeHistory[m_tradeCount].profit = profit;
   m_tradeHistory[m_tradeCount].swap = swap;
   m_tradeHistory[m_tradeCount].commission = commission;
   m_tradeHistory[m_tradeCount].comment = comment;
   m_tradeHistory[m_tradeCount].isWinner = (profit > 0);
   
   m_tradeCount++;
   
   // Update performance metrics
   UpdatePerformanceMetrics();
   
   if(m_detailedLogging)
   {
      LogTestingActivity("TRADE_RECORDED", "Ticket: " + IntegerToString(ticket) + 
                        ", Profit: " + DoubleToString(profit, 2) + 
                        ", Type: " + (type == ORDER_TYPE_BUY ? "BUY" : "SELL"));
   }
}

//+------------------------------------------------------------------+
//| Update Performance Metrics                                     |
//+------------------------------------------------------------------+
void CTestingFramework::UpdatePerformanceMetrics()
{
   if(m_tradeCount == 0)
      return;
   
   // Reset counters
   m_metrics.totalTrades = m_tradeCount;
   m_metrics.winningTrades = 0;
   m_metrics.losingTrades = 0;
   m_metrics.grossProfit = 0;
   m_metrics.grossLoss = 0;
   m_metrics.largestWin = 0;
   m_metrics.largestLoss = 0;
   
   // Calculate trade statistics
   for(int i = 0; i < m_tradeCount; i++)
   {
      double tradeProfit = m_tradeHistory[i].profit + m_tradeHistory[i].swap + m_tradeHistory[i].commission;
      
      if(tradeProfit > 0)
      {
         m_metrics.winningTrades++;
         m_metrics.grossProfit += tradeProfit;
         if(tradeProfit > m_metrics.largestWin)
            m_metrics.largestWin = tradeProfit;
      }
      else if(tradeProfit < 0)
      {
         m_metrics.losingTrades++;
         m_metrics.grossLoss += MathAbs(tradeProfit);
         if(MathAbs(tradeProfit) > m_metrics.largestLoss)
            m_metrics.largestLoss = MathAbs(tradeProfit);
      }
   }
   
   // Calculate derived metrics
   m_metrics.totalProfit = m_metrics.grossProfit;
   m_metrics.totalLoss = m_metrics.grossLoss;
   m_metrics.winRate = (m_metrics.totalTrades > 0) ? (double)m_metrics.winningTrades / m_metrics.totalTrades * 100.0 : 0;
   m_metrics.averageWin = (m_metrics.winningTrades > 0) ? m_metrics.grossProfit / m_metrics.winningTrades : 0;
   m_metrics.averageLoss = (m_metrics.losingTrades > 0) ? m_metrics.grossLoss / m_metrics.losingTrades : 0;
   m_metrics.profitFactor = (m_metrics.grossLoss > 0) ? m_metrics.grossProfit / m_metrics.grossLoss : 0;
   
   // Update current balance and equity
   m_metrics.endBalance = AccountInfoDouble(ACCOUNT_BALANCE);
   m_metrics.endTime = TimeCurrent();
   
   // Calculate drawdown
   CalculateDrawdown();
   
   // Calculate advanced ratios
   m_metrics.sharpeRatio = CalculateSharpeRatio();
   m_metrics.sortinoRatio = CalculateSortinoRatio();
}

//+------------------------------------------------------------------+
//| Calculate Drawdown                                             |
//+------------------------------------------------------------------+
void CTestingFramework::CalculateDrawdown()
{
   double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);
   
   // Update equity peak
   if(currentEquity > m_currentEquityPeak)
   {
      m_currentEquityPeak = currentEquity;
   }
   
   // Calculate current drawdown
   m_currentDrawdown = m_currentEquityPeak - currentEquity;
   double currentDrawdownPercent = (m_currentEquityPeak > 0) ? (m_currentDrawdown / m_currentEquityPeak) * 100.0 : 0;
   
   // Update maximum drawdown
   if(m_currentDrawdown > m_metrics.maxDrawdown)
   {
      m_metrics.maxDrawdown = m_currentDrawdown;
   }
   
   if(currentDrawdownPercent > m_metrics.maxDrawdownPercent)
   {
      m_metrics.maxDrawdownPercent = currentDrawdownPercent;
   }
   
   // Record drawdown point
   RecordDrawdownPoint();
}

//+------------------------------------------------------------------+
//| Record Drawdown Point                                          |
//+------------------------------------------------------------------+
void CTestingFramework::RecordDrawdownPoint()
{
   // Resize array if needed
   if(m_drawdownCount >= ArraySize(m_drawdownHistory))
   {
      ArrayResize(m_drawdownHistory, ArraySize(m_drawdownHistory) + 500);
   }
   
   m_drawdownHistory[m_drawdownCount].time = TimeCurrent();
   m_drawdownHistory[m_drawdownCount].equity = AccountInfoDouble(ACCOUNT_EQUITY);
   m_drawdownHistory[m_drawdownCount].balance = AccountInfoDouble(ACCOUNT_BALANCE);
   m_drawdownHistory[m_drawdownCount].drawdown = m_currentDrawdown;
   m_drawdownHistory[m_drawdownCount].drawdownPercent = (m_currentEquityPeak > 0) ? 
                                                        (m_currentDrawdown / m_currentEquityPeak) * 100.0 : 0;
   
   m_drawdownCount++;
}

//+------------------------------------------------------------------+
//| Calculate Sharpe Ratio                                         |
//+------------------------------------------------------------------+
double CTestingFramework::CalculateSharpeRatio()
{
   if(m_tradeCount < 10) // Need minimum trades for meaningful calculation
      return 0;
   
   // Simplified Sharpe ratio calculation
   // In a full implementation, this would use daily returns and risk-free rate
   double averageReturn = (m_metrics.grossProfit - m_metrics.grossLoss) / m_tradeCount;
   double variance = 0;
   
   // Calculate variance of returns
   for(int i = 0; i < m_tradeCount; i++)
   {
      double tradeReturn = m_tradeHistory[i].profit + m_tradeHistory[i].swap + m_tradeHistory[i].commission;
      variance += MathPow(tradeReturn - averageReturn, 2);
   }
   
   double standardDeviation = MathSqrt(variance / m_tradeCount);
   
   return (standardDeviation > 0) ? averageReturn / standardDeviation : 0;
}

//+------------------------------------------------------------------+
//| Calculate Sortino Ratio                                        |
//+------------------------------------------------------------------+
double CTestingFramework::CalculateSortinoRatio()
{
   if(m_tradeCount < 10)
      return 0;
   
   // Simplified Sortino ratio - focuses on downside deviation
   double averageReturn = (m_metrics.grossProfit - m_metrics.grossLoss) / m_tradeCount;
   double downsideVariance = 0;
   int negativeReturns = 0;
   
   for(int i = 0; i < m_tradeCount; i++)
   {
      double tradeReturn = m_tradeHistory[i].profit + m_tradeHistory[i].swap + m_tradeHistory[i].commission;
      if(tradeReturn < 0)
      {
         downsideVariance += MathPow(tradeReturn, 2);
         negativeReturns++;
      }
   }
   
   double downsideDeviation = (negativeReturns > 0) ? MathSqrt(downsideVariance / negativeReturns) : 0;
   
   return (downsideDeviation > 0) ? averageReturn / downsideDeviation : 0;
}

//+------------------------------------------------------------------+
//| Generate Performance Report                                    |
//+------------------------------------------------------------------+
string CTestingFramework::GeneratePerformanceReport()
{
   UpdatePerformanceMetrics();

   string report = "\n=== EA STRATEGY FOX - PERFORMANCE REPORT ===\n";
   report += "Test Period: " + TimeToString(m_metrics.startTime) + " to " + TimeToString(m_metrics.endTime) + "\n";
   report += "Testing Mode: " + (m_isBacktesting ? "Backtest" : (m_isOptimization ? "Optimization" : "Live")) + "\n\n";

   report += "=== TRADE STATISTICS ===\n";
   report += "Total Trades: " + IntegerToString(m_metrics.totalTrades) + "\n";
   report += "Winning Trades: " + IntegerToString(m_metrics.winningTrades) + " (" + DoubleToString(m_metrics.winRate, 2) + "%)\n";
   report += "Losing Trades: " + IntegerToString(m_metrics.losingTrades) + "\n";
   report += "Largest Win: " + DoubleToString(m_metrics.largestWin, 2) + "\n";
   report += "Largest Loss: " + DoubleToString(m_metrics.largestLoss, 2) + "\n";
   report += "Average Win: " + DoubleToString(m_metrics.averageWin, 2) + "\n";
   report += "Average Loss: " + DoubleToString(m_metrics.averageLoss, 2) + "\n\n";

   report += "=== PROFITABILITY ===\n";
   report += "Gross Profit: " + DoubleToString(m_metrics.grossProfit, 2) + "\n";
   report += "Gross Loss: " + DoubleToString(m_metrics.grossLoss, 2) + "\n";
   report += "Net Profit: " + DoubleToString(m_metrics.grossProfit - m_metrics.grossLoss, 2) + "\n";
   report += "Profit Factor: " + DoubleToString(m_metrics.profitFactor, 2) + "\n";
   report += "Start Balance: " + DoubleToString(m_metrics.startBalance, 2) + "\n";
   report += "End Balance: " + DoubleToString(m_metrics.endBalance, 2) + "\n";
   report += "Total Return: " + DoubleToString(((m_metrics.endBalance - m_metrics.startBalance) / m_metrics.startBalance) * 100, 2) + "%\n\n";

   report += "=== RISK METRICS ===\n";
   report += "Maximum Drawdown: " + DoubleToString(m_metrics.maxDrawdown, 2) + " (" + DoubleToString(m_metrics.maxDrawdownPercent, 2) + "%)\n";
   report += "Current Drawdown: " + DoubleToString(m_currentDrawdown, 2) + "\n";
   report += "Sharpe Ratio: " + DoubleToString(m_metrics.sharpeRatio, 3) + "\n";
   report += "Sortino Ratio: " + DoubleToString(m_metrics.sortinoRatio, 3) + "\n\n";

   report += "=== STRATEGY VALIDATION ===\n";
   report += "Minimum Trades: " + (CheckMinimumTrades() ? "PASS" : "FAIL") + "\n";
   report += "Profitability: " + (CheckProfitability() ? "PASS" : "FAIL") + "\n";
   report += "Drawdown Limits: " + (CheckDrawdownLimits() ? "PASS" : "FAIL") + "\n";
   report += "Overall Validation: " + (ValidateStrategy() ? "PASS" : "FAIL") + "\n\n";

   if(m_isOptimization)
   {
      report += "=== OPTIMIZATION ===\n";
      report += "Optimization Score: " + DoubleToString(GetOptimizationScore(), 3) + "\n";
      report += "Criteria: " + GetOptimizationCriteria() + "\n\n";
   }

   report += "=== END REPORT ===\n";

   return report;
}

//+------------------------------------------------------------------+
//| Validate Strategy                                              |
//+------------------------------------------------------------------+
bool CTestingFramework::ValidateStrategy()
{
   return CheckMinimumTrades() && CheckProfitability() && CheckDrawdownLimits() && CheckConsistency();
}

//+------------------------------------------------------------------+
//| Check Minimum Trades                                          |
//+------------------------------------------------------------------+
bool CTestingFramework::CheckMinimumTrades()
{
   int minimumTrades = m_isBacktesting ? 30 : 10; // Higher requirement for backtests
   return (m_metrics.totalTrades >= minimumTrades);
}

//+------------------------------------------------------------------+
//| Check Profitability                                           |
//+------------------------------------------------------------------+
bool CTestingFramework::CheckProfitability()
{
   // Strategy should be profitable with reasonable profit factor
   return (m_metrics.profitFactor >= 1.2 && (m_metrics.grossProfit - m_metrics.grossLoss) > 0);
}

//+------------------------------------------------------------------+
//| Check Drawdown Limits                                         |
//+------------------------------------------------------------------+
bool CTestingFramework::CheckDrawdownLimits()
{
   // Maximum drawdown should not exceed 30%
   return (m_metrics.maxDrawdownPercent <= 30.0);
}

//+------------------------------------------------------------------+
//| Check Consistency                                             |
//+------------------------------------------------------------------+
bool CTestingFramework::CheckConsistency()
{
   // Win rate should be reasonable (not too high or too low)
   return (m_metrics.winRate >= 20.0 && m_metrics.winRate <= 80.0);
}

//+------------------------------------------------------------------+
//| Get Optimization Score                                        |
//+------------------------------------------------------------------+
double CTestingFramework::GetOptimizationScore()
{
   if(m_metrics.totalTrades < 10)
      return 0;

   // Composite score based on multiple factors
   double profitScore = (m_metrics.grossProfit - m_metrics.grossLoss) / m_metrics.startBalance;
   double drawdownPenalty = m_metrics.maxDrawdownPercent / 100.0;
   double consistencyBonus = (m_metrics.winRate >= 40.0 && m_metrics.winRate <= 60.0) ? 0.1 : 0;
   double tradeCountBonus = (m_metrics.totalTrades >= 50) ? 0.05 : 0;

   double score = profitScore - drawdownPenalty + consistencyBonus + tradeCountBonus;

   return MathMax(0, score);
}

//+------------------------------------------------------------------+
//| Get Optimization Criteria                                     |
//+------------------------------------------------------------------+
string CTestingFramework::GetOptimizationCriteria()
{
   return "Profit/Drawdown Ratio with Consistency Bonus";
}

//+------------------------------------------------------------------+
//| Update Real-Time Metrics                                      |
//+------------------------------------------------------------------+
void CTestingFramework::UpdateRealTimeMetrics()
{
   if(!m_realTimeMonitoring)
      return;

   datetime currentTime = TimeCurrent();

   // Update every minute in live trading, every tick in backtesting
   if(!m_isBacktesting && (currentTime - m_lastUpdateTime) < 60)
      return;

   MonitorEquityDrawdown();
   m_lastUpdateTime = currentTime;
}

//+------------------------------------------------------------------+
//| Monitor Equity Drawdown                                       |
//+------------------------------------------------------------------+
void CTestingFramework::MonitorEquityDrawdown()
{
   CalculateDrawdown();

   // Alert if drawdown is excessive
   if(IsDrawdownExcessive())
   {
      LogTestingActivity("DRAWDOWN_ALERT", "Excessive drawdown detected: " +
                        DoubleToString(m_metrics.maxDrawdownPercent, 2) + "%");
   }
}

//+------------------------------------------------------------------+
//| Check if Drawdown is Excessive                                |
//+------------------------------------------------------------------+
bool CTestingFramework::IsDrawdownExcessive()
{
   return (m_metrics.maxDrawdownPercent > 25.0); // 25% threshold
}

//+------------------------------------------------------------------+
//| Log Testing Activity                                           |
//+------------------------------------------------------------------+
void CTestingFramework::LogTestingActivity(string activity, string message)
{
   if(m_detailedLogging || activity == "DRAWDOWN_ALERT")
   {
      Print("[TESTING_FRAMEWORK] " + activity + ": " + message);
   }
}

//+------------------------------------------------------------------+
//| Getter Methods                                                 |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Get Performance Metrics                                        |
//+------------------------------------------------------------------+
CTestingFramework::PerformanceMetrics CTestingFramework::GetPerformanceMetrics()
{
   UpdatePerformanceMetrics();
   return m_metrics;
}

//+------------------------------------------------------------------+
//| Get Profit Factor                                              |
//+------------------------------------------------------------------+
double CTestingFramework::GetProfitFactor()
{
   return m_metrics.profitFactor;
}

//+------------------------------------------------------------------+
//| Get Win Rate                                                   |
//+------------------------------------------------------------------+
double CTestingFramework::GetWinRate()
{
   return m_metrics.winRate;
}

//+------------------------------------------------------------------+
//| Get Max Drawdown                                               |
//+------------------------------------------------------------------+
double CTestingFramework::GetMaxDrawdown()
{
   return m_metrics.maxDrawdown;
}

//+------------------------------------------------------------------+
//| Get Max Drawdown Percent                                       |
//+------------------------------------------------------------------+
double CTestingFramework::GetMaxDrawdownPercent()
{
   return m_metrics.maxDrawdownPercent;
}

//+------------------------------------------------------------------+
//| Get Total Trades                                               |
//+------------------------------------------------------------------+
int CTestingFramework::GetTotalTrades()
{
   return m_metrics.totalTrades;
}

//+------------------------------------------------------------------+
//| Boolean Status Methods                                         |
//+------------------------------------------------------------------+
bool CTestingFramework::IsBacktesting() { return m_isBacktesting; }
void CTestingFramework::SetBacktestingMode(bool enabled) { m_isBacktesting = enabled; }
void CTestingFramework::SetOptimizationMode(bool enabled) { m_isOptimization = enabled; }
void CTestingFramework::SetDetailedLogging(bool enabled) { m_detailedLogging = enabled; }
bool CTestingFramework::IsOptimization() { return m_isOptimization; }
double CTestingFramework::GetCurrentEquity() { return AccountInfoDouble(ACCOUNT_EQUITY); }
double CTestingFramework::GetCurrentBalance() { return AccountInfoDouble(ACCOUNT_BALANCE); }
datetime CTestingFramework::GetTestingStartTime() { return m_metrics.startTime; }
datetime CTestingFramework::GetTestingEndTime() { return m_metrics.endTime; }

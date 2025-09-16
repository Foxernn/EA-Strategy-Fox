//+------------------------------------------------------------------+
//|                                     GhostTradeReporter.mqh     |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Comprehensive ghost trade reporting and visualization system    |
//+------------------------------------------------------------------+

#ifndef GHOST_TRADE_REPORTER_MQH
#define GHOST_TRADE_REPORTER_MQH

#include "..\Data\GhostTradeData.mqh"
#include "..\Core\GhostTradeEngine.mqh"
#include "..\Analytics\GhostTradeAnalytics.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Report Type Enumeration                                         |
//+------------------------------------------------------------------+
enum ENUM_GHOST_REPORT_TYPE
{
    GHOST_REPORT_SUMMARY,        // Summary report
    GHOST_REPORT_DETAILED,       // Detailed trade-by-trade report
    GHOST_REPORT_PERFORMANCE,    // Performance analysis report
    GHOST_REPORT_COMPARISON,     // Ghost vs Real comparison
    GHOST_REPORT_VISUALIZATION   // Chart and graph data
};

//+------------------------------------------------------------------+
//| Report Configuration                                            |
//+------------------------------------------------------------------+
struct SGhostReportConfig
{
    bool                  enableHtmlOutput;
    bool                  enableCsvExport;
    bool                  enableChartGeneration;
    string                outputDirectory;
    int                   reportFrequency;    // Minutes
    bool                  autoGenerateReports;
    bool                  includeCharts;
    bool                  includeStatistics;
};

//+------------------------------------------------------------------+
//| Performance Summary Structure                                   |
//+------------------------------------------------------------------+
struct SGhostPerformanceSummary
{
    datetime              reportDate;
    int                   totalTrades;
    double                netProfit;
    double                grossProfit;
    double                grossLoss;
    double                winRate;
    double                profitFactor;
    double                averageWin;
    double                averageLoss;
    double                largestWin;
    double                largestLoss;
    double                maxDrawdown;
    double                recoveryFactor;
    double                sharpeRatio;
    double                calmarRatio;
};

//+------------------------------------------------------------------+
//| Ghost Trade Reporter Class                                      |
//+------------------------------------------------------------------+
class CGhostTradeReporter
{
private:
    CLogger*              m_logger;
    CGhostTradeEngine*    m_ghostEngine;
    CGhostTradeAnalytics* m_analytics;
    SGhostReportConfig    m_config;
    
    // Report generation state
    datetime              m_lastReportTime;
    int                   m_reportCounter;
    
public:
                         CGhostTradeReporter(CLogger* logger, CGhostTradeEngine* ghostEngine, 
                                           CGhostTradeAnalytics* analytics);
                        ~CGhostTradeReporter();
    
    bool                  Initialize();
    void                  UpdateReporting();
    
    // Report generation
    string                GenerateReport(ENUM_GHOST_REPORT_TYPE reportType);
    string                GenerateSummaryReport();
    string                GenerateDetailedReport();
    string                GeneratePerformanceReport();
    string                GenerateComparisonReport();
    
    // Export functions
    bool                  ExportToHtml(const string &content, const string &filename);
    bool                  ExportToCsv(const string &filename);
    bool                  ExportToFile(const string &content, const string &filename);
    
    // Visualization
    string                GenerateEquityCurveData();
    string                GenerateDrawdownChart();
    string                GenerateTradeDistribution();
    
    // Automatic reporting
    void                  CheckAutoReporting();
    bool                  ShouldGenerateReport();
    
    // Configuration
    void                  SetConfiguration(const SGhostReportConfig &config);
    SGhostReportConfig    GetConfiguration() const { return m_config; }
    
    // Utilities
    SGhostPerformanceSummary GetPerformanceSummary();
    string                FormatCurrency(double amount);
    string                FormatPercentage(double percentage);
    
private:
    void                  InitializeConfiguration();
    string                GenerateHtmlHeader(const string &title);
    string                GenerateHtmlFooter();
    string                GenerateHtmlTable(const string &data[][]);
    string                FormatTradeRow(const SGhostTrade &trade);
    void                  CreateOutputDirectory();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CGhostTradeReporter::CGhostTradeReporter(CLogger* logger, CGhostTradeEngine* ghostEngine, 
                                       CGhostTradeAnalytics* analytics)
{
    m_logger = logger;
    m_ghostEngine = ghostEngine;
    m_analytics = analytics;
    
    // Initialize state
    m_lastReportTime = 0;
    m_reportCounter = 0;
    
    InitializeConfiguration();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CGhostTradeReporter::~CGhostTradeReporter()
{
    // Cleanup if needed
}

//+------------------------------------------------------------------+
//| Initialize Reporter                                             |
//+------------------------------------------------------------------+
bool CGhostTradeReporter::Initialize()
{
    if(m_logger == NULL || m_ghostEngine == NULL)
    {
        Print("ERROR: Ghost Trade Reporter - Invalid dependencies");
        return false;
    }
    
    m_logger.Info("Initializing Ghost Trade Reporter...");
    
    // Create output directory
    CreateOutputDirectory();
    
    // Reset counters
    m_lastReportTime = 0;
    m_reportCounter = 0;
    
    m_logger.Info(StringFormat("Ghost Trade Reporter initialized - Output: %s, Auto: %s",
                              m_config.outputDirectory, m_config.autoGenerateReports ? "ON" : "OFF"));
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CGhostTradeReporter::InitializeConfiguration()
{
    m_config.enableHtmlOutput = true;
    m_config.enableCsvExport = true;
    m_config.enableChartGeneration = false; // Advanced feature
    m_config.outputDirectory = "Reports\\GhostTrades\\";
    m_config.reportFrequency = 60; // Every hour
    m_config.autoGenerateReports = true;
    m_config.includeCharts = false;
    m_config.includeStatistics = true;
}

//+------------------------------------------------------------------+
//| Update Reporting                                               |
//+------------------------------------------------------------------+
void CGhostTradeReporter::UpdateReporting()
{
    // Check for automatic report generation
    if(m_config.autoGenerateReports)
    {
        CheckAutoReporting();
    }
}

//+------------------------------------------------------------------+
//| Generate Summary Report                                        |
//+------------------------------------------------------------------+
string CGhostTradeReporter::GenerateSummaryReport()
{
    string report = "";
    
    if(m_config.enableHtmlOutput)
    {
        report += GenerateHtmlHeader("Ghost Trade Summary Report");
    }
    
    report += "=== GHOST TRADE SUMMARY REPORT ===\n";
    report += StringFormat("Generated: %s\n\n", TimeToString(TimeCurrent()));
    
    if(m_ghostEngine != NULL)
    {
        SGhostTradeStats stats = m_ghostEngine.GetStatistics();
        
        report += "TRADING STATISTICS:\n";
        report += StringFormat("Total Trades: %d\n", stats.totalTrades);
        report += StringFormat("Winning Trades: %d\n", stats.winningTrades);
        report += StringFormat("Losing Trades: %d\n", stats.losingTrades);
        report += StringFormat("Win Rate: %s\n", FormatPercentage(stats.winRate));
        report += StringFormat("Net Profit: %s\n", FormatCurrency(stats.netProfit));
        report += StringFormat("Profit Factor: %.2f\n", stats.profitFactor);
        report += StringFormat("Average Win: %s\n", FormatCurrency(stats.averageWin));
        report += StringFormat("Average Loss: %s\n", FormatCurrency(stats.averageLoss));
        report += StringFormat("Largest Win: %s\n", FormatCurrency(stats.largestWin));
        report += StringFormat("Largest Loss: %s\n", FormatCurrency(stats.largestLoss));
        report += "\n";
        
        // Active trades summary
        int activeTrades = m_ghostEngine.GetActiveTradesCount();
        report += StringFormat("Active Trades: %d\n", activeTrades);
        
        SGhostTradeConfig config = m_ghostEngine.GetConfiguration();
        report += StringFormat("Max Trades: %d\n", config.maxGhostTrades);
        report += StringFormat("Utilization: %s\n", FormatPercentage((double)activeTrades / config.maxGhostTrades * 100.0));
    }
    
    if(m_config.enableHtmlOutput)
    {
        report += GenerateHtmlFooter();
    }
    
    return report;
}

//+------------------------------------------------------------------+
//| Get Performance Summary                                        |
//+------------------------------------------------------------------+
SGhostPerformanceSummary CGhostTradeReporter::GetPerformanceSummary()
{
    SGhostPerformanceSummary summary;
    ZeroMemory(summary);
    
    summary.reportDate = TimeCurrent();
    
    if(m_ghostEngine != NULL)
    {
        SGhostTradeStats stats = m_ghostEngine.GetStatistics();
        
        summary.totalTrades = stats.totalTrades;
        summary.netProfit = stats.netProfit;
        summary.grossProfit = stats.totalProfit;
        summary.grossLoss = stats.totalLoss;
        summary.winRate = stats.winRate;
        summary.profitFactor = stats.profitFactor;
        summary.averageWin = stats.averageWin;
        summary.averageLoss = stats.averageLoss;
        summary.largestWin = stats.largestWin;
        summary.largestLoss = stats.largestLoss;
        summary.maxDrawdown = stats.maxDrawdown;
        
        // Calculate additional metrics
        if(summary.maxDrawdown > 0)
        {
            summary.recoveryFactor = summary.netProfit / summary.maxDrawdown;
        }
        
        // Simplified Sharpe and Calmar ratios
        summary.sharpeRatio = 0.0; // Would need returns data
        summary.calmarRatio = 0.0; // Would need returns data
    }
    
    return summary;
}

//+------------------------------------------------------------------+
//| Format Currency                                                |
//+------------------------------------------------------------------+
string CGhostTradeReporter::FormatCurrency(double amount)
{
    return StringFormat("$%.2f", amount);
}

//+------------------------------------------------------------------+
//| Format Percentage                                              |
//+------------------------------------------------------------------+
string CGhostTradeReporter::FormatPercentage(double percentage)
{
    return StringFormat("%.1f%%", percentage);
}

//+------------------------------------------------------------------+
//| Generate HTML Header                                           |
//+------------------------------------------------------------------+
string CGhostTradeReporter::GenerateHtmlHeader(const string &title)
{
    string header = "<!DOCTYPE html>\n<html>\n<head>\n";
    header += StringFormat("<title>%s</title>\n", title);
    header += "<style>\n";
    header += "body { font-family: Arial, sans-serif; margin: 20px; }\n";
    header += "table { border-collapse: collapse; width: 100%; }\n";
    header += "th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }\n";
    header += "th { background-color: #f2f2f2; }\n";
    header += ".positive { color: green; }\n";
    header += ".negative { color: red; }\n";
    header += "</style>\n</head>\n<body>\n";
    
    return header;
}

//+------------------------------------------------------------------+
//| Generate HTML Footer                                           |
//+------------------------------------------------------------------+
string CGhostTradeReporter::GenerateHtmlFooter()
{
    return "\n</body>\n</html>";
}

//+------------------------------------------------------------------+
//| Create Output Directory                                        |
//+------------------------------------------------------------------+
void CGhostTradeReporter::CreateOutputDirectory()
{
    // This would create the output directory
    // For now, just log the intention
    m_logger.Debug(StringFormat("Output directory: %s", m_config.outputDirectory));
}

//+------------------------------------------------------------------+
//| Check Auto Reporting                                          |
//+------------------------------------------------------------------+
void CGhostTradeReporter::CheckAutoReporting()
{
    if(ShouldGenerateReport())
    {
        string report = GenerateSummaryReport();
        
        // Export to file
        string filename = StringFormat("GhostTradeSummary_%d.html", m_reportCounter++);
        ExportToFile(report, filename);
        
        m_lastReportTime = TimeCurrent();
        m_logger.Info(StringFormat("Auto-generated ghost trade report: %s", filename));
    }
}

//+------------------------------------------------------------------+
//| Should Generate Report                                         |
//+------------------------------------------------------------------+
bool CGhostTradeReporter::ShouldGenerateReport()
{
    datetime currentTime = TimeCurrent();
    
    // Check frequency
    if(currentTime - m_lastReportTime < m_config.reportFrequency * 60)
        return false;
    
    // Check if we have any data
    if(m_ghostEngine == NULL)
        return false;
    
    SGhostTradeStats stats = m_ghostEngine.GetStatistics();
    if(stats.totalTrades == 0)
        return false;
    
    return true;
}

//+------------------------------------------------------------------+
//| Export To File                                                |
//+------------------------------------------------------------------+
bool CGhostTradeReporter::ExportToFile(const string &content, const string &filename)
{
    // This would export to file
    // For now, just log the content
    m_logger.Info(StringFormat("Exporting report to: %s", filename));
    m_logger.Debug("Report content:\n" + content);
    
    return true;
}

#endif // GHOST_TRADE_REPORTER_MQH
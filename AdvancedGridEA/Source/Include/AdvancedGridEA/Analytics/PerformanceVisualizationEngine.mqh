//+------------------------------------------------------------------+
//|                         PerformanceVisualizationEngine.mqh     |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Performance visualization engine with charts and graphs        |
//+------------------------------------------------------------------+

#ifndef PERFORMANCE_VISUALIZATION_ENGINE_MQH
#define PERFORMANCE_VISUALIZATION_ENGINE_MQH

#include "..\Data\VisualizationData.mqh"
#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Performance Visualization Engine Class                         |
//+------------------------------------------------------------------+
class CPerformanceVisualizationEngine
{
private:
    CLogger*              m_logger;
    SVisualizationConfig  m_config;
    SVisualizationStatistics m_statistics;
    
    // Visualization components
    SEquityCurveVisualization m_equityCurve;
    SDrawdownVisualization m_drawdownChart;
    SPerformanceDistribution m_distributionChart;
    STradeAnalysisVisualization m_tradeAnalysis;
    SRiskMetricsVisualization m_riskMetrics;
    
    // Chart management
    string                m_chartObjects[];
    int                   m_chartCount;
    
public:
                         CPerformanceVisualizationEngine(CLogger* logger);
                        ~CPerformanceVisualizationEngine();
    
    bool                  Initialize();
    void                  UpdateVisualization();
    
    // Main visualization methods
    void                  CreateAllCharts();
    void                  UpdateAllCharts();
    void                  RefreshCharts();
    void                  ClearAllCharts();
    
    // Equity curve visualization
    void                  CreateEquityCurveChart();
    void                  UpdateEquityCurveChart();
    void                  AddEquityPoint(datetime time, double equity, double balance);
    void                  AddTradeMarker(datetime time, double price, bool isWin, double profit);
    
    // Drawdown visualization
    void                  CreateDrawdownChart();
    void                  UpdateDrawdownChart();
    void                  AddDrawdownPoint(datetime time, double drawdown);
    void                  MarkDrawdownPeriod(datetime start, datetime end, double maxDD);
    
    // Distribution visualization
    void                  CreateDistributionChart();
    void                  UpdateDistributionChart();
    void                  CalculateReturnDistribution();
    void                  AddStatisticalOverlays();
    
    // Trade analysis visualization
    void                  CreateTradeAnalysisChart();
    void                  UpdateTradeAnalysisChart();
    void                  CreateTradeScatterPlot();
    void                  CreateQualityDistribution();
    void                  CreatePerformanceByTime();
    
    // Risk metrics visualization
    void                  CreateRiskMetricsChart();
    void                  UpdateRiskMetricsChart();
    void                  CreateRiskReturnScatter();
    void                  CreateRollingMetrics();
    void                  CreateCorrelationHeatmap();
    
    // Chart utilities
    void                  CreateChart(SChartConfig &config, const string &objectName);
    void                  UpdateChart(const string &objectName, const SChartSeries &series);
    void                  DrawLine(const string &objectName, const SChartSeries &series);
    void                  DrawArea(const string &objectName, const SChartSeries &series);
    void                  DrawBars(const string &objectName, const SChartSeries &series);
    void                  DrawScatter(const string &objectName, const SChartSeries &series);
    
    // Data management
    void                  AddDataPoint(SChartSeries &series, datetime time, double value);
    void                  CompressData(SChartSeries &series);
    void                  ValidateDataRange(SChartSeries &series);
    
    // Export functionality
    bool                  ExportChart(const string &chartName, const string &filename, const string &format);
    bool                  ExportAllCharts();
    string                GenerateHTMLReport();
    
    // Configuration and styling
    void                  SetChartStyle(SChartConfig &config, const SChartStyle &style);
    void                  ApplyTheme(const string &themeName);
    void                  SetChartDimensions(SChartConfig &config, int width, int height);
    
    // Getters
    SVisualizationStatistics GetStatistics() const { return m_statistics; }
    SEquityCurveVisualization GetEquityCurve() const { return m_equityCurve; }
    SDrawdownVisualization GetDrawdownChart() const { return m_drawdownChart; }
    
    // Configuration
    void                  SetConfiguration(const SVisualizationConfig &config);
    SVisualizationConfig  GetConfiguration() const { return m_config; }
    
private:
    void                  InitializeConfiguration();
    void                  InitializeChartStyles();
    void                  InitializeVisualizationComponents();
    
    // Chart creation helpers
    string                GenerateObjectName(const string &prefix);
    void                  SetupChartAxes(SChartConfig &config);
    void                  AddChartLegend(const string &objectName, const SChartSeries &series);
    void                  AddChartTitle(const string &objectName, const string &title);
    
    // Data processing
    void                  ProcessEquityData();
    void                  ProcessDrawdownData();
    void                  ProcessTradeData();
    void                  ProcessRiskData();
    
    // Statistical calculations
    void                  CalculateMovingAverages(SChartSeries &series, int period);
    void                  CalculateVolatilityBands(SChartSeries &series, double multiplier);
    void                  CalculateTrendLines(SChartSeries &series);
    
    // Utility methods
    color                 GetColorByValue(double value, double min, double max);
    string                FormatValue(double value, int decimals);
    string                FormatTime(datetime time);
    void                  UpdateStatistics();
    void                  LogVisualizationUpdate(const string &chartName);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CPerformanceVisualizationEngine::CPerformanceVisualizationEngine(CLogger* logger)
{
    m_logger = logger;
    m_chartCount = 0;
    
    // Initialize arrays
    ArrayResize(m_chartObjects, 0);
    
    // Initialize structures
    ZeroMemory(m_statistics);
    ZeroMemory(m_equityCurve);
    ZeroMemory(m_drawdownChart);
    ZeroMemory(m_distributionChart);
    ZeroMemory(m_tradeAnalysis);
    ZeroMemory(m_riskMetrics);
    
    InitializeConfiguration();
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CPerformanceVisualizationEngine::~CPerformanceVisualizationEngine()
{
    ClearAllCharts();
    ArrayFree(m_chartObjects);
}

//+------------------------------------------------------------------+
//| Initialize Engine                                              |
//+------------------------------------------------------------------+
bool CPerformanceVisualizationEngine::Initialize()
{
    if(m_logger == NULL)
    {
        Print("ERROR: Performance Visualization Engine - Invalid logger");
        return false;
    }
    
    m_logger.Info("Initializing Performance Visualization Engine...");
    
    // Initialize chart styles
    InitializeChartStyles();
    
    // Initialize visualization components
    InitializeVisualizationComponents();
    
    // Create initial charts if enabled
    if(m_config.enableVisualization)
    {
        CreateAllCharts();
    }
    
    // Reset statistics
    ZeroMemory(m_statistics);
    m_statistics.firstVisualization = TimeCurrent();
    m_statistics.lastUpdate = TimeCurrent();
    
    m_logger.Info(StringFormat("Performance Visualization Engine initialized - Charts enabled: %s",
                              m_config.enableVisualization ? "YES" : "NO"));
    
    return true;
}

//+------------------------------------------------------------------+
//| Initialize Configuration                                        |
//+------------------------------------------------------------------+
void CPerformanceVisualizationEngine::InitializeConfiguration()
{
    m_config.enableVisualization = true;
    m_config.enableRealTimeUpdates = true;
    
    // Chart settings
    m_config.enableEquityCurve = true;
    m_config.enableDrawdownChart = true;
    m_config.enableDistributionChart = true;
    m_config.enableTradeAnalysis = true;
    m_config.enableRiskMetrics = true;
    
    // Update frequency
    m_config.updateIntervalSeconds = 60; // 1 minute
    m_config.updateOnTrade = true;
    m_config.updateOnNewBar = true;
    
    // Export settings
    m_config.enableExport = true;
    m_config.exportFormat = "PNG";
    m_config.exportDirectory = "Charts\\";
    m_config.autoExport = false;
    m_config.exportIntervalHours = 24;
    
    // Performance settings
    m_config.maxDataPoints = 1000;
    m_config.enableDataCompression = true;
    m_config.useApproximation = false;
    
    // Display settings
    m_config.defaultWidth = 800;
    m_config.defaultHeight = 400;
    
    // Interactive features
    m_config.enableTooltips = true;
    m_config.enableZoom = true;
    m_config.enableCrosshair = true;
    m_config.enableDataLabels = false;
}

//+------------------------------------------------------------------+
//| Initialize Chart Styles                                        |
//+------------------------------------------------------------------+
void CPerformanceVisualizationEngine::InitializeChartStyles()
{
    // Default professional style
    m_config.defaultStyle.backgroundColor = clrWhite;
    m_config.defaultStyle.gridColor = clrLightGray;
    m_config.defaultStyle.axisColor = clrBlack;
    m_config.defaultStyle.textColor = clrBlack;
    m_config.defaultStyle.primaryLineColor = clrBlue;
    m_config.defaultStyle.secondaryLineColor = clrRed;
    m_config.defaultStyle.positiveColor = clrGreen;
    m_config.defaultStyle.negativeColor = clrRed;
    m_config.defaultStyle.neutralColor = clrGray;
    
    // Line styles
    m_config.defaultStyle.lineWidth = 2;
    m_config.defaultStyle.lineStyle = STYLE_SOLID;
    m_config.defaultStyle.showPoints = false;
    m_config.defaultStyle.pointSize = 3;
    
    // Grid and axes
    m_config.defaultStyle.showGrid = true;
    m_config.defaultStyle.showXAxis = true;
    m_config.defaultStyle.showYAxis = true;
    m_config.defaultStyle.showLegend = true;
    
    // Fonts
    m_config.defaultStyle.fontName = "Arial";
    m_config.defaultStyle.fontSize = 9;
    m_config.defaultStyle.titleFontSize = 12;
    m_config.defaultStyle.labelFontSize = 8;
}

//+------------------------------------------------------------------+
//| Update Visualization                                           |
//+------------------------------------------------------------------+
void CPerformanceVisualizationEngine::UpdateVisualization()
{
    if(!m_config.enableVisualization)
        return;
    
    static datetime lastUpdate = 0;
    datetime currentTime = TimeCurrent();
    
    // Check update frequency
    if(currentTime - lastUpdate < m_config.updateIntervalSeconds)
        return;
    
    // Update all charts
    UpdateAllCharts();
    
    // Update statistics
    UpdateStatistics();
    
    lastUpdate = currentTime;
    
    m_logger.Debug("Performance visualization updated");
}

//+------------------------------------------------------------------+
//| Create All Charts                                             |
//+------------------------------------------------------------------+
void CPerformanceVisualizationEngine::CreateAllCharts()
{
    if(m_config.enableEquityCurve)
        CreateEquityCurveChart();
    
    if(m_config.enableDrawdownChart)
        CreateDrawdownChart();
    
    if(m_config.enableDistributionChart)
        CreateDistributionChart();
    
    if(m_config.enableTradeAnalysis)
        CreateTradeAnalysisChart();
    
    if(m_config.enableRiskMetrics)
        CreateRiskMetricsChart();
    
    m_statistics.totalCharts = m_chartCount;
    m_statistics.activeCharts = m_chartCount;
}

//+------------------------------------------------------------------+
//| Create Equity Curve Chart                                     |
//+------------------------------------------------------------------+
void CPerformanceVisualizationEngine::CreateEquityCurveChart()
{
    // Configure equity curve chart
    m_equityCurve.config.title = "Equity Curve";
    m_equityCurve.config.subtitle = "Account Performance Over Time";
    m_equityCurve.config.xAxisLabel = "Time";
    m_equityCurve.config.yAxisLabel = "Account Value";
    m_equityCurve.config.width = m_config.defaultWidth;
    m_equityCurve.config.height = m_config.defaultHeight;
    m_equityCurve.config.x = 10;
    m_equityCurve.config.y = 30;
    m_equityCurve.config.autoTimeRange = true;
    m_equityCurve.config.autoValueRange = true;
    m_equityCurve.config.showTitle = true;
    m_equityCurve.config.showLegend = true;
    m_equityCurve.config.style = m_config.defaultStyle;
    
    // Initialize equity series
    m_equityCurve.equitySeries.name = "Equity";
    m_equityCurve.equitySeries.type = CHART_TYPE_LINE;
    m_equityCurve.equitySeries.seriesColor = clrBlue;
    m_equityCurve.equitySeries.lineWidth = 2;
    m_equityCurve.equitySeries.isVisible = true;
    m_equityCurve.equitySeries.showInLegend = true;
    
    // Initialize balance series
    m_equityCurve.balanceSeries.name = "Balance";
    m_equityCurve.balanceSeries.type = CHART_TYPE_LINE;
    m_equityCurve.balanceSeries.seriesColor = clrGreen;
    m_equityCurve.balanceSeries.lineWidth = 1;
    m_equityCurve.balanceSeries.isVisible = true;
    m_equityCurve.balanceSeries.showInLegend = true;
    
    // Create chart object
    string objectName = GenerateObjectName("EquityCurve");
    CreateChart(m_equityCurve.config, objectName);
    
    m_equityCurve.lastUpdate = TimeCurrent();
    
    m_logger.Info("Equity curve chart created");
}

//+------------------------------------------------------------------+
//| Create Drawdown Chart                                         |
//+------------------------------------------------------------------+
void CPerformanceVisualizationEngine::CreateDrawdownChart()
{
    // Configure drawdown chart
    m_drawdownChart.config.title = "Drawdown Analysis";
    m_drawdownChart.config.subtitle = "Account Drawdown Over Time";
    m_drawdownChart.config.xAxisLabel = "Time";
    m_drawdownChart.config.yAxisLabel = "Drawdown %";
    m_drawdownChart.config.width = m_config.defaultWidth;
    m_drawdownChart.config.height = 300;
    m_drawdownChart.config.x = 10;
    m_drawdownChart.config.y = 450;
    m_drawdownChart.config.autoTimeRange = true;
    m_drawdownChart.config.autoValueRange = false;
    m_drawdownChart.config.minValue = -50.0; // -50% max drawdown display
    m_drawdownChart.config.maxValue = 0.0;
    m_drawdownChart.config.showTitle = true;
    m_drawdownChart.config.showLegend = true;
    m_drawdownChart.config.style = m_config.defaultStyle;
    
    // Initialize drawdown series
    m_drawdownChart.drawdownSeries.name = "Drawdown";
    m_drawdownChart.drawdownSeries.type = CHART_TYPE_AREA;
    m_drawdownChart.drawdownSeries.seriesColor = clrRed;
    m_drawdownChart.drawdownSeries.lineWidth = 1;
    m_drawdownChart.drawdownSeries.isVisible = true;
    m_drawdownChart.drawdownSeries.showInLegend = true;
    
    // Set risk levels
    m_drawdownChart.warningLevel = -5.0;  // 5% warning
    m_drawdownChart.dangerLevel = -10.0;  // 10% danger
    m_drawdownChart.criticalLevel = -20.0; // 20% critical
    
    // Create chart object
    string objectName = GenerateObjectName("DrawdownChart");
    CreateChart(m_drawdownChart.config, objectName);
    
    m_drawdownChart.lastUpdate = TimeCurrent();
    
    m_logger.Info("Drawdown chart created");
}

//+------------------------------------------------------------------+
//| Update Equity Curve Chart                                     |
//+------------------------------------------------------------------+
void CPerformanceVisualizationEngine::UpdateEquityCurveChart()
{
    // Get current account data
    double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);
    double currentBalance = AccountInfoDouble(ACCOUNT_BALANCE);
    datetime currentTime = TimeCurrent();
    
    // Add data points
    AddEquityPoint(currentTime, currentEquity, currentBalance);
    
    // Update chart display
    string objectName = "EquityCurve_" + IntegerToString(m_chartCount);
    UpdateChart(objectName, m_equityCurve.equitySeries);
    
    m_equityCurve.lastUpdate = currentTime;
    
    LogVisualizationUpdate("Equity Curve");
}

//+------------------------------------------------------------------+
//| Add Equity Point                                              |
//+------------------------------------------------------------------+
void CPerformanceVisualizationEngine::AddEquityPoint(datetime time, double equity, double balance)
{
    // Add to equity series
    AddDataPoint(m_equityCurve.equitySeries, time, equity);
    
    // Add to balance series
    AddDataPoint(m_equityCurve.balanceSeries, time, balance);
    
    // Compress data if needed
    if(m_config.enableDataCompression && m_equityCurve.equitySeries.dataCount > m_config.maxDataPoints)
    {
        CompressData(m_equityCurve.equitySeries);
        CompressData(m_equityCurve.balanceSeries);
    }
}

//+------------------------------------------------------------------+
//| Add Data Point                                                |
//+------------------------------------------------------------------+
void CPerformanceVisualizationEngine::AddDataPoint(SChartSeries &series, datetime time, double value)
{
    if(series.dataCount >= 1000)
    {
        // Shift data left
        for(int i = 0; i < 999; i++)
        {
            series.dataPoints[i] = series.dataPoints[i + 1];
        }
        series.dataCount = 999;
    }
    
    // Add new point
    SChartDataPoint point;
    ZeroMemory(point);
    point.time = time;
    point.value = value;
    point.pointColor = series.seriesColor;
    
    series.dataPoints[series.dataCount] = point;
    series.dataCount++;
    
    // Update statistics
    if(series.dataCount == 1)
    {
        series.minValue = value;
        series.maxValue = value;
        series.averageValue = value;
    }
    else
    {
        if(value < series.minValue) series.minValue = value;
        if(value > series.maxValue) series.maxValue = value;
        
        // Update average (simplified)
        series.averageValue = (series.averageValue * (series.dataCount - 1) + value) / series.dataCount;
    }
    
    series.lastValue = value;
    series.lastUpdate = time;
}

//+------------------------------------------------------------------+
//| Generate Object Name                                          |
//+------------------------------------------------------------------+
string CPerformanceVisualizationEngine::GenerateObjectName(const string &prefix)
{
    m_chartCount++;
    string objectName = prefix + "_" + IntegerToString(m_chartCount);
    
    // Add to chart objects array
    int newSize = ArraySize(m_chartObjects) + 1;
    ArrayResize(m_chartObjects, newSize);
    m_chartObjects[newSize - 1] = objectName;
    
    return objectName;
}

//+------------------------------------------------------------------+
//| Create Chart                                                  |
//+------------------------------------------------------------------+
void CPerformanceVisualizationEngine::CreateChart(SChartConfig &config, const string &objectName)
{
    // This would create actual chart objects using MetaTrader's graphic functions
    // For now, just log the chart creation
    m_logger.Debug(StringFormat("Creating chart: %s [%dx%d] at (%d,%d)", 
                                objectName, config.width, config.height, config.x, config.y));
    
    // In a real implementation, you would:
    // 1. Create rectangle object for chart background
    // 2. Create text objects for title and labels
    // 3. Create line objects for axes and grid
    // 4. Set up coordinate system for data plotting
}

//+------------------------------------------------------------------+
//| Update Chart                                                  |
//+------------------------------------------------------------------+
void CPerformanceVisualizationEngine::UpdateChart(const string &objectName, const SChartSeries &series)
{
    // This would update the actual chart display
    // For now, just log the update
    m_logger.Debug(StringFormat("Updating chart: %s with %d data points", objectName, series.dataCount));
    
    // In a real implementation, you would:
    // 1. Clear existing data lines
    // 2. Plot new data points
    // 3. Update axes ranges
    // 4. Refresh chart display
}

//+------------------------------------------------------------------+
//| Clear All Charts                                              |
//+------------------------------------------------------------------+
void CPerformanceVisualizationEngine::ClearAllCharts()
{
    // Remove all chart objects
    for(int i = 0; i < ArraySize(m_chartObjects); i++)
    {
        ObjectDelete(0, m_chartObjects[i]);
    }
    
    ArrayResize(m_chartObjects, 0);
    m_chartCount = 0;
    
    m_logger.Info("All charts cleared");
}

//+------------------------------------------------------------------+
//| Update Statistics                                             |
//+------------------------------------------------------------------+
void CPerformanceVisualizationEngine::UpdateStatistics()
{
    m_statistics.lastUpdate = TimeCurrent();
    m_statistics.activeCharts = m_chartCount;
    
    // Calculate total data points
    m_statistics.totalDataPoints = m_equityCurve.equitySeries.dataCount +
                                  m_equityCurve.balanceSeries.dataCount +
                                  m_drawdownChart.drawdownSeries.dataCount;
    
    // Update compression ratio
    if(m_statistics.totalDataPoints > 0)
    {
        m_statistics.compressionRatio = (double)m_statistics.compressedDataPoints / m_statistics.totalDataPoints;
    }
}

//+------------------------------------------------------------------+
//| Log Visualization Update                                      |
//+------------------------------------------------------------------+
void CPerformanceVisualizationEngine::LogVisualizationUpdate(const string &chartName)
{
    if(m_logger != NULL)
    {
        m_logger.Debug(StringFormat("Visualization updated: %s", chartName));
    }
}

//+------------------------------------------------------------------+
//| Set Configuration                                             |
//+------------------------------------------------------------------+
void CPerformanceVisualizationEngine::SetConfiguration(const SVisualizationConfig &config)
{
    m_config = config;
    if(m_logger != NULL)
        m_logger.Info("Performance visualization configuration updated");
}

#endif // PERFORMANCE_VISUALIZATION_ENGINE_MQH
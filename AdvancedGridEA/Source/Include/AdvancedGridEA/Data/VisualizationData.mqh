//+------------------------------------------------------------------+
//|                                    VisualizationData.mqh       |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Performance visualization data structures and definitions       |
//+------------------------------------------------------------------+

#ifndef VISUALIZATION_DATA_MQH
#define VISUALIZATION_DATA_MQH

//+------------------------------------------------------------------+
//| Chart Type Enumeration                                         |
//+------------------------------------------------------------------+
enum ENUM_CHART_TYPE
{
    CHART_TYPE_LINE,            // Line chart
    CHART_TYPE_AREA,            // Area chart
    CHART_TYPE_BAR,             // Bar chart
    CHART_TYPE_CANDLESTICK,     // Candlestick chart
    CHART_TYPE_SCATTER,         // Scatter plot
    CHART_TYPE_HISTOGRAM,       // Histogram
    CHART_TYPE_PIE,             // Pie chart
    CHART_TYPE_HEATMAP          // Heat map
};

//+------------------------------------------------------------------+
//| Chart Style Configuration                                       |
//+------------------------------------------------------------------+
struct SChartStyle
{
    // Colors
    color                 backgroundColor;
    color                 gridColor;
    color                 axisColor;
    color                 textColor;
    color                 primaryLineColor;
    color                 secondaryLineColor;
    color                 positiveColor;
    color                 negativeColor;
    color                 neutralColor;
    
    // Line styles
    int                   lineWidth;
    int                   lineStyle;
    bool                  showPoints;
    int                   pointSize;
    
    // Grid and axes
    bool                  showGrid;
    bool                  showXAxis;
    bool                  showYAxis;
    bool                  showLegend;
    
    // Fonts
    string                fontName;
    int                   fontSize;
    int                   titleFontSize;
    int                   labelFontSize;
};

//+------------------------------------------------------------------+
//| Chart Data Point                                               |
//+------------------------------------------------------------------+
struct SChartDataPoint
{
    datetime              time;
    double                value;
    double                high;
    double                low;
    double                open;
    double                close;
    double                volume;
    color                 pointColor;
    string                label;
    bool                  isHighlight;
};

//+------------------------------------------------------------------+
//| Chart Series                                                   |
//+------------------------------------------------------------------+
struct SChartSeries
{
    string                name;
    string                description;
    ENUM_CHART_TYPE      type;
    color                 seriesColor;
    int                   lineWidth;
    bool                  isVisible;
    bool                  showInLegend;
    
    // Data points
    SChartDataPoint      dataPoints[1000];
    int                   dataCount;
    
    // Statistics
    double                minValue;
    double                maxValue;
    double                averageValue;
    double                lastValue;
    
    datetime              lastUpdate;
};

//+------------------------------------------------------------------+
//| Chart Configuration                                            |
//+------------------------------------------------------------------+
struct SChartConfig
{
    string                title;
    string                subtitle;
    string                xAxisLabel;
    string                yAxisLabel;
    
    // Dimensions
    int                   width;
    int                   height;
    int                   x;
    int                   y;
    
    // Time range
    datetime              startTime;
    datetime              endTime;
    bool                  autoTimeRange;
    
    // Value range
    double                minValue;
    double                maxValue;
    bool                  autoValueRange;
    
    // Display options
    bool                  showTitle;
    bool                  showSubtitle;
    bool                  showLegend;
    bool                  showTooltips;
    bool                  enableZoom;
    bool                  enablePan;
    
    // Update settings
    bool                  autoUpdate;
    int                   updateIntervalSeconds;
    
    SChartStyle          style;
};

//+------------------------------------------------------------------+
//| Equity Curve Visualization                                     |
//+------------------------------------------------------------------+
struct SEquityCurveVisualization
{
    // Main equity series
    SChartSeries         equitySeries;
    SChartSeries         balanceSeries;
    SChartSeries         drawdownSeries;
    
    // Benchmark comparison
    SChartSeries         benchmarkSeries;
    bool                  showBenchmark;
    
    // Performance zones
    SChartDataPoint      performanceZones[100];
    int                   zoneCount;
    
    // Annotations
    SChartDataPoint      tradeMarkers[500];
    int                   markerCount;
    
    // Statistics overlay
    bool                  showStatistics;
    bool                  showDrawdownFill;
    bool                  showPerformanceZones;
    
    SChartConfig         config;
    datetime              lastUpdate;
};

//+------------------------------------------------------------------+
//| Drawdown Visualization                                         |
//+------------------------------------------------------------------+
struct SDrawdownVisualization
{
    // Drawdown series
    SChartSeries         drawdownSeries;
    SChartSeries         underwaterSeries;
    
    // Drawdown periods
    SChartDataPoint      drawdownPeriods[50];
    int                   periodCount;
    
    // Recovery analysis
    SChartSeries         recoverySeries;
    bool                  showRecoveryTime;
    
    // Risk levels
    double                warningLevel;
    double                dangerLevel;
    double                criticalLevel;
    
    SChartConfig         config;
    datetime              lastUpdate;
};

//+------------------------------------------------------------------+
//| Performance Distribution                                       |
//+------------------------------------------------------------------+
struct SPerformanceDistribution
{
    // Return distribution
    double                returnBins[50];
    int                   returnCounts[50];
    int                   binCount;
    
    // Statistical overlays
    double                meanReturn;
    double                medianReturn;
    double                standardDeviation;
    double                skewness;
    double                kurtosis;
    
    // Risk metrics
    double                var95;
    double                var99;
    double                expectedShortfall;
    
    // Visualization settings
    bool                  showNormalCurve;
    bool                  showStatistics;
    bool                  showRiskMetrics;
    
    SChartConfig         config;
    datetime              lastUpdate;
};

//+------------------------------------------------------------------+
//| Trade Analysis Visualization                                   |
//+------------------------------------------------------------------+
struct STradeAnalysisVisualization
{
    // Trade scatter plot
    SChartSeries         tradeProfitSeries;
    SChartSeries         tradeDurationSeries;
    
    // Quality distribution
    int                   qualityDistribution[5]; // Excellent, Good, Average, Poor, Terrible
    string                qualityLabels[5];
    
    // Entry/Exit analysis
    SChartSeries         entryQualitySeries;
    SChartSeries         exitQualitySeries;
    
    // Performance by time
    SChartSeries         hourlyPerformance[24];
    SChartSeries         dailyPerformance[7];
    SChartSeries         monthlyPerformance[12];
    
    SChartConfig         config;
    datetime              lastUpdate;
};

//+------------------------------------------------------------------+
//| Risk Metrics Visualization                                     |
//+------------------------------------------------------------------+
struct SRiskMetricsVisualization
{
    // Risk-return scatter
    SChartSeries         riskReturnSeries;
    
    // Rolling metrics
    SChartSeries         rollingSharpe;
    SChartSeries         rollingSortino;
    SChartSeries         rollingCalmar;
    
    // Risk decomposition
    SChartSeries         systematicRisk;
    SChartSeries         specificRisk;
    SChartSeries         totalRisk;
    
    // Correlation matrix
    double                correlationMatrix[10][10];
    string                assetNames[10];
    int                   assetCount;
    
    SChartConfig         config;
    datetime              lastUpdate;
};

//+------------------------------------------------------------------+
//| Visualization Engine Configuration                             |
//+------------------------------------------------------------------+
struct SVisualizationConfig
{
    bool                  enableVisualization;
    bool                  enableRealTimeUpdates;
    
    // Chart settings
    bool                  enableEquityCurve;
    bool                  enableDrawdownChart;
    bool                  enableDistributionChart;
    bool                  enableTradeAnalysis;
    bool                  enableRiskMetrics;
    
    // Update frequency
    int                   updateIntervalSeconds;
    bool                  updateOnTrade;
    bool                  updateOnNewBar;
    
    // Export settings
    bool                  enableExport;
    string                exportFormat;        // PNG, SVG, HTML
    string                exportDirectory;
    bool                  autoExport;
    int                   exportIntervalHours;
    
    // Performance settings
    int                   maxDataPoints;
    bool                  enableDataCompression;
    bool                  useApproximation;
    
    // Display settings
    int                   defaultWidth;
    int                   defaultHeight;
    SChartStyle          defaultStyle;
    
    // Interactive features
    bool                  enableTooltips;
    bool                  enableZoom;
    bool                  enableCrosshair;
    bool                  enableDataLabels;
};

//+------------------------------------------------------------------+
//| Visualization Statistics                                       |
//+------------------------------------------------------------------+
struct SVisualizationStatistics
{
    // Chart statistics
    int                   totalCharts;
    int                   activeCharts;
    int                   updatedCharts;
    
    // Data statistics
    int                   totalDataPoints;
    int                   compressedDataPoints;
    double                compressionRatio;
    
    // Performance statistics
    double                averageUpdateTime;
    double                maxUpdateTime;
    int                   updateErrors;
    
    // Export statistics
    int                   chartsExported;
    int                   exportErrors;
    datetime              lastExport;
    
    datetime              lastUpdate;
    datetime              firstVisualization;
};

#endif // VISUALIZATION_DATA_MQH
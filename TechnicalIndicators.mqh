//+------------------------------------------------------------------+
//|                                           TechnicalIndicators.mqh |
//|                                    Technical Indicator Integration System |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

/**
 * @file TechnicalIndicators.mqh
 * @brief Technical indicator integration system for EA Strategy Fox
 * 
 * This module provides comprehensive technical indicator functionality including:
 * - EMA (Exponential Moving Average) calculations and signals
 * - RSI (Relative Strength Index) analysis and levels
 * - ADX (Average Directional Index) trend strength measurement
 * - Proper indicator initialization and data validation
 * - Signal generation and interpretation
 * - Multi-timeframe indicator support
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

#include <Indicators\Indicators.mqh>

//+------------------------------------------------------------------+
//| Indicator Signal Enumeration                                    |
//+------------------------------------------------------------------+
enum ENUM_INDICATOR_SIGNAL
{
   SIGNAL_NONE,                      // No signal
   SIGNAL_BUY,                       // Buy signal
   SIGNAL_SELL,                      // Sell signal
   SIGNAL_NEUTRAL                    // Neutral signal
};

//+------------------------------------------------------------------+
//| Indicator Status Enumeration                                    |
//+------------------------------------------------------------------+
enum ENUM_INDICATOR_STATUS
{
   INDICATOR_STATUS_UNINITIALIZED,   // Not initialized
   INDICATOR_STATUS_INITIALIZING,    // Initializing
   INDICATOR_STATUS_READY,           // Ready for use
   INDICATOR_STATUS_ERROR            // Error state
};

//+------------------------------------------------------------------+
//| EMA Signal Structure                                            |
//+------------------------------------------------------------------+
struct SEMASignal
{
   double               ema1Value;            // EMA 1 value
   double               ema2Value;            // EMA 2 value
   double               ema3Value;            // EMA 3 value
   ENUM_INDICATOR_SIGNAL signal;             // Generated signal
   double               strength;             // Signal strength (0-100)
   bool                 isAligned;            // EMAs are aligned
   bool                 isCrossover;          // Crossover detected
   string               description;          // Signal description
   datetime             timestamp;            // Signal timestamp
};

//+------------------------------------------------------------------+
//| RSI Signal Structure                                            |
//+------------------------------------------------------------------+
struct SRSISignal
{
   double               rsiValue;             // Current RSI value
   double               prevRsiValue;         // Previous RSI value
   ENUM_INDICATOR_SIGNAL signal;             // Generated signal
   double               strength;             // Signal strength (0-100)
   bool                 isOverbought;         // RSI is overbought
   bool                 isOversold;           // RSI is oversold
   bool                 isDivergence;         // Divergence detected
   string               description;          // Signal description
   datetime             timestamp;            // Signal timestamp
};

//+------------------------------------------------------------------+
//| ADX Signal Structure                                            |
//+------------------------------------------------------------------+
struct SADXSignal
{
   double               adxValue;             // Current ADX value
   double               diPlusValue;          // DI+ value
   double               diMinusValue;         // DI- value
   ENUM_INDICATOR_SIGNAL signal;             // Generated signal
   double               strength;             // Signal strength (0-100)
   bool                 isTrending;           // Strong trend detected
   bool                 isRanging;            // Ranging market detected
   string               description;          // Signal description
   datetime             timestamp;            // Signal timestamp
};

//+------------------------------------------------------------------+
//| Technical Indicators Manager Class                             |
//+------------------------------------------------------------------+
class CTechnicalIndicators
{
private:
   // Symbol and timeframe
   string               m_symbol;
   ENUM_TIMEFRAMES      m_timeframe;
   
   // EMA indicator handles and settings
   int                  m_emaHandle1;
   int                  m_emaHandle2;
   int                  m_emaHandle3;
   int                  m_emaPeriod1;
   int                  m_emaPeriod2;
   int                  m_emaPeriod3;
   bool                 m_emaEnabled;
   ENUM_INDICATOR_STATUS m_emaStatus;
   
   // RSI indicator handle and settings
   int                  m_rsiHandle;
   int                  m_rsiPeriod;
   double               m_rsiOverboughtLevel;
   double               m_rsiOversoldLevel;
   bool                 m_rsiEnabled;
   ENUM_INDICATOR_STATUS m_rsiStatus;
   
   // ADX indicator handle and settings
   int                  m_adxHandle;
   int                  m_adxPeriod;
   double               m_adxTrendLevel;
   bool                 m_adxEnabled;
   ENUM_INDICATOR_STATUS m_adxStatus;
   
   // Signal data
   SEMASignal           m_emaSignal;
   SRSISignal           m_rsiSignal;
   SADXSignal           m_adxSignal;
   
   // Data buffers
   double               m_emaBuffer1[];
   double               m_emaBuffer2[];
   double               m_emaBuffer3[];
   double               m_rsiBuffer[];
   double               m_adxBuffer[];
   double               m_diPlusBuffer[];
   double               m_diMinusBuffer[];
   
   // Error handling
   string               m_lastError;
   int                  m_errorCount;
   
   // Internal methods
   bool                 InitializeEMAIndicators();
   bool                 InitializeRSIIndicator();
   bool                 InitializeADXIndicator();
   void                 CleanupIndicators();
   bool                 UpdateIndicatorData();
   bool                 ValidateIndicatorData();
   
   // Signal calculation methods
   SEMASignal           CalculateEMASignal();
   SRSISignal           CalculateRSISignal();
   SADXSignal           CalculateADXSignal();
   
   // Signal analysis methods
   bool                 DetectEMACrossover();
   bool                 CheckEMAAlignment();
   bool                 DetectRSIDivergence();
   double               CalculateSignalStrength(double value, double min, double max);
   
   // Utility methods
   bool                 IsIndicatorReady(int handle);
   bool                 CopyIndicatorData(int handle, double& buffer[], int count = 3);
   void                 ResetSignalStructure(SEMASignal& signal);
   void                 ResetSignalStructure(SRSISignal& signal);
   void                 ResetSignalStructure(SADXSignal& signal);
   void                 LogError(const string error);
   
public:
   // Constructor and Destructor
                        CTechnicalIndicators();
                       ~CTechnicalIndicators();
   
   // Initialization
   bool                 Initialize(const string symbol, ENUM_TIMEFRAMES timeframe);
   void                 Deinitialize();
   bool                 IsInitialized();
   
   // EMA configuration
   bool                 SetupEMA(bool enabled, int period1, int period2, int period3);
   void                 EnableEMA(bool enabled);
   bool                 IsEMAEnabled();
   ENUM_INDICATOR_STATUS GetEMAStatus();
   
   // RSI configuration
   bool                 SetupRSI(bool enabled, int period, double overboughtLevel, double oversoldLevel);
   void                 EnableRSI(bool enabled);
   bool                 IsRSIEnabled();
   ENUM_INDICATOR_STATUS GetRSIStatus();
   
   // ADX configuration
   bool                 SetupADX(bool enabled, int period, double trendLevel);
   void                 EnableADX(bool enabled);
   bool                 IsADXEnabled();
   ENUM_INDICATOR_STATUS GetADXStatus();
   
   // Main update method
   bool                 UpdateAllIndicators();
   
   // Signal retrieval methods
   SEMASignal           GetEMASignal();
   SRSISignal           GetRSISignal();
   SADXSignal           GetADXSignal();
   
   // Individual indicator values
   double               GetEMAValue(int emaIndex, int shift = 0);
   double               GetRSIValue(int shift = 0);
   double               GetADXValue(int shift = 0);
   double               GetDIPlusValue(int shift = 0);
   double               GetDIMinusValue(int shift = 0);
   
   // Signal analysis methods
   ENUM_INDICATOR_SIGNAL GetCombinedSignal();
   double               GetCombinedSignalStrength();
   bool                 IsAllIndicatorsReady();
   bool                 HasValidSignals();
   
   // Status methods
   string               GetLastError();
   int                  GetErrorCount();
   void                 ClearErrors();
   
   // Utility methods
   void                 PrintIndicatorStatus();
   void                 PrintSignalSummary();
   void                 PrintEMASignal();
   void                 PrintRSISignal();
   void                 PrintADXSignal();
   string               GetIndicatorStatusString(ENUM_INDICATOR_STATUS status);
   string               GetSignalString(ENUM_INDICATOR_SIGNAL signal);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CTechnicalIndicators::CTechnicalIndicators()
{
   // Initialize symbol and timeframe
   m_symbol = "";
   m_timeframe = PERIOD_CURRENT;
   
   // Initialize EMA settings
   m_emaHandle1 = INVALID_HANDLE;
   m_emaHandle2 = INVALID_HANDLE;
   m_emaHandle3 = INVALID_HANDLE;
   m_emaPeriod1 = 28;
   m_emaPeriod2 = 172;
   m_emaPeriod3 = 236;
   m_emaEnabled = false;
   m_emaStatus = INDICATOR_STATUS_UNINITIALIZED;
   
   // Initialize RSI settings
   m_rsiHandle = INVALID_HANDLE;
   m_rsiPeriod = 14;
   m_rsiOverboughtLevel = 70.0;
   m_rsiOversoldLevel = 30.0;
   m_rsiEnabled = false;
   m_rsiStatus = INDICATOR_STATUS_UNINITIALIZED;
   
   // Initialize ADX settings
   m_adxHandle = INVALID_HANDLE;
   m_adxPeriod = 14;
   m_adxTrendLevel = 25.0;
   m_adxEnabled = false;
   m_adxStatus = INDICATOR_STATUS_UNINITIALIZED;
   
   // Initialize signal structures
   ResetSignalStructure(m_emaSignal);
   ResetSignalStructure(m_rsiSignal);
   ResetSignalStructure(m_adxSignal);
   
   // Initialize buffers
   ArraySetAsSeries(m_emaBuffer1, true);
   ArraySetAsSeries(m_emaBuffer2, true);
   ArraySetAsSeries(m_emaBuffer3, true);
   ArraySetAsSeries(m_rsiBuffer, true);
   ArraySetAsSeries(m_adxBuffer, true);
   ArraySetAsSeries(m_diPlusBuffer, true);
   ArraySetAsSeries(m_diMinusBuffer, true);
   
   // Initialize error handling
   m_lastError = "";
   m_errorCount = 0;
   
   Print("[TECHNICAL_INDICATORS] Technical indicators manager initialized");
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CTechnicalIndicators::~CTechnicalIndicators()
{
   Deinitialize();
   Print("[TECHNICAL_INDICATORS] Technical indicators manager destroyed");
}

//+------------------------------------------------------------------+
//| Initialize Technical Indicators                                 |
//+------------------------------------------------------------------+
bool CTechnicalIndicators::Initialize(const string symbol, ENUM_TIMEFRAMES timeframe)
{
   if(StringLen(symbol) == 0)
   {
      LogError("Symbol cannot be empty");
      return false;
   }
   
   m_symbol = symbol;
   m_timeframe = timeframe;
   
   Print("[TECHNICAL_INDICATORS] Initialized for symbol: ", symbol, " timeframe: ", EnumToString(timeframe));
   return true;
}

//+------------------------------------------------------------------+
//| Deinitialize Technical Indicators                              |
//+------------------------------------------------------------------+
void CTechnicalIndicators::Deinitialize()
{
   CleanupIndicators();
   
   m_symbol = "";
   m_emaStatus = INDICATOR_STATUS_UNINITIALIZED;
   m_rsiStatus = INDICATOR_STATUS_UNINITIALIZED;
   m_adxStatus = INDICATOR_STATUS_UNINITIALIZED;
}

//+------------------------------------------------------------------+
//| Setup EMA Indicators                                           |
//+------------------------------------------------------------------+
bool CTechnicalIndicators::SetupEMA(bool enabled, int period1, int period2, int period3)
{
   m_emaEnabled = enabled;
   m_emaPeriod1 = period1;
   m_emaPeriod2 = period2;
   m_emaPeriod3 = period3;
   
   if(enabled)
   {
      return InitializeEMAIndicators();
   }
   else
   {
      // Cleanup EMA indicators
      if(m_emaHandle1 != INVALID_HANDLE)
      {
         IndicatorRelease(m_emaHandle1);
         m_emaHandle1 = INVALID_HANDLE;
      }
      if(m_emaHandle2 != INVALID_HANDLE)
      {
         IndicatorRelease(m_emaHandle2);
         m_emaHandle2 = INVALID_HANDLE;
      }
      if(m_emaHandle3 != INVALID_HANDLE)
      {
         IndicatorRelease(m_emaHandle3);
         m_emaHandle3 = INVALID_HANDLE;
      }
      m_emaStatus = INDICATOR_STATUS_UNINITIALIZED;
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Setup RSI Indicator                                            |
//+------------------------------------------------------------------+
bool CTechnicalIndicators::SetupRSI(bool enabled, int period, double overboughtLevel, double oversoldLevel)
{
   m_rsiEnabled = enabled;
   m_rsiPeriod = period;
   m_rsiOverboughtLevel = overboughtLevel;
   m_rsiOversoldLevel = oversoldLevel;
   
   if(enabled)
   {
      return InitializeRSIIndicator();
   }
   else
   {
      // Cleanup RSI indicator
      if(m_rsiHandle != INVALID_HANDLE)
      {
         IndicatorRelease(m_rsiHandle);
         m_rsiHandle = INVALID_HANDLE;
      }
      m_rsiStatus = INDICATOR_STATUS_UNINITIALIZED;
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Setup ADX Indicator                                            |
//+------------------------------------------------------------------+
bool CTechnicalIndicators::SetupADX(bool enabled, int period, double trendLevel)
{
   m_adxEnabled = enabled;
   m_adxPeriod = period;
   m_adxTrendLevel = trendLevel;
   
   if(enabled)
   {
      return InitializeADXIndicator();
   }
   else
   {
      // Cleanup ADX indicator
      if(m_adxHandle != INVALID_HANDLE)
      {
         IndicatorRelease(m_adxHandle);
         m_adxHandle = INVALID_HANDLE;
      }
      m_adxStatus = INDICATOR_STATUS_UNINITIALIZED;
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Initialize EMA Indicators                                      |
//+------------------------------------------------------------------+
bool CTechnicalIndicators::InitializeEMAIndicators()
{
   if(StringLen(m_symbol) == 0)
   {
      LogError("Symbol not set for EMA initialization");
      return false;
   }
   
   m_emaStatus = INDICATOR_STATUS_INITIALIZING;
   
   // Create EMA indicators
   m_emaHandle1 = iMA(m_symbol, m_timeframe, m_emaPeriod1, 0, MODE_EMA, PRICE_CLOSE);
   m_emaHandle2 = iMA(m_symbol, m_timeframe, m_emaPeriod2, 0, MODE_EMA, PRICE_CLOSE);
   m_emaHandle3 = iMA(m_symbol, m_timeframe, m_emaPeriod3, 0, MODE_EMA, PRICE_CLOSE);
   
   if(m_emaHandle1 == INVALID_HANDLE || m_emaHandle2 == INVALID_HANDLE || m_emaHandle3 == INVALID_HANDLE)
   {
      LogError("Failed to create EMA indicators");
      m_emaStatus = INDICATOR_STATUS_ERROR;
      return false;
   }
   
   m_emaStatus = INDICATOR_STATUS_READY;
   Print("[TECHNICAL_INDICATORS] EMA indicators initialized (", m_emaPeriod1, ", ", m_emaPeriod2, ", ", m_emaPeriod3, ")");
   return true;
}

//+------------------------------------------------------------------+
//| Initialize RSI Indicator                                       |
//+------------------------------------------------------------------+
bool CTechnicalIndicators::InitializeRSIIndicator()
{
   if(StringLen(m_symbol) == 0)
   {
      LogError("Symbol not set for RSI initialization");
      return false;
   }
   
   m_rsiStatus = INDICATOR_STATUS_INITIALIZING;
   
   // Create RSI indicator
   m_rsiHandle = iRSI(m_symbol, m_timeframe, m_rsiPeriod, PRICE_CLOSE);
   
   if(m_rsiHandle == INVALID_HANDLE)
   {
      LogError("Failed to create RSI indicator");
      m_rsiStatus = INDICATOR_STATUS_ERROR;
      return false;
   }
   
   m_rsiStatus = INDICATOR_STATUS_READY;
   Print("[TECHNICAL_INDICATORS] RSI indicator initialized (period: ", m_rsiPeriod, ")");
   return true;
}

//+------------------------------------------------------------------+
//| Initialize ADX Indicator                                       |
//+------------------------------------------------------------------+
bool CTechnicalIndicators::InitializeADXIndicator()
{
   if(StringLen(m_symbol) == 0)
   {
      LogError("Symbol not set for ADX initialization");
      return false;
   }
   
   m_adxStatus = INDICATOR_STATUS_INITIALIZING;
   
   // Create ADX indicator
   m_adxHandle = iADX(m_symbol, m_timeframe, m_adxPeriod);
   
   if(m_adxHandle == INVALID_HANDLE)
   {
      LogError("Failed to create ADX indicator");
      m_adxStatus = INDICATOR_STATUS_ERROR;
      return false;
   }
   
   m_adxStatus = INDICATOR_STATUS_READY;
   Print("[TECHNICAL_INDICATORS] ADX indicator initialized (period: ", m_adxPeriod, ")");
   return true;
}

//+------------------------------------------------------------------+
//| Cleanup Indicators                                             |
//+------------------------------------------------------------------+
void CTechnicalIndicators::CleanupIndicators()
{
   // Release EMA indicators
   if(m_emaHandle1 != INVALID_HANDLE)
   {
      IndicatorRelease(m_emaHandle1);
      m_emaHandle1 = INVALID_HANDLE;
   }
   if(m_emaHandle2 != INVALID_HANDLE)
   {
      IndicatorRelease(m_emaHandle2);
      m_emaHandle2 = INVALID_HANDLE;
   }
   if(m_emaHandle3 != INVALID_HANDLE)
   {
      IndicatorRelease(m_emaHandle3);
      m_emaHandle3 = INVALID_HANDLE;
   }
   
   // Release RSI indicator
   if(m_rsiHandle != INVALID_HANDLE)
   {
      IndicatorRelease(m_rsiHandle);
      m_rsiHandle = INVALID_HANDLE;
   }
   
   // Release ADX indicator
   if(m_adxHandle != INVALID_HANDLE)
   {
      IndicatorRelease(m_adxHandle);
      m_adxHandle = INVALID_HANDLE;
   }
}

//+------------------------------------------------------------------+
//| Update All Indicators                                          |
//+------------------------------------------------------------------+
bool CTechnicalIndicators::UpdateAllIndicators()
{
   bool success = true;
   
   // Update indicator data
   if(!UpdateIndicatorData())
   {
      LogError("Failed to update indicator data");
      success = false;
   }
   
   // Calculate signals
   if(m_emaEnabled && m_emaStatus == INDICATOR_STATUS_READY)
   {
      m_emaSignal = CalculateEMASignal();
   }
   
   if(m_rsiEnabled && m_rsiStatus == INDICATOR_STATUS_READY)
   {
      m_rsiSignal = CalculateRSISignal();
   }
   
   if(m_adxEnabled && m_adxStatus == INDICATOR_STATUS_READY)
   {
      m_adxSignal = CalculateADXSignal();
   }
   
   return success;
}

//+------------------------------------------------------------------+
//| Update Indicator Data                                          |
//+------------------------------------------------------------------+
bool CTechnicalIndicators::UpdateIndicatorData()
{
   bool success = true;
   
   // Update EMA data
   if(m_emaEnabled && m_emaStatus == INDICATOR_STATUS_READY)
   {
      if(!CopyIndicatorData(m_emaHandle1, m_emaBuffer1) ||
         !CopyIndicatorData(m_emaHandle2, m_emaBuffer2) ||
         !CopyIndicatorData(m_emaHandle3, m_emaBuffer3))
      {
         LogError("Failed to copy EMA data");
         success = false;
      }
   }
   
   // Update RSI data
   if(m_rsiEnabled && m_rsiStatus == INDICATOR_STATUS_READY)
   {
      if(!CopyIndicatorData(m_rsiHandle, m_rsiBuffer))
      {
         LogError("Failed to copy RSI data");
         success = false;
      }
   }
   
   // Update ADX data
   if(m_adxEnabled && m_adxStatus == INDICATOR_STATUS_READY)
   {
      if(!CopyIndicatorData(m_adxHandle, m_adxBuffer, 3) ||
         CopyBuffer(m_adxHandle, 1, 0, 3, m_diPlusBuffer) <= 0 ||
         CopyBuffer(m_adxHandle, 2, 0, 3, m_diMinusBuffer) <= 0)
      {
         LogError("Failed to copy ADX data");
         success = false;
      }
   }
   
   return success;
}

//+------------------------------------------------------------------+
//| Calculate EMA Signal                                           |
//+------------------------------------------------------------------+
SEMASignal CTechnicalIndicators::CalculateEMASignal()
{
   SEMASignal signal;
   ResetSignalStructure(signal);
   
   if(ArraySize(m_emaBuffer1) < 2 || ArraySize(m_emaBuffer2) < 2 || ArraySize(m_emaBuffer3) < 2)
      return signal;
   
   // Get current EMA values
   signal.ema1Value = m_emaBuffer1[0];
   signal.ema2Value = m_emaBuffer2[0];
   signal.ema3Value = m_emaBuffer3[0];
   
   // Check EMA alignment
   signal.isAligned = CheckEMAAlignment();
   
   // Check for crossovers
   signal.isCrossover = DetectEMACrossover();
   
   // Determine signal
   if(signal.ema1Value > signal.ema2Value && signal.ema2Value > signal.ema3Value)
   {
      signal.signal = SIGNAL_BUY;
      signal.strength = signal.isAligned ? 80.0 : 60.0;
      signal.description = "EMA bullish alignment";
   }
   else if(signal.ema1Value < signal.ema2Value && signal.ema2Value < signal.ema3Value)
   {
      signal.signal = SIGNAL_SELL;
      signal.strength = signal.isAligned ? 80.0 : 60.0;
      signal.description = "EMA bearish alignment";
   }
   else
   {
      signal.signal = SIGNAL_NEUTRAL;
      signal.strength = 30.0;
      signal.description = "EMA mixed signals";
   }
   
   // Boost strength for crossovers
   if(signal.isCrossover)
   {
      signal.strength = MathMin(100.0, signal.strength + 20.0);
      signal.description += " with crossover";
   }
   
   signal.timestamp = TimeCurrent();
   return signal;
}

//+------------------------------------------------------------------+
//| Calculate RSI Signal                                           |
//+------------------------------------------------------------------+
SRSISignal CTechnicalIndicators::CalculateRSISignal()
{
   SRSISignal signal;
   ResetSignalStructure(signal);
   
   if(ArraySize(m_rsiBuffer) < 2)
      return signal;
   
   // Get RSI values
   signal.rsiValue = m_rsiBuffer[0];
   signal.prevRsiValue = m_rsiBuffer[1];
   
   // Check overbought/oversold conditions
   signal.isOverbought = (signal.rsiValue >= m_rsiOverboughtLevel);
   signal.isOversold = (signal.rsiValue <= m_rsiOversoldLevel);
   
   // Check for divergence (simplified)
   signal.isDivergence = DetectRSIDivergence();
   
   // Determine signal
   if(signal.isOversold)
   {
      signal.signal = SIGNAL_BUY;
      signal.strength = CalculateSignalStrength(signal.rsiValue, 0.0, m_rsiOversoldLevel);
      signal.description = "RSI oversold (" + DoubleToString(signal.rsiValue, 1) + ")";
   }
   else if(signal.isOverbought)
   {
      signal.signal = SIGNAL_SELL;
      signal.strength = CalculateSignalStrength(signal.rsiValue, m_rsiOverboughtLevel, 100.0);
      signal.description = "RSI overbought (" + DoubleToString(signal.rsiValue, 1) + ")";
   }
   else
   {
      signal.signal = SIGNAL_NEUTRAL;
      signal.strength = 50.0;
      signal.description = "RSI neutral (" + DoubleToString(signal.rsiValue, 1) + ")";
   }
   
   // Boost strength for divergence
   if(signal.isDivergence)
   {
      signal.strength = MathMin(100.0, signal.strength + 15.0);
      signal.description += " with divergence";
   }
   
   signal.timestamp = TimeCurrent();
   return signal;
}

//+------------------------------------------------------------------+
//| Calculate ADX Signal                                           |
//+------------------------------------------------------------------+
SADXSignal CTechnicalIndicators::CalculateADXSignal()
{
   SADXSignal signal;
   ResetSignalStructure(signal);
   
   if(ArraySize(m_adxBuffer) < 1 || ArraySize(m_diPlusBuffer) < 1 || ArraySize(m_diMinusBuffer) < 1)
      return signal;
   
   // Get ADX values
   signal.adxValue = m_adxBuffer[0];
   signal.diPlusValue = m_diPlusBuffer[0];
   signal.diMinusValue = m_diMinusBuffer[0];
   
   // Determine trend conditions
   signal.isTrending = (signal.adxValue >= m_adxTrendLevel);
   signal.isRanging = (signal.adxValue < m_adxTrendLevel);
   
   // Determine signal based on DI lines
   if(signal.isTrending)
   {
      if(signal.diPlusValue > signal.diMinusValue)
      {
         signal.signal = SIGNAL_BUY;
         signal.strength = CalculateSignalStrength(signal.adxValue, m_adxTrendLevel, 100.0);
         signal.description = "ADX strong uptrend (" + DoubleToString(signal.adxValue, 1) + ")";
      }
      else if(signal.diMinusValue > signal.diPlusValue)
      {
         signal.signal = SIGNAL_SELL;
         signal.strength = CalculateSignalStrength(signal.adxValue, m_adxTrendLevel, 100.0);
         signal.description = "ADX strong downtrend (" + DoubleToString(signal.adxValue, 1) + ")";
      }
      else
      {
         signal.signal = SIGNAL_NEUTRAL;
         signal.strength = 50.0;
         signal.description = "ADX trending but unclear direction (" + DoubleToString(signal.adxValue, 1) + ")";
      }
   }
   else
   {
      signal.signal = SIGNAL_NEUTRAL;
      signal.strength = 25.0;
      signal.description = "ADX ranging market (" + DoubleToString(signal.adxValue, 1) + ")";
   }
   
   signal.timestamp = TimeCurrent();
   return signal;
}

//+------------------------------------------------------------------+
//| Signal Analysis Helper Methods                                 |
//+------------------------------------------------------------------+
bool CTechnicalIndicators::CheckEMAAlignment()
{
   if(ArraySize(m_emaBuffer1) < 3 || ArraySize(m_emaBuffer2) < 3 || ArraySize(m_emaBuffer3) < 3)
      return false;
   
   // Check if EMAs have been aligned for at least 3 periods
   bool bullishAlignment = true;
   bool bearishAlignment = true;
   
   for(int i = 0; i < 3; i++)
   {
      if(!(m_emaBuffer1[i] > m_emaBuffer2[i] && m_emaBuffer2[i] > m_emaBuffer3[i]))
         bullishAlignment = false;
      
      if(!(m_emaBuffer1[i] < m_emaBuffer2[i] && m_emaBuffer2[i] < m_emaBuffer3[i]))
         bearishAlignment = false;
   }
   
   return (bullishAlignment || bearishAlignment);
}

bool CTechnicalIndicators::DetectEMACrossover()
{
   if(ArraySize(m_emaBuffer1) < 2 || ArraySize(m_emaBuffer2) < 2)
      return false;
   
   // Check for EMA1 and EMA2 crossover
   bool currentAbove = (m_emaBuffer1[0] > m_emaBuffer2[0]);
   bool previousAbove = (m_emaBuffer1[1] > m_emaBuffer2[1]);
   
   return (currentAbove != previousAbove);
}

bool CTechnicalIndicators::DetectRSIDivergence()
{
   // Simplified divergence detection
   // In a real implementation, this would compare RSI peaks/troughs with price peaks/troughs
   return false; // Placeholder
}

double CTechnicalIndicators::CalculateSignalStrength(double value, double min, double max)
{
   if(max <= min)
      return 50.0;
   
   double normalized = (value - min) / (max - min);
   return MathMax(0.0, MathMin(100.0, normalized * 100.0));
}

//+------------------------------------------------------------------+
//| Get Combined Signal                                            |
//+------------------------------------------------------------------+
ENUM_INDICATOR_SIGNAL CTechnicalIndicators::GetCombinedSignal()
{
   int buySignals = 0;
   int sellSignals = 0;
   int neutralSignals = 0;
   
   // Count signals from enabled indicators
   if(m_emaEnabled && m_emaStatus == INDICATOR_STATUS_READY)
   {
      switch(m_emaSignal.signal)
      {
         case SIGNAL_BUY: buySignals++; break;
         case SIGNAL_SELL: sellSignals++; break;
         case SIGNAL_NEUTRAL: neutralSignals++; break;
      }
   }
   
   if(m_rsiEnabled && m_rsiStatus == INDICATOR_STATUS_READY)
   {
      switch(m_rsiSignal.signal)
      {
         case SIGNAL_BUY: buySignals++; break;
         case SIGNAL_SELL: sellSignals++; break;
         case SIGNAL_NEUTRAL: neutralSignals++; break;
      }
   }
   
   if(m_adxEnabled && m_adxStatus == INDICATOR_STATUS_READY)
   {
      switch(m_adxSignal.signal)
      {
         case SIGNAL_BUY: buySignals++; break;
         case SIGNAL_SELL: sellSignals++; break;
         case SIGNAL_NEUTRAL: neutralSignals++; break;
      }
   }
   
   // Determine combined signal
   if(buySignals > sellSignals && buySignals > neutralSignals)
      return SIGNAL_BUY;
   else if(sellSignals > buySignals && sellSignals > neutralSignals)
      return SIGNAL_SELL;
   else
      return SIGNAL_NEUTRAL;
}

double CTechnicalIndicators::GetCombinedSignalStrength()
{
   double totalStrength = 0.0;
   int activeIndicators = 0;
   
   if(m_emaEnabled && m_emaStatus == INDICATOR_STATUS_READY)
   {
      totalStrength += m_emaSignal.strength;
      activeIndicators++;
   }
   
   if(m_rsiEnabled && m_rsiStatus == INDICATOR_STATUS_READY)
   {
      totalStrength += m_rsiSignal.strength;
      activeIndicators++;
   }
   
   if(m_adxEnabled && m_adxStatus == INDICATOR_STATUS_READY)
   {
      totalStrength += m_adxSignal.strength;
      activeIndicators++;
   }
   
   return (activeIndicators > 0) ? (totalStrength / activeIndicators) : 0.0;
}

//+------------------------------------------------------------------+
//| Utility Methods                                               |
//+------------------------------------------------------------------+
bool CTechnicalIndicators::IsIndicatorReady(int handle)
{
   return (handle != INVALID_HANDLE && BarsCalculated(handle) > 0);
}

bool CTechnicalIndicators::CopyIndicatorData(int handle, double& buffer[], int count = 3)
{
   if(handle == INVALID_HANDLE)
      return false;
   
   ArraySetAsSeries(buffer, true);
   return (CopyBuffer(handle, 0, 0, count, buffer) > 0);
}

void CTechnicalIndicators::ResetSignalStructure(SEMASignal& signal)
{
   signal.ema1Value = 0.0;
   signal.ema2Value = 0.0;
   signal.ema3Value = 0.0;
   signal.signal = SIGNAL_NONE;
   signal.strength = 0.0;
   signal.isAligned = false;
   signal.isCrossover = false;
   signal.description = "";
   signal.timestamp = 0;
}

void CTechnicalIndicators::ResetSignalStructure(SRSISignal& signal)
{
   signal.rsiValue = 0.0;
   signal.prevRsiValue = 0.0;
   signal.signal = SIGNAL_NONE;
   signal.strength = 0.0;
   signal.isOverbought = false;
   signal.isOversold = false;
   signal.isDivergence = false;
   signal.description = "";
   signal.timestamp = 0;
}

void CTechnicalIndicators::ResetSignalStructure(SADXSignal& signal)
{
   signal.adxValue = 0.0;
   signal.diPlusValue = 0.0;
   signal.diMinusValue = 0.0;
   signal.signal = SIGNAL_NONE;
   signal.strength = 0.0;
   signal.isTrending = false;
   signal.isRanging = false;
   signal.description = "";
   signal.timestamp = 0;
}

//+------------------------------------------------------------------+
//| Status and Information Methods                                 |
//+------------------------------------------------------------------+
bool CTechnicalIndicators::IsInitialized() { return (StringLen(m_symbol) > 0); }
bool CTechnicalIndicators::IsEMAEnabled() { return m_emaEnabled; }
bool CTechnicalIndicators::IsRSIEnabled() { return m_rsiEnabled; }
bool CTechnicalIndicators::IsADXEnabled() { return m_adxEnabled; }
ENUM_INDICATOR_STATUS CTechnicalIndicators::GetEMAStatus() { return m_emaStatus; }
ENUM_INDICATOR_STATUS CTechnicalIndicators::GetRSIStatus() { return m_rsiStatus; }
ENUM_INDICATOR_STATUS CTechnicalIndicators::GetADXStatus() { return m_adxStatus; }

SEMASignal CTechnicalIndicators::GetEMASignal() { return m_emaSignal; }
SRSISignal CTechnicalIndicators::GetRSISignal() { return m_rsiSignal; }
SADXSignal CTechnicalIndicators::GetADXSignal() { return m_adxSignal; }

double CTechnicalIndicators::GetEMAValue(int emaIndex, int shift = 0)
{
   switch(emaIndex)
   {
      case 1: return (ArraySize(m_emaBuffer1) > shift) ? m_emaBuffer1[shift] : 0.0;
      case 2: return (ArraySize(m_emaBuffer2) > shift) ? m_emaBuffer2[shift] : 0.0;
      case 3: return (ArraySize(m_emaBuffer3) > shift) ? m_emaBuffer3[shift] : 0.0;
      default: return 0.0;
   }
}

double CTechnicalIndicators::GetRSIValue(int shift = 0)
{
   return (ArraySize(m_rsiBuffer) > shift) ? m_rsiBuffer[shift] : 0.0;
}

double CTechnicalIndicators::GetADXValue(int shift = 0)
{
   return (ArraySize(m_adxBuffer) > shift) ? m_adxBuffer[shift] : 0.0;
}

double CTechnicalIndicators::GetDIPlusValue(int shift = 0)
{
   return (ArraySize(m_diPlusBuffer) > shift) ? m_diPlusBuffer[shift] : 0.0;
}

double CTechnicalIndicators::GetDIMinusValue(int shift = 0)
{
   return (ArraySize(m_diMinusBuffer) > shift) ? m_diMinusBuffer[shift] : 0.0;
}

bool CTechnicalIndicators::IsAllIndicatorsReady()
{
   bool ready = true;
   
   if(m_emaEnabled && m_emaStatus != INDICATOR_STATUS_READY)
      ready = false;
   
   if(m_rsiEnabled && m_rsiStatus != INDICATOR_STATUS_READY)
      ready = false;
   
   if(m_adxEnabled && m_adxStatus != INDICATOR_STATUS_READY)
      ready = false;
   
   return ready;
}

bool CTechnicalIndicators::HasValidSignals()
{
   bool hasSignals = false;
   
   if(m_emaEnabled && m_emaSignal.signal != SIGNAL_NONE)
      hasSignals = true;
   
   if(m_rsiEnabled && m_rsiSignal.signal != SIGNAL_NONE)
      hasSignals = true;
   
   if(m_adxEnabled && m_adxSignal.signal != SIGNAL_NONE)
      hasSignals = true;
   
   return hasSignals;
}

string CTechnicalIndicators::GetLastError() { return m_lastError; }
int CTechnicalIndicators::GetErrorCount() { return m_errorCount; }

void CTechnicalIndicators::ClearErrors()
{
   m_lastError = "";
   m_errorCount = 0;
}

//+------------------------------------------------------------------+
//| Error Handling                                                 |
//+------------------------------------------------------------------+
void CTechnicalIndicators::LogError(const string error)
{
   m_lastError = error;
   m_errorCount++;
   Print("[TECHNICAL_INDICATORS] ERROR: ", error);
}

//+------------------------------------------------------------------+
//| String Conversion Methods                                       |
//+------------------------------------------------------------------+
string CTechnicalIndicators::GetIndicatorStatusString(ENUM_INDICATOR_STATUS status)
{
   switch(status)
   {
      case INDICATOR_STATUS_UNINITIALIZED: return "Uninitialized";
      case INDICATOR_STATUS_INITIALIZING: return "Initializing";
      case INDICATOR_STATUS_READY: return "Ready";
      case INDICATOR_STATUS_ERROR: return "Error";
      default: return "Unknown";
   }
}

string CTechnicalIndicators::GetSignalString(ENUM_INDICATOR_SIGNAL signal)
{
   switch(signal)
   {
      case SIGNAL_NONE: return "None";
      case SIGNAL_BUY: return "Buy";
      case SIGNAL_SELL: return "Sell";
      case SIGNAL_NEUTRAL: return "Neutral";
      default: return "Unknown";
   }
}

//+------------------------------------------------------------------+
//| Print Methods                                                  |
//+------------------------------------------------------------------+
void CTechnicalIndicators::PrintIndicatorStatus()
{
   Print("=== TECHNICAL INDICATORS STATUS ===");
   Print("Symbol: ", m_symbol, " | Timeframe: ", EnumToString(m_timeframe));
   Print("EMA: ", m_emaEnabled ? "Enabled" : "Disabled", " | Status: ", GetIndicatorStatusString(m_emaStatus));
   Print("RSI: ", m_rsiEnabled ? "Enabled" : "Disabled", " | Status: ", GetIndicatorStatusString(m_rsiStatus));
   Print("ADX: ", m_adxEnabled ? "Enabled" : "Disabled", " | Status: ", GetIndicatorStatusString(m_adxStatus));
   Print("All Ready: ", IsAllIndicatorsReady() ? "Yes" : "No");
   Print("===================================");
}

void CTechnicalIndicators::PrintSignalSummary()
{
   Print("=== SIGNAL SUMMARY ===");
   Print("Combined Signal: ", GetSignalString(GetCombinedSignal()));
   Print("Combined Strength: ", DoubleToString(GetCombinedSignalStrength(), 1), "%");
   
   if(m_emaEnabled)
      Print("EMA: ", GetSignalString(m_emaSignal.signal), " (", DoubleToString(m_emaSignal.strength, 1), "%)");
   
   if(m_rsiEnabled)
      Print("RSI: ", GetSignalString(m_rsiSignal.signal), " (", DoubleToString(m_rsiSignal.strength, 1), "%)");
   
   if(m_adxEnabled)
      Print("ADX: ", GetSignalString(m_adxSignal.signal), " (", DoubleToString(m_adxSignal.strength, 1), "%)");
   
   Print("======================");
}

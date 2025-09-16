//+------------------------------------------------------------------+
//|                                             EntryExitSettings.mqh |
//|                                    Entry and Exit Settings Management Module |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

/**
 * @file EntryExitSettings.mqh
 * @brief Entry and exit settings management module for EA Strategy Fox
 * 
 * This module provides comprehensive entry and exit settings management including:
 * - Entry timing and delay controls
 * - Technical indicator filters and validation
 * - Exit timing and coordination logic
 * - Signal filtering and processing
 * - Entry/exit condition validation
 * - Logical consistency checking
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

#include "ParameterValidator.mqh"

//+------------------------------------------------------------------+
//| Entry Filter Type Enumeration                                   |
//+------------------------------------------------------------------+
enum ENUM_ENTRY_FILTER_TYPE
{
   FILTER_NONE,                      // No filtering
   FILTER_EMA,                       // EMA filter
   FILTER_RSI,                       // RSI filter
   FILTER_ADX,                       // ADX filter
   FILTER_CANDLESTICK,               // Candlestick pattern filter
   FILTER_COMBINED                   // Combined multiple filters
};

//+------------------------------------------------------------------+
//| Exit Strategy Type Enumeration                                  |
//+------------------------------------------------------------------+
enum ENUM_EXIT_STRATEGY
{
   EXIT_IMMEDIATE,                   // Immediate exit
   EXIT_DELAYED,                     // Delayed exit
   EXIT_CONDITIONAL,                 // Conditional exit based on criteria
   EXIT_TRAILING,                    // Trailing exit strategy
   EXIT_TIME_BASED                   // Time-based exit
};

//+------------------------------------------------------------------+
//| Signal Strength Enumeration                                     |
//+------------------------------------------------------------------+
enum ENUM_SIGNAL_STRENGTH
{
   SIGNAL_WEAK,                      // Weak signal
   SIGNAL_MODERATE,                  // Moderate signal
   SIGNAL_STRONG,                    // Strong signal
   SIGNAL_VERY_STRONG                // Very strong signal
};

//+------------------------------------------------------------------+
//| Entry Settings Structure                                        |
//+------------------------------------------------------------------+
struct SEntrySettings
{
   // Entry timing
   bool                 useEntryDelay;           // Enable entry delay
   int                  entryDelaySeconds;       // Entry delay in seconds
   bool                 randomizeDelay;          // Randomize delay timing
   int                  maxDelayVariation;       // Maximum delay variation
   int                  minTimeBetweenTrades;    // Minimum time between trades
   
   // Entry filters
   bool                 useEMAFilter;            // Enable EMA filter
   int                  emaPeriod1;              // EMA period 1
   int                  emaPeriod2;              // EMA period 2
   int                  emaPeriod3;              // EMA period 3
   
   bool                 useRSIFilter;            // Enable RSI filter
   int                  rsiPeriod;               // RSI period
   double               rsiBuyLevel;             // RSI buy threshold
   double               rsiSellLevel;            // RSI sell threshold
   
   bool                 useADXFilter;            // Enable ADX filter
   int                  adxPeriod;               // ADX period
   double               adxMinLevel;             // ADX minimum level
   
   bool                 useCandlestickFilter;    // Enable candlestick filter
   ENUM_TIMEFRAMES      candlestickTimeframe;    // Candlestick timeframe
   
   // Entry conditions
   bool                 invertEntryDirection;    // Invert entry signals
   bool                 requireAllFilters;       // Require all filters to agree
   ENUM_SIGNAL_STRENGTH minSignalStrength;       // Minimum signal strength
   
   // Ghost trading
   bool                 useGhostTrades;          // Enable ghost trading
   double               ghostTradePipStep;       // Ghost trade pip step
   double               ghostTradeTakeProfit;    // Ghost trade take profit
   int                  ghostTradeMaxLevels;     // Ghost trade max levels
};

//+------------------------------------------------------------------+
//| Exit Settings Structure                                         |
//+------------------------------------------------------------------+
struct SExitSettings
{
   // Exit timing
   bool                 useExitDelay;            // Enable exit delay
   int                  exitDelaySeconds;        // Exit delay in seconds
   bool                 randomizeExitDelay;      // Randomize exit delay
   
   // Exit strategy
   ENUM_EXIT_STRATEGY   exitStrategy;           // Exit strategy type
   bool                 useTrailingExit;        // Enable trailing exit
   double               trailingDistance;       // Trailing distance in pips
   double               trailingStep;           // Trailing step in pips
   
   // Exit conditions
   bool                 useTimeBasedExit;       // Enable time-based exit
   int                  maxTradeTimeMinutes;    // Maximum trade time
   bool                 useEquityBasedExit;     // Enable equity-based exit
   double               equityExitThreshold;    // Equity exit threshold
   
   // Coordination settings
   bool                 coordinateWithEntry;    // Coordinate with entry signals
   bool                 waitForAllPositions;    // Wait for all positions to close
   bool                 useEmergencyExit;       // Enable emergency exit
   double               emergencyExitLevel;     // Emergency exit trigger level
};

//+------------------------------------------------------------------+
//| Entry and Exit Settings Manager Class                          |
//+------------------------------------------------------------------+
class CEntryExitSettings
{
private:
   // Settings data
   SEntrySettings       m_entrySettings;
   SExitSettings        m_exitSettings;
   
   // Validation object
   CParameterValidator* m_validator;
   
   // Runtime state
   bool                 m_settingsValid;
   bool                 m_settingsInitialized;
   datetime             m_lastEntryTime;
   datetime             m_lastExitTime;
   bool                 m_entryDelayActive;
   bool                 m_exitDelayActive;
   
   // Signal processing
   ENUM_SIGNAL_STRENGTH m_lastSignalStrength;
   bool                 m_lastEntrySignal;
   bool                 m_lastExitSignal;
   
   // Error handling
   string               m_lastError;
   int                  m_errorCount;
   
   // Internal validation methods
   bool                 ValidateEntrySettings();
   bool                 ValidateExitSettings();
   bool                 ValidateEntryExitConsistency();
   bool                 ValidateFilterSettings();
   bool                 ValidateTimingSettings();
   
   // Signal processing methods
   ENUM_SIGNAL_STRENGTH CalculateSignalStrength();
   bool                 ProcessEMAFilter();
   bool                 ProcessRSIFilter();
   bool                 ProcessADXFilter();
   bool                 ProcessCandlestickFilter();
   bool                 CombineFilterResults(bool emaResult, bool rsiResult, bool adxResult, bool csResult);
   
   // Timing methods
   bool                 IsEntryDelayExpired();
   bool                 IsExitDelayExpired();
   bool                 IsMinTimeBetweenTradesRespected();
   
   // Error handling
   void                 LogError(const string error);
   
public:
   // Constructor and Destructor
                        CEntryExitSettings();
                       ~CEntryExitSettings();
   
   // Initialization
   bool                 Initialize(CParameterValidator* validator);
   bool                 LoadEntrySettings(const SEntrySettings& settings);
   bool                 LoadExitSettings(const SExitSettings& settings);
   void                 ResetToDefaults();
   
   // Entry settings methods
   void                 SetUseEntryDelay(bool use);
   bool                 GetUseEntryDelay();
   void                 SetEntryDelaySeconds(int seconds);
   int                  GetEntryDelaySeconds();
   void                 SetMinTimeBetweenTrades(int seconds);
   int                  GetMinTimeBetweenTrades();
   
   // Entry filter methods
   void                 SetUseEMAFilter(bool use);
   bool                 GetUseEMAFilter();
   void                 SetEMAPeriods(int period1, int period2, int period3);
   void                 GetEMAPeriods(int& period1, int& period2, int& period3);
   
   void                 SetUseRSIFilter(bool use);
   bool                 GetUseRSIFilter();
   void                 SetRSISettings(int period, double buyLevel, double sellLevel);
   void                 GetRSISettings(int& period, double& buyLevel, double& sellLevel);
   
   void                 SetUseADXFilter(bool use);
   bool                 GetUseADXFilter();
   void                 SetADXSettings(int period, double minLevel);
   void                 GetADXSettings(int& period, double& minLevel);
   
   void                 SetUseCandlestickFilter(bool use);
   bool                 GetUseCandlestickFilter();
   void                 SetCandlestickTimeframe(ENUM_TIMEFRAMES timeframe);
   ENUM_TIMEFRAMES      GetCandlestickTimeframe();
   
   // Exit settings methods
   void                 SetUseExitDelay(bool use);
   bool                 GetUseExitDelay();
   void                 SetExitDelaySeconds(int seconds);
   int                  GetExitDelaySeconds();
   void                 SetExitStrategy(ENUM_EXIT_STRATEGY strategy);
   ENUM_EXIT_STRATEGY   GetExitStrategy();
   
   // Signal processing methods
   bool                 ProcessEntrySignal();
   bool                 ProcessExitSignal();
   ENUM_SIGNAL_STRENGTH GetLastSignalStrength();
   bool                 IsEntryAllowed();
   bool                 IsExitAllowed();
   
   // Timing control methods
   void                 StartEntryDelay();
   void                 StartExitDelay();
   bool                 IsEntryTimingValid();
   bool                 IsExitTimingValid();
   
   // Ghost trading methods
   void                 SetUseGhostTrades(bool use);
   bool                 GetUseGhostTrades();
   void                 SetGhostTradeSettings(double pipStep, double takeProfit, int maxLevels);
   void                 GetGhostTradeSettings(double& pipStep, double& takeProfit, int& maxLevels);
   
   // Validation and status methods
   bool                 ValidateSettings();
   bool                 AreSettingsValid();
   bool                 AreSettingsInitialized();
   string               GetLastError();
   int                  GetErrorCount();
   void                 ClearErrors();
   
   // Utility methods
   void                 PrintEntrySettings();
   void                 PrintExitSettings();
   void                 PrintSignalStatus();
   string               GetSignalStrengthString(ENUM_SIGNAL_STRENGTH strength);
   string               GetExitStrategyString(ENUM_EXIT_STRATEGY strategy);
   SEntrySettings       GetCurrentEntrySettings();
   SExitSettings        GetCurrentExitSettings();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CEntryExitSettings::CEntryExitSettings()
{
   // Initialize pointers
   m_validator = NULL;
   
   // Initialize runtime state
   m_settingsValid = false;
   m_settingsInitialized = false;
   m_lastEntryTime = 0;
   m_lastExitTime = 0;
   m_entryDelayActive = false;
   m_exitDelayActive = false;
   
   // Initialize signal processing
   m_lastSignalStrength = SIGNAL_WEAK;
   m_lastEntrySignal = false;
   m_lastExitSignal = false;
   
   // Initialize error handling
   m_lastError = "";
   m_errorCount = 0;
   
   // Set default settings
   ResetToDefaults();
   
   Print("[ENTRY_EXIT_SETTINGS] Entry and exit settings manager initialized");
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CEntryExitSettings::~CEntryExitSettings()
{
   Print("[ENTRY_EXIT_SETTINGS] Entry and exit settings manager destroyed");
}

//+------------------------------------------------------------------+
//| Initialize Entry Exit Settings Manager                          |
//+------------------------------------------------------------------+
bool CEntryExitSettings::Initialize(CParameterValidator* validator)
{
   if(validator == NULL)
   {
      LogError("Validator cannot be NULL");
      return false;
   }
   
   m_validator = validator;
   
   // Validate current settings
   if(!ValidateSettings())
   {
      LogError("Initial settings validation failed");
      return false;
   }
   
   m_settingsInitialized = true;
   
   Print("[ENTRY_EXIT_SETTINGS] Initialized with parameter validator");
   return true;
}

//+------------------------------------------------------------------+
//| Reset to Default Settings                                       |
//+------------------------------------------------------------------+
void CEntryExitSettings::ResetToDefaults()
{
   // Entry settings defaults
   m_entrySettings.useEntryDelay = false;
   m_entrySettings.entryDelaySeconds = 5;
   m_entrySettings.randomizeDelay = false;
   m_entrySettings.maxDelayVariation = 3;
   m_entrySettings.minTimeBetweenTrades = 60;
   
   // Entry filter defaults
   m_entrySettings.useEMAFilter = true;
   m_entrySettings.emaPeriod1 = 28;
   m_entrySettings.emaPeriod2 = 172;
   m_entrySettings.emaPeriod3 = 236;
   
   m_entrySettings.useRSIFilter = true;
   m_entrySettings.rsiPeriod = 14;
   m_entrySettings.rsiBuyLevel = 39.0;
   m_entrySettings.rsiSellLevel = 59.0;
   
   m_entrySettings.useADXFilter = true;
   m_entrySettings.adxPeriod = 14;
   m_entrySettings.adxMinLevel = 20.0;
   
   m_entrySettings.useCandlestickFilter = true;
   m_entrySettings.candlestickTimeframe = PERIOD_CURRENT;
   
   // Entry condition defaults
   m_entrySettings.invertEntryDirection = false;
   m_entrySettings.requireAllFilters = false;
   m_entrySettings.minSignalStrength = SIGNAL_MODERATE;
   
   // Ghost trading defaults
   m_entrySettings.useGhostTrades = true;
   m_entrySettings.ghostTradePipStep = 21.0;
   m_entrySettings.ghostTradeTakeProfit = 34.0;
   m_entrySettings.ghostTradeMaxLevels = 6;
   
   // Exit settings defaults
   m_exitSettings.useExitDelay = false;
   m_exitSettings.exitDelaySeconds = 5;
   m_exitSettings.randomizeExitDelay = false;
   
   m_exitSettings.exitStrategy = EXIT_IMMEDIATE;
   m_exitSettings.useTrailingExit = false;
   m_exitSettings.trailingDistance = 20.0;
   m_exitSettings.trailingStep = 5.0;
   
   m_exitSettings.useTimeBasedExit = false;
   m_exitSettings.maxTradeTimeMinutes = 1440; // 24 hours
   m_exitSettings.useEquityBasedExit = false;
   m_exitSettings.equityExitThreshold = 10.0;
   
   m_exitSettings.coordinateWithEntry = true;
   m_exitSettings.waitForAllPositions = false;
   m_exitSettings.useEmergencyExit = true;
   m_exitSettings.emergencyExitLevel = 20.0;
   
   Print("[ENTRY_EXIT_SETTINGS] Settings reset to defaults");
}

//+------------------------------------------------------------------+
//| Entry Settings Methods                                          |
//+------------------------------------------------------------------+
void CEntryExitSettings::SetUseEntryDelay(bool use) { m_entrySettings.useEntryDelay = use; }
bool CEntryExitSettings::GetUseEntryDelay() { return m_entrySettings.useEntryDelay; }

void CEntryExitSettings::SetEntryDelaySeconds(int seconds)
{
   if(seconds >= 0 && seconds <= 300)
   {
      m_entrySettings.entryDelaySeconds = seconds;
   }
   else
   {
      LogError("Entry delay must be between 0 and 300 seconds");
   }
}

int CEntryExitSettings::GetEntryDelaySeconds() { return m_entrySettings.entryDelaySeconds; }

void CEntryExitSettings::SetMinTimeBetweenTrades(int seconds)
{
   if(seconds >= 0)
   {
      m_entrySettings.minTimeBetweenTrades = seconds;
   }
   else
   {
      LogError("Minimum time between trades must be non-negative");
   }
}

int CEntryExitSettings::GetMinTimeBetweenTrades() { return m_entrySettings.minTimeBetweenTrades; }

//+------------------------------------------------------------------+
//| Entry Filter Methods                                            |
//+------------------------------------------------------------------+
void CEntryExitSettings::SetUseEMAFilter(bool use) { m_entrySettings.useEMAFilter = use; }
bool CEntryExitSettings::GetUseEMAFilter() { return m_entrySettings.useEMAFilter; }

void CEntryExitSettings::SetEMAPeriods(int period1, int period2, int period3)
{
   if(period1 > 0 && period2 > 0 && period3 > 0)
   {
      m_entrySettings.emaPeriod1 = period1;
      m_entrySettings.emaPeriod2 = period2;
      m_entrySettings.emaPeriod3 = period3;
   }
   else
   {
      LogError("EMA periods must be positive");
   }
}

void CEntryExitSettings::GetEMAPeriods(int& period1, int& period2, int& period3)
{
   period1 = m_entrySettings.emaPeriod1;
   period2 = m_entrySettings.emaPeriod2;
   period3 = m_entrySettings.emaPeriod3;
}

void CEntryExitSettings::SetUseRSIFilter(bool use) { m_entrySettings.useRSIFilter = use; }
bool CEntryExitSettings::GetUseRSIFilter() { return m_entrySettings.useRSIFilter; }

void CEntryExitSettings::SetRSISettings(int period, double buyLevel, double sellLevel)
{
   if(period > 0 && buyLevel >= 0 && buyLevel <= 100 && sellLevel >= 0 && sellLevel <= 100)
   {
      m_entrySettings.rsiPeriod = period;
      m_entrySettings.rsiBuyLevel = buyLevel;
      m_entrySettings.rsiSellLevel = sellLevel;
   }
   else
   {
      LogError("Invalid RSI settings - period must be positive, levels must be 0-100");
   }
}

void CEntryExitSettings::GetRSISettings(int& period, double& buyLevel, double& sellLevel)
{
   period = m_entrySettings.rsiPeriod;
   buyLevel = m_entrySettings.rsiBuyLevel;
   sellLevel = m_entrySettings.rsiSellLevel;
}

void CEntryExitSettings::SetUseADXFilter(bool use) { m_entrySettings.useADXFilter = use; }
bool CEntryExitSettings::GetUseADXFilter() { return m_entrySettings.useADXFilter; }

void CEntryExitSettings::SetADXSettings(int period, double minLevel)
{
   if(period > 0 && minLevel >= 0 && minLevel <= 100)
   {
      m_entrySettings.adxPeriod = period;
      m_entrySettings.adxMinLevel = minLevel;
   }
   else
   {
      LogError("Invalid ADX settings - period must be positive, level must be 0-100");
   }
}

void CEntryExitSettings::GetADXSettings(int& period, double& minLevel)
{
   period = m_entrySettings.adxPeriod;
   minLevel = m_entrySettings.adxMinLevel;
}

void CEntryExitSettings::SetUseCandlestickFilter(bool use) { m_entrySettings.useCandlestickFilter = use; }
bool CEntryExitSettings::GetUseCandlestickFilter() { return m_entrySettings.useCandlestickFilter; }

void CEntryExitSettings::SetCandlestickTimeframe(ENUM_TIMEFRAMES timeframe) { m_entrySettings.candlestickTimeframe = timeframe; }
ENUM_TIMEFRAMES CEntryExitSettings::GetCandlestickTimeframe() { return m_entrySettings.candlestickTimeframe; }

//+------------------------------------------------------------------+
//| Exit Settings Methods                                           |
//+------------------------------------------------------------------+
void CEntryExitSettings::SetUseExitDelay(bool use) { m_exitSettings.useExitDelay = use; }
bool CEntryExitSettings::GetUseExitDelay() { return m_exitSettings.useExitDelay; }

void CEntryExitSettings::SetExitDelaySeconds(int seconds)
{
   if(seconds >= 0 && seconds <= 300)
   {
      m_exitSettings.exitDelaySeconds = seconds;
   }
   else
   {
      LogError("Exit delay must be between 0 and 300 seconds");
   }
}

int CEntryExitSettings::GetExitDelaySeconds() { return m_exitSettings.exitDelaySeconds; }

void CEntryExitSettings::SetExitStrategy(ENUM_EXIT_STRATEGY strategy) { m_exitSettings.exitStrategy = strategy; }
ENUM_EXIT_STRATEGY CEntryExitSettings::GetExitStrategy() { return m_exitSettings.exitStrategy; }

//+------------------------------------------------------------------+
//| Signal Processing Methods                                       |
//+------------------------------------------------------------------+
bool CEntryExitSettings::ProcessEntrySignal()
{
   // Check timing constraints
   if(!IsEntryTimingValid())
      return false;
   
   // Process filters
   bool emaResult = m_entrySettings.useEMAFilter ? ProcessEMAFilter() : true;
   bool rsiResult = m_entrySettings.useRSIFilter ? ProcessRSIFilter() : true;
   bool adxResult = m_entrySettings.useADXFilter ? ProcessADXFilter() : true;
   bool csResult = m_entrySettings.useCandlestickFilter ? ProcessCandlestickFilter() : true;
   
   // Combine filter results
   bool signalValid = CombineFilterResults(emaResult, rsiResult, adxResult, csResult);
   
   // Check signal strength
   m_lastSignalStrength = CalculateSignalStrength();
   if(m_lastSignalStrength < m_entrySettings.minSignalStrength)
      signalValid = false;
   
   // Apply direction inversion if enabled
   if(m_entrySettings.invertEntryDirection)
      signalValid = !signalValid;
   
   m_lastEntrySignal = signalValid;
   
   if(signalValid)
   {
      m_lastEntryTime = TimeCurrent();
      if(m_entrySettings.useEntryDelay)
         StartEntryDelay();
   }
   
   return signalValid;
}

bool CEntryExitSettings::ProcessExitSignal()
{
   // Check timing constraints
   if(!IsExitTimingValid())
      return false;
   
   // Process exit strategy
   bool exitSignal = false;
   
   switch(m_exitSettings.exitStrategy)
   {
      case EXIT_IMMEDIATE:
         exitSignal = true;
         break;
         
      case EXIT_DELAYED:
         exitSignal = IsExitDelayExpired();
         break;
         
      case EXIT_CONDITIONAL:
         // Implement conditional exit logic
         exitSignal = true; // Placeholder
         break;
         
      case EXIT_TRAILING:
         // Implement trailing exit logic
         exitSignal = false; // Placeholder
         break;
         
      case EXIT_TIME_BASED:
         // Implement time-based exit logic
         exitSignal = false; // Placeholder
         break;
   }
   
   m_lastExitSignal = exitSignal;
   
   if(exitSignal)
   {
      m_lastExitTime = TimeCurrent();
      if(m_exitSettings.useExitDelay)
         StartExitDelay();
   }
   
   return exitSignal;
}

//+------------------------------------------------------------------+
//| Filter Processing Methods (Placeholders)                       |
//+------------------------------------------------------------------+
bool CEntryExitSettings::ProcessEMAFilter()
{
   // Placeholder for EMA filter logic
   // In real implementation, this would calculate EMA values and compare them
   return true;
}

bool CEntryExitSettings::ProcessRSIFilter()
{
   // Placeholder for RSI filter logic
   // In real implementation, this would calculate RSI and check levels
   return true;
}

bool CEntryExitSettings::ProcessADXFilter()
{
   // Placeholder for ADX filter logic
   // In real implementation, this would calculate ADX and check minimum level
   return true;
}

bool CEntryExitSettings::ProcessCandlestickFilter()
{
   // Placeholder for candlestick pattern filter logic
   // In real implementation, this would analyze candlestick patterns
   return true;
}

bool CEntryExitSettings::CombineFilterResults(bool emaResult, bool rsiResult, bool adxResult, bool csResult)
{
   if(m_entrySettings.requireAllFilters)
   {
      // All filters must agree
      return (emaResult && rsiResult && adxResult && csResult);
   }
   else
   {
      // At least one filter must agree
      return (emaResult || rsiResult || adxResult || csResult);
   }
}

ENUM_SIGNAL_STRENGTH CEntryExitSettings::CalculateSignalStrength()
{
   // Placeholder for signal strength calculation
   // In real implementation, this would analyze multiple factors
   return SIGNAL_MODERATE;
}

//+------------------------------------------------------------------+
//| Timing Control Methods                                          |
//+------------------------------------------------------------------+
void CEntryExitSettings::StartEntryDelay()
{
   m_entryDelayActive = true;
   // In real implementation, would set delay timer
}

void CEntryExitSettings::StartExitDelay()
{
   m_exitDelayActive = true;
   // In real implementation, would set delay timer
}

bool CEntryExitSettings::IsEntryTimingValid()
{
   return IsMinTimeBetweenTradesRespected() && (!m_entrySettings.useEntryDelay || IsEntryDelayExpired());
}

bool CEntryExitSettings::IsExitTimingValid()
{
   return (!m_exitSettings.useExitDelay || IsExitDelayExpired());
}

bool CEntryExitSettings::IsEntryDelayExpired()
{
   // Placeholder for entry delay check
   return !m_entryDelayActive;
}

bool CEntryExitSettings::IsExitDelayExpired()
{
   // Placeholder for exit delay check
   return !m_exitDelayActive;
}

bool CEntryExitSettings::IsMinTimeBetweenTradesRespected()
{
   if(m_lastEntryTime == 0)
      return true;
   
   return (TimeCurrent() - m_lastEntryTime >= m_entrySettings.minTimeBetweenTrades);
}

//+------------------------------------------------------------------+
//| Ghost Trading Methods                                           |
//+------------------------------------------------------------------+
void CEntryExitSettings::SetUseGhostTrades(bool use) { m_entrySettings.useGhostTrades = use; }
bool CEntryExitSettings::GetUseGhostTrades() { return m_entrySettings.useGhostTrades; }

void CEntryExitSettings::SetGhostTradeSettings(double pipStep, double takeProfit, int maxLevels)
{
   if(pipStep > 0 && takeProfit > 0 && maxLevels > 0)
   {
      m_entrySettings.ghostTradePipStep = pipStep;
      m_entrySettings.ghostTradeTakeProfit = takeProfit;
      m_entrySettings.ghostTradeMaxLevels = maxLevels;
   }
   else
   {
      LogError("Ghost trade settings must be positive");
   }
}

void CEntryExitSettings::GetGhostTradeSettings(double& pipStep, double& takeProfit, int& maxLevels)
{
   pipStep = m_entrySettings.ghostTradePipStep;
   takeProfit = m_entrySettings.ghostTradeTakeProfit;
   maxLevels = m_entrySettings.ghostTradeMaxLevels;
}

//+------------------------------------------------------------------+
//| Validation Methods                                             |
//+------------------------------------------------------------------+
bool CEntryExitSettings::ValidateSettings()
{
   bool valid = true;
   
   if(!ValidateEntrySettings())
      valid = false;
   
   if(!ValidateExitSettings())
      valid = false;
   
   if(!ValidateEntryExitConsistency())
      valid = false;
   
   m_settingsValid = valid;
   return valid;
}

bool CEntryExitSettings::ValidateEntrySettings()
{
   bool valid = true;
   
   // Validate timing settings
   if(m_entrySettings.entryDelaySeconds < 0 || m_entrySettings.entryDelaySeconds > 300)
   {
      LogError("Entry delay must be between 0 and 300 seconds");
      valid = false;
   }
   
   if(m_entrySettings.minTimeBetweenTrades < 0)
   {
      LogError("Minimum time between trades must be non-negative");
      valid = false;
   }
   
   // Validate filter settings
   if(m_entrySettings.rsiPeriod <= 0)
   {
      LogError("RSI period must be positive");
      valid = false;
   }
   
   if(m_entrySettings.rsiBuyLevel < 0 || m_entrySettings.rsiBuyLevel > 100 ||
      m_entrySettings.rsiSellLevel < 0 || m_entrySettings.rsiSellLevel > 100)
   {
      LogError("RSI levels must be between 0 and 100");
      valid = false;
   }
   
   // Validate ghost trade settings
   if(m_entrySettings.ghostTradePipStep <= 0)
   {
      LogError("Ghost trade pip step must be positive");
      valid = false;
   }
   
   return valid;
}

bool CEntryExitSettings::ValidateExitSettings()
{
   bool valid = true;
   
   // Validate timing settings
   if(m_exitSettings.exitDelaySeconds < 0 || m_exitSettings.exitDelaySeconds > 300)
   {
      LogError("Exit delay must be between 0 and 300 seconds");
      valid = false;
   }
   
   // Validate trailing settings
   if(m_exitSettings.trailingDistance <= 0)
   {
      LogError("Trailing distance must be positive");
      valid = false;
   }
   
   if(m_exitSettings.trailingStep <= 0)
   {
      LogError("Trailing step must be positive");
      valid = false;
   }
   
   return valid;
}

bool CEntryExitSettings::ValidateEntryExitConsistency()
{
   // Check for logical consistency between entry and exit settings
   // This is a placeholder for more complex consistency checks
   return true;
}

//+------------------------------------------------------------------+
//| Status Methods                                                 |
//+------------------------------------------------------------------+
bool CEntryExitSettings::AreSettingsValid() { return m_settingsValid; }
bool CEntryExitSettings::AreSettingsInitialized() { return m_settingsInitialized; }
string CEntryExitSettings::GetLastError() { return m_lastError; }
int CEntryExitSettings::GetErrorCount() { return m_errorCount; }
ENUM_SIGNAL_STRENGTH CEntryExitSettings::GetLastSignalStrength() { return m_lastSignalStrength; }

bool CEntryExitSettings::IsEntryAllowed() { return m_lastEntrySignal && IsEntryTimingValid(); }
bool CEntryExitSettings::IsExitAllowed() { return m_lastExitSignal && IsExitTimingValid(); }

void CEntryExitSettings::ClearErrors()
{
   m_lastError = "";
   m_errorCount = 0;
}

//+------------------------------------------------------------------+
//| Error Handling                                                 |
//+------------------------------------------------------------------+
void CEntryExitSettings::LogError(const string error)
{
   m_lastError = error;
   m_errorCount++;
   Print("[ENTRY_EXIT_SETTINGS] ERROR: ", error);
}

//+------------------------------------------------------------------+
//| Utility Methods                                               |
//+------------------------------------------------------------------+
string CEntryExitSettings::GetSignalStrengthString(ENUM_SIGNAL_STRENGTH strength)
{
   switch(strength)
   {
      case SIGNAL_WEAK: return "Weak";
      case SIGNAL_MODERATE: return "Moderate";
      case SIGNAL_STRONG: return "Strong";
      case SIGNAL_VERY_STRONG: return "Very Strong";
      default: return "Unknown";
   }
}

string CEntryExitSettings::GetExitStrategyString(ENUM_EXIT_STRATEGY strategy)
{
   switch(strategy)
   {
      case EXIT_IMMEDIATE: return "Immediate";
      case EXIT_DELAYED: return "Delayed";
      case EXIT_CONDITIONAL: return "Conditional";
      case EXIT_TRAILING: return "Trailing";
      case EXIT_TIME_BASED: return "Time Based";
      default: return "Unknown";
   }
}

void CEntryExitSettings::PrintEntrySettings()
{
   Print("=== ENTRY SETTINGS ===");
   Print("Use Entry Delay: ", m_entrySettings.useEntryDelay ? "Yes" : "No");
   Print("Entry Delay: ", m_entrySettings.entryDelaySeconds, " seconds");
   Print("Min Time Between Trades: ", m_entrySettings.minTimeBetweenTrades, " seconds");
   Print("Use EMA Filter: ", m_entrySettings.useEMAFilter ? "Yes" : "No");
   Print("EMA Periods: ", m_entrySettings.emaPeriod1, ", ", m_entrySettings.emaPeriod2, ", ", m_entrySettings.emaPeriod3);
   Print("Use RSI Filter: ", m_entrySettings.useRSIFilter ? "Yes" : "No");
   Print("RSI Settings: Period=", m_entrySettings.rsiPeriod, ", Buy=", m_entrySettings.rsiBuyLevel, ", Sell=", m_entrySettings.rsiSellLevel);
   Print("Use Ghost Trades: ", m_entrySettings.useGhostTrades ? "Yes" : "No");
   Print("======================");
}

void CEntryExitSettings::PrintExitSettings()
{
   Print("=== EXIT SETTINGS ===");
   Print("Use Exit Delay: ", m_exitSettings.useExitDelay ? "Yes" : "No");
   Print("Exit Delay: ", m_exitSettings.exitDelaySeconds, " seconds");
   Print("Exit Strategy: ", GetExitStrategyString(m_exitSettings.exitStrategy));
   Print("Use Trailing Exit: ", m_exitSettings.useTrailingExit ? "Yes" : "No");
   Print("Trailing Distance: ", m_exitSettings.trailingDistance, " pips");
   Print("Use Emergency Exit: ", m_exitSettings.useEmergencyExit ? "Yes" : "No");
   Print("=====================");
}

SEntrySettings CEntryExitSettings::GetCurrentEntrySettings()
{
   return m_entrySettings;
}

SExitSettings CEntryExitSettings::GetCurrentExitSettings()
{
   return m_exitSettings;
}

//+------------------------------------------------------------------+
//|                                            TradeCopyingEngine.mqh |
//|                                    Trade Copying Engine and Signal Processing |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

/**
 * @file TradeCopyingEngine.mqh
 * @brief Trade copying engine and signal processing module for EA Strategy Fox
 * 
 * This module provides comprehensive trade copying functionality including:
 * - Core trade copying logic and signal processing
 * - Trade signal reception and translation
 * - Lot size adjustment and position scaling
 * - Position synchronization between accounts
 * - Symbol mapping and trade filtering
 * - Error handling and recovery mechanisms
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

#include "HeronCopier.mqh"
#include <Trade\Trade.mqh>
#include <Trade\PositionInfo.mqh>

//+------------------------------------------------------------------+
//| Trade Copy Status Enumeration                                   |
//+------------------------------------------------------------------+
enum ENUM_COPY_STATUS
{
   COPY_STATUS_SUCCESS,              // Trade copied successfully
   COPY_STATUS_FAILED,               // Trade copy failed
   COPY_STATUS_FILTERED,             // Trade filtered out
   COPY_STATUS_INVALID_SIGNAL,       // Invalid signal received
   COPY_STATUS_INSUFFICIENT_MARGIN,  // Insufficient margin
   COPY_STATUS_SYMBOL_NOT_FOUND,     // Symbol not available
   COPY_STATUS_LOT_SIZE_ERROR,       // Lot size adjustment error
   COPY_STATUS_EXECUTION_ERROR       // Trade execution error
};

//+------------------------------------------------------------------+
//| Copy Filter Settings Structure                                  |
//+------------------------------------------------------------------+
struct SCopyFilters
{
   bool              enableSymbolFilter;     // Enable symbol filtering
   string            allowedSymbols[];       // List of allowed symbols
   string            blockedSymbols[];       // List of blocked symbols
   bool              enableLotFilter;        // Enable lot size filtering
   double            minLotSize;             // Minimum lot size to copy
   double            maxLotSize;             // Maximum lot size to copy
   bool              enableTimeFilter;       // Enable time-based filtering
   int               startHour;              // Start hour for copying
   int               endHour;                // End hour for copying
   bool              enableMagicFilter;      // Enable magic number filtering
   int               allowedMagicNumbers[];  // List of allowed magic numbers
};

//+------------------------------------------------------------------+
//| Position Mapping Structure                                      |
//+------------------------------------------------------------------+
struct SPositionMapping
{
   ulong             sourceTicket;           // Source position ticket
   ulong             localTicket;            // Local position ticket
   string            sourceSymbol;           // Source symbol
   string            localSymbol;            // Local symbol
   double            sourceVolume;           // Source volume
   double            localVolume;            // Local volume
   datetime          copyTime;               // Time when position was copied
   bool              isActive;               // Position mapping is active
};

//+------------------------------------------------------------------+
//| Trade Copying Engine Class                                     |
//+------------------------------------------------------------------+
class CTradeCopyingEngine
{
private:
   // Core objects
   CHeronCopier*        m_heronCopier;
   CTrade*              m_trade;
   CPositionInfo*       m_positionInfo;
   
   // Copy settings
   bool                 m_copyingEnabled;
   double               m_lotMultiplier;
   double               m_maxLotSize;
   bool                 m_reverseSignals;
   bool                 m_copyStopLoss;
   bool                 m_copyTakeProfit;
   int                  m_slippage;
   
   // Filtering
   SCopyFilters         m_filters;
   
   // Position tracking
   SPositionMapping     m_positionMappings[];
   int                  m_mappingCount;
   
   // Statistics
   int                  m_signalsReceived;
   int                  m_signalsProcessed;
   int                  m_tradesExecuted;
   int                  m_tradesFailed;
   int                  m_tradesFiltered;
   
   // Error handling
   string               m_lastError;
   datetime             m_lastErrorTime;
   int                  m_errorCount;
   
   // Internal methods
   bool                 ProcessTradeSignal(const STradeSignal& signal);
   ENUM_COPY_STATUS     ValidateSignal(const STradeSignal& signal);
   bool                 ApplyFilters(const STradeSignal& signal);
   STradeSignal         AdjustSignalForAccount(const STradeSignal& signal);
   string               MapSymbol(const string sourceSymbol);
   double               CalculateAdjustedLotSize(double sourceLots);
   bool                 ExecuteTradeSignal(const STradeSignal& signal);
   bool                 ExecuteBuyOrder(const STradeSignal& signal);
   bool                 ExecuteSellOrder(const STradeSignal& signal);
   void                 AddPositionMapping(ulong sourceTicket, ulong localTicket, const STradeSignal& signal);
   bool                 FindPositionMapping(ulong sourceTicket, SPositionMapping& mapping);
   void                 UpdatePositionMapping(ulong sourceTicket, ulong localTicket);
   void                 RemovePositionMapping(ulong sourceTicket);
   void                 CleanupInactiveMappings();
   
   // Signal validation methods
   bool                 IsSymbolAllowed(const string symbol);
   bool                 IsLotSizeValid(double lotSize);
   bool                 IsTimeAllowed();
   bool                 IsMagicNumberAllowed(int magicNumber);
   
   // Error handling
   void                 LogError(const string error);
   void                 LogCopyResult(const STradeSignal& signal, ENUM_COPY_STATUS status);
   
public:
   // Constructor and Destructor
                        CTradeCopyingEngine();
                       ~CTradeCopyingEngine();
   
   // Initialization
   bool                 Initialize(CHeronCopier* heronCopier);
   void                 SetTradeObject(CTrade* trade);
   void                 SetPositionInfo(CPositionInfo* positionInfo);
   
   // Main processing methods
   void                 ProcessIncomingSignals();
   bool                 CopyTrade(const STradeSignal& signal);
   bool                 ClosePosition(ulong sourceTicket);
   bool                 ModifyPosition(ulong sourceTicket, double newSL, double newTP);
   
   // Configuration methods
   void                 EnableCopying(bool enable);
   void                 SetLotMultiplier(double multiplier);
   void                 SetMaxLotSize(double maxLots);
   void                 SetReverseSignals(bool reverse);
   void                 SetCopyStopLoss(bool copy);
   void                 SetCopyTakeProfit(bool copy);
   void                 SetSlippage(int slippage);
   
   // Filter configuration
   void                 EnableSymbolFilter(bool enable);
   void                 AddAllowedSymbol(const string symbol);
   void                 AddBlockedSymbol(const string symbol);
   void                 ClearSymbolFilters();
   void                 EnableLotFilter(bool enable, double minLots, double maxLots);
   void                 EnableTimeFilter(bool enable, int startHour, int endHour);
   void                 EnableMagicFilter(bool enable);
   void                 AddAllowedMagicNumber(int magicNumber);
   void                 ClearMagicFilters();
   
   // Position management
   int                  GetActivePositionMappings();
   bool                 SynchronizePositions();
   void                 CloseAllCopiedPositions();
   
   // Statistics and monitoring
   int                  GetSignalsReceived();
   int                  GetSignalsProcessed();
   int                  GetTradesExecuted();
   int                  GetTradesFailed();
   int                  GetTradesFiltered();
   double               GetSuccessRate();
   double               GetFilterRate();
   
   // Status and information
   bool                 IsCopyingEnabled();
   string               GetLastError();
   int                  GetErrorCount();
   datetime             GetLastErrorTime();
   void                 ClearErrors();
   
   // Utility methods
   void                 PrintStatus();
   void                 PrintStatistics();
   void                 PrintPositionMappings();
   string               GetCopyStatusString(ENUM_COPY_STATUS status);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CTradeCopyingEngine::CTradeCopyingEngine()
{
   // Initialize pointers
   m_heronCopier = NULL;
   m_trade = NULL;
   m_positionInfo = NULL;
   
   // Initialize copy settings
   m_copyingEnabled = false;
   m_lotMultiplier = 1.0;
   m_maxLotSize = 100.0;
   m_reverseSignals = false;
   m_copyStopLoss = true;
   m_copyTakeProfit = true;
   m_slippage = 3;
   
   // Initialize filters
   ZeroMemory(m_filters);
   m_filters.enableSymbolFilter = false;
   m_filters.enableLotFilter = false;
   m_filters.enableTimeFilter = false;
   m_filters.enableMagicFilter = false;
   m_filters.minLotSize = 0.01;
   m_filters.maxLotSize = 100.0;
   m_filters.startHour = 0;
   m_filters.endHour = 23;
   
   // Initialize position tracking
   m_mappingCount = 0;
   ArrayResize(m_positionMappings, 0);
   
   // Initialize statistics
   m_signalsReceived = 0;
   m_signalsProcessed = 0;
   m_tradesExecuted = 0;
   m_tradesFailed = 0;
   m_tradesFiltered = 0;
   
   // Initialize error handling
   m_lastError = "";
   m_lastErrorTime = 0;
   m_errorCount = 0;
   
   Print("[TRADE_COPY_ENGINE] Trade copying engine initialized");
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CTradeCopyingEngine::~CTradeCopyingEngine()
{
   // Cleanup arrays
   ArrayFree(m_positionMappings);
   ArrayFree(m_filters.allowedSymbols);
   ArrayFree(m_filters.blockedSymbols);
   ArrayFree(m_filters.allowedMagicNumbers);
   
   Print("[TRADE_COPY_ENGINE] Trade copying engine destroyed");
}

//+------------------------------------------------------------------+
//| Initialize Trade Copying Engine                                |
//+------------------------------------------------------------------+
bool CTradeCopyingEngine::Initialize(CHeronCopier* heronCopier)
{
   if(heronCopier == NULL)
   {
      LogError("HeronCopier pointer cannot be NULL");
      return false;
   }
   
   m_heronCopier = heronCopier;
   
   Print("[TRADE_COPY_ENGINE] Initialized with Heron Copier integration");
   return true;
}

//+------------------------------------------------------------------+
//| Set Trade Object                                               |
//+------------------------------------------------------------------+
void CTradeCopyingEngine::SetTradeObject(CTrade* trade)
{
   m_trade = trade;
   if(m_trade != NULL)
   {
      m_trade.SetDeviationInPoints(m_slippage);
   }
}

//+------------------------------------------------------------------+
//| Set Position Info Object                                       |
//+------------------------------------------------------------------+
void CTradeCopyingEngine::SetPositionInfo(CPositionInfo* positionInfo)
{
   m_positionInfo = positionInfo;
}

//+------------------------------------------------------------------+
//| Process Incoming Signals                                       |
//+------------------------------------------------------------------+
void CTradeCopyingEngine::ProcessIncomingSignals()
{
   if(!m_copyingEnabled || m_heronCopier == NULL)
      return;
   
   // Check for new signals from Heron Copier
   if(!m_heronCopier.CheckForSignals())
      return;
   
   STradeSignal signal;
   while(m_heronCopier.GetNextSignal(signal))
   {
      m_signalsReceived++;
      
      if(ProcessTradeSignal(signal))
      {
         m_signalsProcessed++;
      }
   }
   
   // Cleanup inactive position mappings periodically
   static datetime lastCleanup = 0;
   if(TimeCurrent() - lastCleanup > 3600) // Every hour
   {
      CleanupInactiveMappings();
      lastCleanup = TimeCurrent();
   }
}

//+------------------------------------------------------------------+
//| Process Individual Trade Signal                                |
//+------------------------------------------------------------------+
bool CTradeCopyingEngine::ProcessTradeSignal(const STradeSignal& signal)
{
   // Validate signal
   ENUM_COPY_STATUS status = ValidateSignal(signal);
   if(status != COPY_STATUS_SUCCESS)
   {
      LogCopyResult(signal, status);
      if(status == COPY_STATUS_FILTERED)
         m_tradesFiltered++;
      else
         m_tradesFailed++;
      return false;
   }
   
   // Apply filters
   if(!ApplyFilters(signal))
   {
      LogCopyResult(signal, COPY_STATUS_FILTERED);
      m_tradesFiltered++;
      return false;
   }
   
   // Adjust signal for local account
   STradeSignal adjustedSignal = AdjustSignalForAccount(signal);
   
   // Execute trade
   if(ExecuteTradeSignal(adjustedSignal))
   {
      LogCopyResult(adjustedSignal, COPY_STATUS_SUCCESS);
      m_tradesExecuted++;
      return true;
   }
   else
   {
      LogCopyResult(adjustedSignal, COPY_STATUS_EXECUTION_ERROR);
      m_tradesFailed++;
      return false;
   }
}

//+------------------------------------------------------------------+
//| Validate Trade Signal                                          |
//+------------------------------------------------------------------+
ENUM_COPY_STATUS CTradeCopyingEngine::ValidateSignal(const STradeSignal& signal)
{
   // Check if signal is valid
   if(!signal.isValid)
      return COPY_STATUS_INVALID_SIGNAL;
   
   // Check symbol
   if(StringLen(signal.symbol) == 0)
      return COPY_STATUS_INVALID_SIGNAL;
   
   // Check operation
   if(signal.operation != OP_BUY && signal.operation != OP_SELL)
      return COPY_STATUS_INVALID_SIGNAL;
   
   // Check volume
   if(signal.volume <= 0)
      return COPY_STATUS_INVALID_SIGNAL;
   
   // Check price
   if(signal.price <= 0)
      return COPY_STATUS_INVALID_SIGNAL;
   
   // Check if symbol exists in market watch
   string localSymbol = MapSymbol(signal.symbol);
   if(!SymbolSelect(localSymbol, true))
      return COPY_STATUS_SYMBOL_NOT_FOUND;
   
   return COPY_STATUS_SUCCESS;
}

//+------------------------------------------------------------------+
//| Apply Copy Filters                                             |
//+------------------------------------------------------------------+
bool CTradeCopyingEngine::ApplyFilters(const STradeSignal& signal)
{
   // Symbol filter
   if(m_filters.enableSymbolFilter && !IsSymbolAllowed(signal.symbol))
      return false;
   
   // Lot size filter
   if(m_filters.enableLotFilter && !IsLotSizeValid(signal.volume))
      return false;
   
   // Time filter
   if(m_filters.enableTimeFilter && !IsTimeAllowed())
      return false;
   
   // Magic number filter
   if(m_filters.enableMagicFilter && !IsMagicNumberAllowed(signal.magicNumber))
      return false;
   
   return true;
}

//+------------------------------------------------------------------+
//| Adjust Signal for Local Account                                |
//+------------------------------------------------------------------+
STradeSignal CTradeCopyingEngine::AdjustSignalForAccount(const STradeSignal& signal)
{
   STradeSignal adjustedSignal = signal;
   
   // Map symbol
   adjustedSignal.symbol = MapSymbol(signal.symbol);
   
   // Adjust lot size
   adjustedSignal.volume = CalculateAdjustedLotSize(signal.volume);
   
   // Reverse signals if configured
   if(m_reverseSignals)
   {
      adjustedSignal.operation = (signal.operation == OP_BUY) ? OP_SELL : OP_BUY;
   }
   
   // Adjust stop loss and take profit if not copying
   if(!m_copyStopLoss)
      adjustedSignal.stopLoss = 0;
   
   if(!m_copyTakeProfit)
      adjustedSignal.takeProfit = 0;
   
   return adjustedSignal;
}

//+------------------------------------------------------------------+
//| Map Symbol                                                     |
//+------------------------------------------------------------------+
string CTradeCopyingEngine::MapSymbol(const string sourceSymbol)
{
   // For now, return the same symbol
   // In a real implementation, this would handle symbol mapping
   // between different brokers (e.g., EURUSD -> EURUSDm)
   return sourceSymbol;
}

//+------------------------------------------------------------------+
//| Calculate Adjusted Lot Size                                    |
//+------------------------------------------------------------------+
double CTradeCopyingEngine::CalculateAdjustedLotSize(double sourceLots)
{
   double adjustedLots = sourceLots * m_lotMultiplier;
   
   // Apply maximum lot size limit
   if(adjustedLots > m_maxLotSize)
      adjustedLots = m_maxLotSize;
   
   // Ensure minimum lot size
   double minLot = SymbolInfoDouble(Symbol(), SYMBOL_VOLUME_MIN);
   if(adjustedLots < minLot)
      adjustedLots = minLot;
   
   // Round to lot step
   double lotStep = SymbolInfoDouble(Symbol(), SYMBOL_VOLUME_STEP);
   adjustedLots = MathRound(adjustedLots / lotStep) * lotStep;
   
   return adjustedLots;
}

//+------------------------------------------------------------------+
//| Execute Trade Signal                                           |
//+------------------------------------------------------------------+
bool CTradeCopyingEngine::ExecuteTradeSignal(const STradeSignal& signal)
{
   if(m_trade == NULL)
   {
      LogError("Trade object not initialized");
      return false;
   }
   
   bool result = false;
   
   if(signal.operation == OP_BUY)
   {
      result = ExecuteBuyOrder(signal);
   }
   else if(signal.operation == OP_SELL)
   {
      result = ExecuteSellOrder(signal);
   }
   
   return result;
}

//+------------------------------------------------------------------+
//| Execute Buy Order                                              |
//+------------------------------------------------------------------+
bool CTradeCopyingEngine::ExecuteBuyOrder(const STradeSignal& signal)
{
   double price = SymbolInfoDouble(signal.symbol, SYMBOL_ASK);
   
   bool result = m_trade.Buy(signal.volume, signal.symbol, price, 
                            signal.stopLoss, signal.takeProfit, signal.comment);
   
   if(result)
   {
      ulong ticket = m_trade.ResultOrder();
      AddPositionMapping(signal.sourceAccount == "" ? 0 : StringToInteger(signal.sourceAccount), 
                        ticket, signal);
      
      Print("[TRADE_COPY_ENGINE] Buy order executed: ", signal.symbol, " ", signal.volume, " lots");
   }
   else
   {
      LogError("Failed to execute buy order: " + IntegerToString(m_trade.ResultRetcode()));
   }
   
   return result;
}

//+------------------------------------------------------------------+
//| Execute Sell Order                                             |
//+------------------------------------------------------------------+
bool CTradeCopyingEngine::ExecuteSellOrder(const STradeSignal& signal)
{
   double price = SymbolInfoDouble(signal.symbol, SYMBOL_BID);
   
   bool result = m_trade.Sell(signal.volume, signal.symbol, price, 
                             signal.stopLoss, signal.takeProfit, signal.comment);
   
   if(result)
   {
      ulong ticket = m_trade.ResultOrder();
      AddPositionMapping(signal.sourceAccount == "" ? 0 : StringToInteger(signal.sourceAccount), 
                        ticket, signal);
      
      Print("[TRADE_COPY_ENGINE] Sell order executed: ", signal.symbol, " ", signal.volume, " lots");
   }
   else
   {
      LogError("Failed to execute sell order: " + IntegerToString(m_trade.ResultRetcode()));
   }
   
   return result;
}

//+------------------------------------------------------------------+
//| Add Position Mapping                                           |
//+------------------------------------------------------------------+
void CTradeCopyingEngine::AddPositionMapping(ulong sourceTicket, ulong localTicket, const STradeSignal& signal)
{
   int newIndex = ArraySize(m_positionMappings);
   ArrayResize(m_positionMappings, newIndex + 1);
   
   m_positionMappings[newIndex].sourceTicket = sourceTicket;
   m_positionMappings[newIndex].localTicket = localTicket;
   m_positionMappings[newIndex].sourceSymbol = signal.symbol;
   m_positionMappings[newIndex].localSymbol = signal.symbol;
   m_positionMappings[newIndex].sourceVolume = signal.volume;
   m_positionMappings[newIndex].localVolume = signal.volume;
   m_positionMappings[newIndex].copyTime = TimeCurrent();
   m_positionMappings[newIndex].isActive = true;
   
   m_mappingCount++;
}

//+------------------------------------------------------------------+
//| Filter Validation Methods                                      |
//+------------------------------------------------------------------+
bool CTradeCopyingEngine::IsSymbolAllowed(const string symbol)
{
   // Check blocked symbols first
   for(int i = 0; i < ArraySize(m_filters.blockedSymbols); i++)
   {
      if(StringCompare(symbol, m_filters.blockedSymbols[i], false) == 0)
         return false;
   }
   
   // If allowed symbols list is empty, allow all (except blocked)
   if(ArraySize(m_filters.allowedSymbols) == 0)
      return true;
   
   // Check allowed symbols
   for(int i = 0; i < ArraySize(m_filters.allowedSymbols); i++)
   {
      if(StringCompare(symbol, m_filters.allowedSymbols[i], false) == 0)
         return true;
   }
   
   return false;
}

bool CTradeCopyingEngine::IsLotSizeValid(double lotSize)
{
   return (lotSize >= m_filters.minLotSize && lotSize <= m_filters.maxLotSize);
}

bool CTradeCopyingEngine::IsTimeAllowed()
{
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   
   if(m_filters.startHour <= m_filters.endHour)
   {
      return (dt.hour >= m_filters.startHour && dt.hour <= m_filters.endHour);
   }
   else
   {
      // Handle overnight time range (e.g., 22:00 to 06:00)
      return (dt.hour >= m_filters.startHour || dt.hour <= m_filters.endHour);
   }
}

bool CTradeCopyingEngine::IsMagicNumberAllowed(int magicNumber)
{
   if(ArraySize(m_filters.allowedMagicNumbers) == 0)
      return true;
   
   for(int i = 0; i < ArraySize(m_filters.allowedMagicNumbers); i++)
   {
      if(m_filters.allowedMagicNumbers[i] == magicNumber)
         return true;
   }
   
   return false;
}

//+------------------------------------------------------------------+
//| Configuration Methods                                          |
//+------------------------------------------------------------------+
void CTradeCopyingEngine::EnableCopying(bool enable) { m_copyingEnabled = enable; }
void CTradeCopyingEngine::SetLotMultiplier(double multiplier) { m_lotMultiplier = MathMax(0.01, multiplier); }
void CTradeCopyingEngine::SetMaxLotSize(double maxLots) { m_maxLotSize = MathMax(0.01, maxLots); }
void CTradeCopyingEngine::SetReverseSignals(bool reverse) { m_reverseSignals = reverse; }
void CTradeCopyingEngine::SetCopyStopLoss(bool copy) { m_copyStopLoss = copy; }
void CTradeCopyingEngine::SetCopyTakeProfit(bool copy) { m_copyTakeProfit = copy; }
void CTradeCopyingEngine::SetSlippage(int slippage) { m_slippage = MathMax(0, slippage); }

//+------------------------------------------------------------------+
//| Filter Configuration Methods                                   |
//+------------------------------------------------------------------+
void CTradeCopyingEngine::EnableSymbolFilter(bool enable) { m_filters.enableSymbolFilter = enable; }

void CTradeCopyingEngine::AddAllowedSymbol(const string symbol)
{
   int newIndex = ArraySize(m_filters.allowedSymbols);
   ArrayResize(m_filters.allowedSymbols, newIndex + 1);
   m_filters.allowedSymbols[newIndex] = symbol;
}

void CTradeCopyingEngine::AddBlockedSymbol(const string symbol)
{
   int newIndex = ArraySize(m_filters.blockedSymbols);
   ArrayResize(m_filters.blockedSymbols, newIndex + 1);
   m_filters.blockedSymbols[newIndex] = symbol;
}

void CTradeCopyingEngine::ClearSymbolFilters()
{
   ArrayResize(m_filters.allowedSymbols, 0);
   ArrayResize(m_filters.blockedSymbols, 0);
}

void CTradeCopyingEngine::EnableLotFilter(bool enable, double minLots, double maxLots)
{
   m_filters.enableLotFilter = enable;
   m_filters.minLotSize = minLots;
   m_filters.maxLotSize = maxLots;
}

void CTradeCopyingEngine::EnableTimeFilter(bool enable, int startHour, int endHour)
{
   m_filters.enableTimeFilter = enable;
   m_filters.startHour = MathMax(0, MathMin(23, startHour));
   m_filters.endHour = MathMax(0, MathMin(23, endHour));
}

void CTradeCopyingEngine::EnableMagicFilter(bool enable) { m_filters.enableMagicFilter = enable; }

void CTradeCopyingEngine::AddAllowedMagicNumber(int magicNumber)
{
   int newIndex = ArraySize(m_filters.allowedMagicNumbers);
   ArrayResize(m_filters.allowedMagicNumbers, newIndex + 1);
   m_filters.allowedMagicNumbers[newIndex] = magicNumber;
}

void CTradeCopyingEngine::ClearMagicFilters()
{
   ArrayResize(m_filters.allowedMagicNumbers, 0);
}

//+------------------------------------------------------------------+
//| Statistics and Status Methods                                  |
//+------------------------------------------------------------------+
int CTradeCopyingEngine::GetSignalsReceived() { return m_signalsReceived; }
int CTradeCopyingEngine::GetSignalsProcessed() { return m_signalsProcessed; }
int CTradeCopyingEngine::GetTradesExecuted() { return m_tradesExecuted; }
int CTradeCopyingEngine::GetTradesFailed() { return m_tradesFailed; }
int CTradeCopyingEngine::GetTradesFiltered() { return m_tradesFiltered; }
bool CTradeCopyingEngine::IsCopyingEnabled() { return m_copyingEnabled; }
string CTradeCopyingEngine::GetLastError() { return m_lastError; }
int CTradeCopyingEngine::GetErrorCount() { return m_errorCount; }
datetime CTradeCopyingEngine::GetLastErrorTime() { return m_lastErrorTime; }

double CTradeCopyingEngine::GetSuccessRate()
{
   if(m_signalsProcessed == 0)
      return 0.0;
   
   return (double)m_tradesExecuted / m_signalsProcessed * 100.0;
}

double CTradeCopyingEngine::GetFilterRate()
{
   if(m_signalsReceived == 0)
      return 0.0;
   
   return (double)m_tradesFiltered / m_signalsReceived * 100.0;
}

int CTradeCopyingEngine::GetActivePositionMappings()
{
   int activeCount = 0;
   for(int i = 0; i < ArraySize(m_positionMappings); i++)
   {
      if(m_positionMappings[i].isActive)
         activeCount++;
   }
   return activeCount;
}

//+------------------------------------------------------------------+
//| Error Handling Methods                                         |
//+------------------------------------------------------------------+
void CTradeCopyingEngine::LogError(const string error)
{
   m_lastError = error;
   m_lastErrorTime = TimeCurrent();
   m_errorCount++;
   
   Print("[TRADE_COPY_ENGINE] ERROR: ", error);
}

void CTradeCopyingEngine::LogCopyResult(const STradeSignal& signal, ENUM_COPY_STATUS status)
{
   string statusStr = GetCopyStatusString(status);
   Print("[TRADE_COPY_ENGINE] Copy result: ", signal.symbol, " ", statusStr);
}

void CTradeCopyingEngine::ClearErrors()
{
   m_lastError = "";
   m_errorCount = 0;
   m_lastErrorTime = 0;
}

//+------------------------------------------------------------------+
//| Utility Methods                                               |
//+------------------------------------------------------------------+
string CTradeCopyingEngine::GetCopyStatusString(ENUM_COPY_STATUS status)
{
   switch(status)
   {
      case COPY_STATUS_SUCCESS: return "Success";
      case COPY_STATUS_FAILED: return "Failed";
      case COPY_STATUS_FILTERED: return "Filtered";
      case COPY_STATUS_INVALID_SIGNAL: return "Invalid Signal";
      case COPY_STATUS_INSUFFICIENT_MARGIN: return "Insufficient Margin";
      case COPY_STATUS_SYMBOL_NOT_FOUND: return "Symbol Not Found";
      case COPY_STATUS_LOT_SIZE_ERROR: return "Lot Size Error";
      case COPY_STATUS_EXECUTION_ERROR: return "Execution Error";
      default: return "Unknown";
   }
}

void CTradeCopyingEngine::PrintStatus()
{
   Print("=== TRADE COPYING ENGINE STATUS ===");
   Print("Copying Enabled: ", m_copyingEnabled ? "Yes" : "No");
   Print("Lot Multiplier: ", m_lotMultiplier);
   Print("Max Lot Size: ", m_maxLotSize);
   Print("Reverse Signals: ", m_reverseSignals ? "Yes" : "No");
   Print("Copy Stop Loss: ", m_copyStopLoss ? "Yes" : "No");
   Print("Copy Take Profit: ", m_copyTakeProfit ? "Yes" : "No");
   Print("Slippage: ", m_slippage, " points");
   Print("Active Position Mappings: ", GetActivePositionMappings());
   Print("==================================");
}

void CTradeCopyingEngine::PrintStatistics()
{
   Print("=== TRADE COPYING STATISTICS ===");
   Print("Signals Received: ", m_signalsReceived);
   Print("Signals Processed: ", m_signalsProcessed);
   Print("Trades Executed: ", m_tradesExecuted);
   Print("Trades Failed: ", m_tradesFailed);
   Print("Trades Filtered: ", m_tradesFiltered);
   Print("Success Rate: ", DoubleToString(GetSuccessRate(), 2), "%");
   Print("Filter Rate: ", DoubleToString(GetFilterRate(), 2), "%");
   Print("Error Count: ", m_errorCount);
   Print("Last Error: ", m_lastError);
   Print("===============================");
}

//+------------------------------------------------------------------+
//| Cleanup Inactive Mappings                                      |
//+------------------------------------------------------------------+
void CTradeCopyingEngine::CleanupInactiveMappings()
{
   // Remove mappings for closed positions
   for(int i = ArraySize(m_positionMappings) - 1; i >= 0; i--)
   {
      if(m_positionMappings[i].isActive)
      {
         // Check if position still exists
         if(m_positionInfo != NULL && !m_positionInfo.SelectByTicket(m_positionMappings[i].localTicket))
         {
            m_positionMappings[i].isActive = false;
            m_mappingCount--;
         }
      }
   }
}

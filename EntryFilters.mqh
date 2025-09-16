//+------------------------------------------------------------------+
//|                                                EntryFilters.mqh |
//|                                    Entry Logic & Filter System Module |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox - Entry Filters Module"
#property link      "https://www.mql5.com"
#property version   "1.00"

#ifndef ENTRY_FILTERS_MQH
#define ENTRY_FILTERS_MQH

// Include required dependencies
#include "GlobalDefinitions.mqh"

//+------------------------------------------------------------------+
//| Entry Filters and Logic Class                                   |
//+------------------------------------------------------------------+
class CEntryFilters
{
private:
   // Entry timing management
   datetime          m_lastEntryTime;
   datetime          m_nextAllowedEntryTime;
   bool              m_entryDelayActive;
   
   // Technical indicator handles
   int               m_ema1Handle;
   int               m_ema2Handle;
   int               m_ema3Handle;
   int               m_rsiHandle;
   int               m_adxHandle;
   
   // Filter states
   bool              m_emaFilterPassed;
   bool              m_rsiFilterPassed;
   bool              m_adxFilterPassed;
   bool              m_candlestickFilterPassed;
   
   // Ghost trading system
   struct GhostTrade
   {
      int            direction;
      double         entryPrice;
      double         currentPrice;
      double         profit;
      int            level;
      datetime       openTime;
      bool           isActive;
   };
   
   GhostTrade        m_ghostTrades[];
   int               m_ghostTradeCount;
   double            m_ghostTotalProfit;
   
   // Internal methods
   bool              InitializeIndicators();
   void              CleanupIndicators();
   bool              CheckEntryTiming();
   void              CalculateEntryDelay();
   bool              ValidateIndicatorData();
   
public:
   // Constructor and Destructor
                     CEntryFilters();
                    ~CEntryFilters();
   
   // Initialization
   bool              Initialize();
   void              Deinitialize();
   
   // Main entry logic
   bool              CheckEntryConditions(int orderType);
   bool              IsEntryAllowed();
   void              UpdateEntryTiming();
   
   // Individual filter methods
   bool              CheckEMAFilter(int orderType);
   bool              CheckRSIFilter(int orderType);
   bool              CheckADXFilter();
   bool              CheckCandlestickFilter(int orderType);
   
   // Entry delay system
   bool              IsEntryDelayActive();
   datetime          GetNextAllowedEntryTime();
   void              SetEntryDelay(int seconds);
   void              ResetEntryDelay();
   
   // Ghost trading system
   bool              ProcessGhostTrades();
   void              OpenGhostTrade(int direction, double price);
   void              CloseGhostTrade(int index);
   void              UpdateGhostTrades();
   double            GetGhostTotalProfit();
   int               GetActiveGhostTrades();
   
   // Signal generation
   int               GenerateEntrySignal();
   bool              ValidateEntrySignal(int signal);
   void              ProcessEntrySignal(int signal);
   
   // Filter status and reporting
   string            GetFilterStatus();
   void              LogFilterResults();
   bool              AreAllFiltersEnabled();
   
   // Utility methods
   void              ResetFilters();
   bool              IsMarketConditionsSuitable();
   double            GetMarketVolatility();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CEntryFilters::CEntryFilters()
{
   m_lastEntryTime = 0;
   m_nextAllowedEntryTime = 0;
   m_entryDelayActive = false;
   
   m_ema1Handle = INVALID_HANDLE;
   m_ema2Handle = INVALID_HANDLE;
   m_ema3Handle = INVALID_HANDLE;
   m_rsiHandle = INVALID_HANDLE;
   m_adxHandle = INVALID_HANDLE;
   
   m_emaFilterPassed = false;
   m_rsiFilterPassed = false;
   m_adxFilterPassed = false;
   m_candlestickFilterPassed = false;
   
   m_ghostTradeCount = 0;
   m_ghostTotalProfit = 0;
   ArrayResize(m_ghostTrades, 0);
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CEntryFilters::~CEntryFilters()
{
   Deinitialize();
}

//+------------------------------------------------------------------+
//| Initialize Entry Filters                                        |
//+------------------------------------------------------------------+
bool CEntryFilters::Initialize()
{
   Print("[ENTRY_FILTERS] Initializing entry filters and indicators...");
   
   // Initialize technical indicators
   if(!InitializeIndicators())
   {
      Print("[ENTRY_FILTERS] Failed to initialize indicators");
      return false;
   }
   
   // Initialize ghost trading system
   if(GhostTradeEnabled)
   {
      ArrayResize(m_ghostTrades, GhostTradeMaxLevels);
      for(int i = 0; i < GhostTradeMaxLevels; i++)
      {
         m_ghostTrades[i].isActive = false;
      }
      Print("[ENTRY_FILTERS] Ghost trading system initialized");
   }
   
   // Reset filter states
   ResetFilters();
   
   Print("[ENTRY_FILTERS] Entry filters initialized successfully");
   return true;
}

//+------------------------------------------------------------------+
//| Deinitialize Entry Filters                                     |
//+------------------------------------------------------------------+
void CEntryFilters::Deinitialize()
{
   CleanupIndicators();
   ArrayFree(m_ghostTrades);
   Print("[ENTRY_FILTERS] Entry filters deinitialized");
}

//+------------------------------------------------------------------+
//| Initialize Technical Indicators                                 |
//+------------------------------------------------------------------+
bool CEntryFilters::InitializeIndicators()
{
   // Initialize EMA indicators if filter is enabled
   if(EMAFilter)
   {
      m_ema1Handle = iMA(Symbol(), PERIOD_CURRENT, EMA1Period, 0, MODE_EMA, PRICE_CLOSE);
      m_ema2Handle = iMA(Symbol(), PERIOD_CURRENT, EMA2Period, 0, MODE_EMA, PRICE_CLOSE);
      m_ema3Handle = iMA(Symbol(), PERIOD_CURRENT, EMA3Period, 0, MODE_EMA, PRICE_CLOSE);
      
      if(m_ema1Handle == INVALID_HANDLE || m_ema2Handle == INVALID_HANDLE || m_ema3Handle == INVALID_HANDLE)
      {
         Print("[ENTRY_FILTERS] Failed to create EMA indicators");
         return false;
      }
      
      Print("[ENTRY_FILTERS] EMA indicators initialized (Periods: " + 
            IntegerToString(EMA1Period) + ", " + 
            IntegerToString(EMA2Period) + ", " + 
            IntegerToString(EMA3Period) + ")");
   }
   
   // Initialize RSI indicator if filter is enabled
   if(RSIFilter)
   {
      m_rsiHandle = iRSI(Symbol(), PERIOD_CURRENT, RSIPeriod, PRICE_CLOSE);
      
      if(m_rsiHandle == INVALID_HANDLE)
      {
         Print("[ENTRY_FILTERS] Failed to create RSI indicator");
         return false;
      }
      
      Print("[ENTRY_FILTERS] RSI indicator initialized (Period: " + IntegerToString(RSIPeriod) + ")");
   }
   
   // Initialize ADX indicator if filter is enabled
   if(ADXFilter)
   {
      m_adxHandle = iADX(Symbol(), PERIOD_CURRENT, ADXPeriod);
      
      if(m_adxHandle == INVALID_HANDLE)
      {
         Print("[ENTRY_FILTERS] Failed to create ADX indicator");
         return false;
      }
      
      Print("[ENTRY_FILTERS] ADX indicator initialized (Period: " + IntegerToString(ADXPeriod) + ")");
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Cleanup Indicators                                             |
//+------------------------------------------------------------------+
void CEntryFilters::CleanupIndicators()
{
   if(m_ema1Handle != INVALID_HANDLE)
   {
      IndicatorRelease(m_ema1Handle);
      m_ema1Handle = INVALID_HANDLE;
   }
   
   if(m_ema2Handle != INVALID_HANDLE)
   {
      IndicatorRelease(m_ema2Handle);
      m_ema2Handle = INVALID_HANDLE;
   }
   
   if(m_ema3Handle != INVALID_HANDLE)
   {
      IndicatorRelease(m_ema3Handle);
      m_ema3Handle = INVALID_HANDLE;
   }
   
   if(m_rsiHandle != INVALID_HANDLE)
   {
      IndicatorRelease(m_rsiHandle);
      m_rsiHandle = INVALID_HANDLE;
   }
   
   if(m_adxHandle != INVALID_HANDLE)
   {
      IndicatorRelease(m_adxHandle);
      m_adxHandle = INVALID_HANDLE;
   }
}

//+------------------------------------------------------------------+
//| Check Entry Conditions                                          |
//+------------------------------------------------------------------+
bool CEntryFilters::CheckEntryConditions(int orderType)
{
   // Check entry timing first
   if(!CheckEntryTiming())
   {
      return false;
   }
   
   // Reset filter states
   m_emaFilterPassed = true;
   m_rsiFilterPassed = true;
   m_adxFilterPassed = true;
   m_candlestickFilterPassed = true;
   
   // Check EMA filter
   if(EMAFilter)
   {
      m_emaFilterPassed = CheckEMAFilter(orderType);
      if(!m_emaFilterPassed)
      {
         return false;
      }
   }
   
   // Check RSI filter
   if(RSIFilter)
   {
      m_rsiFilterPassed = CheckRSIFilter(orderType);
      if(!m_rsiFilterPassed)
      {
         return false;
      }
   }
   
   // Check ADX filter
   if(ADXFilter)
   {
      m_adxFilterPassed = CheckADXFilter();
      if(!m_adxFilterPassed)
      {
         return false;
      }
   }
   
   // Check Candlestick filter
   if(CandlestickFilter)
   {
      m_candlestickFilterPassed = CheckCandlestickFilter(orderType);
      if(!m_candlestickFilterPassed)
      {
         return false;
      }
   }
   
   // All filters passed
   LogFilterResults();
   return true;
}

//+------------------------------------------------------------------+
//| Check Entry Timing                                             |
//+------------------------------------------------------------------+
bool CEntryFilters::CheckEntryTiming()
{
   datetime currentTime = TimeCurrent();
   
   // Check if entry delay is active
   if(m_entryDelayActive && currentTime < m_nextAllowedEntryTime)
   {
      return false;
   }
   
   // Check minimum time between trades
   if(m_lastEntryTime > 0 && (currentTime - m_lastEntryTime) < MinTimeBetweenTrades)
   {
      return false;
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Check EMA Filter                                               |
//+------------------------------------------------------------------+
bool CEntryFilters::CheckEMAFilter(int orderType)
{
   if(!ValidateIndicatorData())
      return false;
   
   double ema1[2], ema2[2], ema3[2];
   
   // Get EMA values
   if(CopyBuffer(m_ema1Handle, 0, 0, 2, ema1) != 2 ||
      CopyBuffer(m_ema2Handle, 0, 0, 2, ema2) != 2 ||
      CopyBuffer(m_ema3Handle, 0, 0, 2, ema3) != 2)
   {
      Print("[ENTRY_FILTERS] Failed to get EMA values");
      return false;
   }
   
   // Check EMA alignment for trend direction
   bool bullishAlignment = (ema1[0] > ema2[0] && ema2[0] > ema3[0]);
   bool bearishAlignment = (ema1[0] < ema2[0] && ema2[0] < ema3[0]);
   
   // Apply inversion if enabled
   if(InvertEntryDirection)
   {
      bool temp = bullishAlignment;
      bullishAlignment = bearishAlignment;
      bearishAlignment = temp;
   }
   
   // Check filter condition based on order type
   if(orderType == ORDER_TYPE_BUY)
   {
      return bullishAlignment;
   }
   else if(orderType == ORDER_TYPE_SELL)
   {
      return bearishAlignment;
   }
   
   return false;
}

//+------------------------------------------------------------------+
//| Check RSI Filter                                               |
//+------------------------------------------------------------------+
bool CEntryFilters::CheckRSIFilter(int orderType)
{
   if(!ValidateIndicatorData())
      return false;

   double rsi[2];

   // Get RSI values
   if(CopyBuffer(m_rsiHandle, 0, 0, 2, rsi) != 2)
   {
      Print("[ENTRY_FILTERS] Failed to get RSI values");
      return false;
   }

   double currentRSI = rsi[0];

   // Apply inversion if enabled
   bool buyCondition = (currentRSI < RSIBuyLevel);
   bool sellCondition = (currentRSI > RSISellLevel);

   if(InvertEntryDirection)
   {
      bool temp = buyCondition;
      buyCondition = sellCondition;
      sellCondition = temp;
   }

   // Check filter condition based on order type
   if(orderType == ORDER_TYPE_BUY)
   {
      return buyCondition;
   }
   else if(orderType == ORDER_TYPE_SELL)
   {
      return sellCondition;
   }

   return false;
}

//+------------------------------------------------------------------+
//| Check ADX Filter                                               |
//+------------------------------------------------------------------+
bool CEntryFilters::CheckADXFilter()
{
   if(!ValidateIndicatorData())
      return false;

   double adx[2];

   // Get ADX values
   if(CopyBuffer(m_adxHandle, 0, 0, 2, adx) != 2)
   {
      Print("[ENTRY_FILTERS] Failed to get ADX values");
      return false;
   }

   double currentADX = adx[0];

   // ADX filter: trend strength should be above minimum level
   return (currentADX >= ADXMinLevel);
}

//+------------------------------------------------------------------+
//| Check Candlestick Filter                                       |
//+------------------------------------------------------------------+
bool CEntryFilters::CheckCandlestickFilter(int orderType)
{
   // Get candlestick data for the specified timeframe
   MqlRates rates[3];

   if(CopyRates(Symbol(), CandlestickTimeframe, 0, 3, rates) != 3)
   {
      Print("[ENTRY_FILTERS] Failed to get candlestick data");
      return false;
   }

   // Analyze last completed candle (index 1)
   double open = rates[1].open;
   double high = rates[1].high;
   double low = rates[1].low;
   double close = rates[1].close;

   bool bullishCandle = (close > open);
   bool bearishCandle = (close < open);

   // Apply inversion if enabled
   if(InvertEntryDirection)
   {
      bool temp = bullishCandle;
      bullishCandle = bearishCandle;
      bearishCandle = temp;
   }

   // Check filter condition based on order type
   if(orderType == ORDER_TYPE_BUY)
   {
      return bullishCandle;
   }
   else if(orderType == ORDER_TYPE_SELL)
   {
      return bearishCandle;
   }

   return false;
}

//+------------------------------------------------------------------+
//| Validate Indicator Data                                        |
//+------------------------------------------------------------------+
bool CEntryFilters::ValidateIndicatorData()
{
   // Check if indicators are ready
   if(EMAFilter)
   {
      if(BarsCalculated(m_ema1Handle) < 2 ||
         BarsCalculated(m_ema2Handle) < 2 ||
         BarsCalculated(m_ema3Handle) < 2)
      {
         return false;
      }
   }

   if(RSIFilter)
   {
      if(BarsCalculated(m_rsiHandle) < 2)
      {
         return false;
      }
   }

   if(ADXFilter)
   {
      if(BarsCalculated(m_adxHandle) < 2)
      {
         return false;
      }
   }

   return true;
}

//+------------------------------------------------------------------+
//| Ghost Trading System Methods                                   |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Process Ghost Trades                                           |
//+------------------------------------------------------------------+
bool CEntryFilters::ProcessGhostTrades()
{
   if(!GhostTradeEnabled)
      return true;

   UpdateGhostTrades();

   // Check if we can open new ghost trades
   if(m_ghostTradeCount < GhostTradeMaxLevels)
   {
      // Generate ghost trade signal
      int signal = GenerateEntrySignal();
      if(signal != 0)
      {
         double currentPrice = (signal > 0) ? SymbolInfoDouble(Symbol(), SYMBOL_ASK) :
                                             SymbolInfoDouble(Symbol(), SYMBOL_BID);
         OpenGhostTrade(signal, currentPrice);
      }
   }

   return true;
}

//+------------------------------------------------------------------+
//| Open Ghost Trade                                               |
//+------------------------------------------------------------------+
void CEntryFilters::OpenGhostTrade(int direction, double price)
{
   if(m_ghostTradeCount >= GhostTradeMaxLevels)
      return;

   // Find empty slot
   for(int i = 0; i < GhostTradeMaxLevels; i++)
   {
      if(!m_ghostTrades[i].isActive)
      {
         m_ghostTrades[i].direction = direction;
         m_ghostTrades[i].entryPrice = price;
         m_ghostTrades[i].currentPrice = price;
         m_ghostTrades[i].profit = 0;
         m_ghostTrades[i].level = i + 1;
         m_ghostTrades[i].openTime = TimeCurrent();
         m_ghostTrades[i].isActive = true;

         m_ghostTradeCount++;

         Print("[ENTRY_FILTERS] Ghost trade opened - Level: " + IntegerToString(i + 1) +
               ", Direction: " + (direction > 0 ? "BUY" : "SELL") +
               ", Price: " + DoubleToString(price, 5));
         break;
      }
   }
}

//+------------------------------------------------------------------+
//| Update Ghost Trades                                            |
//+------------------------------------------------------------------+
void CEntryFilters::UpdateGhostTrades()
{
   if(!GhostTradeEnabled || m_ghostTradeCount == 0)
      return;

   double currentBid = SymbolInfoDouble(Symbol(), SYMBOL_BID);
   double currentAsk = SymbolInfoDouble(Symbol(), SYMBOL_ASK);
   double point = SymbolInfoDouble(Symbol(), SYMBOL_POINT);

   m_ghostTotalProfit = 0;

   for(int i = 0; i < GhostTradeMaxLevels; i++)
   {
      if(m_ghostTrades[i].isActive)
      {
         // Update current price and profit
         if(m_ghostTrades[i].direction > 0) // Buy
         {
            m_ghostTrades[i].currentPrice = currentBid;
            m_ghostTrades[i].profit = (currentBid - m_ghostTrades[i].entryPrice) / point;
         }
         else // Sell
         {
            m_ghostTrades[i].currentPrice = currentAsk;
            m_ghostTrades[i].profit = (m_ghostTrades[i].entryPrice - currentAsk) / point;
         }

         m_ghostTotalProfit += m_ghostTrades[i].profit;

         // Check for take profit
         if(m_ghostTrades[i].profit >= GhostTradeTakeProfit)
         {
            CloseGhostTrade(i);
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Close Ghost Trade                                              |
//+------------------------------------------------------------------+
void CEntryFilters::CloseGhostTrade(int index)
{
   if(index < 0 || index >= GhostTradeMaxLevels || !m_ghostTrades[index].isActive)
      return;

   Print("[ENTRY_FILTERS] Ghost trade closed - Level: " + IntegerToString(m_ghostTrades[index].level) +
         ", Profit: " + DoubleToString(m_ghostTrades[index].profit, 1) + " pips");

   m_ghostTrades[index].isActive = false;
   m_ghostTradeCount--;
}

//+------------------------------------------------------------------+
//| Generate Entry Signal                                           |
//+------------------------------------------------------------------+
int CEntryFilters::GenerateEntrySignal()
{
   // Check buy signal
   if(CheckEntryConditions(ORDER_TYPE_BUY))
   {
      return 1; // Buy signal
   }

   // Check sell signal
   if(CheckEntryConditions(ORDER_TYPE_SELL))
   {
      return -1; // Sell signal
   }

   return 0; // No signal
}

//+------------------------------------------------------------------+
//| Utility Methods                                                |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Reset Filters                                                  |
//+------------------------------------------------------------------+
void CEntryFilters::ResetFilters()
{
   m_emaFilterPassed = false;
   m_rsiFilterPassed = false;
   m_adxFilterPassed = false;
   m_candlestickFilterPassed = false;
}

//+------------------------------------------------------------------+
//| Log Filter Results                                             |
//+------------------------------------------------------------------+
void CEntryFilters::LogFilterResults()
{
   string filterStatus = "[ENTRY_FILTERS] Filter Results - ";

   if(EMAFilter)
      filterStatus += "EMA: " + (m_emaFilterPassed ? "PASS" : "FAIL") + " ";

   if(RSIFilter)
      filterStatus += "RSI: " + (m_rsiFilterPassed ? "PASS" : "FAIL") + " ";

   if(ADXFilter)
      filterStatus += "ADX: " + (m_adxFilterPassed ? "PASS" : "FAIL") + " ";

   if(CandlestickFilter)
      filterStatus += "Candle: " + (m_candlestickFilterPassed ? "PASS" : "FAIL") + " ";

   Print(filterStatus);
}

//+------------------------------------------------------------------+
//| Get Filter Status                                              |
//+------------------------------------------------------------------+
string CEntryFilters::GetFilterStatus()
{
   string status = "Filters: ";

   if(!EMAFilter && !RSIFilter && !ADXFilter && !CandlestickFilter)
   {
      status += "None Active";
   }
   else
   {
      if(EMAFilter) status += "EMA ";
      if(RSIFilter) status += "RSI ";
      if(ADXFilter) status += "ADX ";
      if(CandlestickFilter) status += "Candle ";
   }

   if(GhostTradeEnabled)
   {
      status += "| Ghost: " + IntegerToString(m_ghostTradeCount) + "/" +
                IntegerToString(GhostTradeMaxLevels) +
                " (P&L: " + DoubleToString(m_ghostTotalProfit, 1) + " pips)";
   }

   return status;
}

#endif // ENTRY_FILTERS_MQH

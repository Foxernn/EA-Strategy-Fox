//+------------------------------------------------------------------+
//|                                                  HeronCopier.mqh |
//|                                    Heron Copier Integration Module |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox - Heron Copier Module"
#property link      "https://www.mql5.com"
#property version   "1.00"

//+------------------------------------------------------------------+
//| Heron Copier Integration Class                                   |
//+------------------------------------------------------------------+
class CHeronCopier
{
private:
   // Connection settings
   bool              m_syncWithHeron;
   bool              m_isConnected;
   datetime          m_lastConnectionTime;
   datetime          m_lastSyncTime;
   int               m_connectionAttempts;
   int               m_maxConnectionAttempts;
   
   // Trade copying settings
   double            m_lotMultiplier;
   bool              m_copyBuyTrades;
   bool              m_copySellTrades;
   string            m_symbolPrefix;
   string            m_symbolSuffix;
   
   // Signal management
   struct TradeSignal
   {
      string         symbol;
      int            operation;
      double         volume;
      double         price;
      double         stopLoss;
      double         takeProfit;
      string         comment;
      datetime       timestamp;
      ulong          sourceTicket;
   };
   
   TradeSignal       m_pendingSignals[];
   int               m_signalCount;
   
   // Internal methods
   bool              EstablishConnection();
   bool              SendHeartbeat();
   bool              ProcessIncomingSignals();
   bool              ValidateSignal(TradeSignal &signal);
   string            MapSymbolName(string sourceSymbol);
   double            CalculateTargetLotSize(double sourceLotSize);
   
public:
   // Constructor and Destructor
                     CHeronCopier();
                    ~CHeronCopier();
   
   // Initialization and configuration
   bool              Initialize(bool syncEnabled);
   void              SetLotMultiplier(double multiplier);
   void              SetSymbolMapping(string prefix, string suffix);
   void              SetTradeFilters(bool copyBuy, bool copySell);
   
   // Connection management
   bool              Connect();
   void              Disconnect();
   bool              IsConnected();
   bool              CheckConnection();
   datetime          GetLastConnectionTime();
   
   // Signal processing
   bool              SendTradeSignal(string symbol, int operation, double volume, 
                                   double price, double sl, double tp, string comment);
   bool              ReceiveTradeSignals();
   int               GetPendingSignalCount();
   bool              ProcessNextSignal();
   void              ClearPendingSignals();
   
   // Status and monitoring
   string            GetConnectionStatus();
   string            GetLastError();
   void              LogCopierActivity(string activity, string details);
   
   // Utility methods
   bool              ValidateSymbolMapping(string symbol);
   double            GetOptimalLotSize(string symbol, double requestedLot);
   bool              IsSymbolTradeable(string symbol);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CHeronCopier::CHeronCopier()
{
   m_syncWithHeron = false;
   m_isConnected = false;
   m_lastConnectionTime = 0;
   m_lastSyncTime = 0;
   m_connectionAttempts = 0;
   m_maxConnectionAttempts = 5;
   
   m_lotMultiplier = 1.0;
   m_copyBuyTrades = true;
   m_copySellTrades = true;
   m_symbolPrefix = "";
   m_symbolSuffix = "";
   
   m_signalCount = 0;
   ArrayResize(m_pendingSignals, 0);
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CHeronCopier::~CHeronCopier()
{
   if(m_isConnected)
      Disconnect();
   
   ArrayFree(m_pendingSignals);
}

//+------------------------------------------------------------------+
//| Initialize Heron Copier                                         |
//+------------------------------------------------------------------+
bool CHeronCopier::Initialize(bool syncEnabled)
{
   m_syncWithHeron = syncEnabled;
   
   if(!m_syncWithHeron)
   {
      LogCopierActivity("INIT", "Heron Copier synchronization disabled");
      return true;
   }
   
   LogCopierActivity("INIT", "Initializing Heron Copier integration");
   
   // Reset connection state
   m_isConnected = false;
   m_connectionAttempts = 0;
   
   // Clear any pending signals
   ClearPendingSignals();
   
   LogCopierActivity("INIT", "Heron Copier initialization completed");
   return true;
}

//+------------------------------------------------------------------+
//| Set Lot Multiplier                                              |
//+------------------------------------------------------------------+
void CHeronCopier::SetLotMultiplier(double multiplier)
{
   if(multiplier > 0)
   {
      m_lotMultiplier = multiplier;
      LogCopierActivity("CONFIG", "Lot multiplier set to: " + DoubleToString(multiplier, 2));
   }
}

//+------------------------------------------------------------------+
//| Set Symbol Mapping                                              |
//+------------------------------------------------------------------+
void CHeronCopier::SetSymbolMapping(string prefix, string suffix)
{
   m_symbolPrefix = prefix;
   m_symbolSuffix = suffix;
   LogCopierActivity("CONFIG", "Symbol mapping set - Prefix: '" + prefix + "', Suffix: '" + suffix + "'");
}

//+------------------------------------------------------------------+
//| Set Trade Filters                                               |
//+------------------------------------------------------------------+
void CHeronCopier::SetTradeFilters(bool copyBuy, bool copySell)
{
   m_copyBuyTrades = copyBuy;
   m_copySellTrades = copySell;
   LogCopierActivity("CONFIG", "Trade filters - Buy: " + (copyBuy ? "Yes" : "No") + 
                               ", Sell: " + (copySell ? "Yes" : "No"));
}

//+------------------------------------------------------------------+
//| Connect to Heron Copier                                         |
//+------------------------------------------------------------------+
bool CHeronCopier::Connect()
{
   if(!m_syncWithHeron)
      return true;
   
   if(m_isConnected)
      return true;
   
   m_connectionAttempts++;
   
   if(m_connectionAttempts > m_maxConnectionAttempts)
   {
      LogCopierActivity("ERROR", "Maximum connection attempts exceeded");
      return false;
   }
   
   LogCopierActivity("CONNECT", "Attempting connection (attempt " + 
                     IntegerToString(m_connectionAttempts) + ")");
   
   // Simulate connection process (in real implementation, this would connect to Heron API)
   if(EstablishConnection())
   {
      m_isConnected = true;
      m_lastConnectionTime = TimeCurrent();
      LogCopierActivity("CONNECT", "Successfully connected to Heron Copier");
      return true;
   }
   
   LogCopierActivity("ERROR", "Failed to connect to Heron Copier");
   return false;
}

//+------------------------------------------------------------------+
//| Disconnect from Heron Copier                                    |
//+------------------------------------------------------------------+
void CHeronCopier::Disconnect()
{
   if(m_isConnected)
   {
      m_isConnected = false;
      LogCopierActivity("DISCONNECT", "Disconnected from Heron Copier");
   }
}

//+------------------------------------------------------------------+
//| Check if Connected                                              |
//+------------------------------------------------------------------+
bool CHeronCopier::IsConnected()
{
   return m_isConnected && m_syncWithHeron;
}

//+------------------------------------------------------------------+
//| Check Connection Status                                         |
//+------------------------------------------------------------------+
bool CHeronCopier::CheckConnection()
{
   if(!m_syncWithHeron)
      return true;
   
   if(!m_isConnected)
      return false;
   
   // Send heartbeat to verify connection
   if(!SendHeartbeat())
   {
      m_isConnected = false;
      LogCopierActivity("ERROR", "Connection lost - heartbeat failed");
      return false;
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Send Trade Signal                                               |
//+------------------------------------------------------------------+
bool CHeronCopier::SendTradeSignal(string symbol, int operation, double volume, 
                                  double price, double sl, double tp, string comment)
{
   if(!IsConnected())
      return false;
   
   // Create signal structure
   TradeSignal signal;
   signal.symbol = symbol;
   signal.operation = operation;
   signal.volume = volume;
   signal.price = price;
   signal.stopLoss = sl;
   signal.takeProfit = tp;
   signal.comment = comment;
   signal.timestamp = TimeCurrent();
   signal.sourceTicket = 0; // Will be set when trade is executed
   
   // Validate signal
   if(!ValidateSignal(signal))
   {
      LogCopierActivity("ERROR", "Invalid signal for symbol: " + symbol);
      return false;
   }
   
   // In real implementation, send signal to Heron API
   LogCopierActivity("SIGNAL_SENT", "Signal sent - " + symbol + " " + 
                     (operation == ORDER_TYPE_BUY ? "BUY" : "SELL") + " " + 
                     DoubleToString(volume, 2));
   
   return true;
}

//+------------------------------------------------------------------+
//| Receive Trade Signals                                           |
//+------------------------------------------------------------------+
bool CHeronCopier::ReceiveTradeSignals()
{
   if(!IsConnected())
      return false;
   
   // In real implementation, this would query Heron API for new signals
   return ProcessIncomingSignals();
}

//+------------------------------------------------------------------+
//| Get Pending Signal Count                                        |
//+------------------------------------------------------------------+
int CHeronCopier::GetPendingSignalCount()
{
   return m_signalCount;
}

//+------------------------------------------------------------------+
//| Process Next Signal                                             |
//+------------------------------------------------------------------+
bool CHeronCopier::ProcessNextSignal()
{
   if(m_signalCount <= 0)
      return false;
   
   TradeSignal signal = m_pendingSignals[0];
   
   // Map symbol name
   string targetSymbol = MapSymbolName(signal.symbol);
   
   // Calculate target lot size
   double targetLotSize = CalculateTargetLotSize(signal.volume);
   
   // Validate target symbol
   if(!IsSymbolTradeable(targetSymbol))
   {
      LogCopierActivity("ERROR", "Target symbol not tradeable: " + targetSymbol);
      return false;
   }
   
   LogCopierActivity("SIGNAL_PROCESSED", "Processing signal for " + targetSymbol + 
                     " with lot size " + DoubleToString(targetLotSize, 2));
   
   // Remove processed signal
   for(int i = 0; i < m_signalCount - 1; i++)
   {
      m_pendingSignals[i] = m_pendingSignals[i + 1];
   }
   m_signalCount--;
   
   return true;
}

//+------------------------------------------------------------------+
//| Clear Pending Signals                                           |
//+------------------------------------------------------------------+
void CHeronCopier::ClearPendingSignals()
{
   m_signalCount = 0;
   ArrayResize(m_pendingSignals, 0);
   LogCopierActivity("CLEAR", "Pending signals cleared");
}

//+------------------------------------------------------------------+
//| Get Connection Status                                           |
//+------------------------------------------------------------------+
string CHeronCopier::GetConnectionStatus()
{
   if(!m_syncWithHeron)
      return "Disabled";
   
   if(m_isConnected)
      return "Connected";
   
   return "Disconnected";
}

//+------------------------------------------------------------------+
//| Get Last Error                                                  |
//+------------------------------------------------------------------+
string CHeronCopier::GetLastError()
{
   if(m_connectionAttempts > m_maxConnectionAttempts)
      return "Maximum connection attempts exceeded";
   
   if(!m_isConnected && m_syncWithHeron)
      return "Not connected to Heron Copier";
   
   return "No error";
}

//+------------------------------------------------------------------+
//| Log Copier Activity                                             |
//+------------------------------------------------------------------+
void CHeronCopier::LogCopierActivity(string activity, string details)
{
   string logMessage = "[HERON_COPIER] " + TimeToString(TimeCurrent(), TIME_DATE|TIME_SECONDS) +
                      " - " + activity + ": " + details;
   Print(logMessage);
}

//+------------------------------------------------------------------+
//| Private Methods Implementation                                   |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Establish Connection                                             |
//+------------------------------------------------------------------+
bool CHeronCopier::EstablishConnection()
{
   // Simulate connection establishment
   // In real implementation, this would:
   // 1. Connect to Heron Copier API endpoint
   // 2. Authenticate with credentials
   // 3. Establish WebSocket or TCP connection
   // 4. Verify connection stability

   Sleep(100); // Simulate connection delay

   // For simulation, randomly succeed/fail based on attempt number
   if(m_connectionAttempts <= 2)
      return true;

   return (MathRand() % 100) > 30; // 70% success rate
}

//+------------------------------------------------------------------+
//| Send Heartbeat                                                  |
//+------------------------------------------------------------------+
bool CHeronCopier::SendHeartbeat()
{
   // Simulate heartbeat
   // In real implementation, this would send a ping to Heron API

   m_lastSyncTime = TimeCurrent();
   return true;
}

//+------------------------------------------------------------------+
//| Process Incoming Signals                                        |
//+------------------------------------------------------------------+
bool CHeronCopier::ProcessIncomingSignals()
{
   // Simulate receiving signals
   // In real implementation, this would:
   // 1. Query Heron API for new signals
   // 2. Parse signal data
   // 3. Add to pending signals queue

   // For simulation, occasionally add a test signal
   if((MathRand() % 1000) < 5) // 0.5% chance per call
   {
      TradeSignal signal;
      signal.symbol = "EURUSD";
      signal.operation = (MathRand() % 2 == 0) ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
      signal.volume = 0.01;
      signal.price = 1.1000;
      signal.stopLoss = 0;
      signal.takeProfit = 0;
      signal.comment = "Heron Signal";
      signal.timestamp = TimeCurrent();
      signal.sourceTicket = MathRand();

      // Add to pending signals
      ArrayResize(m_pendingSignals, m_signalCount + 1);
      m_pendingSignals[m_signalCount] = signal;
      m_signalCount++;

      LogCopierActivity("SIGNAL_RECEIVED", "New signal received for " + signal.symbol);
   }

   return true;
}

//+------------------------------------------------------------------+
//| Validate Signal                                                 |
//+------------------------------------------------------------------+
bool CHeronCopier::ValidateSignal(TradeSignal &signal)
{
   // Check symbol
   if(StringLen(signal.symbol) < 3)
      return false;

   // Check operation type
   if(signal.operation != ORDER_TYPE_BUY && signal.operation != ORDER_TYPE_SELL)
      return false;

   // Check volume
   if(signal.volume <= 0)
      return false;

   // Check price
   if(signal.price <= 0)
      return false;

   // Check trade filters
   if(signal.operation == ORDER_TYPE_BUY && !m_copyBuyTrades)
      return false;

   if(signal.operation == ORDER_TYPE_SELL && !m_copySellTrades)
      return false;

   return true;
}

//+------------------------------------------------------------------+
//| Map Symbol Name                                                 |
//+------------------------------------------------------------------+
string CHeronCopier::MapSymbolName(string sourceSymbol)
{
   string targetSymbol = m_symbolPrefix + sourceSymbol + m_symbolSuffix;

   // Validate mapped symbol exists
   if(!ValidateSymbolMapping(targetSymbol))
   {
      LogCopierActivity("WARNING", "Symbol mapping failed for: " + sourceSymbol +
                       " -> " + targetSymbol + ", using original");
      return sourceSymbol;
   }

   return targetSymbol;
}

//+------------------------------------------------------------------+
//| Calculate Target Lot Size                                       |
//+------------------------------------------------------------------+
double CHeronCopier::CalculateTargetLotSize(double sourceLotSize)
{
   double targetLotSize = sourceLotSize * m_lotMultiplier;

   // Get optimal lot size for current symbol
   return GetOptimalLotSize(Symbol(), targetLotSize);
}

//+------------------------------------------------------------------+
//| Validate Symbol Mapping                                         |
//+------------------------------------------------------------------+
bool CHeronCopier::ValidateSymbolMapping(string symbol)
{
   // Check if symbol exists in Market Watch
   return SymbolSelect(symbol, true);
}

//+------------------------------------------------------------------+
//| Get Optimal Lot Size                                           |
//+------------------------------------------------------------------+
double CHeronCopier::GetOptimalLotSize(string symbol, double requestedLot)
{
   double minLot = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MIN);
   double maxLot = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MAX);
   double lotStep = SymbolInfoDouble(symbol, SYMBOL_VOLUME_STEP);

   // Ensure lot size is within bounds
   if(requestedLot < minLot)
      return minLot;

   if(requestedLot > maxLot)
      return maxLot;

   // Round to nearest lot step
   return MathRound(requestedLot / lotStep) * lotStep;
}

//+------------------------------------------------------------------+
//| Check if Symbol is Tradeable                                   |
//+------------------------------------------------------------------+
bool CHeronCopier::IsSymbolTradeable(string symbol)
{
   // Check if symbol exists
   if(!SymbolSelect(symbol, true))
      return false;

   // Check if trading is allowed
   if(!SymbolInfoInteger(symbol, SYMBOL_TRADE_MODE))
      return false;

   // Check if symbol has quotes
   double bid = SymbolInfoDouble(symbol, SYMBOL_BID);
   double ask = SymbolInfoDouble(symbol, SYMBOL_ASK);

   return (bid > 0 && ask > 0);
}

//+------------------------------------------------------------------+
//| Get Last Connection Time                                        |
//+------------------------------------------------------------------+
datetime CHeronCopier::GetLastConnectionTime()
{
   return m_lastConnectionTime;
}

//+------------------------------------------------------------------+
//| Trade Copying and Execution Methods                             |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Execute Trade Copy                                              |
//+------------------------------------------------------------------+
bool CHeronCopier::ExecuteTradeCopy(string symbol, int operation, double volume,
                                   double price, double sl, double tp, string comment)
{
   if(!IsConnected())
   {
      LogCopierActivity("ERROR", "Cannot execute trade copy - not connected");
      return false;
   }

   // Map symbol name for target broker
   string targetSymbol = MapSymbolName(symbol);
   if(!IsSymbolTradeable(targetSymbol))
   {
      LogCopierActivity("ERROR", "Target symbol not tradeable: " + targetSymbol);
      return false;
   }

   // Calculate optimal lot size for target account
   double targetLotSize = CalculateTargetLotSize(volume);
   if(targetLotSize <= 0)
   {
      LogCopierActivity("ERROR", "Invalid lot size calculated: " + DoubleToString(targetLotSize, 2));
      return false;
   }

   // Validate trade parameters
   if(!ValidateTradeParameters(targetSymbol, operation, targetLotSize, price, sl, tp))
   {
      LogCopierActivity("ERROR", "Trade parameter validation failed");
      return false;
   }

   // Execute the trade
   bool result = ExecuteTradeOrder(targetSymbol, operation, targetLotSize, price, sl, tp, comment);

   if(result)
   {
      LogCopierActivity("TRADE_EXECUTED", "Successfully copied trade: " + targetSymbol +
                       " " + (operation == ORDER_TYPE_BUY ? "BUY" : "SELL") +
                       " " + DoubleToString(targetLotSize, 2));
   }
   else
   {
      LogCopierActivity("ERROR", "Failed to execute trade copy");
   }

   return result;
}

//+------------------------------------------------------------------+
//| Validate Trade Parameters                                       |
//+------------------------------------------------------------------+
bool CHeronCopier::ValidateTradeParameters(string symbol, int operation, double volume,
                                          double price, double sl, double tp)
{
   // Check symbol validity
   if(!SymbolSelect(symbol, true))
   {
      LogCopierActivity("ERROR", "Symbol not available: " + symbol);
      return false;
   }

   // Check operation type
   if(operation != ORDER_TYPE_BUY && operation != ORDER_TYPE_SELL)
   {
      LogCopierActivity("ERROR", "Invalid operation type: " + IntegerToString(operation));
      return false;
   }

   // Check volume limits
   double minLot = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MIN);
   double maxLot = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MAX);

   if(volume < minLot || volume > maxLot)
   {
      LogCopierActivity("ERROR", "Volume out of range: " + DoubleToString(volume, 2) +
                       " (Min: " + DoubleToString(minLot, 2) +
                       ", Max: " + DoubleToString(maxLot, 2) + ")");
      return false;
   }

   // Check price validity
   if(price <= 0)
   {
      LogCopierActivity("ERROR", "Invalid price: " + DoubleToString(price, 5));
      return false;
   }

   // Check spread conditions
   double currentSpread = (SymbolInfoDouble(symbol, SYMBOL_ASK) -
                          SymbolInfoDouble(symbol, SYMBOL_BID)) / SymbolInfoDouble(symbol, SYMBOL_POINT);

   if(currentSpread > 50) // Maximum 50 pip spread
   {
      LogCopierActivity("WARNING", "High spread detected: " + DoubleToString(currentSpread, 1) + " pips");
   }

   return true;
}

//+------------------------------------------------------------------+
//| Execute Trade Order                                             |
//+------------------------------------------------------------------+
bool CHeronCopier::ExecuteTradeOrder(string symbol, int operation, double volume,
                                    double price, double sl, double tp, string comment)
{
   // Create trade request structure
   MqlTradeRequest request = {};
   MqlTradeResult result = {};

   // Fill trade request
   request.action = TRADE_ACTION_DEAL;
   request.symbol = symbol;
   request.volume = volume;
   request.type = (ENUM_ORDER_TYPE)operation;
   request.deviation = 10;
   request.comment = "Heron Copy: " + comment;

   // Set price based on operation type
   if(operation == ORDER_TYPE_BUY)
   {
      request.price = SymbolInfoDouble(symbol, SYMBOL_ASK);
   }
   else
   {
      request.price = SymbolInfoDouble(symbol, SYMBOL_BID);
   }

   // Set stop loss and take profit if provided
   if(sl > 0)
      request.sl = sl;
   if(tp > 0)
      request.tp = tp;

   // Execute trade with retry logic
   int attempts = 0;
   bool success = false;

   while(attempts < 3 && !success)
   {
      attempts++;

      if(OrderSend(request, result))
      {
         if(result.retcode == TRADE_RETCODE_DONE)
         {
            success = true;
            LogCopierActivity("TRADE_SUCCESS", "Order executed successfully. Ticket: " +
                             IntegerToString(result.order) + ", Deal: " + IntegerToString(result.deal));
         }
         else
         {
            LogCopierActivity("ERROR", "Trade failed with retcode: " + IntegerToString(result.retcode) +
                             " - " + result.comment);

            // Wait before retry
            if(attempts < 3)
               Sleep(1000);
         }
      }
      else
      {
         LogCopierActivity("ERROR", "OrderSend failed on attempt " + IntegerToString(attempts));
         if(attempts < 3)
            Sleep(1000);
      }
   }

   return success;
}

//+------------------------------------------------------------------+
//| Position Management and Equity Calculations                     |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Calculate Position Size Based on Equity Ratio                  |
//+------------------------------------------------------------------+
double CHeronCopier::CalculateEquityBasedLotSize(double sourceEquity, double sourceLotSize)
{
   double targetEquity = AccountInfoDouble(ACCOUNT_EQUITY);

   if(sourceEquity <= 0 || targetEquity <= 0)
   {
      LogCopierActivity("ERROR", "Invalid equity values - Source: " + DoubleToString(sourceEquity, 2) +
                       ", Target: " + DoubleToString(targetEquity, 2));
      return 0;
   }

   // Calculate equity ratio
   double equityRatio = targetEquity / sourceEquity;

   // Apply lot multiplier
   double calculatedLotSize = sourceLotSize * equityRatio * m_lotMultiplier;

   // Get optimal lot size considering broker limits
   double finalLotSize = GetOptimalLotSize(Symbol(), calculatedLotSize);

   LogCopierActivity("LOT_CALC", "Equity ratio: " + DoubleToString(equityRatio, 4) +
                    ", Source lot: " + DoubleToString(sourceLotSize, 2) +
                    ", Calculated: " + DoubleToString(calculatedLotSize, 2) +
                    ", Final: " + DoubleToString(finalLotSize, 2));

   return finalLotSize;
}

//+------------------------------------------------------------------+
//| Monitor and Manage Copied Positions                            |
//+------------------------------------------------------------------+
bool CHeronCopier::ManageCopiedPositions()
{
   if(!IsConnected())
      return false;

   int totalPositions = PositionsTotal();
   int managedPositions = 0;

   for(int i = 0; i < totalPositions; i++)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket <= 0)
         continue;

      string comment = PositionGetString(POSITION_COMMENT);

      // Check if this is a copied position
      if(StringFind(comment, "Heron Copy:") >= 0)
      {
         managedPositions++;

         // Monitor position for risk management
         if(!MonitorPositionRisk(ticket))
         {
            LogCopierActivity("WARNING", "Risk monitoring failed for position: " + IntegerToString(ticket));
         }
      }
   }

   LogCopierActivity("POSITION_MGMT", "Managing " + IntegerToString(managedPositions) +
                    " copied positions out of " + IntegerToString(totalPositions) + " total");

   return true;
}

//+------------------------------------------------------------------+
//| Monitor Individual Position Risk                               |
//+------------------------------------------------------------------+
bool CHeronCopier::MonitorPositionRisk(ulong ticket)
{
   if(!PositionSelectByTicket(ticket))
      return false;

   double positionProfit = PositionGetDouble(POSITION_PROFIT);
   double positionVolume = PositionGetDouble(POSITION_VOLUME);
   string positionSymbol = PositionGetString(POSITION_SYMBOL);

   // Calculate position risk as percentage of equity
   double accountEquity = AccountInfoDouble(ACCOUNT_EQUITY);
   double riskPercentage = (MathAbs(positionProfit) / accountEquity) * 100.0;

   // Log high-risk positions
   if(riskPercentage > 5.0) // 5% risk threshold
   {
      LogCopierActivity("HIGH_RISK", "Position " + IntegerToString(ticket) +
                       " risk: " + DoubleToString(riskPercentage, 2) + "% of equity");
   }

   return true;
}

//+------------------------------------------------------------------+
//| Close Copied Position                                          |
//+------------------------------------------------------------------+
bool CHeronCopier::CloseCopiedPosition(ulong ticket, string reason)
{
   if(!PositionSelectByTicket(ticket))
   {
      LogCopierActivity("ERROR", "Cannot select position for closing: " + IntegerToString(ticket));
      return false;
   }

   string symbol = PositionGetString(POSITION_SYMBOL);
   double volume = PositionGetDouble(POSITION_VOLUME);
   ENUM_POSITION_TYPE positionType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

   // Create close request
   MqlTradeRequest request = {};
   MqlTradeResult result = {};

   request.action = TRADE_ACTION_DEAL;
   request.symbol = symbol;
   request.volume = volume;
   request.position = ticket;
   request.comment = "Heron Close: " + reason;

   // Set close price and type
   if(positionType == POSITION_TYPE_BUY)
   {
      request.type = ORDER_TYPE_SELL;
      request.price = SymbolInfoDouble(symbol, SYMBOL_BID);
   }
   else
   {
      request.type = ORDER_TYPE_BUY;
      request.price = SymbolInfoDouble(symbol, SYMBOL_ASK);
   }

   // Execute close order
   if(OrderSend(request, result))
   {
      if(result.retcode == TRADE_RETCODE_DONE)
      {
         LogCopierActivity("POSITION_CLOSED", "Position " + IntegerToString(ticket) +
                          " closed successfully. Reason: " + reason);
         return true;
      }
      else
      {
         LogCopierActivity("ERROR", "Failed to close position " + IntegerToString(ticket) +
                          ". Retcode: " + IntegerToString(result.retcode));
      }
   }
   else
   {
      LogCopierActivity("ERROR", "OrderSend failed for position close: " + IntegerToString(ticket));
   }

   return false;
}

//+------------------------------------------------------------------+
//| Get Copy Statistics                                            |
//+------------------------------------------------------------------+
void CHeronCopier::GetCopyStatistics(int &totalCopied, int &successfulCopies,
                                    int &failedCopies, double &totalVolumeCopied)
{
   // This would be implemented with persistent storage
   // For now, return placeholder values
   totalCopied = 0;
   successfulCopies = 0;
   failedCopies = 0;
   totalVolumeCopied = 0.0;

   // In a full implementation, these would be tracked in class variables
   // and persisted to files or global variables
}

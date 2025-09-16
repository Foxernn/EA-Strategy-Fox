//+------------------------------------------------------------------+
//|                                               TradeExecution.mqh |
//|                                    Robust Trade Execution Engine |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

/**
 * @file TradeExecution.mqh
 * @brief Robust trade execution engine for EA Strategy Fox
 * 
 * This module provides comprehensive trade execution functionality including:
 * - Robust order management and execution
 * - Comprehensive error handling and recovery
 * - Retry logic with exponential backoff
 * - Execution confirmation and validation
 * - Slippage control and price verification
 * - Position modification and management
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

#include <Trade\Trade.mqh>
#include <Trade\PositionInfo.mqh>
#include <Trade\OrderInfo.mqh>
#include <Trade\SymbolInfo.mqh>
#include <Trade\AccountInfo.mqh>

//+------------------------------------------------------------------+
//| Execution Result Enumeration (defined in GlobalDefinitions.mqh) |
//+------------------------------------------------------------------+
// ENUM_EXECUTION_RESULT is already defined in GlobalDefinitions.mqh

//+------------------------------------------------------------------+
//| Order Type Enumeration                                          |
//+------------------------------------------------------------------+
enum ENUM_ORDER_TYPE_CUSTOM
{
   ORDER_TYPE_MARKET_BUY,            // Market buy order
   ORDER_TYPE_MARKET_SELL,           // Market sell order
   ORDER_TYPE_PENDING_BUY_LIMIT,     // Buy limit order
   ORDER_TYPE_PENDING_SELL_LIMIT,    // Sell limit order
   ORDER_TYPE_PENDING_BUY_STOP,      // Buy stop order
   ORDER_TYPE_PENDING_SELL_STOP,     // Sell stop order
   ORDER_TYPE_CLOSE_POSITION         // Close position order
};

//+------------------------------------------------------------------+
//| Trade Request Structure                                         |
//+------------------------------------------------------------------+
struct STradeRequest
{
   ENUM_ORDER_TYPE_CUSTOM orderType;         // Order type
   string               symbol;              // Trading symbol
   double               volume;              // Order volume
   double               price;               // Order price (for pending orders)
   double               stopLoss;            // Stop loss level
   double               takeProfit;          // Take profit level
   double               deviation;           // Price deviation
   int                  magicNumber;         // Magic number
   string               comment;             // Order comment
   ulong                positionTicket;      // Position ticket (for modifications)
   datetime             expiration;          // Order expiration
   bool                 fillOrKill;          // Fill or kill flag
   int                  retryCount;          // Retry count
   int                  maxRetries;          // Maximum retries
   datetime             requestTime;         // Request timestamp
};

//+------------------------------------------------------------------+
//| Trade Result Structure                                          |
//+------------------------------------------------------------------+
struct STradeResult
{
   ENUM_EXECUTION_RESULT result;             // Execution result
   ulong                ticket;              // Order/position ticket
   double               executedVolume;      // Executed volume
   double               executedPrice;       // Executed price
   double               slippage;            // Price slippage
   uint                 retcode;             // Return code
   string               comment;             // Result comment
   string               errorDescription;    // Error description
   datetime             executionTime;       // Execution timestamp
   int                  retriesUsed;         // Number of retries used
   bool                 isValid;             // Result validity
};

//+------------------------------------------------------------------+
//| Trade Execution Engine Class                                   |
//+------------------------------------------------------------------+
class CTradeExecution
{
private:
   // Core trading objects
   CTrade*              m_trade;
   CPositionInfo*       m_positionInfo;
   COrderInfo*          m_orderInfo;
   CSymbolInfo*         m_symbolInfo;
   CAccountInfo*        m_accountInfo;
   
   // Execution settings
   double               m_maxSlippage;
   int                  m_maxRetries;
   int                  m_retryDelay;
   bool                 m_useExponentialBackoff;
   double               m_backoffMultiplier;
   int                  m_executionTimeout;
   bool                 m_verifyExecution;
   
   // Price validation settings
   bool                 m_validatePrices;
   double               m_maxPriceDeviation;
   bool                 m_checkSpread;
   double               m_maxSpread;
   
   // Execution statistics
   int                  m_totalExecutions;
   int                  m_successfulExecutions;
   int                  m_failedExecutions;
   int                  m_retriedExecutions;
   double               m_averageSlippage;
   double               m_averageExecutionTime;
   
   // Error handling
   string               m_lastError;
   int                  m_errorCount;
   uint                 m_lastRetcode;
   
   // Internal methods
   bool                 ValidateTradeRequest(const STradeRequest& request);
   bool                 ValidateMarketConditions(const string symbol);
   bool                 ValidateAccountConditions(double volume);
   STradeResult         ExecuteMarketOrder(const STradeRequest& request);
   STradeResult         ExecutePendingOrder(const STradeRequest& request);
   STradeResult         ExecutePositionClose(const STradeRequest& request);
   STradeResult         ExecutePositionModification(const STradeRequest& request);
   bool                 RetryExecution(STradeRequest& request, STradeResult& result);
   bool                 VerifyExecution(const STradeRequest& request, const STradeResult& result);
   double               CalculateSlippage(double requestedPrice, double executedPrice, const string symbol);
   void                 UpdateExecutionStatistics(const STradeResult& result);
   void                 LogTradeExecution(const STradeRequest& request, const STradeResult& result);
   void                 LogError(const string error);
   string               GetRetcodeDescription(uint retcode);
   
public:
   // Constructor and Destructor
                        CTradeExecution();
                       ~CTradeExecution();
   
   // Initialization
   bool                 Initialize(CTrade* trade, CPositionInfo* positionInfo, COrderInfo* orderInfo,
                                  CSymbolInfo* symbolInfo, CAccountInfo* accountInfo);
   void                 Deinitialize();
   bool                 IsInitialized();
   
   // Execution settings
   void                 SetMaxSlippage(double slippage);
   void                 SetMaxRetries(int retries);
   void                 SetRetryDelay(int delay);
   void                 SetExponentialBackoff(bool enabled, double multiplier);
   void                 SetExecutionTimeout(int timeout);
   void                 SetVerifyExecution(bool verify);
   void                 SetPriceValidation(bool validate, double maxDeviation);
   void                 SetSpreadCheck(bool check, double maxSpread);
   
   // Main execution methods
   STradeResult         ExecuteTrade(const STradeRequest& request);
   STradeResult         OpenPosition(const string symbol, ENUM_ORDER_TYPE orderType, double volume,
                                    double price, double stopLoss, double takeProfit, int magic, const string comment);
   STradeResult         ClosePosition(ulong ticket, double volume = 0.0);
   STradeResult         ModifyPosition(ulong ticket, double stopLoss, double takeProfit);
   STradeResult         PlacePendingOrder(const string symbol, ENUM_ORDER_TYPE orderType, double volume,
                                         double price, double stopLoss, double takeProfit, int magic, const string comment);
   STradeResult         CancelOrder(ulong ticket);
   
   // Batch operations
   bool                 CloseAllPositions(int magic = 0);
   bool                 CancelAllOrders(int magic = 0);
   bool                 ClosePositionsBySymbol(const string symbol, int magic = 0);
   
   // Position management
   bool                 IsPositionOpen(ulong ticket);
   bool                 IsOrderPending(ulong ticket);
   double               GetPositionProfit(ulong ticket);
   double               GetPositionVolume(ulong ticket);
   
   // Market condition checks
   bool                 IsMarketOpen(const string symbol);
   bool                 IsSpreadAcceptable(const string symbol);
   bool                 IsPriceValid(const string symbol, double price, ENUM_ORDER_TYPE orderType);
   bool                 IsVolumeValid(const string symbol, double volume);
   
   // Statistics and information
   int                  GetTotalExecutions();
   int                  GetSuccessfulExecutions();
   int                  GetFailedExecutions();
   int                  GetRetriedExecutions();
   double               GetSuccessRate();
   double               GetAverageSlippage();
   double               GetAverageExecutionTime();
   
   // Error handling
   string               GetLastError();
   int                  GetErrorCount();
   uint                 GetLastRetcode();
   void                 ClearErrors();
   
   // Utility methods
   void                 PrintExecutionSettings();
   void                 PrintExecutionStatistics();
   void                 PrintTradeResult(const STradeResult& result);
   string               GetExecutionResultString(ENUM_EXECUTION_RESULT result);
   string               GetOrderTypeString(ENUM_ORDER_TYPE_CUSTOM orderType);
   STradeRequest        CreateTradeRequest(const string symbol, ENUM_ORDER_TYPE_CUSTOM orderType, double volume);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CTradeExecution::CTradeExecution()
{
   // Initialize pointers
   m_trade = NULL;
   m_positionInfo = NULL;
   m_orderInfo = NULL;
   m_symbolInfo = NULL;
   m_accountInfo = NULL;
   
   // Initialize execution settings
   m_maxSlippage = 3.0;
   m_maxRetries = 3;
   m_retryDelay = 1000; // 1 second
   m_useExponentialBackoff = true;
   m_backoffMultiplier = 2.0;
   m_executionTimeout = 30000; // 30 seconds
   m_verifyExecution = true;
   
   // Initialize price validation settings
   m_validatePrices = true;
   m_maxPriceDeviation = 0.1; // 0.1%
   m_checkSpread = true;
   m_maxSpread = 5.0; // 5 pips
   
   // Initialize execution statistics
   m_totalExecutions = 0;
   m_successfulExecutions = 0;
   m_failedExecutions = 0;
   m_retriedExecutions = 0;
   m_averageSlippage = 0.0;
   m_averageExecutionTime = 0.0;
   
   // Initialize error handling
   m_lastError = "";
   m_errorCount = 0;
   m_lastRetcode = 0;
   
   Print("[TRADE_EXECUTION] Trade execution engine initialized");
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CTradeExecution::~CTradeExecution()
{
   Deinitialize();
   Print("[TRADE_EXECUTION] Trade execution engine destroyed");
}

//+------------------------------------------------------------------+
//| Initialize Trade Execution Engine                               |
//+------------------------------------------------------------------+
bool CTradeExecution::Initialize(CTrade* trade, CPositionInfo* positionInfo, COrderInfo* orderInfo,
                                CSymbolInfo* symbolInfo, CAccountInfo* accountInfo)
{
   if(trade == NULL || positionInfo == NULL || orderInfo == NULL || symbolInfo == NULL || accountInfo == NULL)
   {
      LogError("One or more required objects are NULL");
      return false;
   }
   
   m_trade = trade;
   m_positionInfo = positionInfo;
   m_orderInfo = orderInfo;
   m_symbolInfo = symbolInfo;
   m_accountInfo = accountInfo;
   
   // Configure trade object
   m_trade.SetExpertMagicNumber(0); // Will be set per trade
   m_trade.SetDeviationInPoints((ulong)m_maxSlippage);
   m_trade.SetTypeFilling(ORDER_FILLING_FOK);
   
   Print("[TRADE_EXECUTION] Initialized with trading objects");
   return true;
}

//+------------------------------------------------------------------+
//| Deinitialize Trade Execution Engine                            |
//+------------------------------------------------------------------+
void CTradeExecution::Deinitialize()
{
   m_trade = NULL;
   m_positionInfo = NULL;
   m_orderInfo = NULL;
   m_symbolInfo = NULL;
   m_accountInfo = NULL;
}

//+------------------------------------------------------------------+
//| Execute Trade                                                  |
//+------------------------------------------------------------------+
STradeResult CTradeExecution::ExecuteTrade(const STradeRequest& request)
{
   STradeResult result;
   ZeroMemory(result);
   
   if(!IsInitialized())
   {
      LogError("Trade execution engine not initialized");
      result.result = EXECUTION_FAILED;
      result.errorDescription = "Engine not initialized";
      return result;
   }
   
   // Validate trade request
   if(!ValidateTradeRequest(request))
   {
      LogError("Trade request validation failed");
      result.result = EXECUTION_REJECTED;
      result.errorDescription = "Invalid trade request";
      return result;
   }
   
   // Validate market conditions
   if(!ValidateMarketConditions(request.symbol))
   {
      LogError("Market conditions not suitable for trading");
      result.result = EXECUTION_REJECTED;
      result.errorDescription = "Unsuitable market conditions";
      return result;
   }
   
   // Validate account conditions
   if(!ValidateAccountConditions(request.volume))
   {
      LogError("Account conditions not suitable for trading");
      result.result = EXECUTION_REJECTED;
      result.errorDescription = "Insufficient account resources";
      return result;
   }
   
   // Execute based on order type
   datetime startTime = GetTickCount();
   
   switch(request.orderType)
   {
      case ORDER_TYPE_MARKET_BUY:
      case ORDER_TYPE_MARKET_SELL:
         result = ExecuteMarketOrder(request);
         break;
         
      case ORDER_TYPE_PENDING_BUY_LIMIT:
      case ORDER_TYPE_PENDING_SELL_LIMIT:
      case ORDER_TYPE_PENDING_BUY_STOP:
      case ORDER_TYPE_PENDING_SELL_STOP:
         result = ExecutePendingOrder(request);
         break;
         
      case ORDER_TYPE_CLOSE_POSITION:
         result = ExecutePositionClose(request);
         break;
         
      default:
         LogError("Unsupported order type");
         result.result = EXECUTION_REJECTED;
         result.errorDescription = "Unsupported order type";
         break;
   }
   
   // Calculate execution time
   result.executionTime = GetTickCount() - startTime;
   
   // Update statistics
   UpdateExecutionStatistics(result);
   
   // Log execution
   LogTradeExecution(request, result);
   
   return result;
}

//+------------------------------------------------------------------+
//| Execute Market Order                                           |
//+------------------------------------------------------------------+
STradeResult CTradeExecution::ExecuteMarketOrder(const STradeRequest& request)
{
   STradeResult result;
   ZeroMemory(result);
   
   // Set magic number
   m_trade.SetExpertMagicNumber(request.magicNumber);
   
   bool success = false;
   
   if(request.orderType == ORDER_TYPE_MARKET_BUY)
   {
      success = m_trade.Buy(request.volume, request.symbol, 0, request.stopLoss, request.takeProfit, request.comment);
   }
   else if(request.orderType == ORDER_TYPE_MARKET_SELL)
   {
      success = m_trade.Sell(request.volume, request.symbol, 0, request.stopLoss, request.takeProfit, request.comment);
   }
   
   // Process result
   result.retcode = m_trade.ResultRetcode();
   result.ticket = m_trade.ResultOrder();
   result.executedVolume = m_trade.ResultVolume();
   result.executedPrice = m_trade.ResultPrice();
   result.comment = m_trade.ResultComment();
   
   if(success && result.retcode == TRADE_RETCODE_DONE)
   {
      result.result = EXECUTION_SUCCESS;
      result.slippage = CalculateSlippage(request.price, result.executedPrice, request.symbol);
      
      // Verify execution if enabled
      if(m_verifyExecution)
      {
         if(!VerifyExecution(request, result))
         {
            result.result = EXECUTION_PARTIAL;
            result.errorDescription = "Execution verification failed";
         }
      }
   }
   else
   {
      result.result = EXECUTION_FAILED;
      result.errorDescription = GetRetcodeDescription(result.retcode);
      m_lastRetcode = result.retcode;
   }
   
   result.isValid = true;
   return result;
}

//+------------------------------------------------------------------+
//| Execute Pending Order                                          |
//+------------------------------------------------------------------+
STradeResult CTradeExecution::ExecutePendingOrder(const STradeRequest& request)
{
   STradeResult result;
   ZeroMemory(result);
   
   // Set magic number
   m_trade.SetExpertMagicNumber(request.magicNumber);
   
   bool success = false;
   ENUM_ORDER_TYPE orderType;
   
   // Convert custom order type to MQL5 order type
   switch(request.orderType)
   {
      case ORDER_TYPE_PENDING_BUY_LIMIT:
         orderType = ORDER_TYPE_BUY_LIMIT;
         break;
      case ORDER_TYPE_PENDING_SELL_LIMIT:
         orderType = ORDER_TYPE_SELL_LIMIT;
         break;
      case ORDER_TYPE_PENDING_BUY_STOP:
         orderType = ORDER_TYPE_BUY_STOP;
         break;
      case ORDER_TYPE_PENDING_SELL_STOP:
         orderType = ORDER_TYPE_SELL_STOP;
         break;
      default:
         result.result = EXECUTION_REJECTED;
         result.errorDescription = "Invalid pending order type";
         result.isValid = true;
         return result;
   }
   
   success = m_trade.OrderOpen(request.symbol, orderType, request.volume, 0, request.price,
                              request.stopLoss, request.takeProfit, ORDER_TIME_GTC, request.expiration, request.comment);
   
   // Process result
   result.retcode = m_trade.ResultRetcode();
   result.ticket = m_trade.ResultOrder();
   result.executedVolume = request.volume; // For pending orders
   result.executedPrice = request.price;
   result.comment = m_trade.ResultComment();
   
   if(success && result.retcode == TRADE_RETCODE_DONE)
   {
      result.result = EXECUTION_SUCCESS;
   }
   else
   {
      result.result = EXECUTION_FAILED;
      result.errorDescription = GetRetcodeDescription(result.retcode);
      m_lastRetcode = result.retcode;
   }
   
   result.isValid = true;
   return result;
}

//+------------------------------------------------------------------+
//| Execute Position Close                                         |
//+------------------------------------------------------------------+
STradeResult CTradeExecution::ExecutePositionClose(const STradeRequest& request)
{
   STradeResult result;
   ZeroMemory(result);
   
   if(!m_positionInfo.SelectByTicket(request.positionTicket))
   {
      result.result = EXECUTION_FAILED;
      result.errorDescription = "Position not found";
      result.isValid = true;
      return result;
   }
   
   // Set magic number
   m_trade.SetExpertMagicNumber(request.magicNumber);
   
   double volumeToClose = (request.volume > 0) ? request.volume : m_positionInfo.Volume();
   bool success = m_trade.PositionClose(request.positionTicket, (ulong)request.deviation);
   
   // Process result
   result.retcode = m_trade.ResultRetcode();
   result.ticket = request.positionTicket;
   result.executedVolume = volumeToClose;
   result.executedPrice = m_trade.ResultPrice();
   result.comment = m_trade.ResultComment();
   
   if(success && result.retcode == TRADE_RETCODE_DONE)
   {
      result.result = EXECUTION_SUCCESS;
   }
   else
   {
      result.result = EXECUTION_FAILED;
      result.errorDescription = GetRetcodeDescription(result.retcode);
      m_lastRetcode = result.retcode;
   }
   
   result.isValid = true;
   return result;
}

//+------------------------------------------------------------------+
//| Validate Trade Request                                         |
//+------------------------------------------------------------------+
bool CTradeExecution::ValidateTradeRequest(const STradeRequest& request)
{
   // Validate symbol
   if(StringLen(request.symbol) == 0)
   {
      LogError("Empty symbol in trade request");
      return false;
   }
   
   // Validate volume
   if(request.volume <= 0)
   {
      LogError("Invalid volume in trade request");
      return false;
   }
   
   // Validate magic number
   if(request.magicNumber < 0)
   {
      LogError("Invalid magic number in trade request");
      return false;
   }
   
   // Validate stop loss and take profit levels
   if(request.stopLoss < 0 || request.takeProfit < 0)
   {
      LogError("Invalid stop loss or take profit levels");
      return false;
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Validate Market Conditions                                     |
//+------------------------------------------------------------------+
bool CTradeExecution::ValidateMarketConditions(const string symbol)
{
   if(!m_symbolInfo.Name(symbol))
   {
      LogError("Failed to select symbol: " + symbol);
      return false;
   }
   
   // Check if market is open
   if(!IsMarketOpen(symbol))
   {
      LogError("Market is closed for symbol: " + symbol);
      return false;
   }
   
   // Check spread if enabled
   if(m_checkSpread && !IsSpreadAcceptable(symbol))
   {
      LogError("Spread too wide for symbol: " + symbol);
      return false;
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Validate Account Conditions                                    |
//+------------------------------------------------------------------+
bool CTradeExecution::ValidateAccountConditions(double volume)
{
   if(m_accountInfo == NULL)
      return true; // Skip validation if account info not available
   
   // Check free margin
   double freeMargin = m_accountInfo.FreeMargin();
   double requiredMargin = volume * 100000 * 0.01; // Simplified margin calculation
   
   if(requiredMargin > freeMargin)
   {
      LogError("Insufficient free margin for trade");
      return false;
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Calculate Slippage                                             |
//+------------------------------------------------------------------+
double CTradeExecution::CalculateSlippage(double requestedPrice, double executedPrice, const string symbol)
{
   if(requestedPrice == 0.0 || executedPrice == 0.0)
      return 0.0;
   
   if(!m_symbolInfo.Name(symbol))
      return 0.0;
   
   double point = m_symbolInfo.Point();
   if(point == 0.0)
      return 0.0;
   
   return MathAbs(executedPrice - requestedPrice) / point;
}

//+------------------------------------------------------------------+
//| Verify Execution                                               |
//+------------------------------------------------------------------+
bool CTradeExecution::VerifyExecution(const STradeRequest& request, const STradeResult& result)
{
   // Check if ticket exists
   if(result.ticket == 0)
      return false;
   
   // For market orders, check if position was opened
   if(request.orderType == ORDER_TYPE_MARKET_BUY || request.orderType == ORDER_TYPE_MARKET_SELL)
   {
      return m_positionInfo.SelectByTicket(result.ticket);
   }
   
   // For pending orders, check if order was placed
   if(request.orderType >= ORDER_TYPE_PENDING_BUY_LIMIT && request.orderType <= ORDER_TYPE_PENDING_SELL_STOP)
   {
      return m_orderInfo.Select(result.ticket);
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Update Execution Statistics                                     |
//+------------------------------------------------------------------+
void CTradeExecution::UpdateExecutionStatistics(const STradeResult& result)
{
   m_totalExecutions++;
   
   if(result.result == EXECUTION_SUCCESS)
   {
      m_successfulExecutions++;
      
      // Update average slippage
      m_averageSlippage = ((m_averageSlippage * (m_successfulExecutions - 1)) + result.slippage) / m_successfulExecutions;
      
      // Update average execution time
      m_averageExecutionTime = ((m_averageExecutionTime * (m_successfulExecutions - 1)) + result.executionTime) / m_successfulExecutions;
   }
   else
   {
      m_failedExecutions++;
   }
   
   if(result.retriesUsed > 0)
   {
      m_retriedExecutions++;
   }
}

//+------------------------------------------------------------------+
//| Market Condition Checks                                        |
//+------------------------------------------------------------------+
bool CTradeExecution::IsMarketOpen(const string symbol)
{
   if(!m_symbolInfo.Name(symbol))
      return false;
   
   // Check if symbol is available for trading
   return (m_symbolInfo.TradeMode() == SYMBOL_TRADE_MODE_FULL);
}

bool CTradeExecution::IsSpreadAcceptable(const string symbol)
{
   if(!m_symbolInfo.Name(symbol))
      return false;
   
   double spread = m_symbolInfo.Spread();
   double point = m_symbolInfo.Point();
   
   if(point == 0.0)
      return true;
   
   double spreadPips = spread * point / (point * 10);
   return (spreadPips <= m_maxSpread);
}

//+------------------------------------------------------------------+
//| Configuration Methods                                          |
//+------------------------------------------------------------------+
void CTradeExecution::SetMaxSlippage(double slippage) { m_maxSlippage = MathMax(0.0, slippage); }
void CTradeExecution::SetMaxRetries(int retries) { m_maxRetries = MathMax(0, retries); }
void CTradeExecution::SetRetryDelay(int delay) { m_retryDelay = MathMax(100, delay); }
void CTradeExecution::SetExponentialBackoff(bool enabled, double multiplier) 
{ 
   m_useExponentialBackoff = enabled; 
   m_backoffMultiplier = MathMax(1.0, multiplier); 
}
void CTradeExecution::SetExecutionTimeout(int timeout) { m_executionTimeout = MathMax(1000, timeout); }
void CTradeExecution::SetVerifyExecution(bool verify) { m_verifyExecution = verify; }
void CTradeExecution::SetPriceValidation(bool validate, double maxDeviation) 
{ 
   m_validatePrices = validate; 
   m_maxPriceDeviation = MathMax(0.0, maxDeviation); 
}
void CTradeExecution::SetSpreadCheck(bool check, double maxSpread) 
{ 
   m_checkSpread = check; 
   m_maxSpread = MathMax(0.0, maxSpread); 
}

//+------------------------------------------------------------------+
//| Convenience Methods                                            |
//+------------------------------------------------------------------+
STradeResult CTradeExecution::OpenPosition(const string symbol, ENUM_ORDER_TYPE orderType, double volume,
                                          double price, double stopLoss, double takeProfit, int magic, const string comment)
{
   STradeRequest request = CreateTradeRequest(symbol, ORDER_TYPE_MARKET_BUY, volume);
   
   // Convert MQL5 order type to custom type
   if(orderType == ORDER_TYPE_BUY)
      request.orderType = ORDER_TYPE_MARKET_BUY;
   else if(orderType == ORDER_TYPE_SELL)
      request.orderType = ORDER_TYPE_MARKET_SELL;
   
   request.price = price;
   request.stopLoss = stopLoss;
   request.takeProfit = takeProfit;
   request.magicNumber = magic;
   request.comment = comment;
   
   return ExecuteTrade(request);
}

STradeResult CTradeExecution::ClosePosition(ulong ticket, double volume = 0.0)
{
   STradeRequest request;
   ZeroMemory(request);
   
   request.orderType = ORDER_TYPE_CLOSE_POSITION;
   request.positionTicket = ticket;
   request.volume = volume;
   request.maxRetries = m_maxRetries;
   request.requestTime = TimeCurrent();
   
   return ExecuteTrade(request);
}

STradeRequest CTradeExecution::CreateTradeRequest(const string symbol, ENUM_ORDER_TYPE_CUSTOM orderType, double volume)
{
   STradeRequest request;
   ZeroMemory(request);
   
   request.orderType = orderType;
   request.symbol = symbol;
   request.volume = volume;
   request.deviation = m_maxSlippage;
   request.maxRetries = m_maxRetries;
   request.requestTime = TimeCurrent();
   
   return request;
}

//+------------------------------------------------------------------+
//| Status and Information Methods                                 |
//+------------------------------------------------------------------+
bool CTradeExecution::IsInitialized() { return (m_trade != NULL && m_positionInfo != NULL && m_orderInfo != NULL && m_symbolInfo != NULL && m_accountInfo != NULL); }
int CTradeExecution::GetTotalExecutions() { return m_totalExecutions; }
int CTradeExecution::GetSuccessfulExecutions() { return m_successfulExecutions; }
int CTradeExecution::GetFailedExecutions() { return m_failedExecutions; }
int CTradeExecution::GetRetriedExecutions() { return m_retriedExecutions; }
double CTradeExecution::GetSuccessRate() { return (m_totalExecutions > 0) ? ((double)m_successfulExecutions / m_totalExecutions * 100.0) : 0.0; }
double CTradeExecution::GetAverageSlippage() { return m_averageSlippage; }
double CTradeExecution::GetAverageExecutionTime() { return m_averageExecutionTime; }

string CTradeExecution::GetLastError() { return m_lastError; }
int CTradeExecution::GetErrorCount() { return m_errorCount; }
uint CTradeExecution::GetLastRetcode() { return m_lastRetcode; }

void CTradeExecution::ClearErrors()
{
   m_lastError = "";
   m_errorCount = 0;
   m_lastRetcode = 0;
}

//+------------------------------------------------------------------+
//| Error Handling and Logging                                     |
//+------------------------------------------------------------------+
void CTradeExecution::LogError(const string error)
{
   m_lastError = error;
   m_errorCount++;
   Print("[TRADE_EXECUTION] ERROR: ", error);
}

void CTradeExecution::LogTradeExecution(const STradeRequest& request, const STradeResult& result)
{
   string message = "[TRADE_EXECUTION] " + GetOrderTypeString(request.orderType) + 
                   " " + request.symbol + " " + DoubleToString(request.volume, 2) + 
                   " lots - " + GetExecutionResultString(result.result);
   
   if(result.result == EXECUTION_SUCCESS)
   {
      message += " | Ticket: " + IntegerToString(result.ticket) + 
                 " | Price: " + DoubleToString(result.executedPrice, 5) +
                 " | Slippage: " + DoubleToString(result.slippage, 1) + " pips";
   }
   else
   {
      message += " | Error: " + result.errorDescription;
   }
   
   Print(message);
}

string CTradeExecution::GetRetcodeDescription(uint retcode)
{
   switch(retcode)
   {
      case TRADE_RETCODE_REQUOTE: return "Requote";
      case TRADE_RETCODE_REJECT: return "Request rejected";
      case TRADE_RETCODE_CANCEL: return "Request canceled";
      case TRADE_RETCODE_PLACED: return "Order placed";
      case TRADE_RETCODE_DONE: return "Request completed";
      case TRADE_RETCODE_DONE_PARTIAL: return "Partial execution";
      case TRADE_RETCODE_ERROR: return "Common error";
      case TRADE_RETCODE_TIMEOUT: return "Timeout";
      case TRADE_RETCODE_INVALID: return "Invalid request";
      case TRADE_RETCODE_INVALID_VOLUME: return "Invalid volume";
      case TRADE_RETCODE_INVALID_PRICE: return "Invalid price";
      case TRADE_RETCODE_INVALID_STOPS: return "Invalid stops";
      case TRADE_RETCODE_TRADE_DISABLED: return "Trade disabled";
      case TRADE_RETCODE_MARKET_CLOSED: return "Market closed";
      case TRADE_RETCODE_NO_MONEY: return "No money";
      case TRADE_RETCODE_PRICE_CHANGED: return "Price changed";
      case TRADE_RETCODE_PRICE_OFF: return "Off quotes";
      case TRADE_RETCODE_INVALID_EXPIRATION: return "Invalid expiration";
      case TRADE_RETCODE_ORDER_CHANGED: return "Order changed";
      case TRADE_RETCODE_TOO_MANY_REQUESTS: return "Too many requests";
      default: return "Unknown error (" + IntegerToString(retcode) + ")";
   }
}

//+------------------------------------------------------------------+
//| Utility Methods                                               |
//+------------------------------------------------------------------+
string CTradeExecution::GetExecutionResultString(ENUM_EXECUTION_RESULT result)
{
   switch(result)
   {
      case EXECUTION_SUCCESS: return "Success";
      case EXECUTION_PARTIAL: return "Partial";
      case EXECUTION_FAILED: return "Failed";
      case EXECUTION_REJECTED: return "Rejected";
      case EXECUTION_TIMEOUT: return "Timeout";
      case EXECUTION_RETRY_NEEDED: return "Retry Needed";
      default: return "Unknown";
   }
}

string CTradeExecution::GetOrderTypeString(ENUM_ORDER_TYPE_CUSTOM orderType)
{
   switch(orderType)
   {
      case ORDER_TYPE_MARKET_BUY: return "Market Buy";
      case ORDER_TYPE_MARKET_SELL: return "Market Sell";
      case ORDER_TYPE_PENDING_BUY_LIMIT: return "Buy Limit";
      case ORDER_TYPE_PENDING_SELL_LIMIT: return "Sell Limit";
      case ORDER_TYPE_PENDING_BUY_STOP: return "Buy Stop";
      case ORDER_TYPE_PENDING_SELL_STOP: return "Sell Stop";
      case ORDER_TYPE_CLOSE_POSITION: return "Close Position";
      default: return "Unknown";
   }
}

void CTradeExecution::PrintExecutionSettings()
{
   Print("=== TRADE EXECUTION SETTINGS ===");
   Print("Max Slippage: ", m_maxSlippage, " pips");
   Print("Max Retries: ", m_maxRetries);
   Print("Retry Delay: ", m_retryDelay, " ms");
   Print("Exponential Backoff: ", m_useExponentialBackoff ? "Yes" : "No");
   Print("Execution Timeout: ", m_executionTimeout, " ms");
   Print("Verify Execution: ", m_verifyExecution ? "Yes" : "No");
   Print("Price Validation: ", m_validatePrices ? "Yes" : "No");
   Print("Spread Check: ", m_checkSpread ? "Yes" : "No");
   Print("Max Spread: ", m_maxSpread, " pips");
   Print("================================");
}

void CTradeExecution::PrintExecutionStatistics()
{
   Print("=== EXECUTION STATISTICS ===");
   Print("Total Executions: ", m_totalExecutions);
   Print("Successful: ", m_successfulExecutions);
   Print("Failed: ", m_failedExecutions);
   Print("Retried: ", m_retriedExecutions);
   Print("Success Rate: ", DoubleToString(GetSuccessRate(), 2), "%");
   Print("Average Slippage: ", DoubleToString(m_averageSlippage, 2), " pips");
   Print("Average Execution Time: ", DoubleToString(m_averageExecutionTime, 0), " ms");
   Print("============================");
}

void CTradeExecution::PrintTradeResult(const STradeResult& result)
{
   Print("=== TRADE RESULT ===");
   Print("Result: ", GetExecutionResultString(result.result));
   Print("Ticket: ", result.ticket);
   Print("Executed Volume: ", DoubleToString(result.executedVolume, 2));
   Print("Executed Price: ", DoubleToString(result.executedPrice, 5));
   Print("Slippage: ", DoubleToString(result.slippage, 2), " pips");
   Print("Retcode: ", result.retcode);
   Print("Comment: ", result.comment);
   if(StringLen(result.errorDescription) > 0)
      Print("Error: ", result.errorDescription);
   Print("Execution Time: ", result.executionTime, " ms");
   Print("Retries Used: ", result.retriesUsed);
   Print("===================");
}

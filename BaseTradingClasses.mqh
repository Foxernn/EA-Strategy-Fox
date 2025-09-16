//+------------------------------------------------------------------+
//|                                           BaseTradingClasses.mqh |
//|                                    Base Trading Classes Integration |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

#ifndef BASE_TRADING_CLASSES_MQH
#define BASE_TRADING_CLASSES_MQH

/**
 * @file BaseTradingClasses.mqh
 * @brief Base trading classes and interfaces for EA Strategy Fox
 * 
 * This module provides foundational trading classes and interfaces including:
 * - Abstract base classes for trading components
 * - Standard interfaces for module communication
 * - Common trading data structures and types
 * - Base functionality for all trading modules
 * - Error handling and validation frameworks
 * - Performance monitoring base classes
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

#include "GlobalDefinitions.mqh"
#include "LoggingFramework.mqh"
#include "EventHandlerArchitecture.mqh"
#include <Trade\Trade.mqh>
#include <Trade\AccountInfo.mqh>
#include <Trade\PositionInfo.mqh>
#include <Trade\OrderInfo.mqh>
#include <Trade\SymbolInfo.mqh>

//+------------------------------------------------------------------+
//| Base Module Interface                                          |
//+------------------------------------------------------------------+
interface IBaseModule
{
   bool Initialize();
   void Deinitialize();
   bool IsInitialized();
   bool Update();
   bool Validate();
   string GetModuleName();
   string GetModuleVersion();
   string GetLastError();
   void ClearErrors();
};

//+------------------------------------------------------------------+
//| Trading Component Interface                                    |
//+------------------------------------------------------------------+
interface ITradingComponent : public IBaseModule
{
   bool SetSymbol(const string symbol);
   string GetSymbol();
   bool SetTimeframe(ENUM_TIMEFRAMES timeframe);
   ENUM_TIMEFRAMES GetTimeframe();
   bool IsReady();
   double GetConfidenceLevel();
};

//+------------------------------------------------------------------+
//| Signal Provider Interface                                      |
//+------------------------------------------------------------------+
interface ISignalProvider : public ITradingComponent
{
   ENUM_SIGNAL_RESULT GetSignal();
   double GetSignalStrength();
   datetime GetLastSignalTime();
   bool HasNewSignal();
   void ResetSignal();
};

//+------------------------------------------------------------------+
//| Risk Assessor Interface                                        |
//+------------------------------------------------------------------+
interface IRiskAssessor : public IBaseModule
{
   ENUM_RISK_LEVEL AssessRisk();
   bool IsRiskAcceptable();
   double GetRiskScore();
   bool ValidateTradeRisk(double lotSize, double stopLoss);
   void UpdateRiskMetrics();
};

//+------------------------------------------------------------------+
//| Performance Tracker Interface                                  |
//+------------------------------------------------------------------+
interface IPerformanceTracker : public IBaseModule
{
   void RecordTrade(ulong ticket, double profit, datetime closeTime);
   void UpdateMetrics();
   double GetWinRate();
   double GetProfitFactor();
   double GetSharpeRatio();
   void GenerateReport();
};

//+------------------------------------------------------------------+
//| Base Trading Module Class                                      |
//+------------------------------------------------------------------+
class CBaseTradingModule : public IEventHandler
{
protected:
   // Module identification
   string               m_moduleName;
   string               m_moduleVersion;
   bool                 m_isInitialized;
   
   // Symbol and timeframe
   string               m_symbol;
   ENUM_TIMEFRAMES      m_timeframe;
   
   // Error handling
   string               m_lastError;
   int                  m_errorCount;
   datetime             m_lastErrorTime;
   
   // Performance tracking
   datetime             m_lastUpdateTime;
   double               m_lastUpdateDuration;
   int                  m_updateCount;
   double               m_averageUpdateTime;
   
   // Configuration
   bool                 m_enableLogging;
   bool                 m_enableEvents;
   bool                 m_enableValidation;
   
   // Event handling
   string               m_eventSubscriberId;
   
   // Internal methods
   virtual bool         DoInitialize() = 0;
   virtual void         DoDeinitialization() = 0;
   virtual bool         DoUpdate() = 0;
   virtual bool         DoValidation();
   void                 LogModuleError(const string error, int errorCode = 0);
   void                 LogModuleInfo(const string message);
   void                 LogModuleDebug(const string message);
   void                 UpdatePerformanceMetrics(double duration);
   
public:
   // Constructor and Destructor
                        CBaseTradingModule(const string moduleName, const string moduleVersion = "1.00");
   virtual             ~CBaseTradingModule();
   
   // IBaseModule implementation
   virtual bool         Initialize() override;
   virtual void         Deinitialize() override;
   virtual bool         IsInitialized() override { return m_isInitialized; }
   virtual bool         Update() override;
   virtual bool         Validate() override;
   virtual string       GetModuleName() override { return m_moduleName; }
   virtual string       GetModuleVersion() override { return m_moduleVersion; }
   virtual string       GetLastError() override { return m_lastError; }
   virtual void         ClearErrors() override;
   
   // IEventHandler implementation
   virtual bool         HandleEvent(const SEventData& eventData);
   virtual string       GetHandlerName() { return m_moduleName; }
   virtual ENUM_EVENT_TYPE GetSupportedEventType() { return EVENT_TYPE_SYSTEM; }
   virtual bool         IsAsync() { return false; }
   
   // Configuration methods
   void                 SetLogging(bool enabled) { m_enableLogging = enabled; }
   void                 SetEvents(bool enabled) { m_enableEvents = enabled; }
   void                 SetValidation(bool enabled) { m_enableValidation = enabled; }
   
   // Symbol and timeframe methods
   virtual bool         SetSymbol(const string symbol);
   virtual string       GetSymbol() { return m_symbol; }
   virtual bool         SetTimeframe(ENUM_TIMEFRAMES timeframe);
   virtual ENUM_TIMEFRAMES GetTimeframe() { return m_timeframe; }
   
   // Performance methods
   datetime             GetLastUpdateTime() { return m_lastUpdateTime; }
   double               GetLastUpdateDuration() { return m_lastUpdateDuration; }
   double               GetAverageUpdateTime() { return m_averageUpdateTime; }
   int                  GetUpdateCount() { return m_updateCount; }
   
   // Error handling methods
   int                  GetErrorCount() { return m_errorCount; }
   datetime             GetLastErrorTime() { return m_lastErrorTime; }
   
   // Utility methods
   void                 PrintModuleStatus();
   bool                 ExportModuleData(const string filename);
};

//+------------------------------------------------------------------+
//| Base Trading Component Class                                   |
//+------------------------------------------------------------------+
class CBaseTradingComponent : public CBaseTradingModule
{
protected:
   // Trading objects
   CTrade*              m_trade;
   CAccountInfo*        m_accountInfo;
   CPositionInfo*       m_positionInfo;
   COrderInfo*          m_orderInfo;
   CSymbolInfo*         m_symbolInfo;
   
   // Component state
   bool                 m_isReady;
   double               m_confidenceLevel;
   datetime             m_lastDataUpdate;
   
   // Data validation
   bool                 m_dataValid;
   datetime             m_dataValidationTime;
   
   // Internal methods
   virtual bool         InitializeTradingObjects();
   virtual void         CleanupTradingObjects();
   virtual bool         UpdateMarketData();
   virtual bool         ValidateMarketData();
   
public:
   // Constructor and Destructor
                        CBaseTradingComponent(const string moduleName, const string moduleVersion = "1.00");
   virtual             ~CBaseTradingComponent();
   
   // Trading component implementation
   virtual bool         SetSymbol(const string symbol);
   virtual string       GetSymbol() { return m_symbol; }
   virtual bool         SetTimeframe(ENUM_TIMEFRAMES timeframe);
   virtual ENUM_TIMEFRAMES GetTimeframe() { return m_timeframe; }
   virtual bool         IsReady() { return m_isReady && m_dataValid; }
   virtual double       GetConfidenceLevel() { return m_confidenceLevel; }
   
   // Trading object access
   CTrade*              GetTradeObject() { return m_trade; }
   CAccountInfo*        GetAccountInfo() { return m_accountInfo; }
   CPositionInfo*       GetPositionInfo() { return m_positionInfo; }
   COrderInfo*          GetOrderInfo() { return m_orderInfo; }
   CSymbolInfo*         GetSymbolInfo() { return m_symbolInfo; }
   
   // Data validation methods
   bool                 IsDataValid() { return m_dataValid; }
   datetime             GetDataValidationTime() { return m_dataValidationTime; }
   bool                 RefreshData();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CBaseTradingModule::CBaseTradingModule(const string moduleName, const string moduleVersion = "1.00")
{
   m_moduleName = moduleName;
   m_moduleVersion = moduleVersion;
   m_isInitialized = false;
   
   m_symbol = _Symbol;
   m_timeframe = _Period;
   
   m_lastError = "";
   m_errorCount = 0;
   m_lastErrorTime = 0;
   
   m_lastUpdateTime = 0;
   m_lastUpdateDuration = 0.0;
   m_updateCount = 0;
   m_averageUpdateTime = 0.0;
   
   m_enableLogging = true;
   m_enableEvents = true;
   m_enableValidation = true;
   
   m_eventSubscriberId = m_moduleName + "_" + IntegerToString(GetTickCount());
   
   LogModuleInfo("Module created: " + m_moduleName + " v" + m_moduleVersion);
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CBaseTradingModule::~CBaseTradingModule()
{
   Deinitialize();
   LogModuleInfo("Module destroyed: " + m_moduleName);
}

//+------------------------------------------------------------------+
//| Initialize Module                                              |
//+------------------------------------------------------------------+
bool CBaseTradingModule::Initialize()
{
   if(m_isInitialized)
   {
      LogModuleInfo("Module already initialized: " + m_moduleName);
      return true;
   }
   
   LogModuleInfo("Initializing module: " + m_moduleName);
   
   // Subscribe to events if enabled
   if(m_enableEvents && g_eventManager != NULL)
   {
      g_eventManager.Subscribe(m_eventSubscriberId, EVENT_TYPE_SYSTEM, GetPointer(this));
   }
   
   // Call derived class initialization
   if(!DoInitialize())
   {
      LogModuleError("Module initialization failed: " + m_moduleName);
      return false;
   }
   
   m_isInitialized = true;
   LogModuleInfo("Module initialized successfully: " + m_moduleName);
   
   // Publish initialization event
   if(m_enableEvents && g_eventManager != NULL)
   {
      g_eventManager.PublishEvent(EVENT_TYPE_SYSTEM, "ModuleInitialized", 
                                 "Module: " + m_moduleName, EVENT_PRIORITY_NORMAL, m_moduleName);
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Deinitialize Module                                            |
//+------------------------------------------------------------------+
void CBaseTradingModule::Deinitialize()
{
   if(!m_isInitialized)
      return;
   
   LogModuleInfo("Deinitializing module: " + m_moduleName);
   
   // Unsubscribe from events
   if(m_enableEvents && g_eventManager != NULL)
   {
      g_eventManager.UnsubscribeAll(m_eventSubscriberId);
   }
   
   // Call derived class deinitialization
   DoDeinitialization();
   
   m_isInitialized = false;
   LogModuleInfo("Module deinitialized: " + m_moduleName);
}

//+------------------------------------------------------------------+
//| Update Module                                                  |
//+------------------------------------------------------------------+
bool CBaseTradingModule::Update()
{
   if(!m_isInitialized)
   {
      LogModuleError("Cannot update uninitialized module: " + m_moduleName);
      return false;
   }
   
   datetime startTime = GetMicrosecondCount();
   
   // Validate if enabled
   if(m_enableValidation && !Validate())
   {
      LogModuleError("Module validation failed: " + m_moduleName);
      return false;
   }
   
   // Call derived class update
   bool result = DoUpdate();
   
   datetime endTime = GetMicrosecondCount();
   double duration = (double)(endTime - startTime) / 1000.0; // Convert to milliseconds
   
   // Update performance metrics
   UpdatePerformanceMetrics(duration);
   
   if(!result)
   {
      LogModuleError("Module update failed: " + m_moduleName);
   }
   
   return result;
}

//+------------------------------------------------------------------+
//| Validate Module                                                |
//+------------------------------------------------------------------+
bool CBaseTradingModule::Validate()
{
   return DoValidation();
}

//+------------------------------------------------------------------+
//| Handle Event                                                   |
//+------------------------------------------------------------------+
bool CBaseTradingModule::HandleEvent(const SEventData& eventData)
{
   LogModuleDebug("Handling event: " + eventData.eventName + " in module: " + m_moduleName);
   
   // Handle common system events
   if(eventData.eventType == EVENT_TYPE_SYSTEM)
   {
      if(eventData.eventName == "SystemShutdown")
      {
         Deinitialize();
         return true;
      }
      else if(eventData.eventName == "SystemRestart")
      {
         Deinitialize();
         return Initialize();
      }
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Set Symbol                                                     |
//+------------------------------------------------------------------+
bool CBaseTradingModule::SetSymbol(const string symbol)
{
   if(StringLen(symbol) == 0)
   {
      LogModuleError("Invalid symbol provided");
      return false;
   }
   
   m_symbol = symbol;
   LogModuleInfo("Symbol set to: " + m_symbol);
   return true;
}

//+------------------------------------------------------------------+
//| Set Timeframe                                                  |
//+------------------------------------------------------------------+
bool CBaseTradingModule::SetTimeframe(ENUM_TIMEFRAMES timeframe)
{
   m_timeframe = timeframe;
   LogModuleInfo("Timeframe set to: " + EnumToString(m_timeframe));
   return true;
}

//+------------------------------------------------------------------+
//| Clear Errors                                                   |
//+------------------------------------------------------------------+
void CBaseTradingModule::ClearErrors()
{
   m_lastError = "";
   m_errorCount = 0;
   m_lastErrorTime = 0;
}

//+------------------------------------------------------------------+
//| Default Validation Implementation                              |
//+------------------------------------------------------------------+
bool CBaseTradingModule::DoValidation()
{
   // Basic validation - can be overridden by derived classes
   if(StringLen(m_symbol) == 0)
   {
      LogModuleError("Symbol not set");
      return false;
   }
   
   if(m_timeframe == PERIOD_CURRENT)
   {
      m_timeframe = _Period;
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Logging Methods                                                |
//+------------------------------------------------------------------+
void CBaseTradingModule::LogModuleError(const string error, int errorCode = 0)
{
   m_lastError = error;
   m_errorCount++;
   m_lastErrorTime = TimeCurrent();
   
   if(m_enableLogging && g_logger != NULL)
   {
      g_logger.LogError(error, m_moduleName, "", errorCode);
   }
}

void CBaseTradingModule::LogModuleInfo(const string message)
{
   if(m_enableLogging && g_logger != NULL)
   {
      g_logger.LogInfo(message, m_moduleName);
   }
}

void CBaseTradingModule::LogModuleDebug(const string message)
{
   if(m_enableLogging && g_logger != NULL)
   {
      g_logger.LogDebug(message, m_moduleName);
   }
}

//+------------------------------------------------------------------+
//| Update Performance Metrics                                     |
//+------------------------------------------------------------------+
void CBaseTradingModule::UpdatePerformanceMetrics(double duration)
{
   m_lastUpdateTime = TimeCurrent();
   m_lastUpdateDuration = duration;
   m_updateCount++;
   
   // Calculate average update time
   m_averageUpdateTime = (m_averageUpdateTime * (m_updateCount - 1) + duration) / m_updateCount;
}

//+------------------------------------------------------------------+
//| Print Module Status                                            |
//+------------------------------------------------------------------+
void CBaseTradingModule::PrintModuleStatus()
{
   Print("=== MODULE STATUS: ", m_moduleName, " ===");
   Print("Version: ", m_moduleVersion);
   Print("Initialized: ", m_isInitialized ? "Yes" : "No");
   Print("Symbol: ", m_symbol);
   Print("Timeframe: ", EnumToString(m_timeframe));
   Print("Update Count: ", m_updateCount);
   Print("Average Update Time: ", DoubleToString(m_averageUpdateTime, 3), "ms");
   Print("Error Count: ", m_errorCount);
   Print("Last Error: ", m_lastError);
   Print("=======================================");
}

//+------------------------------------------------------------------+
//| Base Trading Component Constructor                             |
//+------------------------------------------------------------------+
CBaseTradingComponent::CBaseTradingComponent(const string moduleName, const string moduleVersion = "1.00")
   : CBaseTradingModule(moduleName, moduleVersion)
{
   m_trade = NULL;
   m_accountInfo = NULL;
   m_positionInfo = NULL;
   m_orderInfo = NULL;
   m_symbolInfo = NULL;
   
   m_isReady = false;
   m_confidenceLevel = 0.0;
   m_lastDataUpdate = 0;
   
   m_dataValid = false;
   m_dataValidationTime = 0;
}

//+------------------------------------------------------------------+
//| Base Trading Component Destructor                             |
//+------------------------------------------------------------------+
CBaseTradingComponent::~CBaseTradingComponent()
{
   CleanupTradingObjects();
}

//+------------------------------------------------------------------+
//| Initialize Trading Objects                                     |
//+------------------------------------------------------------------+
bool CBaseTradingComponent::InitializeTradingObjects()
{
   // Initialize trade object
   m_trade = new CTrade();
   if(m_trade == NULL)
   {
      LogModuleError("Failed to create CTrade object");
      return false;
   }
   
   // Initialize account info
   m_accountInfo = new CAccountInfo();
   if(m_accountInfo == NULL)
   {
      LogModuleError("Failed to create CAccountInfo object");
      return false;
   }
   
   // Initialize position info
   m_positionInfo = new CPositionInfo();
   if(m_positionInfo == NULL)
   {
      LogModuleError("Failed to create CPositionInfo object");
      return false;
   }
   
   // Initialize order info
   m_orderInfo = new COrderInfo();
   if(m_orderInfo == NULL)
   {
      LogModuleError("Failed to create COrderInfo object");
      return false;
   }
   
   // Initialize symbol info
   m_symbolInfo = new CSymbolInfo();
   if(m_symbolInfo == NULL)
   {
      LogModuleError("Failed to create CSymbolInfo object");
      return false;
   }
   
   // Set symbol
   if(!m_symbolInfo.Name(m_symbol))
   {
      LogModuleError("Failed to set symbol: " + m_symbol);
      return false;
   }
   
   LogModuleInfo("Trading objects initialized successfully");
   return true;
}

//+------------------------------------------------------------------+
//| Cleanup Trading Objects                                        |
//+------------------------------------------------------------------+
void CBaseTradingComponent::CleanupTradingObjects()
{
   SAFE_DELETE(m_trade);
   SAFE_DELETE(m_accountInfo);
   SAFE_DELETE(m_positionInfo);
   SAFE_DELETE(m_orderInfo);
   SAFE_DELETE(m_symbolInfo);
}

//+------------------------------------------------------------------+
//| Set Symbol for Trading Component                              |
//+------------------------------------------------------------------+
bool CBaseTradingComponent::SetSymbol(const string symbol)
{
   if(!CBaseTradingModule::SetSymbol(symbol))
      return false;
   
   // Update symbol info if initialized
   if(m_symbolInfo != NULL)
   {
      if(!m_symbolInfo.Name(m_symbol))
      {
         LogModuleError("Failed to update symbol info: " + m_symbol);
         return false;
      }
   }
   
   // Invalidate data
   m_dataValid = false;
   m_isReady = false;
   
   return true;
}

//+------------------------------------------------------------------+
//| Set Timeframe for Trading Component                           |
//+------------------------------------------------------------------+
bool CBaseTradingComponent::SetTimeframe(ENUM_TIMEFRAMES timeframe)
{
   if(!CBaseTradingModule::SetTimeframe(timeframe))
      return false;
   
   // Invalidate data
   m_dataValid = false;
   m_isReady = false;
   
   return true;
}

//+------------------------------------------------------------------+
//| Update Market Data                                            |
//+------------------------------------------------------------------+
bool CBaseTradingComponent::UpdateMarketData()
{
   if(m_symbolInfo == NULL)
      return false;
   
   // Refresh symbol rates
   if(!m_symbolInfo.RefreshRates())
   {
      LogModuleError("Failed to refresh symbol rates");
      return false;
   }
   
   m_lastDataUpdate = TimeCurrent();
   return true;
}

//+------------------------------------------------------------------+
//| Validate Market Data                                          |
//+------------------------------------------------------------------+
bool CBaseTradingComponent::ValidateMarketData()
{
   if(m_symbolInfo == NULL)
      return false;
   
   // Check if symbol is selected
   if(!m_symbolInfo.Select())
   {
      LogModuleError("Symbol not available: " + m_symbol);
      return false;
   }
   
   // Check bid and ask prices
   double bid = m_symbolInfo.Bid();
   double ask = m_symbolInfo.Ask();
   
   if(bid <= 0.0 || ask <= 0.0)
   {
      LogModuleError("Invalid bid/ask prices");
      return false;
   }
   
   if(ask <= bid)
   {
      LogModuleError("Invalid spread: ask <= bid");
      return false;
   }
   
   m_dataValid = true;
   m_dataValidationTime = TimeCurrent();
   
   return true;
}

//+------------------------------------------------------------------+
//| Refresh Data                                                   |
//+------------------------------------------------------------------+
bool CBaseTradingComponent::RefreshData()
{
   if(!UpdateMarketData())
      return false;
   
   if(!ValidateMarketData())
      return false;
   
   m_isReady = true;
   return true;
}

//+------------------------------------------------------------------+
//| Global Base Class Utilities                                   |
//+------------------------------------------------------------------+
// Template functions not supported in MQL5 - using specific implementations
/*
template<typename T>
bool SafeModuleOperation(T* module, bool (T::*operation)(), const string operationName)
{
   if(module == NULL)
   {
      LogError("Module is NULL for operation: " + operationName);
      return false;
   }
   
   if(!module.IsInitialized())
   {
      LogError("Module not initialized for operation: " + operationName);
      return false;
   }
   
   return (module.*operation)();
}

template<typename T>
void SafeModuleCleanup(T*& module)
{
   if(module != NULL)
   {
      if(module.IsInitialized())
      {
         module.Deinitialize();
      }
      delete module;
      module = NULL;
   }
}
*/

#endif // BASE_TRADING_CLASSES_MQH

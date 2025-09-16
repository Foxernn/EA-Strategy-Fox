//+------------------------------------------------------------------+
//|                                                  SyncMonitor.mqh |
//|                                    Sync Status Monitoring Module |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox - Sync Monitor Module"
#property link      "https://www.mql5.com"
#property version   "1.00"

//+------------------------------------------------------------------+
//| Sync Status Monitoring Class                                    |
//+------------------------------------------------------------------+
class CSyncMonitor
{
private:
   // Connection monitoring
   bool              m_isMonitoring;
   datetime          m_lastCheckTime;
   datetime          m_lastSuccessfulSync;
   int               m_checkInterval;
   int               m_connectionFailures;
   int               m_maxFailures;
   
   // Reconnection logic
   bool              m_autoReconnect;
   int               m_reconnectAttempts;
   int               m_maxReconnectAttempts;
   int               m_baseReconnectDelay;
   int               m_currentReconnectDelay;
   datetime          m_nextReconnectTime;
   
   // Status tracking
   enum SYNC_STATUS
   {
      SYNC_DISCONNECTED,
      SYNC_CONNECTING,
      SYNC_CONNECTED,
      SYNC_ERROR,
      SYNC_RECONNECTING
   };
   
   SYNC_STATUS       m_currentStatus;
   SYNC_STATUS       m_previousStatus;
   string            m_lastErrorMessage;
   
   // Performance metrics
   int               m_totalConnections;
   int               m_totalDisconnections;
   int               m_totalReconnections;
   double            m_averageConnectionTime;
   datetime          m_monitoringStartTime;
   
   // Internal methods
   void              UpdateConnectionMetrics(bool connected);
   int               CalculateExponentialBackoff();
   void              ResetReconnectionState();
   string            GetStatusText(SYNC_STATUS status);
   
public:
   // Constructor and Destructor
                     CSyncMonitor();
                    ~CSyncMonitor();
   
   // Initialization and configuration
   bool              Initialize(int checkInterval = 30, bool autoReconnect = true);
   void              SetMaxFailures(int maxFailures);
   void              SetReconnectionSettings(int maxAttempts, int baseDelay);
   
   // Monitoring control
   void              StartMonitoring();
   void              StopMonitoring();
   bool              IsMonitoring();
   
   // Status checking
   bool              CheckConnectionStatus(CHeronCopier* copier);
   SYNC_STATUS       GetCurrentStatus();
   string            GetStatusDescription();
   datetime          GetLastSuccessfulSync();
   
   // Reconnection management
   bool              ShouldAttemptReconnection();
   bool              AttemptReconnection(CHeronCopier* copier);
   void              ResetReconnectionAttempts();
   datetime          GetNextReconnectTime();
   
   // Error handling
   void              RecordError(string errorMessage);
   string            GetLastError();
   int               GetConnectionFailures();
   
   // Statistics and reporting
   void              GetConnectionStatistics(int &totalConnections, int &totalDisconnections, 
                                           int &totalReconnections, double &avgConnectionTime);
   string            GenerateStatusReport();
   void              LogStatusChange(SYNC_STATUS oldStatus, SYNC_STATUS newStatus);
   
   // Display and UI
   void              UpdateDisplay();
   string            GetDisplayText();
   void              ShowConnectionAlert(bool connected);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CSyncMonitor::CSyncMonitor()
{
   m_isMonitoring = false;
   m_lastCheckTime = 0;
   m_lastSuccessfulSync = 0;
   m_checkInterval = 30;
   m_connectionFailures = 0;
   m_maxFailures = 5;
   
   m_autoReconnect = true;
   m_reconnectAttempts = 0;
   m_maxReconnectAttempts = 10;
   m_baseReconnectDelay = 5;
   m_currentReconnectDelay = m_baseReconnectDelay;
   m_nextReconnectTime = 0;
   
   m_currentStatus = SYNC_DISCONNECTED;
   m_previousStatus = SYNC_DISCONNECTED;
   m_lastErrorMessage = "";
   
   m_totalConnections = 0;
   m_totalDisconnections = 0;
   m_totalReconnections = 0;
   m_averageConnectionTime = 0;
   m_monitoringStartTime = 0;
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CSyncMonitor::~CSyncMonitor()
{
   StopMonitoring();
}

//+------------------------------------------------------------------+
//| Initialize Sync Monitor                                         |
//+------------------------------------------------------------------+
bool CSyncMonitor::Initialize(int checkInterval = 30, bool autoReconnect = true)
{
   m_checkInterval = MathMax(checkInterval, 5); // Minimum 5 seconds
   m_autoReconnect = autoReconnect;
   m_monitoringStartTime = TimeCurrent();
   
   Print("[SYNC_MONITOR] Initialized - Check interval: " + IntegerToString(m_checkInterval) + 
         "s, Auto-reconnect: " + (m_autoReconnect ? "Yes" : "No"));
   
   return true;
}

//+------------------------------------------------------------------+
//| Set Max Failures                                               |
//+------------------------------------------------------------------+
void CSyncMonitor::SetMaxFailures(int maxFailures)
{
   m_maxFailures = MathMax(maxFailures, 1);
   Print("[SYNC_MONITOR] Max failures set to: " + IntegerToString(m_maxFailures));
}

//+------------------------------------------------------------------+
//| Set Reconnection Settings                                       |
//+------------------------------------------------------------------+
void CSyncMonitor::SetReconnectionSettings(int maxAttempts, int baseDelay)
{
   m_maxReconnectAttempts = MathMax(maxAttempts, 1);
   m_baseReconnectDelay = MathMax(baseDelay, 1);
   m_currentReconnectDelay = m_baseReconnectDelay;
   
   Print("[SYNC_MONITOR] Reconnection settings - Max attempts: " + IntegerToString(m_maxReconnectAttempts) + 
         ", Base delay: " + IntegerToString(m_baseReconnectDelay) + "s");
}

//+------------------------------------------------------------------+
//| Start Monitoring                                               |
//+------------------------------------------------------------------+
void CSyncMonitor::StartMonitoring()
{
   if(!m_isMonitoring)
   {
      m_isMonitoring = true;
      m_lastCheckTime = TimeCurrent();
      Print("[SYNC_MONITOR] Monitoring started");
   }
}

//+------------------------------------------------------------------+
//| Stop Monitoring                                                |
//+------------------------------------------------------------------+
void CSyncMonitor::StopMonitoring()
{
   if(m_isMonitoring)
   {
      m_isMonitoring = false;
      Print("[SYNC_MONITOR] Monitoring stopped");
   }
}

//+------------------------------------------------------------------+
//| Check if Monitoring                                            |
//+------------------------------------------------------------------+
bool CSyncMonitor::IsMonitoring()
{
   return m_isMonitoring;
}

//+------------------------------------------------------------------+
//| Check Connection Status                                         |
//+------------------------------------------------------------------+
bool CSyncMonitor::CheckConnectionStatus(CHeronCopier* copier)
{
   if(!m_isMonitoring || copier == NULL)
      return false;
   
   datetime currentTime = TimeCurrent();
   
   // Check if it's time for a status check
   if(currentTime - m_lastCheckTime < m_checkInterval)
      return true;
   
   m_lastCheckTime = currentTime;
   
   // Store previous status
   m_previousStatus = m_currentStatus;
   
   // Check connection
   bool isConnected = copier.CheckConnection();
   
   if(isConnected)
   {
      if(m_currentStatus != SYNC_CONNECTED)
      {
         m_currentStatus = SYNC_CONNECTED;
         m_lastSuccessfulSync = currentTime;
         m_connectionFailures = 0;
         ResetReconnectionState();
         UpdateConnectionMetrics(true);
         LogStatusChange(m_previousStatus, m_currentStatus);
      }
   }
   else
   {
      m_connectionFailures++;
      
      if(m_connectionFailures >= m_maxFailures)
      {
         if(m_currentStatus != SYNC_ERROR)
         {
            m_currentStatus = SYNC_ERROR;
            UpdateConnectionMetrics(false);
            LogStatusChange(m_previousStatus, m_currentStatus);
         }
      }
      else
      {
         if(m_currentStatus != SYNC_DISCONNECTED)
         {
            m_currentStatus = SYNC_DISCONNECTED;
            LogStatusChange(m_previousStatus, m_currentStatus);
         }
      }
   }
   
   // Update display
   UpdateDisplay();
   
   return isConnected;
}

//+------------------------------------------------------------------+
//| Get Current Status                                              |
//+------------------------------------------------------------------+
CSyncMonitor::SYNC_STATUS CSyncMonitor::GetCurrentStatus()
{
   return m_currentStatus;
}

//+------------------------------------------------------------------+
//| Get Status Description                                          |
//+------------------------------------------------------------------+
string CSyncMonitor::GetStatusDescription()
{
   string description = GetStatusText(m_currentStatus);
   
   if(m_connectionFailures > 0)
   {
      description += " (Failures: " + IntegerToString(m_connectionFailures) + "/" + 
                     IntegerToString(m_maxFailures) + ")";
   }
   
   if(m_currentStatus == SYNC_RECONNECTING && m_nextReconnectTime > 0)
   {
      int secondsUntilReconnect = (int)(m_nextReconnectTime - TimeCurrent());
      if(secondsUntilReconnect > 0)
      {
         description += " (Next attempt in " + IntegerToString(secondsUntilReconnect) + "s)";
      }
   }
   
   return description;
}

//+------------------------------------------------------------------+
//| Get Last Successful Sync                                       |
//+------------------------------------------------------------------+
datetime CSyncMonitor::GetLastSuccessfulSync()
{
   return m_lastSuccessfulSync;
}

//+------------------------------------------------------------------+
//| Should Attempt Reconnection                                    |
//+------------------------------------------------------------------+
bool CSyncMonitor::ShouldAttemptReconnection()
{
   if(!m_autoReconnect)
      return false;
   
   if(m_reconnectAttempts >= m_maxReconnectAttempts)
      return false;
   
   if(m_currentStatus != SYNC_ERROR && m_currentStatus != SYNC_DISCONNECTED)
      return false;
   
   if(m_nextReconnectTime > 0 && TimeCurrent() < m_nextReconnectTime)
      return false;
   
   return true;
}

//+------------------------------------------------------------------+
//| Attempt Reconnection                                           |
//+------------------------------------------------------------------+
bool CSyncMonitor::AttemptReconnection(CHeronCopier* copier)
{
   if(!ShouldAttemptReconnection() || copier == NULL)
      return false;
   
   m_reconnectAttempts++;
   m_currentStatus = SYNC_RECONNECTING;
   
   Print("[SYNC_MONITOR] Attempting reconnection #" + IntegerToString(m_reconnectAttempts));
   
   bool success = copier.Connect();
   
   if(success)
   {
      m_currentStatus = SYNC_CONNECTED;
      m_lastSuccessfulSync = TimeCurrent();
      m_connectionFailures = 0;
      m_totalReconnections++;
      ResetReconnectionState();
      
      Print("[SYNC_MONITOR] Reconnection successful");
      ShowConnectionAlert(true);
   }
   else
   {
      m_currentStatus = SYNC_ERROR;
      m_currentReconnectDelay = CalculateExponentialBackoff();
      m_nextReconnectTime = TimeCurrent() + m_currentReconnectDelay;
      
      Print("[SYNC_MONITOR] Reconnection failed. Next attempt in " + 
            IntegerToString(m_currentReconnectDelay) + " seconds");
   }
   
   return success;
}

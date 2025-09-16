//+------------------------------------------------------------------+
//|                                              ConnectionMonitor.mqh |
//|                                    Connection Monitoring and Health Checking System |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

/**
 * @file ConnectionMonitor.mqh
 * @brief Connection monitoring and health checking system for EA Strategy Fox
 * 
 * This module provides comprehensive connection monitoring functionality including:
 * - Real-time connection health checking and monitoring
 * - Automatic reconnection with exponential backoff
 * - Heartbeat monitoring and timeout detection
 * - Connection status reporting and logging
 * - Network latency and performance tracking
 * - Error detection and recovery mechanisms
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

#include "HeronCopier.mqh"

//+------------------------------------------------------------------+
//| Connection Health Status Enumeration                            |
//+------------------------------------------------------------------+
enum ENUM_CONNECTION_HEALTH
{
   HEALTH_EXCELLENT,                 // Connection is excellent (< 50ms latency)
   HEALTH_GOOD,                      // Connection is good (50-100ms latency)
   HEALTH_FAIR,                      // Connection is fair (100-200ms latency)
   HEALTH_POOR,                      // Connection is poor (200-500ms latency)
   HEALTH_CRITICAL,                  // Connection is critical (> 500ms latency)
   HEALTH_DISCONNECTED               // No connection
};

//+------------------------------------------------------------------+
//| Reconnection Strategy Enumeration                               |
//+------------------------------------------------------------------+
enum ENUM_RECONNECT_STRATEGY
{
   RECONNECT_IMMEDIATE,              // Reconnect immediately
   RECONNECT_LINEAR,                 // Linear backoff (fixed intervals)
   RECONNECT_EXPONENTIAL,            // Exponential backoff
   RECONNECT_CUSTOM                  // Custom reconnection strategy
};

//+------------------------------------------------------------------+
//| Connection Statistics Structure                                 |
//+------------------------------------------------------------------+
struct SConnectionStats
{
   int               totalConnections;       // Total connection attempts
   int               successfulConnections;  // Successful connections
   int               failedConnections;      // Failed connection attempts
   int               disconnections;         // Number of disconnections
   int               reconnections;          // Number of reconnections
   double            averageLatency;         // Average connection latency (ms)
   double            minLatency;             // Minimum latency recorded
   double            maxLatency;             // Maximum latency recorded
   datetime          firstConnectionTime;   // Time of first connection
   datetime          lastConnectionTime;    // Time of last connection
   datetime          lastDisconnectionTime; // Time of last disconnection
   int               uptimeSeconds;          // Total uptime in seconds
   double            uptimePercentage;       // Uptime percentage
};

//+------------------------------------------------------------------+
//| Connection Monitor Class                                        |
//+------------------------------------------------------------------+
class CConnectionMonitor
{
private:
   // Core objects
   CHeronCopier*            m_heronCopier;
   
   // Monitoring settings
   bool                     m_monitoringEnabled;
   int                      m_heartbeatInterval;        // Heartbeat interval in seconds
   int                      m_connectionTimeout;        // Connection timeout in seconds
   int                      m_maxReconnectAttempts;     // Maximum reconnection attempts
   ENUM_RECONNECT_STRATEGY  m_reconnectStrategy;        // Reconnection strategy
   
   // Connection state
   ENUM_CONNECTION_HEALTH   m_connectionHealth;
   bool                     m_isConnected;
   datetime                 m_lastHeartbeat;
   datetime                 m_lastSuccessfulPing;
   double                   m_currentLatency;
   bool                     m_reconnectionInProgress;
   int                      m_currentReconnectAttempt;
   datetime                 m_nextReconnectTime;
   
   // Statistics
   SConnectionStats         m_stats;
   double                   m_latencyHistory[100];      // Last 100 latency measurements
   int                      m_latencyHistoryIndex;
   
   // Error tracking
   string                   m_lastError;
   datetime                 m_lastErrorTime;
   int                      m_errorCount;
   int                      m_consecutiveErrors;
   
   // Internal methods
   void                     UpdateConnectionHealth();
   double                   MeasureLatency();
   bool                     SendHeartbeat();
   bool                     CheckHeartbeatResponse();
   void                     HandleConnectionLoss();
   void                     HandleReconnectionSuccess();
   void                     HandleReconnectionFailure();
   int                      CalculateReconnectDelay();
   void                     UpdateStatistics();
   void                     AddLatencyMeasurement(double latency);
   double                   CalculateAverageLatency();
   void                     LogConnectionEvent(const string event, const string details);
   
public:
   // Constructor and Destructor
                            CConnectionMonitor();
                           ~CConnectionMonitor();
   
   // Initialization
   bool                     Initialize(CHeronCopier* heronCopier);
   void                     SetMonitoringEnabled(bool enabled);
   void                     SetHeartbeatInterval(int seconds);
   void                     SetConnectionTimeout(int seconds);
   void                     SetMaxReconnectAttempts(int attempts);
   void                     SetReconnectStrategy(ENUM_RECONNECT_STRATEGY strategy);
   
   // Main monitoring methods
   void                     Update();
   void                     CheckConnectionHealth();
   void                     ProcessHeartbeat();
   void                     AttemptReconnection();
   bool                     TestConnection();
   
   // Connection management
   void                     ForceReconnect();
   void                     ResetReconnectionState();
   void                     DisableReconnection();
   void                     EnableReconnection();
   
   // Status and information methods
   bool                     IsConnected();
   ENUM_CONNECTION_HEALTH   GetConnectionHealth();
   double                   GetCurrentLatency();
   datetime                 GetLastHeartbeat();
   datetime                 GetLastSuccessfulPing();
   bool                     IsReconnectionInProgress();
   int                      GetCurrentReconnectAttempt();
   datetime                 GetNextReconnectTime();
   
   // Statistics methods
   SConnectionStats         GetConnectionStatistics();
   double                   GetUptimePercentage();
   int                      GetTotalUptime();
   double                   GetAverageLatency();
   double                   GetMinLatency();
   double                   GetMaxLatency();
   void                     ResetStatistics();
   
   // Error handling
   string                   GetLastError();
   int                      GetErrorCount();
   int                      GetConsecutiveErrors();
   datetime                 GetLastErrorTime();
   void                     ClearErrors();
   
   // Utility methods
   string                   GetConnectionHealthString();
   string                   GetReconnectStrategyString();
   void                     PrintStatus();
   void                     PrintStatistics();
   void                     PrintLatencyHistory();
   
   // Event handlers
   void                     OnConnectionEstablished();
   void                     OnConnectionLost();
   void                     OnHeartbeatSent();
   void                     OnHeartbeatReceived(double latency);
   void                     OnReconnectionStarted();
   void                     OnReconnectionCompleted(bool success);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CConnectionMonitor::CConnectionMonitor()
{
   // Initialize core objects
   m_heronCopier = NULL;
   
   // Initialize monitoring settings
   m_monitoringEnabled = true;
   m_heartbeatInterval = 30;        // 30 seconds default
   m_connectionTimeout = 60;        // 60 seconds timeout
   m_maxReconnectAttempts = 10;     // Maximum 10 attempts
   m_reconnectStrategy = RECONNECT_EXPONENTIAL;
   
   // Initialize connection state
   m_connectionHealth = HEALTH_DISCONNECTED;
   m_isConnected = false;
   m_lastHeartbeat = 0;
   m_lastSuccessfulPing = 0;
   m_currentLatency = 0.0;
   m_reconnectionInProgress = false;
   m_currentReconnectAttempt = 0;
   m_nextReconnectTime = 0;
   
   // Initialize statistics
   ZeroMemory(m_stats);
   ArrayInitialize(m_latencyHistory, 0.0);
   m_latencyHistoryIndex = 0;
   
   // Initialize error tracking
   m_lastError = "";
   m_lastErrorTime = 0;
   m_errorCount = 0;
   m_consecutiveErrors = 0;
   
   Print("[CONNECTION_MONITOR] Connection monitoring system initialized");
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CConnectionMonitor::~CConnectionMonitor()
{
   Print("[CONNECTION_MONITOR] Connection monitoring system destroyed");
}

//+------------------------------------------------------------------+
//| Initialize Connection Monitor                                   |
//+------------------------------------------------------------------+
bool CConnectionMonitor::Initialize(CHeronCopier* heronCopier)
{
   if(heronCopier == NULL)
   {
      m_lastError = "HeronCopier pointer cannot be NULL";
      m_errorCount++;
      return false;
   }
   
   m_heronCopier = heronCopier;
   
   // Initialize statistics
   m_stats.firstConnectionTime = TimeCurrent();
   
   Print("[CONNECTION_MONITOR] Initialized with Heron Copier integration");
   return true;
}

//+------------------------------------------------------------------+
//| Main Update Method                                              |
//+------------------------------------------------------------------+
void CConnectionMonitor::Update()
{
   if(!m_monitoringEnabled || m_heronCopier == NULL)
      return;
   
   // Update connection status
   bool currentlyConnected = m_heronCopier.IsConnected();
   
   // Handle connection state changes
   if(currentlyConnected != m_isConnected)
   {
      if(currentlyConnected)
      {
         OnConnectionEstablished();
      }
      else
      {
         OnConnectionLost();
      }
      
      m_isConnected = currentlyConnected;
   }
   
   if(m_isConnected)
   {
      // Check connection health
      CheckConnectionHealth();
      
      // Process heartbeat
      ProcessHeartbeat();
      
      // Update statistics
      UpdateStatistics();
   }
   else if(!m_reconnectionInProgress)
   {
      // Attempt reconnection if not in progress
      AttemptReconnection();
   }
   
   // Check if reconnection should be attempted
   if(m_reconnectionInProgress && TimeCurrent() >= m_nextReconnectTime)
   {
      AttemptReconnection();
   }
}

//+------------------------------------------------------------------+
//| Check Connection Health                                         |
//+------------------------------------------------------------------+
void CConnectionMonitor::CheckConnectionHealth()
{
   if(!m_isConnected)
   {
      m_connectionHealth = HEALTH_DISCONNECTED;
      return;
   }
   
   // Check if heartbeat timeout occurred
   if(TimeCurrent() - m_lastSuccessfulPing > m_connectionTimeout)
   {
      LogConnectionEvent("HEARTBEAT_TIMEOUT", "No response for " + IntegerToString(m_connectionTimeout) + " seconds");
      HandleConnectionLoss();
      return;
   }
   
   // Update health based on latency
   UpdateConnectionHealth();
}

//+------------------------------------------------------------------+
//| Update Connection Health Based on Latency                      |
//+------------------------------------------------------------------+
void CConnectionMonitor::UpdateConnectionHealth()
{
   double avgLatency = CalculateAverageLatency();
   
   if(avgLatency < 50.0)
      m_connectionHealth = HEALTH_EXCELLENT;
   else if(avgLatency < 100.0)
      m_connectionHealth = HEALTH_GOOD;
   else if(avgLatency < 200.0)
      m_connectionHealth = HEALTH_FAIR;
   else if(avgLatency < 500.0)
      m_connectionHealth = HEALTH_POOR;
   else
      m_connectionHealth = HEALTH_CRITICAL;
}

//+------------------------------------------------------------------+
//| Process Heartbeat                                              |
//+------------------------------------------------------------------+
void CConnectionMonitor::ProcessHeartbeat()
{
   // Check if it's time to send heartbeat
   if(TimeCurrent() - m_lastHeartbeat >= m_heartbeatInterval)
   {
      if(SendHeartbeat())
      {
         OnHeartbeatSent();
      }
   }
}

//+------------------------------------------------------------------+
//| Send Heartbeat                                                 |
//+------------------------------------------------------------------+
bool CConnectionMonitor::SendHeartbeat()
{
   if(m_heronCopier == NULL)
      return false;
   
   datetime startTime = GetTickCount();
   
   // Send heartbeat through Heron Copier
   m_heronCopier.ProcessHeartbeat();
   
   // Measure latency
   double latency = MeasureLatency();
   
   m_lastHeartbeat = TimeCurrent();
   
   if(latency > 0)
   {
      OnHeartbeatReceived(latency);
      return true;
   }
   
   return false;
}

//+------------------------------------------------------------------+
//| Measure Connection Latency                                      |
//+------------------------------------------------------------------+
double CConnectionMonitor::MeasureLatency()
{
   // Placeholder for actual latency measurement
   // In a real implementation, this would measure round-trip time
   
   // Simulate latency measurement
   double simulatedLatency = 50.0 + (MathRand() % 100); // 50-150ms
   
   return simulatedLatency;
}

//+------------------------------------------------------------------+
//| Attempt Reconnection                                           |
//+------------------------------------------------------------------+
void CConnectionMonitor::AttemptReconnection()
{
   if(m_currentReconnectAttempt >= m_maxReconnectAttempts)
   {
      LogConnectionEvent("RECONNECT_FAILED", "Maximum reconnection attempts reached");
      return;
   }
   
   if(!m_reconnectionInProgress)
   {
      OnReconnectionStarted();
   }
   
   m_currentReconnectAttempt++;
   
   LogConnectionEvent("RECONNECT_ATTEMPT", "Attempt " + IntegerToString(m_currentReconnectAttempt) + " of " + IntegerToString(m_maxReconnectAttempts));
   
   // Attempt to reconnect
   bool success = false;
   if(m_heronCopier != NULL)
   {
      success = m_heronCopier.Connect();
   }
   
   if(success)
   {
      HandleReconnectionSuccess();
   }
   else
   {
      HandleReconnectionFailure();
   }
}

//+------------------------------------------------------------------+
//| Handle Reconnection Success                                     |
//+------------------------------------------------------------------+
void CConnectionMonitor::HandleReconnectionSuccess()
{
   LogConnectionEvent("RECONNECT_SUCCESS", "Reconnection successful after " + IntegerToString(m_currentReconnectAttempt) + " attempts");
   
   m_reconnectionInProgress = false;
   m_currentReconnectAttempt = 0;
   m_nextReconnectTime = 0;
   m_consecutiveErrors = 0;
   
   m_stats.reconnections++;
   m_stats.successfulConnections++;
   
   OnReconnectionCompleted(true);
}

//+------------------------------------------------------------------+
//| Handle Reconnection Failure                                    |
//+------------------------------------------------------------------+
void CConnectionMonitor::HandleReconnectionFailure()
{
   m_consecutiveErrors++;
   m_stats.failedConnections++;
   
   // Calculate next reconnection time
   int delay = CalculateReconnectDelay();
   m_nextReconnectTime = TimeCurrent() + delay;
   
   LogConnectionEvent("RECONNECT_FAILED", "Reconnection failed, next attempt in " + IntegerToString(delay) + " seconds");
   
   OnReconnectionCompleted(false);
}

//+------------------------------------------------------------------+
//| Calculate Reconnection Delay                                   |
//+------------------------------------------------------------------+
int CConnectionMonitor::CalculateReconnectDelay()
{
   int delay = 0;
   
   switch(m_reconnectStrategy)
   {
      case RECONNECT_IMMEDIATE:
         delay = 1;
         break;
         
      case RECONNECT_LINEAR:
         delay = m_currentReconnectAttempt * 10; // 10, 20, 30, 40... seconds
         break;
         
      case RECONNECT_EXPONENTIAL:
         delay = (int)MathPow(2, m_currentReconnectAttempt); // 2, 4, 8, 16... seconds
         delay = MathMin(delay, 300); // Cap at 5 minutes
         break;
         
      case RECONNECT_CUSTOM:
         // Custom strategy - could be based on time of day, error type, etc.
         delay = 30; // Default 30 seconds
         break;
         
      default:
         delay = 30;
         break;
   }
   
   return delay;
}

//+------------------------------------------------------------------+
//| Handle Connection Loss                                          |
//+------------------------------------------------------------------+
void CConnectionMonitor::HandleConnectionLoss()
{
   if(m_isConnected)
   {
      LogConnectionEvent("CONNECTION_LOST", "Connection lost unexpectedly");
      m_stats.disconnections++;
      m_stats.lastDisconnectionTime = TimeCurrent();
   }
   
   m_isConnected = false;
   m_connectionHealth = HEALTH_DISCONNECTED;
   m_currentLatency = 0.0;
   
   // Start reconnection process
   if(m_currentReconnectAttempt < m_maxReconnectAttempts)
   {
      m_reconnectionInProgress = true;
      m_nextReconnectTime = TimeCurrent() + CalculateReconnectDelay();
   }
}

//+------------------------------------------------------------------+
//| Update Statistics                                              |
//+------------------------------------------------------------------+
void CConnectionMonitor::UpdateStatistics()
{
   if(m_isConnected)
   {
      m_stats.uptimeSeconds++;
      m_stats.lastConnectionTime = TimeCurrent();
      
      // Calculate uptime percentage
      datetime totalTime = TimeCurrent() - m_stats.firstConnectionTime;
      if(totalTime > 0)
      {
         m_stats.uptimePercentage = (double)m_stats.uptimeSeconds / totalTime * 100.0;
      }
   }
}

//+------------------------------------------------------------------+
//| Add Latency Measurement                                        |
//+------------------------------------------------------------------+
void CConnectionMonitor::AddLatencyMeasurement(double latency)
{
   m_currentLatency = latency;
   
   // Add to history
   m_latencyHistory[m_latencyHistoryIndex] = latency;
   m_latencyHistoryIndex = (m_latencyHistoryIndex + 1) % 100;
   
   // Update min/max
   if(m_stats.minLatency == 0 || latency < m_stats.minLatency)
      m_stats.minLatency = latency;
   
   if(latency > m_stats.maxLatency)
      m_stats.maxLatency = latency;
   
   // Update average
   m_stats.averageLatency = CalculateAverageLatency();
}

//+------------------------------------------------------------------+
//| Calculate Average Latency                                      |
//+------------------------------------------------------------------+
double CConnectionMonitor::CalculateAverageLatency()
{
   double sum = 0.0;
   int count = 0;
   
   for(int i = 0; i < 100; i++)
   {
      if(m_latencyHistory[i] > 0)
      {
         sum += m_latencyHistory[i];
         count++;
      }
   }
   
   return (count > 0) ? sum / count : 0.0;
}

//+------------------------------------------------------------------+
//| Configuration Methods                                          |
//+------------------------------------------------------------------+
void CConnectionMonitor::SetMonitoringEnabled(bool enabled) { m_monitoringEnabled = enabled; }
void CConnectionMonitor::SetHeartbeatInterval(int seconds) { m_heartbeatInterval = MathMax(5, seconds); }
void CConnectionMonitor::SetConnectionTimeout(int seconds) { m_connectionTimeout = MathMax(10, seconds); }
void CConnectionMonitor::SetMaxReconnectAttempts(int attempts) { m_maxReconnectAttempts = MathMax(1, attempts); }
void CConnectionMonitor::SetReconnectStrategy(ENUM_RECONNECT_STRATEGY strategy) { m_reconnectStrategy = strategy; }

//+------------------------------------------------------------------+
//| Status Methods                                                 |
//+------------------------------------------------------------------+
bool CConnectionMonitor::IsConnected() { return m_isConnected; }
ENUM_CONNECTION_HEALTH CConnectionMonitor::GetConnectionHealth() { return m_connectionHealth; }
double CConnectionMonitor::GetCurrentLatency() { return m_currentLatency; }
datetime CConnectionMonitor::GetLastHeartbeat() { return m_lastHeartbeat; }
datetime CConnectionMonitor::GetLastSuccessfulPing() { return m_lastSuccessfulPing; }
bool CConnectionMonitor::IsReconnectionInProgress() { return m_reconnectionInProgress; }
int CConnectionMonitor::GetCurrentReconnectAttempt() { return m_currentReconnectAttempt; }
datetime CConnectionMonitor::GetNextReconnectTime() { return m_nextReconnectTime; }

//+------------------------------------------------------------------+
//| Statistics Methods                                             |
//+------------------------------------------------------------------+
SConnectionStats CConnectionMonitor::GetConnectionStatistics() { return m_stats; }
double CConnectionMonitor::GetUptimePercentage() { return m_stats.uptimePercentage; }
int CConnectionMonitor::GetTotalUptime() { return m_stats.uptimeSeconds; }
double CConnectionMonitor::GetAverageLatency() { return m_stats.averageLatency; }
double CConnectionMonitor::GetMinLatency() { return m_stats.minLatency; }
double CConnectionMonitor::GetMaxLatency() { return m_stats.maxLatency; }

void CConnectionMonitor::ResetStatistics()
{
   ZeroMemory(m_stats);
   ArrayInitialize(m_latencyHistory, 0.0);
   m_latencyHistoryIndex = 0;
   m_stats.firstConnectionTime = TimeCurrent();
}

//+------------------------------------------------------------------+
//| Error Handling Methods                                         |
//+------------------------------------------------------------------+
string CConnectionMonitor::GetLastError() { return m_lastError; }
int CConnectionMonitor::GetErrorCount() { return m_errorCount; }
int CConnectionMonitor::GetConsecutiveErrors() { return m_consecutiveErrors; }
datetime CConnectionMonitor::GetLastErrorTime() { return m_lastErrorTime; }

void CConnectionMonitor::ClearErrors()
{
   m_lastError = "";
   m_errorCount = 0;
   m_consecutiveErrors = 0;
   m_lastErrorTime = 0;
}

//+------------------------------------------------------------------+
//| Event Handlers                                                |
//+------------------------------------------------------------------+
void CConnectionMonitor::OnConnectionEstablished()
{
   LogConnectionEvent("CONNECTION_ESTABLISHED", "Connection established successfully");
   m_stats.totalConnections++;
   m_stats.successfulConnections++;
   m_lastSuccessfulPing = TimeCurrent();
}

void CConnectionMonitor::OnConnectionLost()
{
   LogConnectionEvent("CONNECTION_LOST", "Connection lost");
}

void CConnectionMonitor::OnHeartbeatSent()
{
   // Heartbeat sent successfully
}

void CConnectionMonitor::OnHeartbeatReceived(double latency)
{
   m_lastSuccessfulPing = TimeCurrent();
   AddLatencyMeasurement(latency);
}

void CConnectionMonitor::OnReconnectionStarted()
{
   LogConnectionEvent("RECONNECTION_STARTED", "Starting reconnection process");
   m_reconnectionInProgress = true;
}

void CConnectionMonitor::OnReconnectionCompleted(bool success)
{
   string result = success ? "SUCCESS" : "FAILED";
   LogConnectionEvent("RECONNECTION_COMPLETED", "Reconnection " + result);
}

//+------------------------------------------------------------------+
//| Utility Methods                                               |
//+------------------------------------------------------------------+
string CConnectionMonitor::GetConnectionHealthString()
{
   switch(m_connectionHealth)
   {
      case HEALTH_EXCELLENT: return "Excellent";
      case HEALTH_GOOD: return "Good";
      case HEALTH_FAIR: return "Fair";
      case HEALTH_POOR: return "Poor";
      case HEALTH_CRITICAL: return "Critical";
      case HEALTH_DISCONNECTED: return "Disconnected";
      default: return "Unknown";
   }
}

string CConnectionMonitor::GetReconnectStrategyString()
{
   switch(m_reconnectStrategy)
   {
      case RECONNECT_IMMEDIATE: return "Immediate";
      case RECONNECT_LINEAR: return "Linear";
      case RECONNECT_EXPONENTIAL: return "Exponential";
      case RECONNECT_CUSTOM: return "Custom";
      default: return "Unknown";
   }
}

void CConnectionMonitor::LogConnectionEvent(const string event, const string details)
{
   string timestamp = TimeToString(TimeCurrent(), TIME_DATE | TIME_SECONDS);
   string message = "[CONNECTION_MONITOR] " + timestamp + " - " + event + ": " + details;
   Print(message);
}

void CConnectionMonitor::PrintStatus()
{
   Print("=== CONNECTION MONITOR STATUS ===");
   Print("Monitoring Enabled: ", m_monitoringEnabled ? "Yes" : "No");
   Print("Connected: ", m_isConnected ? "Yes" : "No");
   Print("Connection Health: ", GetConnectionHealthString());
   Print("Current Latency: ", DoubleToString(m_currentLatency, 2), " ms");
   Print("Last Heartbeat: ", TimeToString(m_lastHeartbeat));
   Print("Last Successful Ping: ", TimeToString(m_lastSuccessfulPing));
   Print("Reconnection In Progress: ", m_reconnectionInProgress ? "Yes" : "No");
   Print("Reconnect Attempt: ", m_currentReconnectAttempt, "/", m_maxReconnectAttempts);
   Print("Reconnect Strategy: ", GetReconnectStrategyString());
   Print("Consecutive Errors: ", m_consecutiveErrors);
   Print("===============================");
}

void CConnectionMonitor::PrintStatistics()
{
   Print("=== CONNECTION STATISTICS ===");
   Print("Total Connections: ", m_stats.totalConnections);
   Print("Successful Connections: ", m_stats.successfulConnections);
   Print("Failed Connections: ", m_stats.failedConnections);
   Print("Disconnections: ", m_stats.disconnections);
   Print("Reconnections: ", m_stats.reconnections);
   Print("Uptime: ", m_stats.uptimeSeconds, " seconds (", DoubleToString(m_stats.uptimePercentage, 2), "%)");
   Print("Average Latency: ", DoubleToString(m_stats.averageLatency, 2), " ms");
   Print("Min Latency: ", DoubleToString(m_stats.minLatency, 2), " ms");
   Print("Max Latency: ", DoubleToString(m_stats.maxLatency, 2), " ms");
   Print("First Connection: ", TimeToString(m_stats.firstConnectionTime));
   Print("Last Connection: ", TimeToString(m_stats.lastConnectionTime));
   Print("Last Disconnection: ", TimeToString(m_stats.lastDisconnectionTime));
   Print("============================");
}

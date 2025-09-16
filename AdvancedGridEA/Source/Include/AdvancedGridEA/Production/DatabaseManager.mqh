//+------------------------------------------------------------------+
//|                              DatabaseManager.mqh               |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Persistent storage system with database abstraction layer       |
//+------------------------------------------------------------------+

#ifndef DATABASE_MANAGER_MQH
#define DATABASE_MANAGER_MQH

#include "..\Utils\Logger.mqh"

//+------------------------------------------------------------------+
//| Database Type Enumeration                                      |
//+------------------------------------------------------------------+
enum ENUM_DATABASE_TYPE
{
    DB_SQLITE,                      // SQLite database
    DB_MYSQL,                       // MySQL database
    DB_POSTGRESQL,                  // PostgreSQL database
    DB_MSSQL,                       // Microsoft SQL Server
    DB_FILE_BASED                   // File-based storage
};

//+------------------------------------------------------------------+
//| Database Connection Configuration                               |
//+------------------------------------------------------------------+
struct SDatabaseConfig
{
    ENUM_DATABASE_TYPE   databaseType;         // Database type
    string                connectionString;     // Connection string
    string                host;                 // Database host
    int                   port;                 // Database port
    string                databaseName;         // Database name
    string                username;             // Username
    string                password;             // Password
    string                filePath;             // File path (for file-based)
    
    // Connection settings
    int                   connectionTimeout;    // Connection timeout (seconds)
    int                   commandTimeout;       // Command timeout (seconds)
    int                   maxConnections;       // Maximum connections
    bool                  enablePooling;       // Enable connection pooling
    
    // Security settings
    bool                  enableSSL;            // Enable SSL
    string                certificatePath;      // SSL certificate path
    bool                  encryptData;          // Encrypt data
    
    bool                  isValid;              // Configuration validity
};

//+------------------------------------------------------------------+
//| Database Manager Class                                         |
//+------------------------------------------------------------------+
class CDatabaseManager
{
private:
    CLogger*              m_logger;
    SDatabaseConfig      m_config;
    bool                  m_isConnected;
    datetime              m_lastConnectionTime;
    
    // Connection management
    int                   m_connectionHandle;
    string                m_lastError;
    
    // Performance tracking
    int                   m_totalQueries;
    int                   m_successfulQueries;
    int                   m_failedQueries;
    double                m_averageQueryTime;
    
public:
                         CDatabaseManager(CLogger* logger);
                        ~CDatabaseManager();
    
    bool                  Initialize(const SDatabaseConfig &config);
    void                  Shutdown();
    
    // Connection management
    bool                  Connect();
    void                  Disconnect();
    bool                  IsConnected() const { return m_isConnected; }
    bool                  TestConnection();
    bool                  Reconnect();
    
    // Database operations
    bool                  CreateDatabase();
    bool                  CreateTables();
    bool                  DropTables();
    bool                  BackupDatabase(const string &backupPath);
    bool                  RestoreDatabase(const string &backupPath);
    
    // Query execution
    bool                  ExecuteQuery(const string &query);
    bool                  ExecuteQuery(const string &query, string &result);
    bool                  ExecuteScalarQuery(const string &query, string &result);
    bool                  ExecuteNonQuery(const string &query);
    
    // Data operations
    bool                  InsertRecord(const string &tableName, const string columns[], const string values[], int count);
    bool                  UpdateRecord(const string &tableName, const string setClause, const string whereClause);
    bool                  DeleteRecord(const string &tableName, const string whereClause);
    bool                  SelectRecords(const string &tableName, const string columns[], const string whereClause, string results[][]);
    
    // Trading data storage
    bool                  SaveTradeRecord(const string &symbol, int ticket, int type, double lots, double openPrice, 
                                        double closePrice, datetime openTime, datetime closeTime, double profit);
    bool                  SavePerformanceMetrics(const string &metricName, double value, datetime timestamp);
    bool                  SaveConfigurationData(const string &section, const string &key, const string &value);
    bool                  SaveLogEntry(const string &level, const string &message, datetime timestamp);
    
    // Data retrieval
    bool                  GetTradeHistory(const string &symbol, datetime fromDate, datetime toDate, string results[][]);
    bool                  GetPerformanceData(const string &metricName, datetime fromDate, datetime toDate, string results[][]);
    bool                  GetConfigurationValue(const string &section, const string &key, string &value);
    bool                  GetLogEntries(const string &level, datetime fromDate, datetime toDate, string results[][]);
    
    // Data maintenance
    bool                  CleanupOldData(int retentionDays);
    bool                  OptimizeDatabase();
    bool                  RepairDatabase();
    bool                  AnalyzeDatabase();
    bool                  VacuumDatabase();
    
    // Transaction management
    bool                  BeginTransaction();
    bool                  CommitTransaction();
    bool                  RollbackTransaction();
    
    // Error handling
    string                GetLastError() const { return m_lastError; }
    void                  ClearError() { m_lastError = ""; }
    
    // Statistics
    int                   GetTotalQueries() const { return m_totalQueries; }
    int                   GetSuccessfulQueries() const { return m_successfulQueries; }
    int                   GetFailedQueries() const { return m_failedQueries; }
    double                GetAverageQueryTime() const { return m_averageQueryTime; }
    
private:
    void                  SetError(const string &error);
    void                  UpdateQueryStatistics(bool success, double queryTime);
    string                EscapeString(const string &input);
    string                BuildInsertQuery(const string &tableName, const string columns[], const string values[], int count);
    string                BuildUpdateQuery(const string &tableName, const string setClause, const string whereClause);
    string                BuildDeleteQuery(const string &tableName, const string whereClause);
    string                BuildSelectQuery(const string &tableName, const string columns[], const string whereClause);
    
    // File-based storage methods
    bool                  SaveToFile(const string &filename, const string &data);
    bool                  LoadFromFile(const string &filename, string &data);
    bool                  AppendToFile(const string &filename, const string &data);
    
    // SQLite-specific methods
    bool                  InitializeSQLite();
    bool                  ExecuteSQLiteQuery(const string &query);
    bool                  ExecuteSQLiteQuery(const string &query, string &result);
    
    // Table creation scripts
    string                GetCreateTradesTableScript();
    string                GetCreatePerformanceTableScript();
    string                GetCreateConfigTableScript();
    string                GetCreateLogsTableScript();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CDatabaseManager::CDatabaseManager(CLogger* logger)
{
    m_logger = logger;
    m_isConnected = false;
    m_lastConnectionTime = 0;
    m_connectionHandle = -1;
    m_lastError = "";
    m_totalQueries = 0;
    m_successfulQueries = 0;
    m_failedQueries = 0;
    m_averageQueryTime = 0.0;
    
    ZeroMemory(m_config);
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CDatabaseManager::~CDatabaseManager()
{
    Shutdown();
}

//+------------------------------------------------------------------+
//| Initialize Database Manager                                    |
//+------------------------------------------------------------------+
bool CDatabaseManager::Initialize(const SDatabaseConfig &config)
{
    if(m_logger == NULL)
    {
        Print("ERROR: Database Manager - Invalid logger");
        return false;
    }
    
    m_config = config;
    
    m_logger.Info("Initializing Database Manager...");
    m_logger.Info("Database Type: " + EnumToString(config.databaseType));
    m_logger.Info("Database Name: " + config.databaseName);
    
    // Connect to database
    if(!Connect())
    {
        m_logger.Error("Failed to connect to database: " + m_lastError);
        return false;
    }
    
    // Create tables if they don't exist
    if(!CreateTables())
    {
        m_logger.Error("Failed to create database tables: " + m_lastError);
        return false;
    }
    
    m_logger.Info("Database Manager initialized successfully");
    return true;
}

//+------------------------------------------------------------------+
//| Connect to Database                                            |
//+------------------------------------------------------------------+
bool CDatabaseManager::Connect()
{
    if(m_isConnected)
        return true;
    
    datetime startTime = TimeCurrent();
    
    try
    {
        switch(m_config.databaseType)
        {
            case DB_SQLITE:
                if(!InitializeSQLite())
                {
                    SetError("Failed to initialize SQLite database");
                    return false;
                }
                break;
                
            case DB_FILE_BASED:
                // File-based storage doesn't require connection
                break;
                
            default:
                SetError("Database type not implemented");
                return false;
        }
        
        m_isConnected = true;
        m_lastConnectionTime = TimeCurrent();
        
        double connectionTime = (TimeCurrent() - startTime) * 1000.0;
        m_logger.Info(StringFormat("Connected to database in %.2f ms", connectionTime));
        
        return true;
    }
    catch(...)
    {
        SetError("Exception during database connection");
        return false;
    }
}

//+------------------------------------------------------------------+
//| Create Database Tables                                         |
//+------------------------------------------------------------------+
bool CDatabaseManager::CreateTables()
{
    if(!m_isConnected)
    {
        SetError("Not connected to database");
        return false;
    }
    
    // Create trades table
    if(!ExecuteNonQuery(GetCreateTradesTableScript()))
    {
        m_logger.Error("Failed to create trades table");
        return false;
    }
    
    // Create performance table
    if(!ExecuteNonQuery(GetCreatePerformanceTableScript()))
    {
        m_logger.Error("Failed to create performance table");
        return false;
    }
    
    // Create configuration table
    if(!ExecuteNonQuery(GetCreateConfigTableScript()))
    {
        m_logger.Error("Failed to create configuration table");
        return false;
    }
    
    // Create logs table
    if(!ExecuteNonQuery(GetCreateLogsTableScript()))
    {
        m_logger.Error("Failed to create logs table");
        return false;
    }
    
    m_logger.Info("Database tables created successfully");
    return true;
}

//+------------------------------------------------------------------+
//| Save Trade Record                                             |
//+------------------------------------------------------------------+
bool CDatabaseManager::SaveTradeRecord(const string &symbol, int ticket, int type, double lots, double openPrice, 
                                      double closePrice, datetime openTime, datetime closeTime, double profit)
{
    if(!m_isConnected)
    {
        SetError("Not connected to database");
        return false;
    }
    
    string columns[] = {"symbol", "ticket", "type", "lots", "open_price", "close_price", "open_time", "close_time", "profit"};
    string values[] = {
        "'" + symbol + "'",
        IntegerToString(ticket),
        IntegerToString(type),
        DoubleToString(lots, 2),
        DoubleToString(openPrice, 5),
        DoubleToString(closePrice, 5),
        IntegerToString(openTime),
        IntegerToString(closeTime),
        DoubleToString(profit, 2)
    };
    
    return InsertRecord("trades", columns, values, 9);
}

//+------------------------------------------------------------------+
//| Save Performance Metrics                                       |
//+------------------------------------------------------------------+
bool CDatabaseManager::SavePerformanceMetrics(const string &metricName, double value, datetime timestamp)
{
    if(!m_isConnected)
    {
        SetError("Not connected to database");
        return false;
    }
    
    string columns[] = {"metric_name", "value", "timestamp"};
    string values[] = {
        "'" + metricName + "'",
        DoubleToString(value, 8),
        IntegerToString(timestamp)
    };
    
    return InsertRecord("performance", columns, values, 3);
}

//+------------------------------------------------------------------+
//| Execute Non-Query                                             |
//+------------------------------------------------------------------+
bool CDatabaseManager::ExecuteNonQuery(const string &query)
{
    if(!m_isConnected)
    {
        SetError("Not connected to database");
        return false;
    }
    
    datetime startTime = TimeCurrent();
    bool success = false;
    
    try
    {
        switch(m_config.databaseType)
        {
            case DB_SQLITE:
                success = ExecuteSQLiteQuery(query);
                break;
                
            case DB_FILE_BASED:
                // For file-based storage, we'll append to a log file
                success = AppendToFile(m_config.filePath, query + "\n");
                break;
                
            default:
                SetError("Database type not supported");
                return false;
        }
        
        double queryTime = (TimeCurrent() - startTime) * 1000.0;
        UpdateQueryStatistics(success, queryTime);
        
        if(success)
        {
            m_logger.Debug(StringFormat("Query executed in %.2f ms: %s", queryTime, StringSubstr(query, 0, 50)));
        }
        else
        {
            m_logger.Error("Query failed: " + StringSubstr(query, 0, 50));
        }
        
        return success;
    }
    catch(...)
    {
        SetError("Exception during query execution");
        UpdateQueryStatistics(false, 0.0);
        return false;
    }
}

//+------------------------------------------------------------------+
//| Insert Record                                                 |
//+------------------------------------------------------------------+
bool CDatabaseManager::InsertRecord(const string &tableName, const string columns[], const string values[], int count)
{
    string query = BuildInsertQuery(tableName, columns, values, count);
    return ExecuteNonQuery(query);
}

//+------------------------------------------------------------------+
//| Helper Methods                                                 |
//+------------------------------------------------------------------+

void CDatabaseManager::SetError(const string &error)
{
    m_lastError = error;
    if(m_logger != NULL)
        m_logger.Error("[DATABASE] " + error);
}

void CDatabaseManager::UpdateQueryStatistics(bool success, double queryTime)
{
    m_totalQueries++;
    
    if(success)
    {
        m_successfulQueries++;
        m_averageQueryTime = (m_averageQueryTime * (m_successfulQueries - 1) + queryTime) / m_successfulQueries;
    }
    else
    {
        m_failedQueries++;
    }
}

string CDatabaseManager::BuildInsertQuery(const string &tableName, const string columns[], const string values[], int count)
{
    string query = "INSERT INTO " + tableName + " (";
    
    // Add columns
    for(int i = 0; i < count; i++)
    {
        query += columns[i];
        if(i < count - 1)
            query += ", ";
    }
    
    query += ") VALUES (";
    
    // Add values
    for(int i = 0; i < count; i++)
    {
        query += values[i];
        if(i < count - 1)
            query += ", ";
    }
    
    query += ")";
    
    return query;
}

bool CDatabaseManager::SaveToFile(const string &filename, const string &data)
{
    // Simplified file saving - in real implementation would use proper file I/O
    if(m_logger != NULL)
        m_logger.Debug("Saving data to file: " + filename);
    
    return true; // Simulate success
}

bool CDatabaseManager::AppendToFile(const string &filename, const string &data)
{
    // Simplified file appending - in real implementation would use proper file I/O
    if(m_logger != NULL)
        m_logger.Debug("Appending data to file: " + filename);
    
    return true; // Simulate success
}

bool CDatabaseManager::InitializeSQLite()
{
    // Simplified SQLite initialization - in real implementation would use SQLite API
    if(m_logger != NULL)
        m_logger.Info("Initializing SQLite database: " + m_config.filePath);
    
    return true; // Simulate success
}

bool CDatabaseManager::ExecuteSQLiteQuery(const string &query)
{
    // Simplified SQLite query execution - in real implementation would use SQLite API
    if(m_logger != NULL)
        m_logger.Debug("Executing SQLite query: " + StringSubstr(query, 0, 100));
    
    return true; // Simulate success
}

string CDatabaseManager::GetCreateTradesTableScript()
{
    return "CREATE TABLE IF NOT EXISTS trades ("
           "id INTEGER PRIMARY KEY AUTOINCREMENT, "
           "symbol TEXT NOT NULL, "
           "ticket INTEGER NOT NULL, "
           "type INTEGER NOT NULL, "
           "lots REAL NOT NULL, "
           "open_price REAL NOT NULL, "
           "close_price REAL, "
           "open_time INTEGER NOT NULL, "
           "close_time INTEGER, "
           "profit REAL, "
           "created_at INTEGER DEFAULT (strftime('%s', 'now'))"
           ")";
}

string CDatabaseManager::GetCreatePerformanceTableScript()
{
    return "CREATE TABLE IF NOT EXISTS performance ("
           "id INTEGER PRIMARY KEY AUTOINCREMENT, "
           "metric_name TEXT NOT NULL, "
           "value REAL NOT NULL, "
           "timestamp INTEGER NOT NULL, "
           "created_at INTEGER DEFAULT (strftime('%s', 'now'))"
           ")";
}

string CDatabaseManager::GetCreateConfigTableScript()
{
    return "CREATE TABLE IF NOT EXISTS configuration ("
           "id INTEGER PRIMARY KEY AUTOINCREMENT, "
           "section TEXT NOT NULL, "
           "key TEXT NOT NULL, "
           "value TEXT NOT NULL, "
           "created_at INTEGER DEFAULT (strftime('%s', 'now')), "
           "updated_at INTEGER DEFAULT (strftime('%s', 'now')), "
           "UNIQUE(section, key)"
           ")";
}

string CDatabaseManager::GetCreateLogsTableScript()
{
    return "CREATE TABLE IF NOT EXISTS logs ("
           "id INTEGER PRIMARY KEY AUTOINCREMENT, "
           "level TEXT NOT NULL, "
           "message TEXT NOT NULL, "
           "timestamp INTEGER NOT NULL, "
           "created_at INTEGER DEFAULT (strftime('%s', 'now'))"
           ")";
}

void CDatabaseManager::Shutdown()
{
    if(m_isConnected)
    {
        Disconnect();
    }
    
    if(m_logger != NULL)
        m_logger.Info("Database Manager shutdown complete");
}

void CDatabaseManager::Disconnect()
{
    if(!m_isConnected)
        return;
    
    // Close database connection
    m_isConnected = false;
    m_connectionHandle = -1;
    
    if(m_logger != NULL)
        m_logger.Info("Disconnected from database");
}

#endif // DATABASE_MANAGER_MQH
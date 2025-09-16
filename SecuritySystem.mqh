//+------------------------------------------------------------------+
//|                                             SecuritySystem.mqh |
//|                                    Security and Encryption System |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

#ifndef SECURITY_SYSTEM_MQH
#define SECURITY_SYSTEM_MQH

/**
 * @file SecuritySystem.mqh
 * @brief Comprehensive security and encryption system for EA Strategy Fox
 * 
 * This module provides professional security functionality including:
 * - Data encryption and decryption for sensitive information
 * - Secure communication protocols and data transmission
 * - Access control and authentication mechanisms
 * - Input validation and sanitization
 * - Security audit logging and monitoring
 * - Protection against common security vulnerabilities
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

#include "GlobalDefinitions.mqh"
#include "LoggingFramework.mqh"
#include "ErrorHandlingSystem.mqh"

//+------------------------------------------------------------------+
//| Security Level Enumeration                                     |
//+------------------------------------------------------------------+
enum ENUM_SECURITY_LEVEL
{
   SECURITY_LEVEL_NONE,              // No security
   SECURITY_LEVEL_BASIC,             // Basic security measures
   SECURITY_LEVEL_STANDARD,          // Standard security
   SECURITY_LEVEL_HIGH,              // High security
   SECURITY_LEVEL_MAXIMUM            // Maximum security
};

//+------------------------------------------------------------------+
//| Encryption Algorithm Enumeration                               |
//+------------------------------------------------------------------+
enum ENUM_ENCRYPTION_ALGORITHM
{
   ENCRYPTION_NONE,                  // No encryption
   ENCRYPTION_XOR,                   // Simple XOR encryption
   ENCRYPTION_BASE64,                // Base64 encoding
   ENCRYPTION_CUSTOM,                // Custom encryption algorithm
   ENCRYPTION_HASH                   // Hash-based protection
};

//+------------------------------------------------------------------+
//| Access Level Enumeration                                       |
//+------------------------------------------------------------------+
enum ENUM_ACCESS_LEVEL
{
   ACCESS_LEVEL_NONE,                // No access
   ACCESS_LEVEL_READ,                // Read-only access
   ACCESS_LEVEL_WRITE,               // Write access
   ACCESS_LEVEL_ADMIN,               // Administrative access
   ACCESS_LEVEL_SYSTEM               // System-level access
};

//+------------------------------------------------------------------+
//| Security Event Enumeration                                     |
//+------------------------------------------------------------------+
enum ENUM_SECURITY_EVENT
{
   SECURITY_EVENT_LOGIN_ATTEMPT,     // Login attempt
   SECURITY_EVENT_LOGIN_SUCCESS,     // Successful login
   SECURITY_EVENT_LOGIN_FAILURE,     // Failed login
   SECURITY_EVENT_ACCESS_DENIED,     // Access denied
   SECURITY_EVENT_UNAUTHORIZED_ACCESS, // Unauthorized access attempt
   SECURITY_EVENT_DATA_BREACH,       // Data breach detected
   SECURITY_EVENT_ENCRYPTION_FAILURE, // Encryption failure
   SECURITY_EVENT_VALIDATION_FAILURE, // Input validation failure
   SECURITY_EVENT_SECURITY_VIOLATION  // General security violation
};

//+------------------------------------------------------------------+
//| User Credentials Structure                                      |
//+------------------------------------------------------------------+
struct SUserCredentials
{
   string               userId;                  // User identifier
   string               username;                // Username
   string               passwordHash;            // Hashed password
   string               email;                   // Email address
   ENUM_ACCESS_LEVEL    accessLevel;             // Access level
   datetime             lastLogin;               // Last login time
   datetime             accountCreated;          // Account creation time
   bool                 isActive;                // Account active status
   bool                 isLocked;                // Account locked status
   int                  failedLoginAttempts;     // Failed login attempts
   datetime             lockoutTime;             // Account lockout time
   string               sessionToken;            // Current session token
   datetime             sessionExpiry;           // Session expiry time
};

//+------------------------------------------------------------------+
//| Security Configuration Structure                               |
//+------------------------------------------------------------------+
struct SSecurityConfiguration
{
   ENUM_SECURITY_LEVEL  securityLevel;          // Overall security level
   ENUM_ENCRYPTION_ALGORITHM encryptionAlgorithm; // Encryption algorithm
   bool                 enableAuthentication;    // Enable authentication
   bool                 enableEncryption;        // Enable encryption
   bool                 enableInputValidation;   // Enable input validation
   bool                 enableAuditLogging;      // Enable audit logging
   bool                 enableAccessControl;     // Enable access control
   int                  maxLoginAttempts;        // Maximum login attempts
   int                  lockoutDuration;         // Lockout duration in seconds
   int                  sessionTimeout;          // Session timeout in seconds
   int                  passwordMinLength;       // Minimum password length
   bool                 requireStrongPassword;   // Require strong password
   string               encryptionKey;           // Encryption key
   string               saltValue;               // Salt value for hashing
};

//+------------------------------------------------------------------+
//| Security Audit Entry Structure                                 |
//+------------------------------------------------------------------+
struct SSecurityAuditEntry
{
   string               entryId;                 // Audit entry identifier
   datetime             timestamp;               // Event timestamp
   ENUM_SECURITY_EVENT  eventType;              // Security event type
   string               userId;                  // User involved
   string               sourceIP;                // Source IP address
   string               description;             // Event description
   string               details;                 // Additional details
   ENUM_SECURITY_LEVEL  severity;               // Event severity
   bool                 isResolved;              // Resolution status
   string               resolution;              // Resolution details
};

//+------------------------------------------------------------------+
//| Security System Class                                          |
//+------------------------------------------------------------------+
class CSecuritySystem
{
private:
   // Configuration
   SSecurityConfiguration m_config;
   bool                 m_isInitialized;
   
   // User management
   SUserCredentials     m_users[];
   int                  m_userCount;
   string               m_currentUserId;
   string               m_currentSessionToken;
   
   // Audit logging
   SSecurityAuditEntry  m_auditLog[];
   int                  m_auditLogSize;
   int                  m_maxAuditLogSize;
   
   // Security state
   bool                 m_systemLocked;
   datetime             m_lastSecurityCheck;
   int                  m_securityViolations;
   
   // Encryption
   string               m_encryptionKey;
   string               m_saltValue;
   
   // Error handling
   string               m_lastError;
   int                  m_errorCount;
   
   // Internal methods
   string               GenerateUserId();
   string               GenerateSessionToken();
   string               GenerateAuditId();
   string               HashPassword(const string password, const string salt);
   string               EncryptData(const string data, const string key);
   string               DecryptData(const string encryptedData, const string key);
   bool                 ValidatePassword(const string password);
   bool                 ValidateEmail(const string email);
   bool                 ValidateInput(const string inputData, const string pattern);
   void                 LogSecurityEvent(ENUM_SECURITY_EVENT eventType, const string userId,
                                        const string description, const string details = "");
   bool                 AddAuditEntry(const SSecurityAuditEntry& entry);
   int                  FindUser(const string userId);
   int                  FindUserByUsername(const string username);
   int                  FindUserByEmail(const string email);
   bool                 IsSessionValid(const string sessionToken);
   void                 CleanupExpiredSessions();
   
public:
   // Constructor and Destructor
                        CSecuritySystem();
                       ~CSecuritySystem();
   
   // Initialization
   bool                 Initialize();
   void                 Deinitialize();
   bool                 IsInitialized();
   
   // Configuration
   void                 SetSecurityLevel(ENUM_SECURITY_LEVEL level);
   void                 SetEncryptionAlgorithm(ENUM_ENCRYPTION_ALGORITHM algorithm);
   void                 SetEncryptionKey(const string key);
   void                 SetConfiguration(const SSecurityConfiguration& config);
   SSecurityConfiguration GetConfiguration();
   
   // User management
   string               CreateUser(const string username, const string password, 
                                  const string email, ENUM_ACCESS_LEVEL accessLevel);
   bool                 DeleteUser(const string userId);
   bool                 UpdateUser(const string userId, const SUserCredentials& credentials);
   bool                 ChangePassword(const string userId, const string oldPassword, 
                                      const string newPassword);
   bool                 ResetPassword(const string userId, const string newPassword);
   bool                 LockUser(const string userId);
   bool                 UnlockUser(const string userId);
   
   // Authentication
   string               AuthenticateUser(const string username, const string password);
   bool                 ValidateSession(const string sessionToken);
   bool                 LogoutUser(const string sessionToken);
   bool                 IsUserLoggedIn(const string userId);
   string               GetCurrentUserId();
   ENUM_ACCESS_LEVEL    GetUserAccessLevel(const string userId);
   
   // Access control
   bool                 CheckAccess(const string userId, ENUM_ACCESS_LEVEL requiredLevel);
   bool                 CheckPermission(const string userId, const string resource, 
                                       const string action);
   bool                 GrantPermission(const string userId, const string resource, 
                                       const string action);
   bool                 RevokePermission(const string userId, const string resource, 
                                        const string action);
   
   // Data encryption
   string               EncryptSensitiveData(const string data);
   string               DecryptSensitiveData(const string encryptedData);
   string               HashSensitiveData(const string data);
   bool                 VerifyDataIntegrity(const string data, const string hash);
   
   // Input validation
   bool                 ValidateUserInput(const string inputData, const string inputType);
   string               SanitizeInput(const string inputData);
   bool                 ValidateEmailFormat(const string email);
   bool                 ValidatePasswordStrength(const string password);
   bool                 ValidateNumericInput(const string inputData, double minValue, double maxValue);
   
   // Security monitoring
   void                 PerformSecurityCheck();
   bool                 DetectSecurityViolations();
   void                 HandleSecurityViolation(ENUM_SECURITY_EVENT eventType, 
                                               const string description);
   bool                 IsSystemSecure();
   int                  GetSecurityViolationCount();
   
   // Audit logging
   void                 LogUserAction(const string userId, const string action, 
                                     const string details = "");
   void                 LogSecurityViolation(const string description, const string details = "");
   void                 LogDataAccess(const string userId, const string resource, 
                                     const string action);
   SSecurityAuditEntry  GetAuditEntry(int index);
   int                  GetAuditLogSize();
   bool                 ExportAuditLog(const string filename);
   
   // System security
   bool                 LockSystem();
   bool                 UnlockSystem();
   bool                 IsSystemLocked();
   void                 InitiateSecurityLockdown();
   void                 ClearSecurityLockdown();
   
   // Utility methods
   string               GetSecurityLevelString(ENUM_SECURITY_LEVEL level);
   string               GetEncryptionAlgorithmString(ENUM_ENCRYPTION_ALGORITHM algorithm);
   string               GetAccessLevelString(ENUM_ACCESS_LEVEL level);
   string               GetSecurityEventString(ENUM_SECURITY_EVENT event);
   
   // Statistics and reporting
   void                 PrintSecurityStatus();
   void                 PrintUserSummary();
   void                 PrintAuditSummary();
   bool                 GenerateSecurityReport(const string filename);
   
   // Error handling
   string               GetLastError();
   int                  GetErrorCount();
   void                 ClearErrors();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CSecuritySystem::CSecuritySystem()
{
   // Initialize arrays
   ArrayResize(m_users, 0);
   ArrayResize(m_auditLog, 0);
   
   m_userCount = 0;
   m_auditLogSize = 0;
   m_maxAuditLogSize = 10000;
   
   // Initialize configuration with defaults
   m_config.securityLevel = SECURITY_LEVEL_STANDARD;
   m_config.encryptionAlgorithm = ENCRYPTION_XOR;
   m_config.enableAuthentication = true;
   m_config.enableEncryption = true;
   m_config.enableInputValidation = true;
   m_config.enableAuditLogging = true;
   m_config.enableAccessControl = true;
   m_config.maxLoginAttempts = 3;
   m_config.lockoutDuration = 300; // 5 minutes
   m_config.sessionTimeout = 3600; // 1 hour
   m_config.passwordMinLength = 8;
   m_config.requireStrongPassword = true;
   m_config.encryptionKey = "EA_STRATEGY_FOX_DEFAULT_KEY_2024";
   m_config.saltValue = "EA_STRATEGY_FOX_SALT_2024";
   
   // Initialize state
   m_isInitialized = false;
   m_currentUserId = "";
   m_currentSessionToken = "";
   m_systemLocked = false;
   m_lastSecurityCheck = TimeCurrent();
   m_securityViolations = 0;
   
   // Initialize encryption
   m_encryptionKey = m_config.encryptionKey;
   m_saltValue = m_config.saltValue;
   
   // Initialize error handling
   m_lastError = "";
   m_errorCount = 0;
   
   LogInfo("Security system created", "CSecuritySystem::CSecuritySystem");
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CSecuritySystem::~CSecuritySystem()
{
   Deinitialize();
   LogInfo("Security system destroyed", "CSecuritySystem::~CSecuritySystem");
}

//+------------------------------------------------------------------+
//| Initialize Security System                                      |
//+------------------------------------------------------------------+
bool CSecuritySystem::Initialize()
{
   if(m_isInitialized)
   {
      LogWarning("Security system already initialized", "CSecuritySystem::Initialize");
      return true;
   }
   
   // Initialize user array
   if(ArrayResize(m_users, 100) != 100) // Initial capacity for 100 users
   {
      m_lastError = "Failed to allocate users array";
      LogError(m_lastError, "CSecuritySystem::Initialize");
      return false;
   }
   
   // Initialize audit log
   if(ArrayResize(m_auditLog, m_maxAuditLogSize) != m_maxAuditLogSize)
   {
      m_lastError = "Failed to allocate audit log array";
      LogError(m_lastError, "CSecuritySystem::Initialize");
      return false;
   }
   
   // Create default admin user if none exists
   if(m_userCount == 0)
   {
      string adminId = CreateUser("admin", "Admin123!", "admin@ea-strategy-fox.com", ACCESS_LEVEL_ADMIN);
      if(StringLen(adminId) == 0)
      {
         LogWarning("Failed to create default admin user", "CSecuritySystem::Initialize");
      }
      else
      {
         LogInfo("Default admin user created", "CSecuritySystem::Initialize");
      }
   }
   
   m_isInitialized = true;
   
   LogInfo("Security system initialized successfully", "CSecuritySystem::Initialize",
           "SecurityLevel: " + GetSecurityLevelString(m_config.securityLevel) +
           ", Encryption: " + GetEncryptionAlgorithmString(m_config.encryptionAlgorithm));
   
   // Log initialization event
   LogSecurityEvent(SECURITY_EVENT_LOGIN_SUCCESS, "SYSTEM", "Security system initialized");
   
   return true;
}

//+------------------------------------------------------------------+
//| Deinitialize Security System                                   |
//+------------------------------------------------------------------+
void CSecuritySystem::Deinitialize()
{
   if(!m_isInitialized)
      return;
   
   LogInfo("Security system shutting down", "CSecuritySystem::Deinitialize");
   
   // Log shutdown event
   LogSecurityEvent(SECURITY_EVENT_LOGIN_SUCCESS, "SYSTEM", "Security system shutting down");
   
   // Export audit log if enabled
   if(m_config.enableAuditLogging && m_auditLogSize > 0)
   {
      ExportAuditLog("security_audit_" + TimeToString(TimeCurrent(), TIME_DATE) + ".log");
   }
   
   // Clear sensitive data
   for(int i = 0; i < m_userCount; i++)
   {
      m_users[i].passwordHash = "";
      m_users[i].sessionToken = "";
   }
   
   // Clear arrays
   ArrayFree(m_users);
   ArrayFree(m_auditLog);
   
   // Reset state
   m_userCount = 0;
   m_auditLogSize = 0;
   m_currentUserId = "";
   m_currentSessionToken = "";
   
   m_isInitialized = false;
   
   LogInfo("Security system deinitialized", "CSecuritySystem::Deinitialize");
}

//+------------------------------------------------------------------+
//| Create User                                                     |
//+------------------------------------------------------------------+
string CSecuritySystem::CreateUser(const string username, const string password, 
                                   const string email, ENUM_ACCESS_LEVEL accessLevel)
{
   if(!m_isInitialized)
   {
      m_lastError = "Security system not initialized";
      return "";
   }
   
   // Validate input
   if(StringLen(username) == 0)
   {
      m_lastError = "Username cannot be empty";
      LogSecurityEvent(SECURITY_EVENT_VALIDATION_FAILURE, "", "Empty username provided");
      return "";
   }
   
   if(!ValidatePasswordStrength(password))
   {
      m_lastError = "Password does not meet strength requirements";
      LogSecurityEvent(SECURITY_EVENT_VALIDATION_FAILURE, "", "Weak password provided");
      return "";
   }
   
   if(!ValidateEmailFormat(email))
   {
      m_lastError = "Invalid email format";
      LogSecurityEvent(SECURITY_EVENT_VALIDATION_FAILURE, "", "Invalid email format: " + email);
      return "";
   }
   
   // Check if user already exists
   if(FindUserByUsername(username) != NULL)
   {
      m_lastError = "Username already exists";
      LogSecurityEvent(SECURITY_EVENT_VALIDATION_FAILURE, "", "Duplicate username: " + username);
      return "";
   }
   
   if(FindUserByEmail(email) != NULL)
   {
      m_lastError = "Email already exists";
      LogSecurityEvent(SECURITY_EVENT_VALIDATION_FAILURE, "", "Duplicate email: " + email);
      return "";
   }
   
   // Resize array if needed
   if(m_userCount >= ArraySize(m_users))
   {
      int newSize = ArraySize(m_users) + 50;
      if(ArrayResize(m_users, newSize) != newSize)
      {
         m_lastError = "Failed to resize users array";
         LogError(m_lastError, "CSecuritySystem::CreateUser");
         return "";
      }
   }
   
   // Create user
   SUserCredentials& user = m_users[m_userCount];
   user.userId = GenerateUserId();
   user.username = username;
   user.passwordHash = HashPassword(password, m_saltValue);
   user.email = email;
   user.accessLevel = accessLevel;
   user.lastLogin = 0;
   user.accountCreated = TimeCurrent();
   user.isActive = true;
   user.isLocked = false;
   user.failedLoginAttempts = 0;
   user.lockoutTime = 0;
   user.sessionToken = "";
   user.sessionExpiry = 0;
   
   m_userCount++;
   
   LogInfo("User created: " + username, "CSecuritySystem::CreateUser", 
           "UserId: " + user.userId + ", AccessLevel: " + GetAccessLevelString(accessLevel));
   
   LogSecurityEvent(SECURITY_EVENT_LOGIN_SUCCESS, user.userId, "User account created", 
                   "Username: " + username + ", Email: " + email);
   
   return user.userId;
}

//+------------------------------------------------------------------+
//| Authenticate User                                              |
//+------------------------------------------------------------------+
string CSecuritySystem::AuthenticateUser(const string username, const string password)
{
   if(!m_isInitialized || !m_config.enableAuthentication)
   {
      m_lastError = "Authentication not available";
      return "";
   }
   
   // Find user
   SUserCredentials* user = FindUserByUsername(username);
   if(user == NULL)
   {
      LogSecurityEvent(SECURITY_EVENT_LOGIN_FAILURE, "", "Authentication failed - user not found", 
                      "Username: " + username);
      m_lastError = "Invalid credentials";
      return "";
   }
   
   // Check if account is locked
   if(user.isLocked)
   {
      if(TimeCurrent() - user.lockoutTime < m_config.lockoutDuration)
      {
         LogSecurityEvent(SECURITY_EVENT_ACCESS_DENIED, user.userId, "Account locked", 
                         "Username: " + username);
         m_lastError = "Account is locked";
         return "";
      }
      else
      {
         // Unlock account after lockout period
         user.isLocked = false;
         user.failedLoginAttempts = 0;
         user.lockoutTime = 0;
      }
   }
   
   // Check if account is active
   if(!user.isActive)
   {
      LogSecurityEvent(SECURITY_EVENT_ACCESS_DENIED, user.userId, "Account inactive", 
                      "Username: " + username);
      m_lastError = "Account is inactive";
      return "";
   }
   
   // Verify password
   string hashedPassword = HashPassword(password, m_saltValue);
   if(user.passwordHash != hashedPassword)
   {
      user.failedLoginAttempts++;
      
      if(user.failedLoginAttempts >= m_config.maxLoginAttempts)
      {
         user.isLocked = true;
         user.lockoutTime = TimeCurrent();
         LogSecurityEvent(SECURITY_EVENT_ACCESS_DENIED, user.userId, "Account locked due to failed attempts", 
                         "Username: " + username + ", Attempts: " + IntegerToString(user.failedLoginAttempts));
      }
      else
      {
         LogSecurityEvent(SECURITY_EVENT_LOGIN_FAILURE, user.userId, "Authentication failed - invalid password", 
                         "Username: " + username + ", Attempts: " + IntegerToString(user.failedLoginAttempts));
      }
      
      m_lastError = "Invalid credentials";
      return "";
   }
   
   // Authentication successful
   user.failedLoginAttempts = 0;
   user.lastLogin = TimeCurrent();
   user.sessionToken = GenerateSessionToken();
   user.sessionExpiry = TimeCurrent() + m_config.sessionTimeout;
   
   m_currentUserId = user.userId;
   m_currentSessionToken = user.sessionToken;
   
   LogInfo("User authenticated: " + username, "CSecuritySystem::AuthenticateUser", 
           "UserId: " + user.userId + ", SessionToken: " + user.sessionToken);
   
   LogSecurityEvent(SECURITY_EVENT_LOGIN_SUCCESS, user.userId, "User authenticated successfully", 
                   "Username: " + username);
   
   return user.sessionToken;
}

//+------------------------------------------------------------------+
//| Data Encryption Methods                                        |
//+------------------------------------------------------------------+
string CSecuritySystem::EncryptSensitiveData(const string data)
{
   if(!m_config.enableEncryption || StringLen(data) == 0)
      return data;
   
   return EncryptData(data, m_encryptionKey);
}

string CSecuritySystem::DecryptSensitiveData(const string encryptedData)
{
   if(!m_config.enableEncryption || StringLen(encryptedData) == 0)
      return encryptedData;
   
   return DecryptData(encryptedData, m_encryptionKey);
}

string CSecuritySystem::HashSensitiveData(const string data)
{
   if(StringLen(data) == 0)
      return "";
   
   return HashPassword(data, m_saltValue);
}

//+------------------------------------------------------------------+
//| Input Validation Methods                                       |
//+------------------------------------------------------------------+
bool CSecuritySystem::ValidateUserInput(const string inputData, const string inputType)
{
   if(!m_config.enableInputValidation)
      return true;
   
   if(inputType == "email")
      return ValidateEmailFormat(inputData);
   else if(inputType == "password")
      return ValidatePasswordStrength(inputData);
   else if(inputType == "username")
      return (StringLen(inputData) >= 3 && StringLen(inputData) <= 50);
   else if(inputType == "numeric")
      return ValidateNumericInput(inputData, -999999999, 999999999);
   
   return true; // Default to valid for unknown types
}

string CSecuritySystem::SanitizeInput(const string inputData)
{
   string sanitized = inputData;
   
   // Remove potentially dangerous characters
   StringReplace(sanitized, "<", "&lt;");
   StringReplace(sanitized, ">", "&gt;");
   StringReplace(sanitized, "\"", "&quot;");
   StringReplace(sanitized, "'", "&#x27;");
   StringReplace(sanitized, "&", "&amp;");
   
   return sanitized;
}

bool CSecuritySystem::ValidateEmailFormat(const string email)
{
   if(StringLen(email) < 5 || StringLen(email) > 254)
      return false;
   
   // Basic email validation
   int atPos = StringFind(email, "@");
   if(atPos <= 0 || atPos >= StringLen(email) - 1)
      return false;
   
   int dotPos = StringFind(email, ".", atPos);
   if(dotPos <= atPos + 1 || dotPos >= StringLen(email) - 1)
      return false;
   
   return true;
}

bool CSecuritySystem::ValidatePasswordStrength(const string password)
{
   if(!m_config.requireStrongPassword)
      return (StringLen(password) >= m_config.passwordMinLength);
   
   if(StringLen(password) < m_config.passwordMinLength)
      return false;
   
   bool hasUpper = false, hasLower = false, hasDigit = false, hasSpecial = false;
   
   for(int i = 0; i < StringLen(password); i++)
   {
      ushort ch = StringGetCharacter(password, i);
      
      if(ch >= 'A' && ch <= 'Z') hasUpper = true;
      else if(ch >= 'a' && ch <= 'z') hasLower = true;
      else if(ch >= '0' && ch <= '9') hasDigit = true;
      else hasSpecial = true;
   }
   
   return (hasUpper && hasLower && hasDigit && hasSpecial);
}

bool CSecuritySystem::ValidateNumericInput(const string inputData, double minValue, double maxValue)
{
   double value = StringToDouble(inputData);
   return (value >= minValue && value <= maxValue);
}

//+------------------------------------------------------------------+
//| Internal Helper Methods                                        |
//+------------------------------------------------------------------+
string CSecuritySystem::GenerateUserId()
{
   return "USER_" + IntegerToString(TimeCurrent()) + "_" + IntegerToString(MathRand());
}

string CSecuritySystem::GenerateSessionToken()
{
   return "SESSION_" + IntegerToString(TimeCurrent()) + "_" + IntegerToString(MathRand()) + 
          "_" + IntegerToString(GetTickCount());
}

string CSecuritySystem::GenerateAuditId()
{
   return "AUDIT_" + IntegerToString(TimeCurrent()) + "_" + IntegerToString(MathRand());
}

string CSecuritySystem::HashPassword(const string password, const string salt)
{
   // Simple hash implementation (in production, use stronger hashing)
   string combined = password + salt;
   int hash = 0;
   
   for(int i = 0; i < StringLen(combined); i++)
   {
      hash = ((hash << 5) - hash) + StringGetCharacter(combined, i);
      hash = hash & 0x7FFFFFFF; // Keep positive
   }
   
   return IntegerToString(hash);
}

string CSecuritySystem::EncryptData(const string data, const string key)
{
   if(m_config.encryptionAlgorithm == ENCRYPTION_NONE)
      return data;
   
   // Simple XOR encryption implementation
   string encrypted = "";
   int keyLen = StringLen(key);
   
   for(int i = 0; i < StringLen(data); i++)
   {
      ushort dataChar = StringGetCharacter(data, i);
      ushort keyChar = StringGetCharacter(key, i % keyLen);
      ushort encryptedChar = dataChar ^ keyChar;
      encrypted += ShortToString(encryptedChar);
   }
   
   return encrypted;
}

string CSecuritySystem::DecryptData(const string encryptedData, const string key)
{
   // XOR decryption is the same as encryption
   return EncryptData(encryptedData, key);
}

SUserCredentials* CSecuritySystem::FindUser(const string userId)
{
   for(int i = 0; i < m_userCount; i++)
   {
      if(m_users[i].userId == userId)
      {
         return GetPointer(m_users[i]);
      }
   }
   return NULL;
}

SUserCredentials* CSecuritySystem::FindUserByUsername(const string username)
{
   for(int i = 0; i < m_userCount; i++)
   {
      if(m_users[i].username == username)
      {
         return GetPointer(m_users[i]);
      }
   }
   return NULL;
}

SUserCredentials* CSecuritySystem::FindUserByEmail(const string email)
{
   for(int i = 0; i < m_userCount; i++)
   {
      if(m_users[i].email == email)
      {
         return GetPointer(m_users[i]);
      }
   }
   return NULL;
}

void CSecuritySystem::LogSecurityEvent(ENUM_SECURITY_EVENT eventType, const string userId,
                                       const string description, const string details = "")
{
   if(!m_config.enableAuditLogging)
      return;
   
   SSecurityAuditEntry entry;
   entry.entryId = GenerateAuditId();
   entry.timestamp = TimeCurrent();
   entry.eventType = eventType;
   entry.userId = userId;
   entry.sourceIP = "127.0.0.1"; // Placeholder
   entry.description = description;
   entry.details = details;
   entry.severity = SECURITY_LEVEL_STANDARD;
   entry.isResolved = false;
   entry.resolution = "";
   
   AddAuditEntry(entry);
   
   // Log to system logger as well
   string logMessage = GetSecurityEventString(eventType) + ": " + description;
   if(StringLen(details) > 0)
      logMessage += " (" + details + ")";
   
   LogInfo(logMessage, "SecuritySystem", "UserId: " + userId);
}

bool CSecuritySystem::AddAuditEntry(const SSecurityAuditEntry& entry)
{
   if(m_auditLogSize >= m_maxAuditLogSize)
   {
      // Remove oldest entry (simple FIFO)
      for(int i = 0; i < m_auditLogSize - 1; i++)
      {
         m_auditLog[i] = m_auditLog[i + 1];
      }
      m_auditLogSize--;
   }
   
   m_auditLog[m_auditLogSize] = entry;
   m_auditLogSize++;
   
   return true;
}

//+------------------------------------------------------------------+
//| Status and Information Methods                                 |
//+------------------------------------------------------------------+
bool CSecuritySystem::IsInitialized() { return m_isInitialized; }
SSecurityConfiguration CSecuritySystem::GetConfiguration() { return m_config; }
string CSecuritySystem::GetCurrentUserId() { return m_currentUserId; }
bool CSecuritySystem::IsSystemLocked() { return m_systemLocked; }
int CSecuritySystem::GetSecurityViolationCount() { return m_securityViolations; }
int CSecuritySystem::GetAuditLogSize() { return m_auditLogSize; }
string CSecuritySystem::GetLastError() { return m_lastError; }
int CSecuritySystem::GetErrorCount() { return m_errorCount; }

void CSecuritySystem::ClearErrors()
{
   m_lastError = "";
   m_errorCount = 0;
}

//+------------------------------------------------------------------+
//| Utility Methods                                               |
//+------------------------------------------------------------------+
string CSecuritySystem::GetSecurityLevelString(ENUM_SECURITY_LEVEL level)
{
   switch(level)
   {
      case SECURITY_LEVEL_NONE: return "NONE";
      case SECURITY_LEVEL_BASIC: return "BASIC";
      case SECURITY_LEVEL_STANDARD: return "STANDARD";
      case SECURITY_LEVEL_HIGH: return "HIGH";
      case SECURITY_LEVEL_MAXIMUM: return "MAXIMUM";
      default: return "UNKNOWN";
   }
}

string CSecuritySystem::GetEncryptionAlgorithmString(ENUM_ENCRYPTION_ALGORITHM algorithm)
{
   switch(algorithm)
   {
      case ENCRYPTION_NONE: return "NONE";
      case ENCRYPTION_XOR: return "XOR";
      case ENCRYPTION_BASE64: return "BASE64";
      case ENCRYPTION_CUSTOM: return "CUSTOM";
      case ENCRYPTION_HASH: return "HASH";
      default: return "UNKNOWN";
   }
}

string CSecuritySystem::GetAccessLevelString(ENUM_ACCESS_LEVEL level)
{
   switch(level)
   {
      case ACCESS_LEVEL_NONE: return "NONE";
      case ACCESS_LEVEL_READ: return "READ";
      case ACCESS_LEVEL_WRITE: return "WRITE";
      case ACCESS_LEVEL_ADMIN: return "ADMIN";
      case ACCESS_LEVEL_SYSTEM: return "SYSTEM";
      default: return "UNKNOWN";
   }
}

string CSecuritySystem::GetSecurityEventString(ENUM_SECURITY_EVENT event)
{
   switch(event)
   {
      case SECURITY_EVENT_LOGIN_ATTEMPT: return "LOGIN_ATTEMPT";
      case SECURITY_EVENT_LOGIN_SUCCESS: return "LOGIN_SUCCESS";
      case SECURITY_EVENT_LOGIN_FAILURE: return "LOGIN_FAILURE";
      case SECURITY_EVENT_ACCESS_DENIED: return "ACCESS_DENIED";
      case SECURITY_EVENT_UNAUTHORIZED_ACCESS: return "UNAUTHORIZED_ACCESS";
      case SECURITY_EVENT_DATA_BREACH: return "DATA_BREACH";
      case SECURITY_EVENT_ENCRYPTION_FAILURE: return "ENCRYPTION_FAILURE";
      case SECURITY_EVENT_VALIDATION_FAILURE: return "VALIDATION_FAILURE";
      case SECURITY_EVENT_SECURITY_VIOLATION: return "SECURITY_VIOLATION";
      default: return "UNKNOWN";
   }
}

void CSecuritySystem::PrintSecurityStatus()
{
   Print("=== SECURITY SYSTEM STATUS ===");
   Print("Security Level: ", GetSecurityLevelString(m_config.securityLevel));
   Print("Encryption: ", GetEncryptionAlgorithmString(m_config.encryptionAlgorithm));
   Print("Authentication: ", m_config.enableAuthentication ? "ENABLED" : "DISABLED");
   Print("System Locked: ", m_systemLocked ? "YES" : "NO");
   Print("Current User: ", m_currentUserId);
   Print("Total Users: ", m_userCount);
   Print("Security Violations: ", m_securityViolations);
   Print("Audit Log Size: ", m_auditLogSize);
   Print("==============================");
}

//+------------------------------------------------------------------+
//| Global Security System Instance                                |
//+------------------------------------------------------------------+
CSecuritySystem* g_securitySystem = NULL;

//+------------------------------------------------------------------+
//| Global Security Functions                                      |
//+------------------------------------------------------------------+
void InitializeSecuritySystem()
{
   if(g_securitySystem == NULL)
   {
      g_securitySystem = new CSecuritySystem();
      g_securitySystem.Initialize();
   }
}

void DeinitializeSecuritySystem()
{
   if(g_securitySystem != NULL)
   {
      delete g_securitySystem;
      g_securitySystem = NULL;
   }
}

// Convenience global security functions
string AuthenticateUser(const string username, const string password)
{
   if(g_securitySystem != NULL)
      return g_securitySystem.AuthenticateUser(username, password);
   return "";
}

bool ValidateUserInput(const string inputData, const string inputType)
{
   if(g_securitySystem != NULL)
      return g_securitySystem.ValidateUserInput(inputData, inputType);
   return true;
}

string EncryptSensitiveData(const string data)
{
   if(g_securitySystem != NULL)
      return g_securitySystem.EncryptSensitiveData(data);
   return data;
}

string DecryptSensitiveData(const string encryptedData)
{
   if(g_securitySystem != NULL)
      return g_securitySystem.DecryptSensitiveData(encryptedData);
   return encryptedData;
}

bool IsSystemSecure()
{
   if(g_securitySystem != NULL)
      return g_securitySystem.IsSystemSecure();
   return true;
}

#endif // SECURITY_SYSTEM_MQH

//+------------------------------------------------------------------+
//|                                              UserAuthentication.mqh |
//|                                    User Authentication and Session Management |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox Development Team"
#property link      "https://www.mql5.com"
#property version   "1.00"

/**
 * @file UserAuthentication.mqh
 * @brief User authentication and session management module for EA Strategy Fox
 * 
 * This module provides comprehensive user authentication functionality including:
 * - Email-based user verification and authorization
 * - Secure session management with timeout handling
 * - Access control and permission management
 * - Authentication logging and security monitoring
 * - Integration with EmailValidation module
 * 
 * @version 1.00
 * @date 2024
 * @author EA Strategy Fox Development Team
 */

#include "EmailValidation.mqh"

//+------------------------------------------------------------------+
//| Authentication Status Enumeration                               |
//+------------------------------------------------------------------+
enum ENUM_AUTH_STATUS
{
   AUTH_STATUS_NOT_AUTHENTICATED,    // User not authenticated
   AUTH_STATUS_AUTHENTICATED,        // User successfully authenticated
   AUTH_STATUS_EXPIRED,              // Authentication session expired
   AUTH_STATUS_LOCKED,               // Account locked due to security issues
   AUTH_STATUS_INVALID_CREDENTIALS,  // Invalid credentials provided
   AUTH_STATUS_PERMISSION_DENIED     // Access permission denied
};

//+------------------------------------------------------------------+
//| User Permission Levels                                          |
//+------------------------------------------------------------------+
enum ENUM_USER_PERMISSION
{
   PERMISSION_NONE,                  // No permissions
   PERMISSION_BASIC,                 // Basic trading permissions
   PERMISSION_ADVANCED,              // Advanced trading features
   PERMISSION_ADMIN,                 // Administrative access
   PERMISSION_DEVELOPER              // Developer/debug access
};

//+------------------------------------------------------------------+
//| User Authentication Class                                       |
//+------------------------------------------------------------------+
class CUserAuthentication
{
private:
   // Authentication state
   ENUM_AUTH_STATUS     m_authStatus;
   string               m_authenticatedUser;
   datetime             m_authenticationTime;
   datetime             m_lastActivityTime;
   ENUM_USER_PERMISSION m_userPermission;
   
   // Session management
   int                  m_sessionTimeoutMinutes;
   bool                 m_sessionActive;
   string               m_sessionId;
   
   // Security tracking
   int                  m_failedAttempts;
   datetime             m_lockoutTime;
   bool                 m_isLocked;
   string               m_lastError;
   
   // Email validator integration
   CEmailValidator*     m_emailValidator;
   
   // Internal methods
   bool                 ValidateUserCredentials(const string email);
   bool                 CheckUserPermissions(const string email);
   void                 CreateSession(const string email);
   void                 UpdateLastActivity();
   bool                 IsSessionValid();
   void                 InvalidateSession();
   string               GenerateSessionId();
   
   // Security methods
   void                 LogAuthenticationAttempt(const string email, bool success);
   void                 LogSecurityEvent(const string event, const string details);
   void                 IncrementFailedAttempts();
   void                 ResetFailedAttempts();
   void                 SetAccountLockout(int minutes);
   bool                 IsAccountLocked();
   
public:
   // Constructor and Destructor
                        CUserAuthentication();
                       ~CUserAuthentication();
   
   // Main authentication methods
   bool                 AuthenticateUser(const string email);
   bool                 IsAuthenticated();
   bool                 ValidateSession();
   void                 Logout();
   void                 RefreshSession();
   
   // Permission management
   ENUM_USER_PERMISSION GetUserPermission();
   bool                 HasPermission(ENUM_USER_PERMISSION requiredPermission);
   bool                 CanExecuteTrades();
   bool                 CanAccessAdvancedFeatures();
   bool                 CanModifySettings();
   
   // Session management
   void                 SetSessionTimeout(int minutes);
   int                  GetSessionTimeout();
   datetime             GetSessionStartTime();
   datetime             GetLastActivityTime();
   string               GetSessionId();
   int                  GetSessionDurationMinutes();
   
   // Status and information methods
   ENUM_AUTH_STATUS     GetAuthenticationStatus();
   string               GetAuthenticatedUser();
   string               GetLastError();
   int                  GetFailedAttempts();
   bool                 IsAccountLocked();
   datetime             GetLockoutTime();
   
   // Security methods
   void                 ResetSecurity();
   void                 ForceLogout();
   bool                 VerifyUserAccess(const string feature);
   
   // Utility methods
   string               GetAuthStatusString();
   string               GetPermissionString();
   void                 PrintAuthenticationStatus();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CUserAuthentication::CUserAuthentication()
{
   // Initialize authentication state
   m_authStatus = AUTH_STATUS_NOT_AUTHENTICATED;
   m_authenticatedUser = "";
   m_authenticationTime = 0;
   m_lastActivityTime = 0;
   m_userPermission = PERMISSION_NONE;
   
   // Initialize session management
   m_sessionTimeoutMinutes = 60; // Default 1 hour timeout
   m_sessionActive = false;
   m_sessionId = "";
   
   // Initialize security tracking
   m_failedAttempts = 0;
   m_lockoutTime = 0;
   m_isLocked = false;
   m_lastError = "";
   
   // Create email validator instance
   m_emailValidator = new CEmailValidator();
   
   Print("[USER_AUTH] User authentication module initialized");
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CUserAuthentication::~CUserAuthentication()
{
   // Cleanup email validator
   if(m_emailValidator != NULL)
   {
      delete m_emailValidator;
      m_emailValidator = NULL;
   }
   
   Print("[USER_AUTH] User authentication module destroyed");
}

//+------------------------------------------------------------------+
//| Main User Authentication Method                                 |
//+------------------------------------------------------------------+
bool CUserAuthentication::AuthenticateUser(const string email)
{
   // Check if account is locked
   if(IsAccountLocked())
   {
      m_lastError = "Account is locked due to multiple failed attempts";
      m_authStatus = AUTH_STATUS_LOCKED;
      LogSecurityEvent("AUTH_BLOCKED", "Authentication attempt while account locked");
      return false;
   }
   
   // Validate email format first
   if(!m_emailValidator.ValidateEmail(email))
   {
      m_lastError = "Invalid email format: " + m_emailValidator.GetLastError();
      m_authStatus = AUTH_STATUS_INVALID_CREDENTIALS;
      IncrementFailedAttempts();
      LogAuthenticationAttempt(email, false);
      return false;
   }
   
   // Validate user credentials
   if(!ValidateUserCredentials(email))
   {
      m_lastError = "Invalid user credentials";
      m_authStatus = AUTH_STATUS_INVALID_CREDENTIALS;
      IncrementFailedAttempts();
      LogAuthenticationAttempt(email, false);
      return false;
   }
   
   // Check user permissions
   if(!CheckUserPermissions(email))
   {
      m_lastError = "Access permission denied for user";
      m_authStatus = AUTH_STATUS_PERMISSION_DENIED;
      LogAuthenticationAttempt(email, false);
      return false;
   }
   
   // Create authenticated session
   CreateSession(email);
   
   // Reset failed attempts on successful authentication
   ResetFailedAttempts();
   
   // Log successful authentication
   LogAuthenticationAttempt(email, true);
   
   Print("[USER_AUTH] User authenticated successfully: ", email);
   return true;
}

//+------------------------------------------------------------------+
//| Validate User Credentials                                       |
//+------------------------------------------------------------------+
bool CUserAuthentication::ValidateUserCredentials(const string email)
{
   // In a production environment, this would:
   // 1. Connect to user database or authentication service
   // 2. Verify user credentials against stored data
   // 3. Check account status (active, suspended, etc.)
   // 4. Validate license or subscription status
   
   // For now, use email validation as credential check
   return m_emailValidator.ValidateLicense(email);
}

//+------------------------------------------------------------------+
//| Check User Permissions                                          |
//+------------------------------------------------------------------+
bool CUserAuthentication::CheckUserPermissions(const string email)
{
   // Determine user permission level based on email or user database
   // This is a simplified implementation - production would use proper user roles
   
   // Convert email to lowercase for comparison
   string lowerEmail = email;
   StringToLower(lowerEmail);
   
   // Admin permissions for specific domains or users
   if(StringFind(lowerEmail, "admin") >= 0 || StringFind(lowerEmail, "developer") >= 0)
   {
      m_userPermission = PERMISSION_ADMIN;
      return true;
   }
   
   // Advanced permissions for verified domains
   string advancedDomains[] = {"gmail.com", "outlook.com", "yahoo.com"};
   for(int i = 0; i < ArraySize(advancedDomains); i++)
   {
      if(StringFind(lowerEmail, advancedDomains[i]) >= 0)
      {
         m_userPermission = PERMISSION_ADVANCED;
         return true;
      }
   }
   
   // Basic permissions for all other validated emails
   m_userPermission = PERMISSION_BASIC;
   return true;
}

//+------------------------------------------------------------------+
//| Create Authentication Session                                   |
//+------------------------------------------------------------------+
void CUserAuthentication::CreateSession(const string email)
{
   m_authenticatedUser = email;
   m_authenticationTime = TimeCurrent();
   m_lastActivityTime = TimeCurrent();
   m_authStatus = AUTH_STATUS_AUTHENTICATED;
   m_sessionActive = true;
   m_sessionId = GenerateSessionId();
   
   LogSecurityEvent("SESSION_CREATED", "New session created for: " + email);
}

//+------------------------------------------------------------------+
//| Generate Session ID                                            |
//+------------------------------------------------------------------+
string CUserAuthentication::GenerateSessionId()
{
   // Generate a simple session ID based on timestamp and user
   ulong timestamp = (ulong)TimeCurrent();
   ulong userHash = 0;
   
   for(int i = 0; i < StringLen(m_authenticatedUser); i++)
   {
      userHash = userHash * 31 + StringGetCharacter(m_authenticatedUser, i);
   }
   
   return "SID_" + IntegerToString(timestamp) + "_" + IntegerToString(userHash);
}

//+------------------------------------------------------------------+
//| Validate Current Session                                        |
//+------------------------------------------------------------------+
bool CUserAuthentication::ValidateSession()
{
   if(!m_sessionActive || m_authStatus != AUTH_STATUS_AUTHENTICATED)
   {
      return false;
   }
   
   // Check session timeout
   if(!IsSessionValid())
   {
      InvalidateSession();
      m_authStatus = AUTH_STATUS_EXPIRED;
      m_lastError = "Session has expired";
      LogSecurityEvent("SESSION_EXPIRED", "Session expired for: " + m_authenticatedUser);
      return false;
   }
   
   // Update last activity time
   UpdateLastActivity();
   return true;
}

//+------------------------------------------------------------------+
//| Check if Session is Valid                                       |
//+------------------------------------------------------------------+
bool CUserAuthentication::IsSessionValid()
{
   if(!m_sessionActive)
      return false;
   
   datetime currentTime = TimeCurrent();
   int sessionDuration = (int)(currentTime - m_lastActivityTime) / 60; // Convert to minutes
   
   return (sessionDuration < m_sessionTimeoutMinutes);
}

//+------------------------------------------------------------------+
//| Update Last Activity Time                                       |
//+------------------------------------------------------------------+
void CUserAuthentication::UpdateLastActivity()
{
   m_lastActivityTime = TimeCurrent();
}

//+------------------------------------------------------------------+
//| Invalidate Current Session                                      |
//+------------------------------------------------------------------+
void CUserAuthentication::InvalidateSession()
{
   m_sessionActive = false;
   m_sessionId = "";
   LogSecurityEvent("SESSION_INVALIDATED", "Session invalidated for: " + m_authenticatedUser);
}

//+------------------------------------------------------------------+
//| Logout User                                                     |
//+------------------------------------------------------------------+
void CUserAuthentication::Logout()
{
   if(m_sessionActive)
   {
      LogSecurityEvent("USER_LOGOUT", "User logged out: " + m_authenticatedUser);
   }
   
   // Reset authentication state
   m_authStatus = AUTH_STATUS_NOT_AUTHENTICATED;
   m_authenticatedUser = "";
   m_authenticationTime = 0;
   m_lastActivityTime = 0;
   m_userPermission = PERMISSION_NONE;
   m_sessionActive = false;
   m_sessionId = "";
   m_lastError = "";
   
   Print("[USER_AUTH] User logged out successfully");
}

//+------------------------------------------------------------------+
//| Security and Logging Methods                                   |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Log Authentication Attempt                                     |
//+------------------------------------------------------------------+
void CUserAuthentication::LogAuthenticationAttempt(const string email, bool success)
{
   string status = success ? "SUCCESS" : "FAILED";
   string message = "[USER_AUTH] Authentication " + status + " for: " + email;
   Print(message);
}

//+------------------------------------------------------------------+
//| Log Security Event                                             |
//+------------------------------------------------------------------+
void CUserAuthentication::LogSecurityEvent(const string event, const string details)
{
   string timestamp = TimeToString(TimeCurrent(), TIME_DATE | TIME_SECONDS);
   string message = "[USER_AUTH] " + timestamp + " - " + event + ": " + details;
   Print(message);
}

//+------------------------------------------------------------------+
//| Increment Failed Attempts                                      |
//+------------------------------------------------------------------+
void CUserAuthentication::IncrementFailedAttempts()
{
   m_failedAttempts++;
   
   // Lock account after 5 failed attempts
   if(m_failedAttempts >= 5)
   {
      SetAccountLockout(30); // 30 minute lockout
      LogSecurityEvent("ACCOUNT_LOCKED", "Account locked due to " + IntegerToString(m_failedAttempts) + " failed attempts");
   }
}

//+------------------------------------------------------------------+
//| Reset Failed Attempts                                          |
//+------------------------------------------------------------------+
void CUserAuthentication::ResetFailedAttempts()
{
   m_failedAttempts = 0;
   m_isLocked = false;
   m_lockoutTime = 0;
}

//+------------------------------------------------------------------+
//| Set Account Lockout                                            |
//+------------------------------------------------------------------+
void CUserAuthentication::SetAccountLockout(int minutes)
{
   m_isLocked = true;
   m_lockoutTime = TimeCurrent() + (minutes * 60);
   
   Print("[USER_AUTH] Account locked for ", minutes, " minutes");
}

//+------------------------------------------------------------------+
//| Check Account Lockout Status                                   |
//+------------------------------------------------------------------+
bool CUserAuthentication::IsAccountLocked()
{
   if(!m_isLocked)
      return false;
   
   // Check if lockout period has expired
   if(TimeCurrent() >= m_lockoutTime)
   {
      m_isLocked = false;
      m_lockoutTime = 0;
      LogSecurityEvent("LOCKOUT_EXPIRED", "Account lockout period expired");
      return false;
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Permission and Access Control Methods                          |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Check if User Has Required Permission                          |
//+------------------------------------------------------------------+
bool CUserAuthentication::HasPermission(ENUM_USER_PERMISSION requiredPermission)
{
   if(!IsAuthenticated())
      return false;
   
   return (m_userPermission >= requiredPermission);
}

//+------------------------------------------------------------------+
//| Check if User Can Execute Trades                               |
//+------------------------------------------------------------------+
bool CUserAuthentication::CanExecuteTrades()
{
   return HasPermission(PERMISSION_BASIC) && ValidateSession();
}

//+------------------------------------------------------------------+
//| Check if User Can Access Advanced Features                     |
//+------------------------------------------------------------------+
bool CUserAuthentication::CanAccessAdvancedFeatures()
{
   return HasPermission(PERMISSION_ADVANCED) && ValidateSession();
}

//+------------------------------------------------------------------+
//| Check if User Can Modify Settings                              |
//+------------------------------------------------------------------+
bool CUserAuthentication::CanModifySettings()
{
   return HasPermission(PERMISSION_ADMIN) && ValidateSession();
}

//+------------------------------------------------------------------+
//| Getter Methods                                                 |
//+------------------------------------------------------------------+
bool CUserAuthentication::IsAuthenticated() { return (m_authStatus == AUTH_STATUS_AUTHENTICATED && m_sessionActive); }
ENUM_AUTH_STATUS CUserAuthentication::GetAuthenticationStatus() { return m_authStatus; }
string CUserAuthentication::GetAuthenticatedUser() { return m_authenticatedUser; }
string CUserAuthentication::GetLastError() { return m_lastError; }
int CUserAuthentication::GetFailedAttempts() { return m_failedAttempts; }
datetime CUserAuthentication::GetLockoutTime() { return m_lockoutTime; }
ENUM_USER_PERMISSION CUserAuthentication::GetUserPermission() { return m_userPermission; }
string CUserAuthentication::GetSessionId() { return m_sessionId; }
datetime CUserAuthentication::GetSessionStartTime() { return m_authenticationTime; }
datetime CUserAuthentication::GetLastActivityTime() { return m_lastActivityTime; }
int CUserAuthentication::GetSessionTimeout() { return m_sessionTimeoutMinutes; }

//+------------------------------------------------------------------+
//| Session Management Methods                                     |
//+------------------------------------------------------------------+
void CUserAuthentication::SetSessionTimeout(int minutes) 
{ 
   m_sessionTimeoutMinutes = MathMax(5, MathMin(1440, minutes)); // 5 min to 24 hours
}

void CUserAuthentication::RefreshSession()
{
   if(IsAuthenticated())
   {
      UpdateLastActivity();
      LogSecurityEvent("SESSION_REFRESHED", "Session refreshed for: " + m_authenticatedUser);
   }
}

int CUserAuthentication::GetSessionDurationMinutes()
{
   if(!m_sessionActive)
      return 0;
   
   return (int)(TimeCurrent() - m_authenticationTime) / 60;
}

//+------------------------------------------------------------------+
//| Utility Methods                                                |
//+------------------------------------------------------------------+
string CUserAuthentication::GetAuthStatusString()
{
   switch(m_authStatus)
   {
      case AUTH_STATUS_NOT_AUTHENTICATED: return "Not Authenticated";
      case AUTH_STATUS_AUTHENTICATED: return "Authenticated";
      case AUTH_STATUS_EXPIRED: return "Session Expired";
      case AUTH_STATUS_LOCKED: return "Account Locked";
      case AUTH_STATUS_INVALID_CREDENTIALS: return "Invalid Credentials";
      case AUTH_STATUS_PERMISSION_DENIED: return "Permission Denied";
      default: return "Unknown Status";
   }
}

string CUserAuthentication::GetPermissionString()
{
   switch(m_userPermission)
   {
      case PERMISSION_NONE: return "No Permissions";
      case PERMISSION_BASIC: return "Basic";
      case PERMISSION_ADVANCED: return "Advanced";
      case PERMISSION_ADMIN: return "Administrator";
      case PERMISSION_DEVELOPER: return "Developer";
      default: return "Unknown Permission";
   }
}

void CUserAuthentication::PrintAuthenticationStatus()
{
   Print("=== USER AUTHENTICATION STATUS ===");
   Print("Status: ", GetAuthStatusString());
   Print("User: ", m_authenticatedUser);
   Print("Permission Level: ", GetPermissionString());
   Print("Session Active: ", m_sessionActive ? "Yes" : "No");
   Print("Session Duration: ", GetSessionDurationMinutes(), " minutes");
   Print("Failed Attempts: ", m_failedAttempts);
   Print("Account Locked: ", IsAccountLocked() ? "Yes" : "No");
   Print("==================================");
}

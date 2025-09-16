//+------------------------------------------------------------------+
//|                                              EmailValidation.mqh |
//|                                    Email Validation and Authentication |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox - Email Validation Module"
#property link      "https://www.mql5.com"
#property version   "1.00"

//+------------------------------------------------------------------+
//| Email Validation Class                                           |
//+------------------------------------------------------------------+
class CEmailValidator
{
private:
   string            m_validatedEmail;
   bool              m_isValidated;
   datetime          m_validationTime;
   int               m_validationAttempts;
   static const int  MAX_VALIDATION_ATTEMPTS;
   
   // Email validation patterns
   bool              ValidateEmailFormat(string email);
   bool              ValidateEmailDomain(string email);
   bool              ValidateEmailLength(string email);
   string            ExtractDomain(string email);
   bool              IsValidCharacter(ushort character);
   
public:
   // Constructor and Destructor
                     CEmailValidator();
                    ~CEmailValidator();
   
   // Main validation methods
   bool              ValidateEmail(string email);
   bool              IsEmailValid();
   string            GetValidatedEmail();
   datetime          GetValidationTime();
   int               GetValidationAttempts();
   
   // Security methods
   bool              CheckEmailSecurity(string email);
   string            HashEmail(string email);
   bool              VerifyEmailHash(string email, string hash);
   
   // Licensing integration
   bool              ValidateLicense(string email);
   bool              CheckLicenseStatus(string email);
   void              ResetValidation();
   
   // Error handling
   string            GetLastError();
   void              LogValidationAttempt(string email, bool success);
};

//+------------------------------------------------------------------+
//| Static Member Definition                                         |
//+------------------------------------------------------------------+
const int CEmailValidator::MAX_VALIDATION_ATTEMPTS = 3;

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CEmailValidator::CEmailValidator()
{
   m_validatedEmail = "";
   m_isValidated = false;
   m_validationTime = 0;
   m_validationAttempts = 0;
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CEmailValidator::~CEmailValidator()
{
   // Cleanup if needed
}

//+------------------------------------------------------------------+
//| Main Email Validation Function                                  |
//+------------------------------------------------------------------+
bool CEmailValidator::ValidateEmail(string email)
{
   m_validationAttempts++;
   
   // Check validation attempt limit
   if(m_validationAttempts > MAX_VALIDATION_ATTEMPTS)
   {
      LogValidationAttempt(email, false);
      return false;
   }
   
   // Trim whitespace
   StringTrimLeft(email);
   StringTrimRight(email);
   
   // Basic validation checks
   if(!ValidateEmailLength(email))
   {
      LogValidationAttempt(email, false);
      return false;
   }
   
   if(!ValidateEmailFormat(email))
   {
      LogValidationAttempt(email, false);
      return false;
   }
   
   if(!ValidateEmailDomain(email))
   {
      LogValidationAttempt(email, false);
      return false;
   }
   
   if(!CheckEmailSecurity(email))
   {
      LogValidationAttempt(email, false);
      return false;
   }
   
   // If all validations pass
   m_validatedEmail = email;
   m_isValidated = true;
   m_validationTime = TimeCurrent();
   
   LogValidationAttempt(email, true);
   return true;
}

//+------------------------------------------------------------------+
//| Validate Email Format                                           |
//+------------------------------------------------------------------+
bool CEmailValidator::ValidateEmailFormat(string email)
{
   // Check for @ symbol
   int atPos = StringFind(email, "@");
   if(atPos <= 0 || atPos >= StringLen(email) - 1)
      return false;
   
   // Check for only one @ symbol
   if(StringFind(email, "@", atPos + 1) >= 0)
      return false;
   
   // Check for dot in domain part
   string domain = StringSubstr(email, atPos + 1);
   if(StringFind(domain, ".") <= 0)
      return false;
   
   // Validate characters
   for(int i = 0; i < StringLen(email); i++)
   {
      ushort character = StringGetCharacter(email, i);
      if(!IsValidCharacter(character))
         return false;
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Validate Email Domain                                           |
//+------------------------------------------------------------------+
bool CEmailValidator::ValidateEmailDomain(string email)
{
   string domain = ExtractDomain(email);
   
   // Check domain length
   if(StringLen(domain) < 3 || StringLen(domain) > 255)
      return false;
   
   // Check for valid domain format
   if(StringFind(domain, "..") >= 0)
      return false;
   
   // Check domain starts and ends properly
   if(StringGetCharacter(domain, 0) == '.' || 
      StringGetCharacter(domain, StringLen(domain) - 1) == '.')
      return false;
   
   // Check for common valid domains (basic whitelist)
   string validDomains[] = {"gmail.com", "yahoo.com", "hotmail.com", "outlook.com", 
                           "live.com", "aol.com", "icloud.com", "protonmail.com"};
   
   for(int i = 0; i < ArraySize(validDomains); i++)
   {
      if(StringCompare(domain, validDomains[i], false) == 0)
         return true;
   }
   
   // Allow other domains with basic format validation
   return StringFind(domain, ".") > 0;
}

//+------------------------------------------------------------------+
//| Validate Email Length                                           |
//+------------------------------------------------------------------+
bool CEmailValidator::ValidateEmailLength(string email)
{
   int length = StringLen(email);
   return (length >= 5 && length <= 254);
}

//+------------------------------------------------------------------+
//| Extract Domain from Email                                       |
//+------------------------------------------------------------------+
string CEmailValidator::ExtractDomain(string email)
{
   int atPos = StringFind(email, "@");
   if(atPos < 0)
      return "";
   
   return StringSubstr(email, atPos + 1);
}

//+------------------------------------------------------------------+
//| Check if Character is Valid for Email                          |
//+------------------------------------------------------------------+
bool CEmailValidator::IsValidCharacter(ushort character)
{
   // Allow alphanumeric characters
   if((character >= 'a' && character <= 'z') ||
      (character >= 'A' && character <= 'Z') ||
      (character >= '0' && character <= '9'))
      return true;
   
   // Allow special characters commonly used in emails
   if(character == '@' || character == '.' || character == '-' || 
      character == '_' || character == '+')
      return true;
   
   return false;
}

//+------------------------------------------------------------------+
//| Check Email Security                                            |
//+------------------------------------------------------------------+
bool CEmailValidator::CheckEmailSecurity(string email)
{
   // Convert to lowercase for security checks
   StringToLower(email);
   
   // Check for suspicious patterns
   string suspiciousPatterns[] = {"test", "temp", "fake", "spam", "noreply", "admin"};
   
   for(int i = 0; i < ArraySize(suspiciousPatterns); i++)
   {
      if(StringFind(email, suspiciousPatterns[i]) >= 0)
      {
         // Log suspicious email attempt
         Print("[EMAIL_SECURITY] Suspicious email pattern detected: " + email);
         return false;
      }
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Hash Email for Security                                         |
//+------------------------------------------------------------------+
string CEmailValidator::HashEmail(string email)
{
   // Simple hash implementation (in production, use stronger hashing)
   ulong hash = 0;
   for(int i = 0; i < StringLen(email); i++)
   {
      hash = hash * 31 + StringGetCharacter(email, i);
   }
   
   return IntegerToString(hash);
}

//+------------------------------------------------------------------+
//| Verify Email Hash                                               |
//+------------------------------------------------------------------+
bool CEmailValidator::VerifyEmailHash(string email, string hash)
{
   return StringCompare(HashEmail(email), hash) == 0;
}

//+------------------------------------------------------------------+
//| Validate License                                                |
//+------------------------------------------------------------------+
bool CEmailValidator::ValidateLicense(string email)
{
   // Placeholder for license validation logic
   // In production, this would connect to a licensing server
   
   if(!m_isValidated || StringCompare(m_validatedEmail, email) != 0)
      return false;
   
   // For now, accept any validated email
   return true;
}

//+------------------------------------------------------------------+
//| Check License Status                                            |
//+------------------------------------------------------------------+
bool CEmailValidator::CheckLicenseStatus(string email)
{
   // Placeholder for license status checking
   return ValidateLicense(email);
}

//+------------------------------------------------------------------+
//| Reset Validation                                                |
//+------------------------------------------------------------------+
void CEmailValidator::ResetValidation()
{
   m_validatedEmail = "";
   m_isValidated = false;
   m_validationTime = 0;
   m_validationAttempts = 0;
}

//+------------------------------------------------------------------+
//| Get Last Error                                                  |
//+------------------------------------------------------------------+
string CEmailValidator::GetLastError()
{
   if(m_validationAttempts > MAX_VALIDATION_ATTEMPTS)
      return "Maximum validation attempts exceeded";
   
   if(!m_isValidated)
      return "Email validation failed";
   
   return "No error";
}

//+------------------------------------------------------------------+
//| Log Validation Attempt                                         |
//+------------------------------------------------------------------+
void CEmailValidator::LogValidationAttempt(string email, bool success)
{
   string status = success ? "SUCCESS" : "FAILED";
   string logMessage = "[EMAIL_VALIDATION] Attempt " + IntegerToString(m_validationAttempts) + 
                      " for email validation: " + status + " at " + 
                      TimeToString(TimeCurrent(), TIME_DATE|TIME_SECONDS);
   
   Print(logMessage);
}

//+------------------------------------------------------------------+
//| Getter Methods                                                  |
//+------------------------------------------------------------------+
bool CEmailValidator::IsEmailValid()
{
   return m_isValidated;
}

string CEmailValidator::GetValidatedEmail()
{
   return m_validatedEmail;
}

datetime CEmailValidator::GetValidationTime()
{
   return m_validationTime;
}

int CEmailValidator::GetValidationAttempts()
{
   return m_validationAttempts;
}

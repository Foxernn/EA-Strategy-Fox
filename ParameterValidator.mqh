//+------------------------------------------------------------------+
//|                                            ParameterValidator.mqh |
//|                                    Parameter Validation Module |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox - Parameter Validator Module"
#property link      "https://www.mql5.com"
#property version   "1.00"

//+------------------------------------------------------------------+
//| Parameter Validation Class                                       |
//+------------------------------------------------------------------+
class CParameterValidator
{
private:
   string            m_lastError;
   int               m_validationErrors;
   int               m_validationWarnings;
   
   // Validation helper methods
   bool              ValidateRange(double value, double min, double max, string paramName);
   bool              ValidateRange(int value, int min, int max, string paramName);
   bool              ValidatePositive(double value, string paramName);
   bool              ValidatePositive(int value, string paramName);
   bool              ValidateTimeFormat(string timeStr, string paramName);
   bool              ValidateEmailFormat(string email);
   void              LogValidationError(string message);
   void              LogValidationWarning(string message);
   
public:
   // Constructor and Destructor
                     CParameterValidator();
                    ~CParameterValidator();
   
   // Main validation methods
   bool              ValidateAllParameters();
   bool              ValidateBasicSettings();
   bool              ValidateEntrySettings();
   bool              ValidateExitSettings();
   bool              ValidateTakeProfitSettings();
   bool              ValidateStopLossSettings();
   bool              ValidateScheduleSettings();
   bool              ValidateNewsSettings();
   bool              ValidateTradeSenderSettings();
   bool              ValidateTesterSettings();
   
   // Dependency validation
   bool              ValidateParameterDependencies();
   bool              ValidateLotSizeSettings();
   bool              ValidateRiskManagementSettings();
   bool              ValidateFilterSettings();
   
   // Error handling and reporting
   string            GetLastError();
   int               GetValidationErrors();
   int               GetValidationWarnings();
   void              ResetValidation();
   string            GenerateValidationReport();
   
   // Parameter correction
   double            CorrectLotSize(double lotSize);
   int               CorrectMagicNumber(int magicNumber);
   double            CorrectPipValue(double pipValue);
   string            CorrectTimeFormat(string timeStr);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CParameterValidator::CParameterValidator()
{
   m_lastError = "";
   m_validationErrors = 0;
   m_validationWarnings = 0;
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CParameterValidator::~CParameterValidator()
{
   // Cleanup if needed
}

//+------------------------------------------------------------------+
//| Validate All Parameters                                         |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidateAllParameters()
{
   ResetValidation();
   
   Print("[PARAM_VALIDATOR] Starting comprehensive parameter validation...");
   
   bool allValid = true;
   
   // Validate each parameter section
   if(!ValidateBasicSettings())
      allValid = false;
   
   if(!ValidateEntrySettings())
      allValid = false;
   
   if(!ValidateExitSettings())
      allValid = false;
   
   if(!ValidateTakeProfitSettings())
      allValid = false;
   
   if(!ValidateStopLossSettings())
      allValid = false;
   
   if(!ValidateScheduleSettings())
      allValid = false;
   
   if(!ValidateNewsSettings())
      allValid = false;
   
   if(!ValidateTradeSenderSettings())
      allValid = false;
   
   if(!ValidateTesterSettings())
      allValid = false;
   
   // Validate parameter dependencies
   if(!ValidateParameterDependencies())
      allValid = false;
   
   // Generate validation report
   string report = GenerateValidationReport();
   Print(report);
   
   return allValid;
}

//+------------------------------------------------------------------+
//| Validate Basic Settings                                         |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidateBasicSettings()
{
   bool valid = true;
   
   // Validate Magic Number
   if(!ValidateRange(MagicNumber, 1, 999999, "MagicNumber"))
      valid = false;
   
   // Validate Fixed Lot Size
   if(!ValidateRange(FixedLotSize, 0.01, 100.0, "FixedLotSize"))
      valid = false;
   
   // Validate Risk Percentage
   if(!ValidateRange(RiskPercentage, 0.1, 50.0, "RiskPercentage"))
      valid = false;
   
   // Validate Lot Multiplier
   if(!ValidateRange(LotMultiplier, 1.1, 10.0, "LotMultiplier"))
      valid = false;
   
   // Validate Lot Multiplier Interval
   if(!ValidateRange(LotMultiplierInterval, 1, 100, "LotMultiplierInterval"))
      valid = false;
   
   // Validate Max Lot Size
   if(!ValidateRange(MaxLotSize, 0.01, 1000.0, "MaxLotSize"))
      valid = false;
   
   // Validate Max Orders
   if(!ValidateRange(MaxOrders, 1, 1000, "MaxOrders"))
      valid = false;
   
   // Validate Pip Step Size
   if(!ValidatePositive(PipStepSize, "PipStepSize"))
      valid = false;
   
   // Validate Max Levels
   if(!ValidateRange(MaxLevels, 1, 100, "MaxLevels"))
      valid = false;
   
   // Check lot size consistency
   if(FixedLotSize > MaxLotSize)
   {
      LogValidationError("FixedLotSize (" + DoubleToString(FixedLotSize, 2) + 
                        ") cannot be greater than MaxLotSize (" + DoubleToString(MaxLotSize, 2) + ")");
      valid = false;
   }
   
   return valid;
}

//+------------------------------------------------------------------+
//| Validate Entry Settings                                         |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidateEntrySettings()
{
   bool valid = true;
   
   // Validate Entry Delay
   if(!ValidateRange(EntryDelay, 0, 3600, "EntryDelay"))
      valid = false;
   
   // Validate Min Time Between Trades
   if(!ValidateRange(MinTimeBetweenTrades, 1, 86400, "MinTimeBetweenTrades"))
      valid = false;
   
   // Validate EMA Periods
   if(EMAFilter)
   {
      if(!ValidateRange(EMA1Period, 1, 1000, "EMA1Period"))
         valid = false;
      
      if(!ValidateRange(EMA2Period, 1, 1000, "EMA2Period"))
         valid = false;
      
      if(!ValidateRange(EMA3Period, 1, 1000, "EMA3Period"))
         valid = false;
      
      // Check EMA period ordering
      if(EMA1Period >= EMA2Period || EMA2Period >= EMA3Period)
      {
         LogValidationWarning("EMA periods should be in ascending order (EMA1 < EMA2 < EMA3)");
      }
   }
   
   // Validate RSI Settings
   if(RSIFilter)
   {
      if(!ValidateRange(RSIPeriod, 2, 100, "RSIPeriod"))
         valid = false;
      
      if(!ValidateRange(RSIBuyLevel, 0.0, 100.0, "RSIBuyLevel"))
         valid = false;
      
      if(!ValidateRange(RSISellLevel, 0.0, 100.0, "RSISellLevel"))
         valid = false;
      
      // Check RSI level logic
      if(RSIBuyLevel >= RSISellLevel)
      {
         LogValidationError("RSIBuyLevel (" + DoubleToString(RSIBuyLevel, 1) + 
                           ") should be less than RSISellLevel (" + DoubleToString(RSISellLevel, 1) + ")");
         valid = false;
      }
   }
   
   // Validate ADX Settings
   if(ADXFilter)
   {
      if(!ValidateRange(ADXPeriod, 2, 100, "ADXPeriod"))
         valid = false;
      
      if(!ValidateRange(ADXMinLevel, 0.0, 100.0, "ADXMinLevel"))
         valid = false;
   }
   
   // Validate Ghost Trade Settings
   if(GhostTradeEnabled)
   {
      if(!ValidatePositive(GhostTradePipStep, "GhostTradePipStep"))
         valid = false;
      
      if(!ValidatePositive(GhostTradeTakeProfit, "GhostTradeTakeProfit"))
         valid = false;
      
      if(!ValidateRange(GhostTradeMaxLevels, 1, 100, "GhostTradeMaxLevels"))
         valid = false;
   }
   
   return valid;
}

//+------------------------------------------------------------------+
//| Validate Exit Settings                                          |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidateExitSettings()
{
   bool valid = true;
   
   // Validate Exit Delay
   if(!ValidateRange(ExitDelay, 0, 3600, "ExitDelay"))
      valid = false;
   
   return valid;
}

//+------------------------------------------------------------------+
//| Validate Take Profit Settings                                  |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidateTakeProfitSettings()
{
   bool valid = true;
   
   if(TakeProfitEnabled)
   {
      if(!ValidatePositive(TakeProfitPips, "TakeProfitPips"))
         valid = false;
   }
   
   if(AccountTakeProfitEnabled)
   {
      if(!ValidatePositive(AccountTakeProfitAmount, "AccountTakeProfitAmount"))
         valid = false;
   }
   
   if(FloatingBasketEnabled)
   {
      if(!ValidatePositive(FloatingBasketProfit, "FloatingBasketProfit"))
         valid = false;
   }
   
   if(DailyGoalEnabled)
   {
      if(!ValidatePositive(DailyGoalAmount, "DailyGoalAmount"))
         valid = false;
   }
   
   if(WeeklyGoalEnabled)
   {
      if(!ValidatePositive(WeeklyGoalAmount, "WeeklyGoalAmount"))
         valid = false;
   }
   
   return valid;
}

//+------------------------------------------------------------------+
//| Helper Validation Methods                                       |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Validate Range (Double)                                        |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidateRange(double value, double min, double max, string paramName)
{
   if(value < min || value > max)
   {
      LogValidationError(paramName + " (" + DoubleToString(value, 2) +
                        ") must be between " + DoubleToString(min, 2) +
                        " and " + DoubleToString(max, 2));
      return false;
   }
   return true;
}

//+------------------------------------------------------------------+
//| Validate Range (Integer)                                       |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidateRange(int value, int min, int max, string paramName)
{
   if(value < min || value > max)
   {
      LogValidationError(paramName + " (" + IntegerToString(value) +
                        ") must be between " + IntegerToString(min) +
                        " and " + IntegerToString(max));
      return false;
   }
   return true;
}

//+------------------------------------------------------------------+
//| Validate Positive (Double)                                     |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidatePositive(double value, string paramName)
{
   if(value <= 0)
   {
      LogValidationError(paramName + " (" + DoubleToString(value, 2) + ") must be positive");
      return false;
   }
   return true;
}

//+------------------------------------------------------------------+
//| Validate Positive (Integer)                                    |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidatePositive(int value, string paramName)
{
   if(value <= 0)
   {
      LogValidationError(paramName + " (" + IntegerToString(value) + ") must be positive");
      return false;
   }
   return true;
}

//+------------------------------------------------------------------+
//| Validate Time Format                                           |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidateTimeFormat(string timeStr, string paramName)
{
   if(StringLen(timeStr) != 5 || StringFind(timeStr, ":") != 2)
   {
      LogValidationError(paramName + " (" + timeStr + ") must be in HH:MM format");
      return false;
   }

   string parts[];
   if(StringSplit(timeStr, ':', parts) != 2)
   {
      LogValidationError(paramName + " (" + timeStr + ") invalid time format");
      return false;
   }

   int hours = (int)StringToInteger(parts[0]);
   int minutes = (int)StringToInteger(parts[1]);

   if(hours < 0 || hours > 23 || minutes < 0 || minutes > 59)
   {
      LogValidationError(paramName + " (" + timeStr + ") contains invalid time values");
      return false;
   }

   return true;
}

//+------------------------------------------------------------------+
//| Log Validation Error                                           |
//+------------------------------------------------------------------+
void CParameterValidator::LogValidationError(string message)
{
   m_validationErrors++;
   m_lastError = message;
   Print("[PARAM_VALIDATOR] ERROR: " + message);
}

//+------------------------------------------------------------------+
//| Log Validation Warning                                         |
//+------------------------------------------------------------------+
void CParameterValidator::LogValidationWarning(string message)
{
   m_validationWarnings++;
   Print("[PARAM_VALIDATOR] WARNING: " + message);
}

//+------------------------------------------------------------------+
//| Get Last Error                                                 |
//+------------------------------------------------------------------+
string CParameterValidator::GetLastError()
{
   return m_lastError;
}

//+------------------------------------------------------------------+
//| Get Validation Errors                                          |
//+------------------------------------------------------------------+
int CParameterValidator::GetValidationErrors()
{
   return m_validationErrors;
}

//+------------------------------------------------------------------+
//| Get Validation Warnings                                        |
//+------------------------------------------------------------------+
int CParameterValidator::GetValidationWarnings()
{
   return m_validationWarnings;
}

//+------------------------------------------------------------------+
//| Reset Validation                                               |
//+------------------------------------------------------------------+
void CParameterValidator::ResetValidation()
{
   m_lastError = "";
   m_validationErrors = 0;
   m_validationWarnings = 0;
}

//+------------------------------------------------------------------+
//| Generate Validation Report                                     |
//+------------------------------------------------------------------+
string CParameterValidator::GenerateValidationReport()
{
   string report = "[PARAM_VALIDATOR] Validation completed - ";
   report += "Errors: " + IntegerToString(m_validationErrors) + ", ";
   report += "Warnings: " + IntegerToString(m_validationWarnings);

   if(m_validationErrors == 0)
   {
      report += " - All parameters valid";
   }
   else
   {
      report += " - Validation FAILED";
   }

   return report;
}

//+------------------------------------------------------------------+
//|                                      ParameterValidator.mqh    |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Parameter validation and constraint checking system             |
//+------------------------------------------------------------------+

#ifndef PARAMETER_VALIDATOR_MQH
#define PARAMETER_VALIDATOR_MQH

#include "..\Enums\TradingEnums.mqh"
#include "..\Enums\ParameterEnums.mqh"

//+------------------------------------------------------------------+
//| Parameter Validation Structure                                   |
//+------------------------------------------------------------------+
struct SValidationResult
{
    ENUM_VALIDATION_RESULT result;
    string                 message;
    string                 parameterName;
};

//+------------------------------------------------------------------+
//| Parameter Validator Class                                        |
//+------------------------------------------------------------------+
class CParameterValidator
{
private:
    SValidationResult     m_lastResult;
    
public:
                         CParameterValidator();
                        ~CParameterValidator();
    
    // Main validation methods
    bool                  ValidateAllParameters();
    SValidationResult     GetLastValidationResult() const { return m_lastResult; }
    
    // Individual parameter validation
    bool                  ValidateBasicSettings();
    bool                  ValidatePositionManagement();
    bool                  ValidateEntrySettings();
    bool                  ValidateRiskSettings();
    bool                  ValidateFilterSettings();
    
    // Specific validation functions
    bool                  ValidateMagicNumber(int magicNumber);
    bool                  ValidateLotSize(double lotSize);
    bool                  ValidateMaxLevels(int maxLevels);
    bool                  ValidatePSAmount(double psAmount);
    bool                  ValidateMultiplier(double multiplier);
    
    // Dependency validation
    bool                  ValidateDependencies();
    bool                  ValidateLogicalConsistency();
    
private:
    void                  SetValidationResult(ENUM_VALIDATION_RESULT result, 
                                            string message, string paramName);
    bool                  IsInRange(double value, double min, double max);
    bool                  IsInRange(int value, int min, int max);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CParameterValidator::CParameterValidator()
{
    m_lastResult.result = VALIDATION_SUCCESS;
    m_lastResult.message = "";
    m_lastResult.parameterName = "";
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CParameterValidator::~CParameterValidator()
{
    // No cleanup needed
}

//+------------------------------------------------------------------+
//| Validate All Parameters                                          |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidateAllParameters()
{
    // Validate each category
    if(!ValidateBasicSettings()) return false;
    if(!ValidatePositionManagement()) return false;
    if(!ValidateEntrySettings()) return false;
    if(!ValidateRiskSettings()) return false;
    if(!ValidateFilterSettings()) return false;
    
    // Validate dependencies and logical consistency
    if(!ValidateDependencies()) return false;
    if(!ValidateLogicalConsistency()) return false;
    
    SetValidationResult(VALIDATION_SUCCESS, "All parameters validated successfully", "ALL");
    return true;
}

//+------------------------------------------------------------------+
//| Validate Basic Settings                                          |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidateBasicSettings()
{
    // Validate Magic Number
    if(!ValidateMagicNumber(MagicNumber))
        return false;
    
    // Validate LS Amount
    if(!ValidateLotSize(LSAmount))
        return false;
    
    // Validate Max LS Offset
    if(!IsInRange(MaxLSOffset, 0, 100))
    {
        SetValidationResult(VALIDATION_ERROR_RANGE, 
                          "Max LS Offset must be between 0 and 100", "MaxLSOffset");
        return false;
    }
    
    // Validate Per Cash Amount
    if(AutoScale && PerCashAmount <= 0)
    {
        SetValidationResult(VALIDATION_ERROR_DEPENDENCY, 
                          "Per Cash Amount must be > 0 when Auto-Scale is enabled", "PerCashAmount");
        return false;
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Validate Position Management                                     |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidatePositionManagement()
{
    // Validate LS Multiplier
    if(!ValidateMultiplier(LSMultiplier))
        return false;
    
    // Validate LS Multiplier Interval
    if(!IsInRange(LSMultiplierInterval, 1, 10))
    {
        SetValidationResult(VALIDATION_ERROR_RANGE, 
                          "LS Multiplier Interval must be between 1 and 10", "LSMultiplierInterval");
        return false;
    }
    
    // Validate Max Lot Size
    if(MaxLotSize <= 0 || MaxLotSize > 1000)
    {
        SetValidationResult(VALIDATION_ERROR_RANGE, 
                          "Max Lot Size must be between 0 and 1000", "MaxLotSize");
        return false;
    }
    
    // Validate PS Amount
    if(!ValidatePSAmount(PSAmount))
        return false;
    
    // Validate PS Multiplier
    if(!IsInRange(PSMultiplier, 0.1, 10.0))
    {
        SetValidationResult(VALIDATION_ERROR_RANGE, 
                          "PS Multiplier must be between 0.1 and 10.0", "PSMultiplier");
        return false;
    }
    
    // Validate Max Levels
    if(!ValidateMaxLevels(MaxLevels))
        return false;
    
    return true;
}

//+------------------------------------------------------------------+
//| Validate Magic Number                                            |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidateMagicNumber(int magicNumber)
{
    if(!IsInRange(magicNumber, 1000, 99999))
    {
        SetValidationResult(VALIDATION_ERROR_RANGE, 
                          "Magic Number must be between 1000 and 99999", "MagicNumber");
        return false;
    }
    return true;
}

//+------------------------------------------------------------------+
//| Validate Lot Size                                               |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidateLotSize(double lotSize)
{
    double minLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
    double maxLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
    
    if(lotSize < minLot || lotSize > maxLot)
    {
        SetValidationResult(VALIDATION_ERROR_RANGE, 
                          StringFormat("Lot size must be between %.2f and %.2f", minLot, maxLot), 
                          "LSAmount");
        return false;
    }
    return true;
}

//+------------------------------------------------------------------+
//| Validate Max Levels                                             |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidateMaxLevels(int maxLevels)
{
    if(!IsInRange(maxLevels, 1, 100))
    {
        SetValidationResult(VALIDATION_ERROR_RANGE, 
                          "Max Levels must be between 1 and 100", "MaxLevels");
        return false;
    }
    return true;
}

//+------------------------------------------------------------------+
//| Validate PS Amount                                              |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidatePSAmount(double psAmount)
{
    if(psAmount <= 0)
    {
        SetValidationResult(VALIDATION_ERROR_RANGE, 
                          "PS Amount must be greater than 0", "PSAmount");
        return false;
    }
    return true;
}

//+------------------------------------------------------------------+
//| Validate Multiplier                                             |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidateMultiplier(double multiplier)
{
    if(multiplier < 1.0 || multiplier > 10.0)
    {
        SetValidationResult(VALIDATION_ERROR_RANGE, 
                          "Multiplier must be between 1.0 and 10.0", "LSMultiplier");
        return false;
    }
    return true;
}

//+------------------------------------------------------------------+
//| Set Validation Result                                           |
//+------------------------------------------------------------------+
void CParameterValidator::SetValidationResult(ENUM_VALIDATION_RESULT result, 
                                             string message, string paramName)
{
    m_lastResult.result = result;
    m_lastResult.message = message;
    m_lastResult.parameterName = paramName;
}

//+------------------------------------------------------------------+
//| Check if value is in range (double)                             |
//+------------------------------------------------------------------+
bool CParameterValidator::IsInRange(double value, double min, double max)
{
    return (value >= min && value <= max);
}

//+------------------------------------------------------------------+
//| Check if value is in range (int)                                |
//+------------------------------------------------------------------+
bool CParameterValidator::IsInRange(int value, int min, int max)
{
    return (value >= min && value <= max);
}

#endif // PARAMETER_VALIDATOR_MQH//+------------------------------------------------------------------+
//| Validate Entry Settings                                          |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidateEntrySettings()
{
    // Validate Max Delay
    if(UseEntryDelay && !IsInRange(MaxDelay, 0, 300))
    {
        SetValidationResult(VALIDATION_ERROR_RANGE, 
                          "Max Delay must be between 0 and 300 seconds", "MaxDelay");
        return false;
    }
    
    // Validate CSF Start hour
    if(UseCandlestickFilter && !IsInRange(CSFStart, 0, 23))
    {
        SetValidationResult(VALIDATION_ERROR_RANGE, 
                          "CSF Start must be between 0 and 23", "CSFStart");
        return false;
    }
    
    // Validate Min Time Between CS Trades
    if(UseCandlestickFilter && !IsInRange(MinTimeBetweenCSTrades, 0, 1440))
    {
        SetValidationResult(VALIDATION_ERROR_RANGE, 
                          "Min Time Between CS Trades must be between 0 and 1440 minutes", "MinTimeBetweenCSTrades");
        return false;
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Validate Risk Settings                                          |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidateRiskSettings()
{
    // Validate that LS Amount doesn't exceed Max Lot Size
    if(LSAmount > MaxLotSize)
    {
        SetValidationResult(VALIDATION_ERROR_LOGIC, 
                          "LS Amount cannot exceed Max Lot Size", "LSAmount");
        return false;
    }
    
    // Validate lot size step compliance
    double stepLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
    if(stepLot > 0)
    {
        double remainder = fmod(LSAmount, stepLot);
        if(remainder > 0.001) // Allow small floating point errors
        {
            SetValidationResult(VALIDATION_ERROR_RANGE, 
                              StringFormat("LS Amount must be multiple of %.3f", stepLot), "LSAmount");
            return false;
        }
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Validate Filter Settings                                        |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidateFilterSettings()
{
    // Validate MA periods
    if(UseMAFilter)
    {
        if(!IsInRange(MAPeriodFast, 1, 1000))
        {
            SetValidationResult(VALIDATION_ERROR_RANGE, 
                              "MA Period Fast must be between 1 and 1000", "MAPeriodFast");
            return false;
        }
        
        if(!IsInRange(MAPeriodSlow, 1, 1000))
        {
            SetValidationResult(VALIDATION_ERROR_RANGE, 
                              "MA Period Slow must be between 1 and 1000", "MAPeriodSlow");
            return false;
        }
        
        // Fast MA should be faster than slow MA
        if(MAPeriodFast >= MAPeriodSlow)
        {
            SetValidationResult(VALIDATION_ERROR_LOGIC, 
                              "MA Period Fast must be less than MA Period Slow", "MAPeriodFast");
            return false;
        }
    }
    
    // Validate Ghost Trading parameters
    if(UseGhostTrades)
    {
        if(!IsInRange(GTPipStep, 1, 1000))
        {
            SetValidationResult(VALIDATION_ERROR_RANGE, 
                              "GT Pip Step must be between 1 and 1000", "GTPipStep");
            return false;
        }
        
        if(!IsInRange(GTTP, 1, 10000))
        {
            SetValidationResult(VALIDATION_ERROR_RANGE, 
                              "GT TP must be between 1 and 10000", "GTTP");
            return false;
        }
        
        if(!IsInRange(GTLevels, 1, 50))
        {
            SetValidationResult(VALIDATION_ERROR_RANGE, 
                              "GT Levels must be between 1 and 50", "GTLevels");
            return false;
        }
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Validate Dependencies                                           |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidateDependencies()
{
    // Auto-Scale dependency
    if(AutoScale && PerCashAmount <= 0)
    {
        SetValidationResult(VALIDATION_ERROR_DEPENDENCY, 
                          "Per Cash Amount must be > 0 when Auto-Scale is enabled", "PerCashAmount");
        return false;
    }
    
    // Randomize LS Amount dependency
    if(RandomizeLSAmount && MaxLSOffset <= 0)
    {
        SetValidationResult(VALIDATION_ERROR_DEPENDENCY, 
                          "Max LS Offset must be > 0 when Randomize LS Amount is enabled", "MaxLSOffset");
        return false;
    }
    
    // Entry delay dependencies
    if(UseEntryDelay && RandomizeDelay && MaxDelay <= 0)
    {
        SetValidationResult(VALIDATION_ERROR_DEPENDENCY, 
                          "Max Delay must be > 0 when Randomize Delay is enabled", "MaxDelay");
        return false;
    }
    
    // Candlestick filter dependencies
    if(UseCandlestickFilter)
    {
        if(CSFStart < 0 || CSFStart > 23)
        {
            SetValidationResult(VALIDATION_ERROR_DEPENDENCY, 
                              "CSF Start must be valid hour (0-23) when Candlestick Filter is enabled", "CSFStart");
            return false;
        }
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Validate Logical Consistency                                    |
//+------------------------------------------------------------------+
bool CParameterValidator::ValidateLogicalConsistency()
{
    // Check if trade direction allows any trading
    if(AllowTradeDirection != TRADE_DIRECTION_BUY && 
       AllowTradeDirection != TRADE_DIRECTION_SELL && 
       AllowTradeDirection != TRADE_DIRECTION_BOTH)
    {
        SetValidationResult(VALIDATION_ERROR_LOGIC, 
                          "Invalid trade direction specified", "AllowTradeDirection");
        return false;
    }
    
    // Check if lot size type is valid
    if(StartingLotSizeType != LOT_TYPE_FIXED && 
       StartingLotSizeType != LOT_TYPE_RISK_BASED && 
       StartingLotSizeType != LOT_TYPE_BALANCE_PERCENT)
    {
        SetValidationResult(VALIDATION_ERROR_LOGIC, 
                          "Invalid lot size type specified", "StartingLotSizeType");
        return false;
    }
    
    // Check maximum levels vs multiplier progression
    double maxPossibleLot = LSAmount;
    for(int i = 1; i < MaxLevels; i++)
    {
        if(i % LSMultiplierInterval == 0)
            maxPossibleLot *= LSMultiplier;
        
        if(maxPossibleLot > MaxLotSize)
        {
            SetValidationResult(VALIDATION_ERROR_LOGIC, 
                              "Lot progression will exceed Max Lot Size before reaching Max Levels", "MaxLevels");
            return false;
        }
    }
    
    // Check PS Amount vs symbol specifications
    double minDistance = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * SymbolInfoDouble(_Symbol, SYMBOL_POINT);
    if(PSAmount * SymbolInfoDouble(_Symbol, SYMBOL_POINT) < minDistance)
    {
        SetValidationResult(VALIDATION_ERROR_LOGIC, 
                          StringFormat("PS Amount too small for symbol (min: %.1f pips)", 
                                     minDistance / SymbolInfoDouble(_Symbol, SYMBOL_POINT)), "PSAmount");
        return false;
    }
    
    return true;
}

#endif // PARAMETER_VALIDATOR_MQH
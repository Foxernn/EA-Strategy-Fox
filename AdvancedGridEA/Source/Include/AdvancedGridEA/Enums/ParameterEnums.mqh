//+------------------------------------------------------------------+
//|                                        ParameterEnums.mqh      |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Parameter-related enumeration definitions                       |
//+------------------------------------------------------------------+

#ifndef PARAMETER_ENUMS_MQH
#define PARAMETER_ENUMS_MQH

//+------------------------------------------------------------------+
//| Parameter Category Enumeration                                  |
//+------------------------------------------------------------------+
enum ENUM_PARAMETER_CATEGORY
{
    PARAM_CATEGORY_BASIC,       // Basic settings
    PARAM_CATEGORY_ENTRY,       // Entry settings
    PARAM_CATEGORY_EXIT,        // Exit settings
    PARAM_CATEGORY_RISK,        // Risk management
    PARAM_CATEGORY_ADVANCED,    // Advanced features
    PARAM_CATEGORY_FILTERS      // Filtering systems
};

//+------------------------------------------------------------------+
//| Parameter Validation Result                                     |
//+------------------------------------------------------------------+
enum ENUM_VALIDATION_RESULT
{
    VALIDATION_SUCCESS,         // Parameter is valid
    VALIDATION_ERROR_RANGE,     // Value outside valid range
    VALIDATION_ERROR_TYPE,      // Invalid data type
    VALIDATION_ERROR_DEPENDENCY,// Dependency constraint violated
    VALIDATION_ERROR_LOGIC      // Logical inconsistency
};

#endif // PARAMETER_ENUMS_MQH
//+------------------------------------------------------------------+
//|                                           TimeFilters.mqh     |
//|                        Copyright 2025, Advanced Trading Systems |
//|                                    https://advancedtrading.com  |
//+------------------------------------------------------------------+
//| Time-based filtering data structures and configurations         |
//+------------------------------------------------------------------+

#ifndef TIME_FILTERS_MQH
#define TIME_FILTERS_MQH

//+------------------------------------------------------------------+
//| Trading Session Enumeration                                     |
//+------------------------------------------------------------------+
enum ENUM_TRADING_SESSION
{
    SESSION_ASIAN,               // Asian session
    SESSION_EUROPEAN,            // European session
    SESSION_AMERICAN,            // American session
    SESSION_OVERLAP_ASIAN_EUR,   // Asian-European overlap
    SESSION_OVERLAP_EUR_US,      // European-US overlap
    SESSION_WEEKEND,             // Weekend
    SESSION_UNKNOWN              // Unknown session
};

//+------------------------------------------------------------------+
//| News Impact Level                                              |
//+------------------------------------------------------------------+
enum ENUM_NEWS_IMPACT
{
    NEWS_IMPACT_LOW,             // Low impact news
    NEWS_IMPACT_MEDIUM,          // Medium impact news
    NEWS_IMPACT_HIGH,            // High impact news
    NEWS_IMPACT_CRITICAL         // Critical impact news
};

//+------------------------------------------------------------------+
//| Trading Session Configuration                                   |
//+------------------------------------------------------------------+
struct STradingSession
{
    string                sessionName;
    int                   startHour;
    int                   startMinute;
    int                   endHour;
    int                   endMinute;
    bool                  allowTrading;
    double                volatilityMultiplier;
    double                spreadMultiplier;
};

//+------------------------------------------------------------------+
//| Time Filter Configuration                                       |
//+------------------------------------------------------------------+
struct STimeFilterConfig
{
    bool                  enableSessionFilter;
    bool                  enableNewsFilter;
    bool                  enableHolidayFilter;
    bool                  enableVolatilityFilter;
    
    // Session settings
    bool                  allowAsianSession;
    bool                  allowEuropeanSession;
    bool                  allowAmericanSession;
    bool                  allowOverlapSessions;
    bool                  allowWeekendTrading;
    
    // Time restrictions
    int                   dailyStartHour;
    int                   dailyStartMinute;
    int                   dailyEndHour;
    int                   dailyEndMinute;
    
    // News filter settings
    int                   newsAvoidanceMinutes;
    ENUM_NEWS_IMPACT     maxAllowedNewsImpact;
    
    // Volatility settings
    double                maxVolatilityThreshold;
    double                minVolatilityThreshold;
};

//+------------------------------------------------------------------+
//| News Event Structure                                           |
//+------------------------------------------------------------------+
struct SNewsEvent
{
    datetime              eventTime;
    string                currency;
    string                eventName;
    ENUM_NEWS_IMPACT     impact;
    string                forecast;
    string                previous;
    bool                  isActive;
};

//+------------------------------------------------------------------+
//| Market Condition Assessment                                     |
//+------------------------------------------------------------------+
struct SMarketCondition
{
    ENUM_TRADING_SESSION currentSession;
    double                currentVolatility;
    double                currentSpread;
    bool                  isNewsTime;
    bool                  isHoliday;
    bool                  isTradingAllowed;
    string                restrictionReason;
    datetime              lastUpdate;
};

#endif // TIME_FILTERS_MQH
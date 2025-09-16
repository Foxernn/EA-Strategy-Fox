//+------------------------------------------------------------------+
//|                                                BasicSettings.mqh |
//|                                    Basic Settings Management Module |
//|                                                   https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "EA Strategy Fox - Basic Settings Module"
#property link      "https://www.mql5.com"
#property version   "1.00"

#ifndef BASIC_SETTINGS_MQH
#define BASIC_SETTINGS_MQH

// Include required dependencies
#include "GlobalDefinitions.mqh"

//+------------------------------------------------------------------+
//| Basic Settings Management Class                                 |
//+------------------------------------------------------------------+
class CBasicSettings
{
private:
   // Strategy management
   string            m_currentStrategy;
   bool              m_strategyRandomized;
   int               m_effectiveMagicNumber;
   ENUM_TRADE_DIRECTION m_currentTradeDirection;
   
   // Lot sizing system
   double            m_currentLotSize;
   double            m_baseLotSize;
   int               m_currentLevel;
   int               m_tradesAtCurrentLevel;
   
   // Position management
   double            m_lastEntryPrice;
   datetime          m_lastTradeTime;
   int               m_totalPositions;
   double            m_totalVolume;
   
   // Pip step calculations
   double            m_currentPipStep;
   double            m_nextEntryPrice;
   bool              m_pipStepCalculated;
   
   // Internal methods
   void              RandomizeStrategy();
   int               GenerateRandomMagicNumber();
   double            CalculateRiskBasedLotSize();
   double            CalculatePercentageBasedLotSize();
   double            ApplyLotMultiplier(double baseLot, int level);
   double            CalculateDynamicPipStep();
   
public:
   // Constructor and Destructor
                     CBasicSettings();
                    ~CBasicSettings();
   
   // Initialization
   bool              Initialize();
   void              Reset();
   
   // Strategy management
   string            GetCurrentStrategy();
   void              SetStrategy(string strategyName);
   bool              IsStrategyRandomized();
   void              ApplyStrategyRandomization();
   
   // Magic number management
   int               GetEffectiveMagicNumber();
   void              SetMagicNumber(int magicNumber);
   bool              ValidateMagicNumber(int magicNumber);
   
   // Trade direction management
   ENUM_TRADE_DIRECTION GetCurrentTradeDirection();
   void              SetTradeDirection(ENUM_TRADE_DIRECTION direction);
   bool              IsDirectionAllowed(int orderType);
   
   // Lot sizing system
   double            CalculateOptimalLotSize();
   double            GetCurrentLotSize();
   double            GetLotSizeForLevel(int level);
   double            GetMaxAllowedLotSize();
   bool              ValidateLotSize(double lotSize);
   
   // Position management
   void              UpdatePositionInfo();
   int               GetCurrentLevel();
   int               GetTotalPositions();
   double            GetTotalVolume();
   double            GetAverageEntryPrice();
   
   // Pip step calculations
   double            CalculateNextPipStep();
   double            GetCurrentPipStep();
   double            GetNextEntryPrice(int orderType);
   void              UpdatePipStepCalculation();
   
   // Level management
   bool              CanOpenNewLevel();
   bool              IsMaxLevelsReached();
   void              IncrementLevel();
   void              ResetLevels();
   
   // Utility methods
   void              LogCurrentSettings();
   string            GetSettingsReport();
   bool              IsWithinRiskLimits();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CBasicSettings::CBasicSettings()
{
   m_currentStrategy = "";
   m_strategyRandomized = false;
   m_effectiveMagicNumber = 0;
   m_currentTradeDirection = TRADE_DIRECTION_BOTH;
   
   m_currentLotSize = 0.01;
   m_baseLotSize = 0.01;
   m_currentLevel = 0;
   m_tradesAtCurrentLevel = 0;
   
   m_lastEntryPrice = 0;
   m_lastTradeTime = 0;
   m_totalPositions = 0;
   m_totalVolume = 0;
   
   m_currentPipStep = 0;
   m_nextEntryPrice = 0;
   m_pipStepCalculated = false;
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CBasicSettings::~CBasicSettings()
{
   // Cleanup if needed
}

//+------------------------------------------------------------------+
//| Initialize Basic Settings                                       |
//+------------------------------------------------------------------+
bool CBasicSettings::Initialize()
{
   Print("[BASIC_SETTINGS] Initializing basic settings module...");
   
   // Set initial strategy
   m_currentStrategy = StrategyName;
   
   // Apply strategy randomization if enabled
   if(StrategyRandomization)
   {
      ApplyStrategyRandomization();
   }
   
   // Set effective magic number
   m_effectiveMagicNumber = MagicNumber;
   if(m_strategyRandomized)
   {
      m_effectiveMagicNumber = GenerateRandomMagicNumber();
   }
   
   // Set trade direction
   m_currentTradeDirection = TradeDirection;
   
   // Initialize lot sizing
   m_baseLotSize = FixedLotSize;
   m_currentLotSize = CalculateOptimalLotSize();
   
   // Initialize pip step
   m_currentPipStep = PipStepSize;
   
   LogCurrentSettings();
   
   Print("[BASIC_SETTINGS] Basic settings initialized successfully");
   return true;
}

//+------------------------------------------------------------------+
//| Reset Settings                                                  |
//+------------------------------------------------------------------+
void CBasicSettings::Reset()
{
   m_currentLevel = 0;
   m_tradesAtCurrentLevel = 0;
   m_lastEntryPrice = 0;
   m_lastTradeTime = 0;
   m_totalPositions = 0;
   m_totalVolume = 0;
   m_pipStepCalculated = false;
   
   Print("[BASIC_SETTINGS] Settings reset to initial state");
}

//+------------------------------------------------------------------+
//| Apply Strategy Randomization                                   |
//+------------------------------------------------------------------+
void CBasicSettings::ApplyStrategyRandomization()
{
   if(!StrategyRandomization)
      return;
   
   // Generate random strategy variation
   int randomSeed = (int)(TimeCurrent() % 1000);
   MathSrand(randomSeed);
   
   string randomSuffix = "_R" + IntegerToString(MathRand() % 1000);
   m_currentStrategy = StrategyName + randomSuffix;
   m_strategyRandomized = true;
   
   Print("[BASIC_SETTINGS] Strategy randomized to: " + m_currentStrategy);
}

//+------------------------------------------------------------------+
//| Generate Random Magic Number                                   |
//+------------------------------------------------------------------+
int CBasicSettings::GenerateRandomMagicNumber()
{
   int baseMagic = MagicNumber;
   int randomOffset = MathRand() % 1000;
   return baseMagic + randomOffset;
}

//+------------------------------------------------------------------+
//| Calculate Optimal Lot Size                                     |
//+------------------------------------------------------------------+
double CBasicSettings::CalculateOptimalLotSize()
{
   double calculatedLot = 0;
   
   switch(LotType)
   {
      case LOT_TYPE_FIXED:
         calculatedLot = FixedLotSize;
         break;
         
      case LOT_TYPE_RISK_BASED:
         calculatedLot = CalculateRiskBasedLotSize();
         break;
         
      case LOT_TYPE_BALANCE_PERCENT:
         calculatedLot = CalculatePercentageBasedLotSize();
         break;
         
      default:
         calculatedLot = FixedLotSize;
         break;
   }
   
   // Apply lot multiplier for current level
   if(m_currentLevel > 0)
   {
      calculatedLot = ApplyLotMultiplier(calculatedLot, m_currentLevel);
   }
   
   // Validate and normalize lot size
   calculatedLot = NormalizeLotSize(calculatedLot);
   
   // Check maximum lot size limit
   if(calculatedLot > MaxLotSize)
   {
      calculatedLot = MaxLotSize;
      Print("[BASIC_SETTINGS] Lot size capped at maximum: " + DoubleToString(MaxLotSize, 2));
   }
   
   return calculatedLot;
}

//+------------------------------------------------------------------+
//| Calculate Risk-Based Lot Size                                  |
//+------------------------------------------------------------------+
double CBasicSettings::CalculateRiskBasedLotSize()
{
   double accountEquity = AccountInfoDouble(ACCOUNT_EQUITY);
   double riskAmount = accountEquity * (RiskPercentage / 100.0);
   
   // Calculate lot size based on risk amount and pip value
   double pipValue = CalculatePipValue(0.01); // Pip value for 0.01 lot
   double stopLossPips = StopLossEnabled ? StopLossPips : PipStepSize;
   
   if(pipValue > 0 && stopLossPips > 0)
   {
      double calculatedLot = riskAmount / (stopLossPips * pipValue * 100);
      return calculatedLot;
   }
   
   return FixedLotSize; // Fallback to fixed lot
}

//+------------------------------------------------------------------+
//| Calculate Percentage-Based Lot Size                            |
//+------------------------------------------------------------------+
double CBasicSettings::CalculatePercentageBasedLotSize()
{
   double accountBalance = AccountInfoDouble(ACCOUNT_BALANCE);
   double percentageAmount = accountBalance * (RiskPercentage / 100.0);
   
   // Simple percentage-based calculation
   // This could be enhanced with more sophisticated algorithms
   double baseLot = 0.01;
   double multiplier = percentageAmount / 1000.0; // $1000 = 0.01 lot
   
   return baseLot * multiplier;
}

//+------------------------------------------------------------------+
//| Apply Lot Multiplier                                           |
//+------------------------------------------------------------------+
double CBasicSettings::ApplyLotMultiplier(double baseLot, int level)
{
   if(level <= 0 || LotMultiplier <= 1.0)
      return baseLot;
   
   // Calculate multiplier based on interval
   int multiplierApplications = level / LotMultiplierInterval;
   
   if(multiplierApplications > 0)
   {
      double multipliedLot = baseLot * MathPow(LotMultiplier, multiplierApplications);
      return multipliedLot;
   }
   
   return baseLot;
}

//+------------------------------------------------------------------+
//| Calculate Next Pip Step                                        |
//+------------------------------------------------------------------+
double CBasicSettings::CalculateNextPipStep()
{
   double pipStep = PipStepSize;
   
   switch(PipStepType)
   {
      case PIP_STEP_FIXED:
         pipStep = PipStepSize;
         break;
         
      case PIP_STEP_DYNAMIC:
         pipStep = CalculateDynamicPipStep();
         break;
         
      case PIP_STEP_STACKED:
         pipStep = PipStepSize * (m_currentLevel + 1);
         break;
         
      default:
         pipStep = PipStepSize;
         break;
   }
   
   return pipStep;
}

//+------------------------------------------------------------------+
//| Calculate Dynamic Pip Step                                     |
//+------------------------------------------------------------------+
double CBasicSettings::CalculateDynamicPipStep()
{
   // Dynamic pip step based on market volatility
   // This is a simplified implementation
   double currentSpread = GetCurrentSpreadPips();
   double volatilityMultiplier = MathMax(1.0, currentSpread / 10.0);
   
   return PipStepSize * volatilityMultiplier;
}

//+------------------------------------------------------------------+
//| Getter Methods                                                  |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Get Current Strategy                                            |
//+------------------------------------------------------------------+
string CBasicSettings::GetCurrentStrategy()
{
   return m_currentStrategy;
}

//+------------------------------------------------------------------+
//| Get Effective Magic Number                                      |
//+------------------------------------------------------------------+
int CBasicSettings::GetEffectiveMagicNumber()
{
   return m_effectiveMagicNumber;
}

//+------------------------------------------------------------------+
//| Get Current Trade Direction                                     |
//+------------------------------------------------------------------+
ENUM_TRADE_DIRECTION CBasicSettings::GetCurrentTradeDirection()
{
   return m_currentTradeDirection;
}

//+------------------------------------------------------------------+
//| Get Current Lot Size                                           |
//+------------------------------------------------------------------+
double CBasicSettings::GetCurrentLotSize()
{
   return m_currentLotSize;
}

//+------------------------------------------------------------------+
//| Get Current Level                                              |
//+------------------------------------------------------------------+
int CBasicSettings::GetCurrentLevel()
{
   return m_currentLevel;
}

//+------------------------------------------------------------------+
//| Get Total Positions                                            |
//+------------------------------------------------------------------+
int CBasicSettings::GetTotalPositions()
{
   return m_totalPositions;
}

//+------------------------------------------------------------------+
//| Get Current Pip Step                                           |
//+------------------------------------------------------------------+
double CBasicSettings::GetCurrentPipStep()
{
   return m_currentPipStep;
}

//+------------------------------------------------------------------+
//| Position and Level Management Methods                          |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Update Position Information                                     |
//+------------------------------------------------------------------+
void CBasicSettings::UpdatePositionInfo()
{
   m_totalPositions = 0;
   m_totalVolume = 0;
   double totalWeightedPrice = 0;

   // Count positions with our magic number
   for(int i = 0; i < PositionsTotal(); i++)
   {
      if(PositionGetTicket(i) > 0)
      {
         if(PositionGetInteger(POSITION_MAGIC) == m_effectiveMagicNumber)
         {
            m_totalPositions++;
            double volume = PositionGetDouble(POSITION_VOLUME);
            double price = PositionGetDouble(POSITION_PRICE_OPEN);

            m_totalVolume += volume;
            totalWeightedPrice += price * volume;
         }
      }
   }

   // Calculate average entry price
   if(m_totalVolume > 0)
   {
      m_lastEntryPrice = totalWeightedPrice / m_totalVolume;
   }

   // Update current level based on position count
   m_currentLevel = m_totalPositions;
}

//+------------------------------------------------------------------+
//| Check if Direction is Allowed                                  |
//+------------------------------------------------------------------+
bool CBasicSettings::IsDirectionAllowed(int orderType)
{
   switch(m_currentTradeDirection)
   {
      case TRADE_DIRECTION_BUY:
         return (orderType == ORDER_TYPE_BUY);

      case TRADE_DIRECTION_SELL:
         return (orderType == ORDER_TYPE_SELL);

      case TRADE_DIRECTION_BOTH:
         return (orderType == ORDER_TYPE_BUY || orderType == ORDER_TYPE_SELL);

      default:
         return false;
   }
}

//+------------------------------------------------------------------+
//| Check if Can Open New Level                                    |
//+------------------------------------------------------------------+
bool CBasicSettings::CanOpenNewLevel()
{
   // Check maximum levels
   if(m_currentLevel >= MaxLevels)
   {
      return false;
   }

   // Check maximum orders
   if(m_totalPositions >= MaxOrders)
   {
      return false;
   }

   // Check risk limits
   if(!IsWithinRiskLimits())
   {
      return false;
   }

   return true;
}

//+------------------------------------------------------------------+
//| Check if Max Levels Reached                                    |
//+------------------------------------------------------------------+
bool CBasicSettings::IsMaxLevelsReached()
{
   return (m_currentLevel >= MaxLevels);
}

//+------------------------------------------------------------------+
//| Get Next Entry Price                                           |
//+------------------------------------------------------------------+
double CBasicSettings::GetNextEntryPrice(int orderType)
{
   if(m_totalPositions == 0)
   {
      // First position - use current market price
      if(orderType == ORDER_TYPE_BUY)
         return SymbolInfoDouble(Symbol(), SYMBOL_ASK);
      else
         return SymbolInfoDouble(Symbol(), SYMBOL_BID);
   }

   // Calculate next entry price based on pip step
   double pipStep = CalculateNextPipStep();
   double point = SymbolInfoDouble(Symbol(), SYMBOL_POINT);
   double pipValue = pipStep * point * 10; // Convert pips to price

   double nextPrice = 0;

   switch(PipStepDirection)
   {
      case PIP_STEP_UP:
         nextPrice = m_lastEntryPrice + pipValue;
         break;

      case PIP_STEP_DOWN:
         nextPrice = m_lastEntryPrice - pipValue;
         break;

      case PIP_STEP_BOTH:
         // Determine direction based on order type and current market
         if(orderType == ORDER_TYPE_BUY)
            nextPrice = m_lastEntryPrice - pipValue; // Buy lower
         else
            nextPrice = m_lastEntryPrice + pipValue; // Sell higher
         break;

      case PIP_STEP_COUNTDOWN:
         // Reverse direction for countdown
         if(orderType == ORDER_TYPE_BUY)
            nextPrice = m_lastEntryPrice + pipValue;
         else
            nextPrice = m_lastEntryPrice - pipValue;
         break;

      default:
         nextPrice = m_lastEntryPrice;
         break;
   }

   return nextPrice;
}

//+------------------------------------------------------------------+
//| Check if Within Risk Limits                                    |
//+------------------------------------------------------------------+
bool CBasicSettings::IsWithinRiskLimits()
{
   // Check equity protection
   if(EquityProtectionEnabled)
   {
      double currentEquity = AccountInfoDouble(ACCOUNT_EQUITY);
      double balance = AccountInfoDouble(ACCOUNT_BALANCE);
      double equityPercentage = (currentEquity / balance) * 100.0;

      if(equityPercentage < (100.0 - EquityProtectionPercent))
      {
         Print("[BASIC_SETTINGS] Equity protection triggered: " + DoubleToString(equityPercentage, 2) + "%");
         return false;
      }
   }

   // Check maximum lot size exposure
   double nextLotSize = GetLotSizeForLevel(m_currentLevel + 1);
   if(nextLotSize > MaxLotSize)
   {
      Print("[BASIC_SETTINGS] Next lot size exceeds maximum: " + DoubleToString(nextLotSize, 2));
      return false;
   }

   return true;
}

//+------------------------------------------------------------------+
//| Get Lot Size for Specific Level                               |
//+------------------------------------------------------------------+
double CBasicSettings::GetLotSizeForLevel(int level)
{
   double baseLot = (LotType == LOT_TYPE_FIXED) ? FixedLotSize : CalculateOptimalLotSize();
   return ApplyLotMultiplier(baseLot, level);
}

//+------------------------------------------------------------------+
//| Log Current Settings                                           |
//+------------------------------------------------------------------+
void CBasicSettings::LogCurrentSettings()
{
   Print("[BASIC_SETTINGS] Current Configuration:");
   Print("  Strategy: " + m_currentStrategy + (m_strategyRandomized ? " (Randomized)" : ""));
   Print("  Magic Number: " + IntegerToString(m_effectiveMagicNumber));
   Print("  Trade Direction: " + EnumToString(m_currentTradeDirection));
   Print("  Lot Type: " + EnumToString(LotType));
   Print("  Current Lot Size: " + DoubleToString(m_currentLotSize, 2));
   Print("  Current Level: " + IntegerToString(m_currentLevel));
   Print("  Pip Step: " + DoubleToString(m_currentPipStep, 1) + " pips");
   Print("  Total Positions: " + IntegerToString(m_totalPositions));
}

#endif // BASIC_SETTINGS_MQH

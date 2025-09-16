# Complete EA Parameter Analysis
## Based on EA STRATEGY.set File - Full Parameter Specification

### ANALYSIS STATUS: CRITICAL DISCOVERY ⚠️

## EXECUTIVE SUMMARY

**MAJOR FINDING**: The provided .set file reveals that the EA contains **100+ parameters** across **11 major sections**, which is significantly more complex than the 37 parameters initially implemented. This requires a **complete EA rewrite** to match the full specification.

## COMPLETE PARAMETER BREAKDOWN BY SECTION

### SECTION 1: VALIDATION (2 parameters)
```
Email = charliehjfox@gmail.com
```
**Parameters Identified:**
1. **Email** (string) - User email for validation

### SECTION 2: HERON COPIER (1 parameter)
```
SyncWithHeron = false
```
**Parameters Identified:**
2. **SyncWithHeron** (bool) - Enable Heron copier synchronization

### SECTION 3: BASIC SETTINGS (19 parameters)
```
RandomizeStrategy = false
strategyName = MAIN STRAT FOX
magicNumber = [value]
TradesType = 2
lsType = 0
startingLot = 2.0
RandomizeLS = false
MaxLSOffset = 0
autoScale = false
perCashAmmount = 1000.0
LotMultiplier = 1.0
lotMultInterval = 2
maxLot = 1000.0
PipStepType = 0
PipStepDirection = 2
PipStep = 9.0
PipStepMult = 3.5
MaxOrders = 1
```
**Parameters Identified:**
3. **RandomizeStrategy** (bool) = false
4. **strategyName** (string) = "MAIN STRAT FOX"
5. **magicNumber** (int) = [value]
6. **TradesType** (int) = 2 [NEW - Trade direction type]
7. **lsType** (int) = 0 [NEW - Lot size type]
8. **startingLot** (double) = 2.0
9. **RandomizeLS** (bool) = false
10. **MaxLSOffset** (int) = 0
11. **autoScale** (bool) = false
12. **perCashAmmount** (double) = 1000.0
13. **LotMultiplier** (double) = 1.0
14. **lotMultInterval** (int) = 2
15. **maxLot** (double) = 1000.0
16. **PipStepType** (int) = 0 [NEW]
17. **PipStepDirection** (int) = 2 [NEW]
18. **PipStep** (double) = 9.0 [NEW]
19. **PipStepMult** (double) = 3.5 [NEW]
20. **MaxOrders** (int) = 1 [NEW]

### SECTION 4: ENTRY SETTINGS (30+ parameters)
```
InvertEntry = false
useEntryDelay = true
randomizeDelay = false
delay = 308
Use_HedgingMode = false
BiStart = 1
useCSFilter = true
csfStart = 1
CSTimeFrame = 12
CandleFilter = 1
Min_Time = 5
useGhostTrades = false
ghostPipStep = 21
ghostTP = 34
ghostLevel = 6
realTradeDir = 1
useEMAFilter = true
maFilterType = 2
useMACrossDelay = false
maMethod = 0
EMATimeFrame = 2
MA1 = 28
MA2 = 172
MA3 = 236
maEntryDir = 0
changeDir = false
useRSI = true
rsiTimeframe = 15
rsiPeriod = 14
rsiSellThresh = 59
rsiBuyThresh = 39
rsiEntryDir = 0
useADX = false
adxTimeframe = 30
adxPeriod = 14
adxMaxValue = 22
adxMaxValueAction = 0
useMaxCharts = false
maxCharts = 3
UsesSpreadFilter = true
MaxSpread = 30
EA_Name = [value]
```
**Parameters Identified:**
21. **InvertEntry** (bool) = false
22. **useEntryDelay** (bool) = true
23. **randomizeDelay** (bool) = false
24. **delay** (int) = 308
25. **Use_HedgingMode** (bool) = false [NEW]
26. **BiStart** (int) = 1 [NEW]
27. **useCSFilter** (bool) = true
28. **csfStart** (int) = 1
29. **CSTimeFrame** (int) = 12
30. **CandleFilter** (int) = 1
31. **Min_Time** (int) = 5
32. **useGhostTrades** (bool) = false
33. **ghostPipStep** (int) = 21
34. **ghostTP** (int) = 34
35. **ghostLevel** (int) = 6
36. **realTradeDir** (int) = 1 [NEW]
37. **useEMAFilter** (bool) = true [NEW]
38. **maFilterType** (int) = 2 [NEW]
39. **useMACrossDelay** (bool) = false [NEW]
40. **maMethod** (int) = 0 [NEW]
41. **EMATimeFrame** (int) = 2 [NEW]
42. **MA1** (int) = 28 [NEW]
43. **MA2** (int) = 172 [NEW]
44. **MA3** (int) = 236 [NEW]
45. **maEntryDir** (int) = 0 [NEW]
46. **changeDir** (bool) = false [NEW]
47. **useRSI** (bool) = true [NEW]
48. **rsiTimeframe** (int) = 15 [NEW]
49. **rsiPeriod** (int) = 14 [NEW]
50. **rsiSellThresh** (int) = 59 [NEW]
51. **rsiBuyThresh** (int) = 39 [NEW]
52. **rsiEntryDir** (int) = 0 [NEW]
53. **useADX** (bool) = false [NEW]
54. **adxTimeframe** (int) = 30 [NEW]
55. **adxPeriod** (int) = 14 [NEW]
56. **adxMaxValue** (int) = 22 [NEW]
57. **adxMaxValueAction** (int) = 0 [NEW]
58. **useMaxCharts** (bool) = false [NEW]
59. **maxCharts** (int) = 3 [NEW]
60. **UsesSpreadFilter** (bool) = true [NEW]
61. **MaxSpread** (int) = 30 [NEW]
62. **EA_Name** (string) = [value] [NEW]

### SECTION 5: EXIT SETTINGS (3 parameters)
```
useExitDelay = false
randomizeExitDelay = false
exitDelay = 5
```
**Parameters Identified:**
63. **useExitDelay** (bool) = false [NEW]
64. **randomizeExitDelay** (bool) = false [NEW]
65. **exitDelay** (int) = 5 [NEW]

### SECTION 6: TAKE PROFIT SETTINGS (12 parameters)
```
TakeProfit = 1300.0
useAccTP = true
MaximumEquityLimit = 153480.0
trancheAmountType = 0
trancheAmount = 0.0
trancheAutoResume = 0
useFloatingBasket = false
fbDirectionalBased = false
floatingBasketType = 1
fbGoal = 1000.0
fbStart = 0.0
fbStop = 0.0
fbAutoResumeMode = 1
fbEpReset = false
fbReset = false
fbStopReset = false
UseWeeklyGoal = false
wgType = 0
WeeklyGoal = 5.0
useDailyGoal = true
dgType = 0
dgAmount = 1300.0
```
**Parameters Identified:**
66. **TakeProfit** (double) = 1300.0 [NEW]
67. **useAccTP** (bool) = true [NEW]
68. **MaximumEquityLimit** (double) = 153480.0 [NEW]
69. **trancheAmountType** (int) = 0 [NEW]
70. **trancheAmount** (double) = 0.0 [NEW]
71. **trancheAutoResume** (int) = 0 [NEW]
72. **useFloatingBasket** (bool) = false [NEW]
73. **fbDirectionalBased** (bool) = false [NEW]
74. **floatingBasketType** (int) = 1 [NEW]
75. **fbGoal** (double) = 1000.0 [NEW]
76. **fbStart** (double) = 0.0 [NEW]
77. **fbStop** (double) = 0.0 [NEW]
78. **fbAutoResumeMode** (int) = 1 [NEW]
79. **fbEpReset** (bool) = false [NEW]
80. **fbReset** (bool) = false [NEW]
81. **fbStopReset** (bool) = false [NEW]
82. **UseWeeklyGoal** (bool) = false [NEW]
83. **wgType** (int) = 0 [NEW]
84. **WeeklyGoal** (double) = 5.0 [NEW]
85. **useDailyGoal** (bool) = true [NEW]
86. **dgType** (int) = 0 [NEW]
87. **dgAmount** (double) = 1300.0 [NEW]

### SECTION 7: STOP LOSS SETTINGS (15 parameters)
```
stopLoss = 886.0
useAccSL = true
MinimumEquityLimit = 142000.0
useTrailStop = false
TS_type = 0
TrailStart = 4.0
TrailStop = 4.0
trailIncrement = 5.0
DeleteTP = false
useEqProtector = true
EquityProtection = 4
epAmount = 738.75
autoResumeMode = 0
UseMaxDailyLoss = false
MDLType = 1
MaxDailyLoss = 5.0
mdlResetTime = 00:00
useMaxWeeklyLoss = false
maxWLType = 1
maxWeeklyLoss = 5.0
```
**Parameters Identified:**
88. **stopLoss** (double) = 886.0 [NEW]
89. **useAccSL** (bool) = true [NEW]
90. **MinimumEquityLimit** (double) = 142000.0 [NEW]
91. **useTrailStop** (bool) = false [NEW]
92. **TS_type** (int) = 0 [NEW]
93. **TrailStart** (double) = 4.0 [NEW]
94. **TrailStop** (double) = 4.0 [NEW]
95. **trailIncrement** (double) = 5.0 [NEW]
96. **DeleteTP** (bool) = false [NEW]
97. **useEqProtector** (bool) = true [NEW]
98. **EquityProtection** (int) = 4 [NEW]
99. **epAmount** (double) = 738.75 [NEW]
100. **autoResumeMode** (int) = 0 [NEW]
101. **UseMaxDailyLoss** (bool) = false [NEW]
102. **MDLType** (int) = 1 [NEW]
103. **MaxDailyLoss** (double) = 5.0 [NEW]
104. **mdlResetTime** (string) = "00:00" [NEW]
105. **useMaxWeeklyLoss** (bool) = false [NEW]
106. **maxWLType** (int) = 1 [NEW]
107. **maxWeeklyLoss** (double) = 5.0 [NEW]

### SECTION 8: SCHEDULE SETTINGS (25+ parameters)
```
tradingDays = 0,1,2,3,4,5,6
StopTradeByDT = false
StopDay = 5
StopHour = 21
StopMinute = 0
StopTradeByDT_TP = false
StopDay_TP = 5
StopHour_TP = 21
StopMinute_TP = 0
useTradingSessions = true
WaitForSessionStartOnLaunch = false
TradeAsian = false
AsianStartHour = 23
AsianStartMinute = 0
AsianEndHour = 6
AsianEndMinute = 0
asianEndMode = 1
TradeLondon = true
LondonStartHour = 3
LondonStartMinute = 0
LondonEndHour = 22
LondonEndMinute = 40
londonEndMode = 0
TradeNewYork = false
NewYorkStartHour = 12
NewYorkStartMinute = 0
NewYorkEndHour = 21
NewYorkEndMinute = 0
newyorkEndMode = 1
```
**Parameters Identified:**
108. **tradingDays** (string) = "0,1,2,3,4,5,6" [NEW]
109. **StopTradeByDT** (bool) = false [NEW]
110. **StopDay** (int) = 5 [NEW]
111. **StopHour** (int) = 21 [NEW]
112. **StopMinute** (int) = 0 [NEW]
113. **StopTradeByDT_TP** (bool) = false [NEW]
114. **StopDay_TP** (int) = 5 [NEW]
115. **StopHour_TP** (int) = 21 [NEW]
116. **StopMinute_TP** (int) = 0 [NEW]
117. **useTradingSessions** (bool) = true [NEW]
118. **WaitForSessionStartOnLaunch** (bool) = false [NEW]
119. **TradeAsian** (bool) = false [NEW]
120. **AsianStartHour** (int) = 23 [NEW]
121. **AsianStartMinute** (int) = 0 [NEW]
122. **AsianEndHour** (int) = 6 [NEW]
123. **AsianEndMinute** (int) = 0 [NEW]
124. **asianEndMode** (int) = 1 [NEW]
125. **TradeLondon** (bool) = true [NEW]
126. **LondonStartHour** (int) = 3 [NEW]
127. **LondonStartMinute** (int) = 0 [NEW]
128. **LondonEndHour** (int) = 22 [NEW]
129. **LondonEndMinute** (int) = 40 [NEW]
130. **londonEndMode** (int) = 0 [NEW]
131. **TradeNewYork** (bool) = false [NEW]
132. **NewYorkStartHour** (int) = 12 [NEW]
133. **NewYorkStartMinute** (int) = 0 [NEW]
134. **NewYorkEndHour** (int) = 21 [NEW]
135. **NewYorkEndMinute** (int) = 0 [NEW]
136. **newyorkEndMode** (int) = 1 [NEW]

### SECTION 9: NEWS SETTINGS (15 parameters)
```
UseNewsFilter = false
OverrideGMTOffset = false
GMTOffset = 3.0
HighNews = 2
HighPadding = 60
HighColor = 255
MediumNews = 2
MediumPadding = 30
MediumColor = 55295
LowNews = 2
LowPadding = 15
LowColor = 32768
BacktestNewsFile = calendar-event-list.csv
```
**Parameters Identified:**
137. **UseNewsFilter** (bool) = false [NEW]
138. **OverrideGMTOffset** (bool) = false [NEW]
139. **GMTOffset** (double) = 3.0 [NEW]
140. **HighNews** (int) = 2 [NEW]
141. **HighPadding** (int) = 60 [NEW]
142. **HighColor** (int) = 255 [NEW]
143. **MediumNews** (int) = 2 [NEW]
144. **MediumPadding** (int) = 30 [NEW]
145. **MediumColor** (int) = 55295 [NEW]
146. **LowNews** (int) = 2 [NEW]
147. **LowPadding** (int) = 15 [NEW]
148. **LowColor** (int) = 32768 [NEW]
149. **BacktestNewsFile** (string) = "calendar-event-list.csv" [NEW]

### SECTION 10: TRADE SENDER SETTINGS (3 parameters)
```
HedgeOnLiveAccount = false
SenderPrefix = [value]
SenderSuffix = [value]
```
**Parameters Identified:**
150. **HedgeOnLiveAccount** (bool) = false [NEW]
151. **SenderPrefix** (string) = "" [NEW]
152. **SenderSuffix** (string) = "" [NEW]

### SECTION 11: TESTER SETTINGS (1 parameter)
```
ShowPanel = false
```
**Parameters Identified:**
153. **ShowPanel** (bool) = false [NEW]

## CRITICAL ANALYSIS SUMMARY

### SCOPE COMPARISON
- **Previously Implemented**: 37 parameters
- **Actually Required**: 153+ parameters
- **Missing Parameters**: 116+ parameters (75% of total)
- **Missing Sections**: 8 complete sections

### COMPLEXITY ASSESSMENT
This EA is a **professional-grade trading system** with:
- ✅ **Multiple Entry Filters**: RSI, ADX, EMA, Candlestick
- ✅ **Advanced Exit Management**: Multiple TP/SL systems
- ✅ **Account Protection**: Equity protection, daily/weekly limits
- ✅ **Session Management**: Asian, London, New York sessions
- ✅ **News Filtering**: Economic calendar integration
- ✅ **Risk Management**: Multiple lot sizing methods
- ✅ **Trade Management**: Trailing stops, floating baskets
- ✅ **Validation System**: Email validation, copier integration

### IMPLEMENTATION REQUIREMENTS
This requires a **COMPLETE EA REWRITE** with:
1. **153+ Input Parameters** properly organized
2. **20+ Custom Enumerations** for all option types
3. **50+ Validation Rules** for parameter integrity
4. **30+ Dependency Chains** for conditional logic
5. **Complete Trading Logic** for all entry/exit systems
6. **Advanced Risk Management** systems
7. **Session and News Management** functionality
8. **Account Protection** features

## RECOMMENDATION

**IMMEDIATE ACTION REQUIRED**: Complete EA rewrite to implement all 153+ parameters and full functionality as specified in the .set file. The current 37-parameter implementation represents only 25% of the required functionality.
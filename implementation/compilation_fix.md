# Compilation Error Fix Applied

## Errors Fixed:
1. **'Refresh' - undeclared identifier** at line 175
2. **')' - expression expected** at line 175

## Root Cause:
The `Refresh()` method doesn't exist for `CSymbolInfo` and `CAccountInfo` objects in MQL5.

## Corrections Applied:
1. **Line 174**: Changed `symbolInfo.Refresh()` to `symbolInfo.RefreshRates()`
2. **Line 175**: Removed `accountInfo.Refresh()` (not needed for CAccountInfo)
3. **Line 222**: Changed `symbolInfo.Refresh()` to `symbolInfo.RefreshRates()`

## Correct MQL5 Syntax:
- **CSymbolInfo**: Use `RefreshRates()` method
- **CAccountInfo**: No refresh method needed - data is automatically current

The EA should now compile without errors.
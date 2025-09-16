# EA Strategy Fox Repository Verification Script
# This script verifies that all critical files are present and the repository is ready for GitHub upload

Write-Host "🦊 EA Strategy Fox Repository Verification" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# Initialize counters
$totalFiles = 0
$missingFiles = @()
$presentFiles = @()

# Function to check if file exists and count it
function Test-ProjectFile {
    param(
        [string]$FilePath,
        [string]$Description,
        [bool]$Required = $true
    )
    
    if (Test-Path $FilePath) {
        $script:presentFiles += $FilePath
        $script:totalFiles++
        Write-Host "✅ $Description" -ForegroundColor Green
        return $true
    } else {
        if ($Required) {
            $script:missingFiles += $FilePath
            Write-Host "❌ $Description (MISSING)" -ForegroundColor Red
        } else {
            Write-Host "⚠️  $Description (Optional - Not Found)" -ForegroundColor Yellow
        }
        return $false
    }
}

Write-Host "🔍 Checking Core EA Files..." -ForegroundColor Yellow
Test-ProjectFile "EA_STRATEGY_FOX.mq5" "Main Expert Advisor file"
Test-ProjectFile "EA_STRATEGY_FOX.ex5" "Compiled EA file" $false

Write-Host ""
Write-Host "📚 Checking Include Files..." -ForegroundColor Yellow
$includeFiles = @(
    "AdvancedFeatureParameters.mqh",
    "AdvancedFeatures.mqh", 
    "AdvancedFeatureValidator.mqh",
    "BacktestingEngine.mqh",
    "BaseTradingClasses.mqh",
    "BasicSettings.mqh",
    "ConfigurationManager.mqh",
    "ConnectionMonitor.mqh",
    "EmailValidation.mqh",
    "EntryExitSettings.mqh",
    "EntryFilters.mqh",
    "ErrorHandling.mqh",
    "ErrorHandlingSystem.mqh",
    "EventHandlerArchitecture.mqh",
    "ExitManager.mqh",
    "FrameworkTesting.mqh",
    "GlobalDefinitions.mqh",
    "HeronCopier.mqh",
    "IntegrationTesting.mqh",
    "LoggingFramework.mqh",
    "MemoryManagement.mqh",
    "MonitoringSystem.mqh",
    "ParameterDependencyValidator.mqh",
    "ParameterValidator.mqh",
    "PositionSizing.mqh",
    "QualityAssurance.mqh",
    "RiskManagementParameters.mqh",
    "RiskManager.mqh",
    "RiskParameterValidator.mqh",
    "SecuritySystem.mqh",
    "SyncMonitor.mqh",
    "TechnicalIndicators.mqh",
    "TestingFramework.mqh",
    "TradeCopyingEngine.mqh",
    "TradeExecution.mqh",
    "UserAuthentication.mqh",
    "ValidationFramework.mqh"
)

foreach ($file in $includeFiles) {
    Test-ProjectFile $file "Include file: $file"
}

Write-Host ""
Write-Host "📖 Checking Documentation Files..." -ForegroundColor Yellow
Test-ProjectFile "README.md" "Main project documentation"
Test-ProjectFile "CHANGELOG.md" "Version history and changelog"
Test-ProjectFile "LICENSE" "MIT License with trading disclaimers"
Test-ProjectFile "USER_MANUAL.md" "User manual"
Test-ProjectFile "TECHNICAL_DOCS.md" "Technical documentation"
Test-ProjectFile "TROUBLESHOOTING.md" "Troubleshooting guide"
Test-ProjectFile "GITHUB_SETUP_GUIDE.md" "GitHub setup guide"

Write-Host ""
Write-Host "⚙️ Checking Configuration Files..." -ForegroundColor Yellow
Test-ProjectFile ".gitignore" "Git ignore file"
Test-ProjectFile "install.ps1" "Windows installation script"
Test-ProjectFile "EA_STRATEGY_FOX.set" "Default parameter set"
Test-ProjectFile "EA_STRATEGY_FOX_Conservative.set" "Conservative parameter set"
Test-ProjectFile "EA_STRATEGY_FOX_Aggressive.set" "Aggressive parameter set"

Write-Host ""
Write-Host "📁 Checking Directory Structure..." -ForegroundColor Yellow
Test-ProjectFile "docs" "Documentation directory"
Test-ProjectFile "config" "Configuration directory"
Test-ProjectFile "implementation" "Implementation directory"
Test-ProjectFile "parameter_replication" "Parameter replication directory"
Test-ProjectFile "AdvancedGridEA" "Advanced Grid EA subproject"
Test-ProjectFile "Expert_Advisor_Planning_Guide" "Planning guide directory"

Write-Host ""
Write-Host "🔧 Checking Git Repository Status..." -ForegroundColor Yellow

# Check if Git repository is initialized
if (Test-Path ".git") {
    Write-Host "✅ Git repository initialized" -ForegroundColor Green
    
    # Check Git status
    $gitStatus = git status --porcelain
    if ($gitStatus) {
        Write-Host "⚠️  Uncommitted changes detected:" -ForegroundColor Yellow
        git status --short
    } else {
        Write-Host "✅ All changes committed" -ForegroundColor Green
    }
    
    # Check for remote origin
    $remoteOrigin = git remote get-url origin 2>$null
    if ($remoteOrigin) {
        Write-Host "✅ Remote origin configured: $remoteOrigin" -ForegroundColor Green
    } else {
        Write-Host "⚠️  Remote origin not configured (run GitHub setup)" -ForegroundColor Yellow
    }
    
    # Show commit count
    $commitCount = git rev-list --count HEAD
    Write-Host "📊 Total commits: $commitCount" -ForegroundColor Cyan
    
} else {
    Write-Host "❌ Git repository not initialized" -ForegroundColor Red
}

Write-Host ""
Write-Host "📊 Repository Statistics..." -ForegroundColor Yellow

# Count all files
$allFiles = Get-ChildItem -Recurse -File | Where-Object { $_.Name -notlike ".*" -and $_.Directory.Name -notlike ".*" }
$totalFileCount = $allFiles.Count

Write-Host "📁 Total files in repository: $totalFileCount" -ForegroundColor Cyan
Write-Host "📄 MQ5/MQH files: $((Get-ChildItem -Recurse -File -Include "*.mq5", "*.mqh").Count)" -ForegroundColor Cyan
Write-Host "📋 Documentation files: $((Get-ChildItem -Recurse -File -Include "*.md").Count)" -ForegroundColor Cyan
Write-Host "⚙️ Configuration files: $((Get-ChildItem -Recurse -File -Include "*.set", "*.ini").Count)" -ForegroundColor Cyan

# Calculate total lines of code
$codeFiles = Get-ChildItem -Recurse -File -Include "*.mq5", "*.mqh"
$totalLines = 0
foreach ($file in $codeFiles) {
    $lines = (Get-Content $file.FullName).Count
    $totalLines += $lines
}
Write-Host "📏 Total lines of code: $totalLines" -ForegroundColor Cyan

Write-Host ""
Write-Host "🎯 Verification Summary" -ForegroundColor Cyan
Write-Host "======================" -ForegroundColor Cyan

if ($missingFiles.Count -eq 0) {
    Write-Host "🎉 SUCCESS: All critical files are present!" -ForegroundColor Green
    Write-Host "✅ Repository is ready for GitHub upload" -ForegroundColor Green
    Write-Host ""
    Write-Host "📋 Next Steps:" -ForegroundColor Yellow
    Write-Host "1. Create GitHub repository (see GITHUB_SETUP_GUIDE.md)" -ForegroundColor White
    Write-Host "2. Add remote origin: git remote add origin <repository-url>" -ForegroundColor White
    Write-Host "3. Push to GitHub: git push -u origin main" -ForegroundColor White
    Write-Host "4. Verify upload and configure repository settings" -ForegroundColor White
} else {
    Write-Host "⚠️  WARNING: Missing critical files!" -ForegroundColor Red
    Write-Host "Missing files:" -ForegroundColor Red
    foreach ($file in $missingFiles) {
        Write-Host "  - $file" -ForegroundColor Red
    }
    Write-Host ""
    Write-Host "Please ensure all required files are present before uploading to GitHub." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "📊 Repository Metrics:" -ForegroundColor Cyan
Write-Host "  • Files verified: $($presentFiles.Count)" -ForegroundColor White
Write-Host "  • Total files: $totalFileCount" -ForegroundColor White
Write-Host "  • Lines of code: $totalLines" -ForegroundColor White
Write-Host "  • Missing files: $($missingFiles.Count)" -ForegroundColor White

Write-Host ""
Write-Host "🦊 EA Strategy Fox Repository Verification Complete!" -ForegroundColor Cyan

# Return exit code based on verification result
if ($missingFiles.Count -eq 0) {
    exit 0  # Success
} else {
    exit 1  # Missing files
}

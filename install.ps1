#Requires -Version 5.1
<#
.SYNOPSIS
    EA Strategy Fox Installation Script
    
.DESCRIPTION
    Automated installation script for EA Strategy Fox Expert Advisor.
    This script handles the complete installation process including:
    - System requirements validation
    - File deployment
    - Configuration setup
    - Verification procedures
    
.PARAMETER InstallPath
    Custom installation path for MetaTrader 5 (optional)
    
.PARAMETER CreateBackup
    Create backup of existing files before installation (default: true)
    
.PARAMETER ConfigProfile
    Configuration profile to apply (conservative, moderate, aggressive)
    
.PARAMETER Silent
    Run installation in silent mode with minimal output
    
.EXAMPLE
    .\install.ps1
    Standard installation with default settings
    
.EXAMPLE
    .\install.ps1 -ConfigProfile "conservative" -CreateBackup $true
    Install with conservative configuration and backup
    
.EXAMPLE
    .\install.ps1 -InstallPath "D:\MT5" -Silent
    Install to custom path in silent mode
    
.NOTES
    Author: EA Strategy Fox Development Team
    Version: 1.0.0
    Requires: PowerShell 5.1+, Administrator privileges
#>

param(
    [string]$InstallPath = "",
    [bool]$CreateBackup = $true,
    [ValidateSet("conservative", "moderate", "aggressive", "custom")]
    [string]$ConfigProfile = "moderate",
    [switch]$Silent = $false
)

# Script configuration
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

# Installation constants
$SCRIPT_VERSION = "1.0.0"
$EA_NAME = "EA_STRATEGY_FOX"
$REQUIRED_FILES = @(
    "EA_STRATEGY_FOX.ex5",
    "BasicSettings.mqh",
    "EntryFilters.mqh",
    "ExitManager.mqh",
    "RiskManager.mqh",
    "PositionSizing.mqh",
    "TechnicalIndicators.mqh",
    "TradeExecution.mqh",
    "AdvancedFeatures.mqh",
    "TestingFramework.mqh",
    "BacktestingEngine.mqh",
    "QualityAssurance.mqh"
)

# Color output functions
function Write-ColorOutput {
    param(
        [string]$Message,
        [string]$Color = "White"
    )
    if (-not $Silent) {
        Write-Host $Message -ForegroundColor $Color
    }
}

function Write-Success { param([string]$Message) Write-ColorOutput $Message "Green" }
function Write-Warning { param([string]$Message) Write-ColorOutput $Message "Yellow" }
function Write-Error { param([string]$Message) Write-ColorOutput $Message "Red" }
function Write-Info { param([string]$Message) Write-ColorOutput $Message "Cyan" }

# Header
function Show-Header {
    if (-not $Silent) {
        Clear-Host
        Write-ColorOutput "╔══════════════════════════════════════════════════════════════╗" "Cyan"
        Write-ColorOutput "║                    EA Strategy Fox                           ║" "Cyan"
        Write-ColorOutput "║                 Installation Script v$SCRIPT_VERSION                ║" "Cyan"
        Write-ColorOutput "║              Professional Trading Expert Advisor             ║" "Cyan"
        Write-ColorOutput "╚══════════════════════════════════════════════════════════════╝" "Cyan"
        Write-ColorOutput ""
    }
}

# System requirements check
function Test-SystemRequirements {
    Write-Info "Checking system requirements..."
    
    $requirements = @{
        "PowerShell Version" = $PSVersionTable.PSVersion.Major -ge 5
        "Operating System" = $env:OS -eq "Windows_NT"
        "Administrator Rights" = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")
        "Available Disk Space" = (Get-WmiObject -Class Win32_LogicalDisk -Filter "DeviceID='C:'").FreeSpace -gt 1GB
    }
    
    $allPassed = $true
    foreach ($requirement in $requirements.GetEnumerator()) {
        if ($requirement.Value) {
            Write-Success "  ✓ $($requirement.Key)"
        } else {
            Write-Error "  ✗ $($requirement.Key)"
            $allPassed = $false
        }
    }
    
    if (-not $allPassed) {
        throw "System requirements not met. Please resolve the issues above and try again."
    }
    
    Write-Success "System requirements check passed."
    return $true
}

# Find MetaTrader 5 installation
function Find-MetaTrader5Path {
    Write-Info "Locating MetaTrader 5 installation..."
    
    $commonPaths = @(
        "C:\Program Files\MetaTrader 5",
        "C:\Program Files (x86)\MetaTrader 5",
        "D:\MetaTrader 5",
        "C:\Users\$env:USERNAME\AppData\Roaming\MetaQuotes\Terminal"
    )
    
    if ($InstallPath -ne "") {
        $commonPaths = @($InstallPath) + $commonPaths
    }
    
    foreach ($path in $commonPaths) {
        $terminalPath = Join-Path $path "terminal64.exe"
        if (Test-Path $terminalPath) {
            Write-Success "  Found MetaTrader 5 at: $path"
            return $path
        }
    }
    
    # Search registry
    try {
        $regPath = Get-ItemProperty -Path "HKLM:\SOFTWARE\MetaQuotes\MetaTrader 5" -Name "Path" -ErrorAction SilentlyContinue
        if ($regPath -and (Test-Path $regPath.Path)) {
            Write-Success "  Found MetaTrader 5 via registry: $($regPath.Path)"
            return $regPath.Path
        }
    } catch {
        # Registry search failed, continue
    }
    
    throw "MetaTrader 5 installation not found. Please install MetaTrader 5 first or specify the correct path."
}

# Validate installation files
function Test-InstallationFiles {
    Write-Info "Validating installation files..."
    
    $missingFiles = @()
    foreach ($file in $REQUIRED_FILES) {
        if (-not (Test-Path $file)) {
            $missingFiles += $file
        }
    }
    
    if ($missingFiles.Count -gt 0) {
        Write-Error "Missing required files:"
        foreach ($file in $missingFiles) {
            Write-Error "  - $file"
        }
        throw "Installation files incomplete. Please ensure all files are present."
    }
    
    Write-Success "All required files present."
    return $true
}

# Create backup
function New-InstallationBackup {
    param([string]$MT5Path)
    
    if (-not $CreateBackup) {
        return $null
    }
    
    Write-Info "Creating backup of existing files..."
    
    $backupPath = "C:\EA_Strategy_Fox_Backup_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
    New-Item -ItemType Directory -Path $backupPath -Force | Out-Null
    
    $expertsPath = Join-Path $MT5Path "MQL5\Experts"
    $includePath = Join-Path $MT5Path "MQL5\Include"
    
    # Backup existing EA file
    $existingEA = Join-Path $expertsPath "$EA_NAME.ex5"
    if (Test-Path $existingEA) {
        Copy-Item $existingEA $backupPath -Force
        Write-Success "  Backed up existing EA file"
    }
    
    # Backup existing include files
    foreach ($file in $REQUIRED_FILES) {
        if ($file.EndsWith(".mqh")) {
            $existingFile = Join-Path $includePath $file
            if (Test-Path $existingFile) {
                Copy-Item $existingFile $backupPath -Force
            }
        }
    }
    
    Write-Success "Backup created at: $backupPath"
    return $backupPath
}

# Install EA files
function Install-EAFiles {
    param([string]$MT5Path)
    
    Write-Info "Installing EA Strategy Fox files..."
    
    $expertsPath = Join-Path $MT5Path "MQL5\Experts"
    $includePath = Join-Path $MT5Path "MQL5\Include"
    
    # Ensure directories exist
    if (-not (Test-Path $expertsPath)) {
        New-Item -ItemType Directory -Path $expertsPath -Force | Out-Null
    }
    if (-not (Test-Path $includePath)) {
        New-Item -ItemType Directory -Path $includePath -Force | Out-Null
    }
    
    # Copy EA file
    $eaFile = "$EA_NAME.ex5"
    if (Test-Path $eaFile) {
        Copy-Item $eaFile $expertsPath -Force
        Write-Success "  Installed: $eaFile"
    }
    
    # Copy include files
    foreach ($file in $REQUIRED_FILES) {
        if ($file.EndsWith(".mqh") -and (Test-Path $file)) {
            Copy-Item $file $includePath -Force
            Write-Success "  Installed: $file"
        }
    }
    
    Write-Success "EA files installation completed."
}

# Setup configuration
function Set-EAConfiguration {
    param([string]$MT5Path)
    
    Write-Info "Setting up EA configuration..."
    
    # Create configuration directory
    $configPath = "$env:APPDATA\MetaQuotes\Terminal\Common\Files\EA_Strategy_Fox"
    if (-not (Test-Path $configPath)) {
        New-Item -ItemType Directory -Path $configPath -Force | Out-Null
    }
    
    # Create subdirectories
    $subDirs = @("config", "logs", "reports", "backups")
    foreach ($dir in $subDirs) {
        $fullPath = Join-Path $configPath $dir
        if (-not (Test-Path $fullPath)) {
            New-Item -ItemType Directory -Path $fullPath -Force | Out-Null
        }
    }
    
    # Copy configuration templates
    if (Test-Path "config") {
        Copy-Item "config\*" "$configPath\config\" -Recurse -Force
        Write-Success "  Configuration templates installed"
    }
    
    # Apply selected configuration profile
    $profileFile = "$configPath\config\risk_profiles\$ConfigProfile.ini"
    if (Test-Path $profileFile) {
        Copy-Item $profileFile "$configPath\current_config.ini" -Force
        Write-Success "  Applied configuration profile: $ConfigProfile"
    }
    
    Write-Success "Configuration setup completed."
    return $configPath
}

# Create desktop shortcut
function New-DesktopShortcut {
    param([string]$MT5Path)
    
    Write-Info "Creating desktop shortcut..."
    
    try {
        $WshShell = New-Object -comObject WScript.Shell
        $Shortcut = $WshShell.CreateShortcut("$env:USERPROFILE\Desktop\EA Strategy Fox.lnk")
        $Shortcut.TargetPath = Join-Path $MT5Path "terminal64.exe"
        $Shortcut.WorkingDirectory = $MT5Path
        $Shortcut.Description = "EA Strategy Fox - Professional Trading Expert Advisor"
        $Shortcut.Save()
        
        Write-Success "Desktop shortcut created."
    } catch {
        Write-Warning "Could not create desktop shortcut: $($_.Exception.Message)"
    }
}

# Verify installation
function Test-Installation {
    param([string]$MT5Path)
    
    Write-Info "Verifying installation..."
    
    $expertsPath = Join-Path $MT5Path "MQL5\Experts"
    $includePath = Join-Path $MT5Path "MQL5\Include"
    
    # Check EA file
    $eaFile = Join-Path $expertsPath "$EA_NAME.ex5"
    if (Test-Path $eaFile) {
        $fileInfo = Get-Item $eaFile
        Write-Success "  ✓ EA file installed ($($fileInfo.Length) bytes)"
    } else {
        Write-Error "  ✗ EA file missing"
        return $false
    }
    
    # Check include files
    $installedIncludes = 0
    foreach ($file in $REQUIRED_FILES) {
        if ($file.EndsWith(".mqh")) {
            $fullPath = Join-Path $includePath $file
            if (Test-Path $fullPath) {
                $installedIncludes++
            }
        }
    }
    
    $totalIncludes = ($REQUIRED_FILES | Where-Object { $_.EndsWith(".mqh") }).Count
    Write-Success "  ✓ Include files installed ($installedIncludes/$totalIncludes)"
    
    # Check configuration
    $configPath = "$env:APPDATA\MetaQuotes\Terminal\Common\Files\EA_Strategy_Fox"
    if (Test-Path $configPath) {
        Write-Success "  ✓ Configuration directory created"
    } else {
        Write-Warning "  ! Configuration directory not found"
    }
    
    Write-Success "Installation verification completed."
    return $true
}

# Show post-installation instructions
function Show-PostInstallInstructions {
    param([string]$MT5Path, [string]$ConfigPath, [string]$BackupPath)
    
    if ($Silent) { return }
    
    Write-ColorOutput ""
    Write-ColorOutput "╔══════════════════════════════════════════════════════════════╗" "Green"
    Write-ColorOutput "║                 Installation Completed!                     ║" "Green"
    Write-ColorOutput "╚══════════════════════════════════════════════════════════════╝" "Green"
    Write-ColorOutput ""
    
    Write-Info "Installation Summary:"
    Write-ColorOutput "  • EA Location: $(Join-Path $MT5Path "MQL5\Experts\$EA_NAME.ex5")" "White"
    Write-ColorOutput "  • Configuration: $ConfigPath" "White"
    Write-ColorOutput "  • Profile Applied: $ConfigProfile" "White"
    if ($BackupPath) {
        Write-ColorOutput "  • Backup Location: $BackupPath" "White"
    }
    
    Write-ColorOutput ""
    Write-Info "Next Steps:"
    Write-ColorOutput "  1. Start MetaTrader 5" "Yellow"
    Write-ColorOutput "  2. Open a chart for your desired trading pair" "Yellow"
    Write-ColorOutput "  3. Drag 'EA_STRATEGY_FOX' from Navigator to the chart" "Yellow"
    Write-ColorOutput "  4. Configure parameters in the EA settings dialog" "Yellow"
    Write-ColorOutput "  5. Enable 'Allow live trading' if trading on live account" "Yellow"
    Write-ColorOutput "  6. Click 'OK' to start the EA" "Yellow"
    
    Write-ColorOutput ""
    Write-Info "Important Notes:"
    Write-ColorOutput "  • Always test on demo account first" "Red"
    Write-ColorOutput "  • Review risk management settings carefully" "Red"
    Write-ColorOutput "  • Monitor EA performance regularly" "Red"
    Write-ColorOutput "  • Keep backups of your configuration" "Red"
    
    Write-ColorOutput ""
    Write-Info "Documentation:"
    Write-ColorOutput "  • User Manual: docs\USER_MANUAL.md" "Cyan"
    Write-ColorOutput "  • Parameter Guide: docs\PARAMETER_GUIDE.md" "Cyan"
    Write-ColorOutput "  • Troubleshooting: docs\TROUBLESHOOTING.md" "Cyan"
    
    Write-ColorOutput ""
    Write-Success "Thank you for choosing EA Strategy Fox!"
}

# Main installation function
function Start-Installation {
    try {
        Show-Header
        
        Write-Info "Starting EA Strategy Fox installation..."
        Write-ColorOutput ""
        
        # System checks
        Test-SystemRequirements
        Test-InstallationFiles
        
        # Find MetaTrader 5
        $mt5Path = Find-MetaTrader5Path
        
        # Create backup
        $backupPath = New-InstallationBackup -MT5Path $mt5Path
        
        # Install files
        Install-EAFiles -MT5Path $mt5Path
        
        # Setup configuration
        $configPath = Set-EAConfiguration -MT5Path $mt5Path
        
        # Create shortcut
        New-DesktopShortcut -MT5Path $mt5Path
        
        # Verify installation
        if (-not (Test-Installation -MT5Path $mt5Path)) {
            throw "Installation verification failed"
        }
        
        # Show completion message
        Show-PostInstallInstructions -MT5Path $mt5Path -ConfigPath $configPath -BackupPath $backupPath
        
        return $true
        
    } catch {
        Write-Error ""
        Write-Error "Installation failed: $($_.Exception.Message)"
        Write-Error ""
        Write-Error "Please check the error message above and try again."
        Write-Error "If the problem persists, contact support with the error details."
        return $false
    }
}

# Script entry point
if ($MyInvocation.InvocationName -ne '.') {
    $result = Start-Installation
    if (-not $result) {
        exit 1
    }
}

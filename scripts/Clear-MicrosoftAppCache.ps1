<#
.SYNOPSIS
    Clears cache for all Microsoft applications (Teams, Outlook, Office Suite, Power Platform).
.DESCRIPTION
    Stops running Microsoft processes and removes their cached data from AppData folders.
    Covers: Teams, Outlook (classic & new), OneNote, Word, Excel, PowerPoint, Power BI, Power Automate.
.NOTES
    Requires administrative privileges. Run as Administrator for best results.
    Safe to run repeatedly - handles missing paths gracefully.
#>

param(
    [switch]$SkipTeams,
    [switch]$SkipOutlook,
    [switch]$SkipOneNote,
    [switch]$SkipWord,
    [switch]$SkipExcel,
    [switch]$SkipPowerPoint,
    [switch]$SkipPowerBI,
    [switch]$SkipPowerAutomate,
    [switch]$SkipTemp
)

# ============================================
# PREREQUISITE CHECK & INITIALIZATION
# ============================================

# 1. REQUIRE ADMIN PRIVILEGES
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "⚠️  This script requires Administrator privileges!" -ForegroundColor Red
    Write-Host "Please run PowerShell as Administrator and try again.`n" -ForegroundColor Yellow
    exit
}

# 2. SET ERROR HANDLING
$ErrorActionPreference = "SilentlyContinue"
$ProgressPreference = "SilentlyContinue"

# 3. VERIFY USER INTENT
Write-Host "`n" + ("═" * 50) -ForegroundColor Magenta
Write-Host "🔄 MICROSOFT CACHE CLEANER" -ForegroundColor Magenta
Write-Host ("═" * 50) -ForegroundColor Magenta
Write-Host "`nThis will close Microsoft applications and clear their cache files.`n" -ForegroundColor Yellow
$Confirm = Read-Host "Continue? (Y/N)"
if ($Confirm -ne "Y" -and $Confirm -ne "y") {
    Write-Host "Operation cancelled.`n" -ForegroundColor Gray
    exit
}

# 4. TIMESTAMP LOG
$LogFile = "$env:TEMP\CacheClean_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"
Add-Content -Path $LogFile -Value "=== Cache Cleanup Started: $(Get-Date) ===" -ErrorAction SilentlyContinue

Write-Host "`n⏱️  Starting cleanup process...`n" -ForegroundColor Cyan

# ============================================
# COLOR & OUTPUT HELPERS
# ============================================

function Write-Step { Write-Host "→ $args" -ForegroundColor Cyan }
function Write-Success { Write-Host "✓ $args" -ForegroundColor Green }
function Write-Error { Write-Host "✗ $args" -ForegroundColor Red }
function Write-Info { Write-Host "  $args" -ForegroundColor Gray }

# ============================================
# DEFINE CACHE TARGETS
# ============================================

$CacheTargets = @()

# MICROSOFT TEAMS
if (-not $SkipTeams) {
    $CacheTargets += @{
        Name       = "Microsoft Teams"
        Processes  = @("Teams", "msteams")
        Paths      = @(
            "$env:LOCALAPPDATA\Microsoft\Teams\Cache",
            "$env:LOCALAPPDATA\Microsoft\Teams\Code Cache",
            "$env:LOCALAPPDATA\Microsoft\Teams\Blob Storage",
            "$env:APPDATA\Microsoft\Teams\cache",
            "$env:LOCALAPPDATA\Packages\MSTeams_8wekyb3d8bbwe\LocalCache"
        )
    }
}

# OUTLOOK (Classic)
if (-not $SkipOutlook) {
    $CacheTargets += @{
        Name       = "Outlook (Classic)"
        Processes  = @("OUTLOOK")
        Paths      = @(
            "$env:LOCALAPPDATA\Microsoft\Outlook",
            "$env:LOCALAPPDATA\Microsoft\Windows\INetCache",
            "$env:APPDATA\Microsoft\Outlook"
        )
    }
}

# OUTLOOK (New UWP)
if (-not $SkipOutlook) {
    $CacheTargets += @{
        Name       = "Outlook (New UWP)"
        Processes  = @("outlook")
        Paths      = @(
            "$env:LOCALAPPDATA\Packages\Microsoft.Outlook_8wekyb3d8bbwe\LocalCache",
            "$env:LOCALAPPDATA\Packages\Microsoft.Outlook_8wekyb3d8bbwe\RoamingState",
            "$env:LOCALAPPDATA\Packages\Microsoft.Outlook_8wekyb3d8bbwe\AC\INetCache"
        )
    }
}

# ONENOTE
if (-not $SkipOneNote) {
    $CacheTargets += @{
        Name       = "OneNote"
        Processes  = @("ONENOTE", "ONENOTEM")
        Paths      = @(
            "$env:LOCALAPPDATA\Microsoft\OneNote\16.0\Cache",
            "$env:LOCALAPPDATA\Microsoft\OneNote\Cache",
            "$env:APPDATA\Microsoft\OneNote\16.0",
            "$env:LOCALAPPDATA\Microsoft\Office\16.0"
        )
    }
}

# WORD
if (-not $SkipWord) {
    $CacheTargets += @{
        Name       = "Microsoft Word"
        Processes  = @("WINWORD")
        Paths      = @(
            "$env:LOCALAPPDATA\Microsoft\Office\16.0\OfficeFileCache",
            "$env:LOCALAPPDATA\Microsoft\Windows\INetCache\Content.Word",
            "$env:APPDATA\Microsoft\Office\16.0\StartupCache"
        )
    }
}

# EXCEL
if (-not $SkipExcel) {
    $CacheTargets += @{
        Name       = "Microsoft Excel"
        Processes  = @("EXCEL")
        Paths      = @(
            "$env:LOCALAPPDATA\Microsoft\Office\16.0\OfficeFileCache",
            "$env:LOCALAPPDATA\Microsoft\Windows\INetCache\Content.Excel",
            "$env:APPDATA\Microsoft\Office\16.0\StartupCache"
        )
    }
}

# POWERPOINT
if (-not $SkipPowerPoint) {
    $CacheTargets += @{
        Name       = "Microsoft PowerPoint"
        Processes  = @("POWERPNT")
        Paths      = @(
            "$env:LOCALAPPDATA\Microsoft\Office\16.0\OfficeFileCache",
            "$env:LOCALAPPDATA\Microsoft\Windows\INetCache\Content.PowerPoint",
            "$env:APPDATA\Microsoft\Office\16.0\StartupCache"
        )
    }
}

# POWER BI
if (-not $SkipPowerBI) {
    $CacheTargets += @{
        Name       = "Power BI Desktop"
        Processes  = @("PBIDesktop", "mspbi")
        Paths      = @(
            "$env:LOCALAPPDATA\Microsoft\Power BI Desktop\Cache",
            "$env:LOCALAPPDATA\Microsoft\Power BI Desktop\ExtensionInstall",
            "$env:APPDATA\Microsoft\Power BI Desktop"
        )
    }
}

# POWER AUTOMATE
if (-not $SkipPowerAutomate) {
    $CacheTargets += @{
        Name       = "Power Automate (Desktop)"
        Processes  = @("PAD", "RoboticsProcess", "PowerAutomateDesktop")
        Paths      = @(
            "$env:LOCALAPPDATA\Microsoft\RPA\Cache",
            "$env:LOCALAPPDATA\Microsoft\Power Automate\Cache",
            "$env:APPDATA\Microsoft\Power Automate"
        )
    }
}

# WINDOWS TEMP
if (-not $SkipTemp) {
    $CacheTargets += @{
        Name       = "Windows Temp Files"
        Processes  = $null
        Paths      = @("$env:LOCALAPPDATA\Temp")
    }
}

# ============================================
# EXECUTION
# ============================================

$SuccessCount = 0
$FailureCount = 0
$SkippedCount = 0

foreach ($Target in $CacheTargets) {
    Write-Host ("─" * 50) -ForegroundColor Cyan
    Write-Step $Target.Name
    
    # Kill running processes
    if ($Target.Processes) {
        foreach ($Process in $Target.Processes) {
            $Running = Get-Process -Name $Process -ErrorAction SilentlyContinue
            if ($Running) {
                Write-Info "Stopping process: $Process"
                Stop-Process -Name $Process -Force -ErrorAction SilentlyContinue | Out-Null
                Start-Sleep -Milliseconds 300
            }
        }
    }
    
    # Clear cache paths
    $PathCleared = $false
    foreach ($Path in $Target.Paths) {
        if (Test-Path -Path $Path) {
            Write-Info "Clearing: $Path"
            try {
                Get-ChildItem -Path $Path -Recurse -Force -ErrorAction SilentlyContinue | 
                    Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
                
                Write-Success "Cleared"
                $PathCleared = $true
                $SuccessCount++
                Add-Content -Path $LogFile -Value "✓ Cleared: $Path" -ErrorAction SilentlyContinue
            }
            catch {
                Write-Error "Some files locked (process may still be running)"
                $FailureCount++
                Add-Content -Path $LogFile -Value "✗ Failed to clear: $Path" -ErrorAction SilentlyContinue
            }
        }
        else {
            Write-Info "Path not found (already clean)"
            $SkippedCount++
        }
    }
}

# ============================================
# SUMMARY
# ============================================

Write-Host "`n" + ("═" * 50) -ForegroundColor Cyan
Write-Host "`n╔════════════════════════════════════════════════╗" -ForegroundColor Magenta
Write-Host "║              CLEANUP COMPLETE                 ║" -ForegroundColor Magenta
Write-Host "╚════════════════════════════════════════════════╝`n" -ForegroundColor Magenta

Write-Success "Successfully cleared: $SuccessCount cache target(s)"
if ($SkippedCount -gt 0) {
    Write-Info "Skipped (not found): $SkippedCount path(s)"
}
if ($FailureCount -gt 0) {
    Write-Error "Partial failures: $FailureCount (files may still be in use)"
    Write-Info "→ Close the application and try again if needed"
}

Write-Host "`n💡 TIP: Restart Microsoft applications to load fresh cache.`n" -ForegroundColor Yellow
Write-Host "📋 Log file: $LogFile`n" -ForegroundColor Gray

Add-Content -Path $LogFile -Value "=== Cache Cleanup Completed: $(Get-Date) ===" -ErrorAction SilentlyContinue

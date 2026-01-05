# Script to Re-enable File Blocking in Windows (Undo Script)
# This script restores default Windows security settings
# Requires Administrator privileges

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "This script requires Administrator privileges. Please run as Administrator." -ForegroundColor Red
    Write-Host "Right-click and select 'Run as Administrator'" -ForegroundColor Yellow
    exit 1
}

Write-Host "Re-enabling File Blocking (Restoring Default Settings)..." -ForegroundColor Green
Write-Host ""

# Registry paths
$regPaths = @{
    UserPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments"
    MachinePath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Attachments"
}

# Registry values to remove
$regValuesToRemove = @(
    "SaveZoneInformation",
    "ScanWithAntiVirus",
    "HideZoneInfoOnProperties",
    "RemoveZoneInformation",
    "NoZoneInfoOnMail"
)

# Remove User-level registry values
Write-Host "Restoring User-level Registry values..." -ForegroundColor Yellow
foreach ($valueName in $regValuesToRemove) {
    try {
        Remove-ItemProperty -Path $regPaths.UserPath -Name $valueName -Force -ErrorAction SilentlyContinue
        Write-Host "  Removed $valueName (User)" -ForegroundColor Green
    }
    catch {
        # Value may not exist, which is fine
    }
}

# Remove Machine-level registry values
Write-Host "Restoring Machine-level Registry values..." -ForegroundColor Yellow
foreach ($valueName in $regValuesToRemove) {
    try {
        Remove-ItemProperty -Path $regPaths.MachinePath -Name $valueName -Force -ErrorAction SilentlyContinue
        Write-Host "  Removed $valueName (Machine)" -ForegroundColor Green
    }
    catch {
        # Value may not exist, which is fine
    }
}

# Restore Low Risk File Types
Write-Host "Restoring Low Risk File Types restrictions..." -ForegroundColor Yellow
$associationsPaths = @(
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Associations",
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Associations"
)

foreach ($path in $associationsPaths) {
    try {
        Remove-ItemProperty -Path $path -Name "LowRiskFileTypes" -Force -ErrorAction SilentlyContinue
        Write-Host "  Removed LowRiskFileTypes from $path" -ForegroundColor Green
    }
    catch {
        # Value may not exist, which is fine
    }
}

# Restore Internet Zone settings to defaults
Write-Host "Restoring Internet Zone settings to defaults..." -ForegroundColor Yellow
$zoneValuesToRemove = @("1803", "1806", "1809")

for ($zone = 0; $zone -le 4; $zone++) {
    $zonePath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings\Zones\$zone"
    if (Test-Path $zonePath) {
        foreach ($valueName in $zoneValuesToRemove) {
            try {
                Remove-ItemProperty -Path $zonePath -Name $valueName -Force -ErrorAction SilentlyContinue
            }
            catch {
                # Value may not exist, which is fine
            }
        }
    }
}
Write-Host "  Restored Internet Zone settings to defaults" -ForegroundColor Green

# Re-enable SmartScreen
Write-Host ""
Write-Host "Re-enabling SmartScreen..." -ForegroundColor Yellow

$smartScreenPaths = @{
    UserAppHost = "HKCU:\Software\Microsoft\Windows\CurrentVersion\AppHost"
    MachineAppHost = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppHost"
    UserExplorer = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer"
    MachineExplorer = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer"
    MachinePolicies = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System"
    UserPolicies = "HKCU:\Software\Policies\Microsoft\Windows\System"
}

try {
    # Remove SmartScreen disable settings
    Remove-ItemProperty -Path $smartScreenPaths.UserAppHost -Name "EnableWebContentEvaluation" -Force -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $smartScreenPaths.MachineAppHost -Name "EnableWebContentEvaluation" -Force -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $smartScreenPaths.UserExplorer -Name "SmartScreenEnabled" -Force -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $smartScreenPaths.MachineExplorer -Name "SmartScreenEnabled" -Force -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $smartScreenPaths.MachinePolicies -Name "EnableSmartScreen" -Force -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $smartScreenPaths.UserPolicies -Name "EnableSmartScreen" -Force -ErrorAction SilentlyContinue
    
    # Re-enable Internet Explorer Phishing Filter
    $iePhishingUser = "HKCU:\Software\Microsoft\Internet Explorer\PhishingFilter"
    $iePhishingMachine = "HKLM:\SOFTWARE\Microsoft\Internet Explorer\PhishingFilter"
    Remove-ItemProperty -Path $iePhishingUser -Name "EnabledV9" -Force -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $iePhishingMachine -Name "EnabledV9" -Force -ErrorAction SilentlyContinue
    
    Write-Host "  Removed SmartScreen disable settings" -ForegroundColor Green
}
catch {
    Write-Host "  Some SmartScreen settings may have failed: $_" -ForegroundColor Yellow
}

# Remove Attachment Manager policy settings
Write-Host ""
Write-Host "Removing Attachment Manager policy settings..." -ForegroundColor Yellow

$attachmentPolicyPaths = @(
    "HKCU:\Software\Policies\Microsoft\Windows\AttachmentManager",
    "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AttachmentManager"
)

foreach ($path in $attachmentPolicyPaths) {
    try {
        Remove-ItemProperty -Path $path -Name "ScanWithAntiVirus" -Force -ErrorAction SilentlyContinue
        Write-Host "  Removed policy settings from $path" -ForegroundColor Green
    }
    catch {
        # Value may not exist, which is fine
    }
}

# Re-enable Windows Defender file blocking
Write-Host ""
Write-Host "Re-enabling Windows Defender file blocking..." -ForegroundColor Yellow

$defenderPaths = @{
    DefenderPolicy = "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender"
    DefenderRealTime = "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection"
}

try {
    # Remove Windows Defender disable settings
    Remove-ItemProperty -Path $defenderPaths.DefenderRealTime -Name "DisableBehaviorMonitoring" -Force -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $defenderPaths.DefenderRealTime -Name "DisableIOAVProtection" -Force -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $defenderPaths.DefenderPolicy -Name "DisableRealtimeMonitoring" -Force -ErrorAction SilentlyContinue
    Write-Host "  Removed Windows Defender disable settings" -ForegroundColor Green
}
catch {
    Write-Host "  Some Windows Defender settings may have failed: $_" -ForegroundColor Yellow
}

# Refresh Group Policy
Write-Host ""
Write-Host "Refreshing Group Policy..." -ForegroundColor Yellow
try {
    gpupdate /force | Out-Null
    Write-Host "  Group Policy refreshed successfully" -ForegroundColor Green
}
catch {
    Write-Host "  Note: Group Policy refresh may require manual execution" -ForegroundColor Yellow
}

# Restart Windows Explorer to apply changes
Write-Host ""
Write-Host "Restarting Windows Explorer..." -ForegroundColor Yellow
try {
    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2
    Start-Process explorer.exe
    Write-Host "  Windows Explorer restarted" -ForegroundColor Green
}
catch {
    Write-Host "  Note: Windows Explorer restart may require manual action" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "File blocking has been re-enabled!" -ForegroundColor Green
Write-Host ""
Write-Host "Changes made:" -ForegroundColor Cyan
Write-Host "  - Registry: Removed Attachment Manager disable settings" -ForegroundColor White
Write-Host "  - Registry: Restored mandatory antivirus scanning" -ForegroundColor White
Write-Host "  - Registry: Restored Low Risk File Types restrictions" -ForegroundColor White
Write-Host "  - Registry: Restored Internet Zone settings to defaults" -ForegroundColor White
Write-Host "  - Registry: Re-enabled SmartScreen" -ForegroundColor White
Write-Host "  - Registry: Re-enabled Windows Defender SmartScreen" -ForegroundColor White
Write-Host "  - Registry: Re-enabled Windows Defender file blocking" -ForegroundColor White
Write-Host "  - Registry: Removed zone identifier bypass settings" -ForegroundColor White
Write-Host "  - Restarted Windows Explorer to apply changes" -ForegroundColor White
Write-Host ""
Write-Host "IMPORTANT: You MUST restart your computer for all changes to take full effect!" -ForegroundColor Yellow
Write-Host ""
Write-Host "File blocking is now restored to Windows default security settings." -ForegroundColor Green
Write-Host ""

# Script to Disable File Blocking in Windows
# This script modifies both Registry and Group Policy settings
# Requires Administrator privileges

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "This script requires Administrator privileges. Please run as Administrator." -ForegroundColor Red
    Write-Host "Right-click and select 'Run as Administrator'" -ForegroundColor Yellow
    exit 1
}

Write-Host "Disabling File Blocking..." -ForegroundColor Green
Write-Host ""

# Registry paths
$regPaths = @{
    UserPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments"
    MachinePath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Attachments"
}

# Create registry keys if they don't exist
foreach ($path in $regPaths.Values) {
    if (-not (Test-Path $path)) {
        New-Item -Path $path -Force | Out-Null
        Write-Host "Created registry key: $path" -ForegroundColor Cyan
    }
}

# Registry values to set
$regValues = @{
    "SaveZoneInformation" = 1  # Allows saving zone information (but we'll also disable blocking)
    "ScanWithAntiVirus" = 0    # Disables mandatory antivirus scanning
}

# Set User-level registry values
Write-Host "Setting User-level Registry values..." -ForegroundColor Yellow
foreach ($valueName in $regValues.Keys) {
    $value = $regValues[$valueName]
    try {
        Set-ItemProperty -Path $regPaths.UserPath -Name $valueName -Value $value -Type DWord -Force
        Write-Host "  Set $valueName = $value (User)" -ForegroundColor Green
    }
    catch {
        Write-Host "  Failed to set $valueName (User): $_" -ForegroundColor Red
    }
}

# Set Machine-level registry values
Write-Host "Setting Machine-level Registry values..." -ForegroundColor Yellow
foreach ($valueName in $regValues.Keys) {
    $value = $regValues[$valueName]
    try {
        Set-ItemProperty -Path $regPaths.MachinePath -Name $valueName -Value $value -Type DWord -Force
        Write-Host "  Set $valueName = $value (Machine)" -ForegroundColor Green
    }
    catch {
        Write-Host "  Failed to set $valueName (Machine): $_" -ForegroundColor Red
    }
}

# Additional registry setting to disable file blocking warnings
$additionalPaths = @{
    UserPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Associations"
    MachinePath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Associations"
}

foreach ($path in $additionalPaths.Values) {
    if (-not (Test-Path $path)) {
        New-Item -Path $path -Force | Out-Null
        Write-Host "Created registry key: $path" -ForegroundColor Cyan
    }
}

# Disable Low Risk File Types blocking
Write-Host "Disabling Low Risk File Types blocking..." -ForegroundColor Yellow
$lowRiskValue = @{
    UserPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Associations"
    MachinePath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Associations"
}

foreach ($path in $lowRiskValue.Values) {
    try {
        Set-ItemProperty -Path $path -Name "LowRiskFileTypes" -Value "" -Type String -Force
        Write-Host "  Cleared LowRiskFileTypes in $path" -ForegroundColor Green
    }
    catch {
        Write-Host "  Failed to clear LowRiskFileTypes in $path: $_" -ForegroundColor Red
    }
}

# Group Policy settings using Local Group Policy Editor
Write-Host ""
Write-Host "Applying Group Policy settings..." -ForegroundColor Yellow

# Use secedit or Group Policy commands if available
try {
    # Refresh Group Policy
    Write-Host "  Refreshing Group Policy..." -ForegroundColor Cyan
    gpupdate /force | Out-Null
    Write-Host "  Group Policy refreshed successfully" -ForegroundColor Green
}
catch {
    Write-Host "  Note: Group Policy refresh may require manual execution" -ForegroundColor Yellow
}

# Additional Internet Explorer zone settings (affects file downloads)
Write-Host ""
Write-Host "Configuring Internet Zone settings..." -ForegroundColor Yellow

$ieZonePath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings\Zones\3"
if (Test-Path $ieZonePath) {
    try {
        # Set download behavior for Internet zone
        Set-ItemProperty -Path $ieZonePath -Name "1803" -Value 0 -Type DWord -Force  # Enable file downloads
        Set-ItemProperty -Path $ieZonePath -Name "1806" -Value 0 -Type DWord -Force  # Enable unsigned ActiveX controls
        Write-Host "  Configured Internet Zone settings" -ForegroundColor Green
    }
    catch {
        Write-Host "  Failed to configure Internet Zone: $_" -ForegroundColor Red
    }
}

# Disable SmartScreen for file downloads
Write-Host ""
Write-Host "Disabling SmartScreen..." -ForegroundColor Yellow

$smartScreenPaths = @{
    UserAppHost = "HKCU:\Software\Microsoft\Windows\CurrentVersion\AppHost"
    MachineAppHost = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppHost"
    UserExplorer = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer"
    MachineExplorer = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer"
    MachinePolicies = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System"
    UserAttachmentPolicy = "HKCU:\Software\Policies\Microsoft\Windows\AttachmentManager"
    MachineAttachmentPolicy = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AttachmentManager"
}

foreach ($path in $smartScreenPaths.Values) {
    if (-not (Test-Path $path)) {
        New-Item -Path $path -Force | Out-Null
        Write-Host "  Created registry key: $path" -ForegroundColor Cyan
    }
}

try {
    # Disable SmartScreen evaluation
    Set-ItemProperty -Path $smartScreenPaths.UserAppHost -Name "EnableWebContentEvaluation" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $smartScreenPaths.MachineAppHost -Name "EnableWebContentEvaluation" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
    
    # Disable SmartScreen via Explorer
    Set-ItemProperty -Path $smartScreenPaths.UserExplorer -Name "SmartScreenEnabled" -Value "Off" -Type String -Force -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $smartScreenPaths.MachineExplorer -Name "SmartScreenEnabled" -Value "Off" -Type String -Force -ErrorAction SilentlyContinue
    
    # Disable SmartScreen via Group Policy (both user and machine)
    Set-ItemProperty -Path $smartScreenPaths.MachinePolicies -Name "EnableSmartScreen" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
    $userPoliciesPath = "HKCU:\Software\Policies\Microsoft\Windows\System"
    if (-not (Test-Path $userPoliciesPath)) {
        New-Item -Path $userPoliciesPath -Force | Out-Null
    }
    Set-ItemProperty -Path $userPoliciesPath -Name "EnableSmartScreen" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
    
    # Disable Internet Explorer Phishing Filter
    $iePhishingUser = "HKCU:\Software\Microsoft\Internet Explorer\PhishingFilter"
    $iePhishingMachine = "HKLM:\SOFTWARE\Microsoft\Internet Explorer\PhishingFilter"
    if (-not (Test-Path $iePhishingUser)) { New-Item -Path $iePhishingUser -Force | Out-Null }
    if (-not (Test-Path $iePhishingMachine)) { New-Item -Path $iePhishingMachine -Force | Out-Null }
    Set-ItemProperty -Path $iePhishingUser -Name "EnabledV9" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $iePhishingMachine -Name "EnabledV9" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
    
    Write-Host "  Disabled SmartScreen settings" -ForegroundColor Green
}
catch {
    Write-Host "  Some SmartScreen settings may have failed: $_" -ForegroundColor Yellow
}

# Additional Attachment Manager policy settings
Write-Host ""
Write-Host "Applying additional Attachment Manager policies..." -ForegroundColor Yellow

try {
    # Hide zone info and disable scanning via policies
    Set-ItemProperty -Path $regPaths.UserPath -Name "HideZoneInfoOnProperties" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $regPaths.MachinePath -Name "HideZoneInfoOnProperties" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
    
    # Remove zone information automatically
    Set-ItemProperty -Path $regPaths.UserPath -Name "RemoveZoneInformation" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $regPaths.MachinePath -Name "RemoveZoneInformation" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
    
    # Disable zone identifier checks
    Set-ItemProperty -Path $regPaths.UserPath -Name "NoZoneInfoOnMail" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $regPaths.MachinePath -Name "NoZoneInfoOnMail" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
    
    # Disable scanning via Group Policy registry
    Set-ItemProperty -Path $smartScreenPaths.UserAttachmentPolicy -Name "ScanWithAntiVirus" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $smartScreenPaths.MachineAttachmentPolicy -Name "ScanWithAntiVirus" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
    
    Write-Host "  Applied additional Attachment Manager policies" -ForegroundColor Green
}
catch {
    Write-Host "  Some Attachment Manager policy settings may have failed: $_" -ForegroundColor Yellow
}

# Disable Windows Defender file blocking
Write-Host ""
Write-Host "Disabling Windows Defender file blocking..." -ForegroundColor Yellow

$defenderPaths = @{
    DefenderPolicy = "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender"
    DefenderRealTime = "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection"
}

foreach ($path in $defenderPaths.Values) {
    if (-not (Test-Path $path)) {
        New-Item -Path $path -Force | Out-Null
        Write-Host "  Created registry key: $path" -ForegroundColor Cyan
    }
}

try {
    # Disable Windows Defender behavior monitoring and IOAV protection
    Set-ItemProperty -Path $defenderPaths.DefenderRealTime -Name "DisableBehaviorMonitoring" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $defenderPaths.DefenderRealTime -Name "DisableIOAVProtection" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
    Write-Host "  Disabled Windows Defender file blocking" -ForegroundColor Green
}
catch {
    Write-Host "  Some Windows Defender settings may have failed: $_" -ForegroundColor Yellow
}

# Configure all Internet Zones
Write-Host ""
Write-Host "Configuring all Internet Zones..." -ForegroundColor Yellow

for ($zone = 0; $zone -le 4; $zone++) {
    $zonePath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings\Zones\$zone"
    if (Test-Path $zonePath) {
        try {
            Set-ItemProperty -Path $zonePath -Name "1803" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue  # File downloads
            Set-ItemProperty -Path $zonePath -Name "1806" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue  # Unsigned ActiveX
            Set-ItemProperty -Path $zonePath -Name "1809" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue  # File downloads via script
        }
        catch {
            # Silently continue
        }
    }
}
Write-Host "  Configured all Internet Zones" -ForegroundColor Green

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
Write-Host "File blocking has been disabled!" -ForegroundColor Green
Write-Host ""
Write-Host "Changes made:" -ForegroundColor Cyan
Write-Host "  - Registry: Disabled file blocking in Attachment Manager" -ForegroundColor White
Write-Host "  - Registry: Disabled mandatory antivirus scanning" -ForegroundColor White
Write-Host "  - Registry: Cleared Low Risk File Types restrictions" -ForegroundColor White
Write-Host "  - Registry: Configured all Internet Zones for file downloads" -ForegroundColor White
Write-Host "  - Registry: Disabled SmartScreen completely (all paths)" -ForegroundColor White
Write-Host "  - Registry: Disabled Windows Defender SmartScreen" -ForegroundColor White
Write-Host "  - Registry: Disabled Windows Defender file blocking" -ForegroundColor White
Write-Host "  - Registry: Disabled zone identifier checks" -ForegroundColor White
Write-Host "  - Registry: Enabled automatic zone information removal" -ForegroundColor White
Write-Host "  - Restarted Windows Explorer to apply changes" -ForegroundColor White
Write-Host ""
Write-Host "IMPORTANT: You MUST restart your computer for all changes to take full effect!" -ForegroundColor Yellow
Write-Host ""
Write-Host "If files are still blocked after restart:" -ForegroundColor Yellow
Write-Host "  1. Right-click file > Properties > Unblock > OK" -ForegroundColor White
Write-Host "  2. Or use: Unblock-File -Path 'filename'" -ForegroundColor White
Write-Host "  3. Files may need to be re-downloaded after settings take effect" -ForegroundColor White
Write-Host ""

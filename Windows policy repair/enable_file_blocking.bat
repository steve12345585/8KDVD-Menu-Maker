@echo off
REM Script to Re-enable File Blocking in Windows (Undo Script)
REM This script restores default Windows security settings
REM Requires Administrator privileges

:: Check for administrator privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo This script requires Administrator privileges.
    echo Please right-click and select "Run as Administrator"
    pause
    exit /b 1
)

echo Re-enabling File Blocking (Restoring Default Settings)...
echo.

REM Restore User-level Attachment Manager settings
echo Restoring User-level Registry values...
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments" /v SaveZoneInformation /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments" /v ScanWithAntiVirus /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments" /v HideZoneInfoOnProperties /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments" /v RemoveZoneInformation /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments" /v NoZoneInfoOnMail /f >nul 2>&1
echo   Removed Attachment Manager settings (User)

REM Restore Machine-level Attachment Manager settings
echo Restoring Machine-level Registry values...
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Attachments" /v SaveZoneInformation /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Attachments" /v ScanWithAntiVirus /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Attachments" /v HideZoneInfoOnProperties /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Attachments" /v RemoveZoneInformation /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Attachments" /v NoZoneInfoOnMail /f >nul 2>&1
echo   Removed Attachment Manager settings (Machine)

REM Restore Low Risk File Types
echo Restoring Low Risk File Types restrictions...
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Associations" /v LowRiskFileTypes /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Associations" /v LowRiskFileTypes /f >nul 2>&1
echo   Removed Low Risk File Types restrictions

REM Restore Internet Zone settings to defaults
echo Restoring Internet Zone settings to defaults...
REM Zone 3 (Internet) - Default values: 1803=3 (prompt), 1806=0 (allow), 1809=0 (allow)
for /L %%i in (0,1,4) do (
    reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings\Zones\%%i" /v 1803 /f >nul 2>&1
    reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings\Zones\%%i" /v 1806 /f >nul 2>&1
    reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings\Zones\%%i" /v 1809 /f >nul 2>&1
)
echo   Restored Internet Zone settings to defaults

REM Re-enable SmartScreen
echo Re-enabling SmartScreen...
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\AppHost" /v EnableWebContentEvaluation /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\AppHost" /v EnableWebContentEvaluation /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer" /v SmartScreenEnabled /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v SmartScreenEnabled /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v EnableSmartScreen /f >nul 2>&1
reg delete "HKCU\Software\Policies\Microsoft\Windows\System" /v EnableSmartScreen /f >nul 2>&1
echo   Removed SmartScreen disable settings

REM Re-enable Internet Explorer Phishing Filter
echo Re-enabling Internet Explorer Phishing Filter...
reg delete "HKCU\Software\Microsoft\Internet Explorer\PhishingFilter" /v EnabledV9 /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Internet Explorer\PhishingFilter" /v EnabledV9 /f >nul 2>&1
echo   Removed Phishing Filter disable settings

REM Re-enable Windows Defender file blocking
echo Re-enabling Windows Defender file blocking...
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableBehaviorMonitoring /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableIOAVProtection /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender" /v DisableRealtimeMonitoring /f >nul 2>&1
echo   Removed Windows Defender disable settings

REM Remove Attachment Manager policy settings
echo Removing Attachment Manager policy settings...
reg delete "HKCU\Software\Policies\Microsoft\Windows\AttachmentManager" /v ScanWithAntiVirus /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\AttachmentManager" /v ScanWithAntiVirus /f >nul 2>&1
echo   Removed Attachment Manager policy settings

REM Refresh Group Policy
echo.
echo Refreshing Group Policy...
gpupdate /force >nul 2>&1

REM Stop and restart Windows Explorer to apply changes
echo Restarting Windows Explorer...
taskkill /f /im explorer.exe >nul 2>&1
timeout /t 2 /nobreak >nul 2>&1
start explorer.exe >nul 2>&1

echo.
echo File blocking has been re-enabled!
echo.
echo Changes made:
echo   - Registry: Removed Attachment Manager disable settings
echo   - Registry: Restored mandatory antivirus scanning
echo   - Registry: Restored Low Risk File Types restrictions
echo   - Registry: Restored Internet Zone settings to defaults
echo   - Registry: Re-enabled SmartScreen
echo   - Registry: Re-enabled Windows Defender SmartScreen
echo   - Registry: Re-enabled Windows Defender file blocking
echo   - Registry: Removed zone identifier bypass settings
echo   - Restarted Windows Explorer to apply changes
echo.
echo IMPORTANT: You MUST restart your computer for all changes to take full effect!
echo.
echo File blocking is now restored to Windows default security settings.
echo.
pause

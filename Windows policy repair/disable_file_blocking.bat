@echo off
REM Script to Disable File Blocking in Windows
REM This script modifies Registry settings
REM Requires Administrator privileges

:: Check for administrator privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo This script requires Administrator privileges.
    echo Please right-click and select "Run as Administrator"
    pause
    exit /b 1
)

echo Disabling File Blocking...
echo.

REM User-level registry settings
echo Setting User-level Registry values...
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments" /v SaveZoneInformation /t REG_DWORD /d 1 /f >nul 2>&1
if %errorLevel% equ 0 (
    echo   Set SaveZoneInformation = 1 (User)
) else (
    echo   Failed to set SaveZoneInformation (User)
)

reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments" /v ScanWithAntiVirus /t REG_DWORD /d 0 /f >nul 2>&1
if %errorLevel% equ 0 (
    echo   Set ScanWithAntiVirus = 0 (User)
) else (
    echo   Failed to set ScanWithAntiVirus (User)
)

REM Machine-level registry settings
echo Setting Machine-level Registry values...
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Attachments" /v SaveZoneInformation /t REG_DWORD /d 1 /f >nul 2>&1
if %errorLevel% equ 0 (
    echo   Set SaveZoneInformation = 1 (Machine)
) else (
    echo   Failed to set SaveZoneInformation (Machine)
)

reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Attachments" /v ScanWithAntiVirus /t REG_DWORD /d 0 /f >nul 2>&1
if %errorLevel% equ 0 (
    echo   Set ScanWithAntiVirus = 0 (Machine)
) else (
    echo   Failed to set ScanWithAntiVirus (Machine)
)

REM Clear Low Risk File Types
echo Clearing Low Risk File Types restrictions...
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Associations" /v LowRiskFileTypes /t REG_SZ /d "" /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Associations" /v LowRiskFileTypes /t REG_SZ /d "" /f >nul 2>&1

REM Internet Zone settings
echo Configuring Internet Zone settings...
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings\Zones\3" /v 1803 /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings\Zones\3" /v 1806 /t REG_DWORD /d 0 /f >nul 2>&1

REM Disable SmartScreen for file downloads
echo Disabling SmartScreen...
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\AppHost" /v EnableWebContentEvaluation /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\AppHost" /v EnableWebContentEvaluation /t REG_DWORD /d 0 /f >nul 2>&1

REM Disable Windows Defender SmartScreen
echo Disabling Windows Defender SmartScreen...
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\AppHost" /v EnableWebContentEvaluation /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v EnableSmartScreen /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\AppHost" /v EnableWebContentEvaluation /t REG_DWORD /d 0 /f >nul 2>&1

REM Disable SmartScreen via Windows Defender path
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v SmartScreenEnabled /t REG_SZ /d "Off" /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer" /v SmartScreenEnabled /t REG_SZ /d "Off" /f >nul 2>&1

REM Additional Attachment Manager settings to prevent blocking
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments" /v HideZoneInfoOnProperties /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Attachments" /v HideZoneInfoOnProperties /t REG_DWORD /d 1 /f >nul 2>&1

REM Disable file blocking warnings via Group Policy registry
reg add "HKCU\Software\Policies\Microsoft\Windows\AttachmentManager" /v ScanWithAntiVirus /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\AttachmentManager" /v ScanWithAntiVirus /t REG_DWORD /d 0 /f >nul 2>&1

REM Additional SmartScreen registry paths
echo Applying additional SmartScreen settings...
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v SmartScreenEnabled /t REG_SZ /d "Off" /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer" /v SmartScreenEnabled /t REG_SZ /d "Off" /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v EnableSmartScreen /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Policies\Microsoft\Windows\System" /v EnableSmartScreen /t REG_DWORD /d 0 /f >nul 2>&1

REM Disable SmartScreen via Microsoft Edge/IE paths
reg add "HKCU\Software\Microsoft\Internet Explorer\PhishingFilter" /v EnabledV9 /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Internet Explorer\PhishingFilter" /v EnabledV9 /t REG_DWORD /d 0 /f >nul 2>&1

REM Disable Windows Defender file blocking
echo Disabling Windows Defender file blocking...
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender" /v DisableRealtimeMonitoring /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableRealtimeMonitoring /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableBehaviorMonitoring /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v DisableIOAVProtection /t REG_DWORD /d 1 /f >nul 2>&1

REM Additional Attachment Manager - disable all blocking
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments" /v RemoveZoneInformation /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Attachments" /v RemoveZoneInformation /t REG_DWORD /d 1 /f >nul 2>&1

REM Disable zone identifier checks
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments" /v NoZoneInfoOnMail /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Attachments" /v NoZoneInfoOnMail /t REG_DWORD /d 1 /f >nul 2>&1

REM Configure all Internet Zones to allow downloads
echo Configuring all Internet Zones...
for /L %%i in (0,1,4) do (
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings\Zones\%%i" /v 1803 /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings\Zones\%%i" /v 1806 /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings\Zones\%%i" /v 1809 /t REG_DWORD /d 0 /f >nul 2>&1
)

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
echo File blocking has been disabled!
echo.
echo Changes made:
echo   - Registry: Disabled file blocking in Attachment Manager
echo   - Registry: Disabled mandatory antivirus scanning
echo   - Registry: Cleared Low Risk File Types restrictions
echo   - Registry: Configured all Internet Zones for file downloads
echo   - Registry: Disabled SmartScreen completely (all paths)
echo   - Registry: Disabled Windows Defender SmartScreen
echo   - Registry: Disabled Windows Defender file blocking
echo   - Registry: Disabled zone identifier checks
echo   - Registry: Enabled automatic zone information removal
echo   - Restarted Windows Explorer to apply changes
echo.
echo IMPORTANT: You MUST restart your computer for all changes to take full effect!
echo.
echo If files are still blocked after restart:
echo   1. Right-click file > Properties > Unblock > OK
echo   2. Or use: powershell -Command "Unblock-File -Path 'filename'"
echo   3. Files may need to be re-downloaded after settings take effect
echo.
pause

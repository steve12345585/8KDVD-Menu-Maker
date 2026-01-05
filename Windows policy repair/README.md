# Windows File Blocking Repair Tools

⚠️ **IMPORTANT**: These scripts modify Windows security settings. **You MUST restore the policies after use by running the enable scripts.**

This script disables Windows file blocking for files downloaded from the internet. It modifies both Registry and Group Policy settings.

## Files

### Disable Scripts
- **disable_file_blocking.ps1** - PowerShell script (recommended)
- **disable_file_blocking.bat** - Batch script (alternative)

### Re-enable Scripts (Undo)
- **enable_file_blocking.ps1** - PowerShell script to restore defaults
- **enable_file_blocking.bat** - Batch script to restore defaults

## Usage

### PowerShell Script (Recommended)

1. Right-click `disable_file_blocking.ps1`
2. Select "Run with PowerShell" or "Run as Administrator"
3. If you get an execution policy error, run:
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

### Batch Script

1. Right-click `disable_file_blocking.bat`
2. Select "Run as Administrator"

## What This Script Does

### Registry Changes

1. **Attachment Manager Settings**
   - `SaveZoneInformation = 1` - Allows zone information to be saved
   - `ScanWithAntiVirus = 0` - Disables mandatory antivirus scanning
   - Applied to both User (HKCU) and Machine (HKLM) levels

2. **Low Risk File Types**
   - Clears restrictions on low-risk file types

3. **Internet Zone Settings**
   - Enables file downloads from Internet zone
   - Configures download behavior

### Group Policy

- Refreshes Group Policy to apply changes immediately

## Requirements

- Windows operating system
- Administrator privileges
- PowerShell 3.0 or later (for .ps1 script)

## ⚠️ CRITICAL WARNINGS

- **These changes affect security settings - use with caution**
- **You MUST restore policies after use** - see "Reverting Changes" section below
- **Do NOT leave these settings disabled permanently** - it reduces your system security
- You may need to restart your computer for all changes to take effect
- Existing blocked files may need to be manually unblocked via Properties > Unblock

## 🔄 Reverting Changes (REQUIRED)

**⚠️ YOU MUST RUN THESE SCRIPTS AFTER EXTRACTING YOUR FILES**

To re-enable file blocking and restore Windows default security settings:

### Using the Undo Scripts (Recommended)

1. Right-click `enable_file_blocking.ps1` or `enable_file_blocking.bat`
2. Select "Run as Administrator"
3. Restart your computer

The undo scripts will:
- Remove all registry modifications made by the disable scripts
- Restore SmartScreen to default settings
- Re-enable Windows Defender file blocking
- Restore Internet Zone settings to defaults
- Remove all policy overrides

### Manual Reversion

If you prefer to manually revert changes:
1. Set `ScanWithAntiVirus` back to `1` (or remove the value)
2. Set `SaveZoneInformation` back to `0` (or remove the value)
3. Restore default Internet Zone settings
4. Re-enable SmartScreen in Windows Security settings

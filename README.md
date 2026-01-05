# 8KDVD Menu Maker

A web-based tool for creating 8KDVD disc structures with interactive menus, certificates, chapters, subtitles, and more.

## ⚠️ Important: Deployment Recommendations

### Running on HTTPS Server (Recommended)

**While this application can technically run locally (file:// protocol), it is strongly recommended to deploy it on a web server with HTTPS for better stability and functionality.**

**Why HTTPS?**
- **CORS Issues**: Local file access can cause Cross-Origin Resource Sharing (CORS) errors when loading images and resources
- **File Access**: Some browsers restrict file access from local files, making it difficult to load background images and logos
- **Stability**: HTTPS eliminates many browser security restrictions that can cause unexpected behavior
- **Tiny Footprint**: The application is lightweight and can run on any basic web server

**Quick Setup Options:**
- **Python**: `python -m http.server 8000` (or `python3 -m http.server 8000`)
- **Node.js**: `npx serve` or `npx http-server`
- **PHP**: `php -S localhost:8000`
- **Any Web Server**: Upload to Apache, Nginx, IIS, or any hosting service

Simply place all files in the web server directory and access via `https://yourdomain.com/` or `http://localhost:8000/` for local testing.

## 🪟 Windows 11 File Blocking Issues

If you're using **Windows 11** and cannot extract/unzip the exported files, Windows security policies may be blocking them.

### Solution: Use Windows Policy Repair Tools

Located in the `Windows policy repair/` folder, you'll find scripts to temporarily disable file blocking:

**Files Available:**
- `disable_file_blocking.ps1` - PowerShell script (recommended)
- `disable_file_blocking.bat` - Batch script (alternative)
- `enable_file_blocking.ps1` - **Restore script** (PowerShell)
- `enable_file_blocking.bat` - **Restore script** (Batch)

### ⚠️ CRITICAL: Restore Policies After Use

**IMPORTANT**: These scripts modify Windows security settings. **You MUST restore the policies after extracting your files.**

**Steps:**
1. **Disable blocking** (if needed):
   - Right-click `disable_file_blocking.ps1` or `disable_file_blocking.bat`
   - Select "Run as Administrator"
   - Extract your files

2. **Restore policies** (REQUIRED):
   - Right-click `enable_file_blocking.ps1` or `enable_file_blocking.bat`
   - Select "Run as Administrator"
   - Restart your computer

**Why restore?** These security policies protect your system from potentially unsafe downloaded files. Leaving them disabled reduces your security.

See `Windows policy repair/README.md` for detailed information about what these scripts do.

## 📖 Documentation

- **[BUILDER_README.md](BUILDER_README.md)** - Complete usage guide and feature documentation
- **[CACHE_CONTROL_GUIDE.md](CACHE_CONTROL_GUIDE.md)** - Cache control settings for Cloudflare and browsers
- **[Windows policy repair/README.md](Windows%20policy%20repair/README.md)** - Detailed information about Windows file blocking scripts

## 🚀 Quick Start

1. **Deploy to a web server** (recommended) or open `index.html` locally
2. Navigate through the 7 steps:
   - Step 1: Certificate Information
   - Step 2: Video Configuration
   - Step 3: Chapters
   - Step 4: Subtitles
   - Step 5: License & Protection
   - Step 6: Graphical Menu Editor
   - Step 7: Export Disc Structure
3. Export your disc structure as a ZIP file or batch creator
4. Add your video files to the `8KDVD_TS/STREAM/` folder

## 📁 Project Structure

```
8KDVD-Menu-Maker/
├── index.html                 # Welcome/start page
├── Step1_Certificate.html     # Certificate configuration
├── Step2_Video.html          # Video settings
├── Step3_Chapters.html       # Chapter configuration
├── Step4_Subtitles.html      # Subtitle management
├── Step5_License.html        # License & protection
├── Step6_Editor.html         # Visual menu editor
├── Step7_Export.html         # Export functionality
├── builder_common.js         # Shared JavaScript functions
├── builder_common.css        # Shared styles
├── Backgrounds/               # Default background images
├── Sample/                    # Sample disc structure
└── Windows policy repair/    # Windows 11 file blocking tools
```

## 🔧 Requirements

- Modern web browser (Chrome, Firefox, Edge, Safari)
- Web server with HTTPS (recommended) or local file access
- For Windows 11 users: Administrator privileges to use policy repair scripts (if needed)

## 📝 License

See project documentation for license information.

## 🤝 Contributing

This tool follows the 8KDVD Standard Specification v1.0. Refer to `8KDVD-Standard-White-Paper-v1.0-FINAL2.pdf` for specification details.

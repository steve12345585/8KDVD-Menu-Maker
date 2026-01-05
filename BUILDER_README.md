# 8KDVD Disc Builder

A comprehensive web-based tool for building 8KDVD disc structures according to the 8KDVD Standard Specification v1.0.

## Features

The builder allows you to configure all aspects of an 8KDVD disc:

### 1. Certificate Tab
- **Title**: Film/project title
- **Year**: Release year
- **Studio**: Production studio name
- **Director**: Director name
- **Producer**: Producer name (optional)
- **Budget**: Production budget (optional)
- **Social Links**: Add multiple official links (Website, Twitter, Facebook, YouTube, TMDB, IMDb, etc.)

### 2. Menu Tab
- **Menu Title**: Title displayed in the menu
- **Background Image**: Upload 8K background image (recommended: 7680x4320 PNG/JPG)
- **Logo Image**: Upload logo (PNG with transparency recommended)
- **8KDVD Website Link**: Link to 8KDVD information page

### 3. Video Tab
- **Payload Base Name**: Base filename for video files (e.g., PAYLOAD_01)
- **Available Qualities**: Select which video qualities are available:
  - 8K (EVO8) - 7680x4320
  - 4K (EVO4) - 3840x2160
  - 1080p (EVOH) - 1920x1080
  - 3D 4K (3D4) - 3840x2160 anaglyph
- **Default Quality**: Which quality to use by default
- **Intro Video**: Optional intro video filename (e.g., INTRO.EVOH)

### 4. Chapters Tab
- Add multiple chapters with:
  - Chapter title
  - Start time (format: HH:MM:SS, e.g., 00:05:00)

### 5. Subtitles Tab
- Add subtitle languages:
  - Language code (ISO 639-1, e.g., en, fr, es)
  - Language name (e.g., English, French, Spanish)
  - Upload .srt subtitle file

### 6. License Tab
- **Enable License Protection**: Toggle license protection (adds "License: Yes" to certificate)
- **Region Code**: DVD region (1-8)
- **DRM Setting**: Lock (DRM enabled) or Unlock (no DRM)

## Generated Files

The builder creates the complete 8KDVD disc structure:

```
ROOT/
├── CERTIFICATE/
│   └── Certificate.html
├── 8KDVD_TS/
│   ├── ADV_OBJ/
│   │   ├── index.xml
│   │   ├── weblauncher.html
│   │   ├── background_8k.png (if uploaded)
│   │   └── logo.png (if uploaded)
│   ├── CLIPINF/
│   │   └── chapters.xml
│   ├── PLAYLIST/
│   │   └── main.m3u8
│   └── STREAM/ (placeholder - add your video files here)
├── LICENSEINFO/ (if license enabled)
│   └── LICENCEINFO.xml
├── subtitles/ (if subtitles added)
│   └── [lang]/[lang].srt
├── Universal_web_launcher.html
└── Launch_8KDVD_Windows.bat
```

## Usage

1. Open `8KDVD_Disc_Builder.html` in a web browser
2. Fill in all required fields across the tabs
3. Upload images (background, logo) and subtitle files as needed
4. Click "Build 8KDVD Disc" to generate a ZIP file
5. Extract the ZIP file
6. Add your video files to `8KDVD_TS/STREAM/` folder:
   - `PAYLOAD_01.EVO8` (8K version)
   - `PAYLOAD_01.EVO4` (4K version)
   - `PAYLOAD_01.EVOH` (1080p version)
   - `PAYLOAD_01.3D4` (3D version, if applicable)
   - `INTRO.EVOH` (intro video, if specified)

## Important Notes

### License Protection
If License Protection is enabled:
- The certificate will include `<p><strong>License:</strong> Yes</p>`
- You must create a **0 KB dummy file** in `8KDVD_TS/STREAM/` named: `[PAYLOAD_NAME]C` (e.g., `PAYLOAD_01.EVO8C`)
- The LICENCEINFO folder and LICENCEINFO.xml will be created
- Players will verify these files before allowing playback

### Video File Requirements
- Video files must be encoded as VP9 video with Opus audio
- Files should be MP4 containers renamed to .EVO8, .EVO4, .EVOH, or .3D4 extensions
- Recommended bitrates:
  - 8K: 26.9 Mbps
  - 4K: 14.9 Mbps
  - 1080p: 6.0 Mbps

### File Naming
- Payload files: `[PAYLOAD_NAME].EVO8`, `[PAYLOAD_NAME].EVO4`, etc.
- Intro video: `INTRO.EVOH` (or as specified)
- Dummy file (if licensed): `[PAYLOAD_NAME]C` (0 KB)

## Export/Import Configuration

- **Export Config**: Save your configuration as JSON for later use
- **Import Config**: Load a previously saved configuration
- **Load Sample Data**: Populate the form with sample data from "Elephants Dream"

## Browser Compatibility

Works in modern browsers that support:
- ES6 JavaScript
- FileReader API
- JSZip library (loaded from CDN)

## References

- 8KDVD Standard Specification v1.0 White Paper
- Sample disc structure in `/Sample` folder

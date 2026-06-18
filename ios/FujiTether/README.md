# FujiTether — iPad Tethering App for Fuji X100VI

Auto-imports photos from your Fuji X100VI to iPad via **WiFi** or **USB-C**,
with live thumbnail preview and EXIF readout.

## Requirements

| Item | Version |
|------|---------|
| Xcode | 15+ |
| iPadOS | 17+ |
| Swift | 5.9+ |
| Camera | Fuji X100VI (any X-series with WiFi API) |

## Setting up the Xcode project

1. Open Xcode → **File → New → Project → App**
2. Set Product Name `FujiTether`, Interface `SwiftUI`, Language `Swift`
3. Set Deployment Target to `17.0`, devices to `iPad`
4. Delete the generated `ContentView.swift` and `FujiTetherApp.swift`
5. Drag all `.swift` files from this directory into the project (maintaining the folder structure as groups)
6. Replace the generated `Info.plist` entries with the ones in `Info.plist` here (or merge via the target's Info tab)
7. Under **Signing & Capabilities**, add:
   - `Photo Library` (already in Info.plist)
   - `Background Modes` → enable **Background fetch** and **Background processing**

## How it works

### WiFi import

```
iPad ──WiFi──▶ Fuji X100VI hotspot (192.168.0.1:8080)
                │
                ├─ GET /cgi-bin/inquiry.cgi?mode=ls&path=/DCIM   ← file list (XML)
                ├─ GET /cgi-bin/inquiry.cgi?mode=getthumb&...     ← thumbnail JPEG
                └─ GET /cgi-bin/inquiry.cgi?mode=getimage&...     ← full-res RAF/JPEG
```

The app polls every 2 s (configurable). Only files added after the session
starts are downloaded, so pre-existing card contents are skipped.

**On the camera:**
MENU → Connection Setting → Wireless Communication → ON

**On iPad:**
Settings → Wi-Fi → FUJIFILM-X-… → then open FujiTether → Connect → WiFi

### USB-C import

Uses Apple's `ImageCaptureCore` framework. When the camera is plugged in
via USB-C (camera in PC Connection mode), `ICDeviceBrowser` discovers it and
opens a session automatically. Every new `ICCameraFile` added after the
session starts is downloaded to the app's Documents folder.

**On the camera:**
SET UP → PC Connection → USB Tether Shoot Auto

## File structure

```
FujiTether/
├── FujiTetherApp.swift         App entry point & AppState
├── ContentView.swift           TabView shell
├── Models/
│   ├── ImportedPhoto.swift     Photo value type + EXIFData
│   ├── ImportSession.swift     Live session state (ObservableObject)
│   └── CameraConnection.swift  Connection config
├── Services/
│   ├── FujiWiFiService.swift   HTTP polling + Fuji XML parser
│   ├── USBImportService.swift  ImageCaptureCore delegate
│   └── PhotoLibraryService.swift  PHPhotoLibrary save helper
├── Views/
│   ├── Dashboard/DashboardView.swift
│   ├── Connection/
│   │   ├── ConnectionView.swift    Mode selection + session lifecycle
│   │   └── WiFiSetupView.swift     WiFi host/port setup sheet
│   ├── Import/
│   │   ├── ImportSessionView.swift  Live grid + status bar
│   │   └── PhotoThumbnailView.swift Thumbnail cell + detail sheet
│   ├── Gallery/GalleryView.swift    Searchable/filterable full gallery
│   └── Settings/SettingsView.swift  WiFi config, poll interval, permissions
├── Utilities/
│   └── EXIFExtractor.swift     ImageIO wrapper → ImportedPhoto.EXIFData
└── Info.plist                  Permissions + ATS exceptions
```

## Key permissions (Info.plist)

| Key | Purpose |
|-----|---------|
| `NSLocalNetworkUsageDescription` | WiFi access to camera hotspot |
| `NSPhotoLibraryAddUsageDescription` | Save imported photos |
| `NSAppTransportSecurity / NSAllowsLocalNetworking` | HTTP (not HTTPS) to 192.168.0.1 |
| `UIBackgroundModes: fetch` | Keep WiFi polling alive in background |

## Notes

- The Fuji HTTP API is undocumented but stable across X-series firmware; see
  community documentation at github.com/pzhlkj6612/fuji-cam-wifi-hack for
  endpoint details.
- USB-C tethered shooting requires the camera to be in **PC Connection / USB
  Tether Shoot Auto** mode — not MTP/Mass Storage.
- Full-resolution RAF files are ~25 MB each; plan storage accordingly.
- The app intentionally does **not** delete files from the card after import.

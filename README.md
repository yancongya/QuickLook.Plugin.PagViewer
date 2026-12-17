# QuickLook.Plugin.PagViewer

<p align="center">
  <img src="docs/assets/latest/logo.png" width="96" height="96" alt="PagViewer logo">
</p>

<p align="center">
  <a href="https://github.com/yancongya/QuickLook.Plugin.PagViewer/releases"><img src="https://img.shields.io/github/v/release/yancongya/QuickLook.Plugin.PagViewer?label=release" alt="Release"></a>
  <a href="https://github.com/yancongya/QuickLook.Plugin.PagViewer/actions/workflows/build.yml"><img src="https://github.com/yancongya/QuickLook.Plugin.PagViewer/actions/workflows/build.yml/badge.svg?branch=master" alt="Build"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/yancongya/QuickLook.Plugin.PagViewer?label=license" alt="License"></a>
  <img src="https://img.shields.io/badge/QuickLook-4.x-4a6fa5" alt="QuickLook 4.x">
  <img src="https://img.shields.io/badge/platform-Windows%2010%20%7C%2011-0078d4" alt="Windows 10 | 11">
  <img src="https://img.shields.io/badge/WebView2-libpag%20WASM-005ad9" alt="WebView2 · libpag WASM">
</p>

<p align="center"><a href="README.md">English</a> | <a href="README.zh-CN.md">简体中文</a></p>

A [QuickLook](https://github.com/QL-Win/QuickLook) plugin for previewing **PAG (Portable Animated Graphics)** files in a WebView2 panel powered by the [libpag](https://github.com/Tencent/libpag) WebAssembly engine. Landing page: https://yancongya.github.io/QuickLook.Plugin.PagViewer/

## Related repositories

| Repository | Description |
| --- | --- |
| [quicklook-workspace](https://github.com/yancongya/quicklook-workspace) | Workspace (meta) repository for the QuickLook plugin family: shared scripts and manifest |
| [quicklook-plugin-ship](https://github.com/yancongya/quicklook-plugin-ship) | Development and release guidelines (Agent Skill) for the plugin family |
| [QuickLook.Plugin.SvgaViewer](https://github.com/yancongya/QuickLook.Plugin.SvgaViewer) | SVGA animation preview plugin |
| [QuickLook.Plugin.AlphaVideoViewer](https://github.com/yancongya/QuickLook.Plugin.AlphaVideoViewer) | Alpha-channel transparent video preview plugin |
| [QuickLook.Plugin.PluginManager](https://github.com/yancongya/QuickLook.Plugin.PluginManager) | Plugin manager for QuickLook's data folder |
| [QuickLook](https://github.com/QL-Win/QuickLook) | QuickLook host application |

## Features

- **PAG playback**: real-time libpag WebAssembly rendering with auto-loop, play/pause, frame stepping, timeline seek, volume/mute, loop toggle, and auto-hiding controls
- **File Structure & Layer Inspector** (`F`): sortable table with live filter, semantic type badges, canvas click layer picking, and live text/image replacement preview for editable layers
- **Info & Performance panel** (`L`): dimensions, duration, FPS, layer counts, render-pressure feedback, and a frame-time waveform in a draggable, resizable overlay
- **Render & Debug options**: cache/video toggles, cache scale, max frame rate, playback speed, scale mode, time-stretch mode, cache freeing, plus AE timeline markers on the progress bar and in the File Structure panel
- **Canvas & backgrounds**: Ctrl+wheel zoom (0.1x–5x), drag to pan, double-click to reset, checkerboard/white/black/custom background, and window drag
- **Export & clipboard**: save the current frame as PNG beside the PAG file; copy the original PAG file to the clipboard with `Ctrl+C`
- **Native WPF shell**: monochrome loading indicator, QuickLook dark/light theme support, and Chinese/English UI

## Preview

These images come from the landing page `docs/assets/` set. The demo video is a real screen recording; the illustrations below are **functional diagrams, not Windows screenshots**.

https://github.com/user-attachments/assets/022e882c-8733-42f8-812f-e8d6c5fdd309

| Press Space to preview | Playback & timeline |
| --- | --- |
| ![Press Space to preview](docs/assets/illustrations/01-space-preview.svg) | ![Playback & timeline](docs/assets/illustrations/02-timeline.svg) |
| **Transparency & zoom** | **Save the current frame** |
| ![Transparency & zoom](docs/assets/illustrations/03-transparency.svg) | ![Save the current frame](docs/assets/illustrations/05-export.svg) |

## Installation

1. Download `QuickLook.Plugin.PagViewer.qlplugin` from [Releases](https://github.com/yancongya/QuickLook.Plugin.PagViewer/releases)
2. Make sure QuickLook is running
3. Select the downloaded `.qlplugin` file and press Space to preview it
4. Click "Click here to install this plugin" to hand it to the official installer
5. Restart QuickLook

## Usage

1. Select a `.pag` file in File Explorer
2. Press Space; PagViewer opens when the file has a valid `PAG` header
3. Play, inspect, or export from the preview panel

| Action | How |
| --- | --- |
| Play / Pause | `Space` or the play button |
| Step one frame | `←` / `→` or the previous/next frame buttons |
| Seek | Click or drag the progress bar (AE markers are clickable) |
| Info & Performance panel | `L` or the Info button |
| File Structure & Layer Inspector | `F` or the Structure button |
| Render & Debug options | The Options button in the control bar |
| Zoom | `Ctrl` + mouse wheel (0.1x–5x) |
| Pan / reset view | Drag the canvas / double-click the canvas |
| Save current frame | The Save PNG button (written beside the PAG file) |
| Copy original file | `Ctrl+C` |
| Background picker | Right-click the background button |
| Volume / mute | Volume slider, mouse wheel, or mute button |

## Notes and caveats

- **Routing boundary**: only `.pag` files whose first three bytes are `PAG` are handled; directories and other file types are ignored
- **Runtime dependency**: the embedded player requires the WebView2 Runtime and renders with WebGL; performance depends on the local GPU and WebView2 build
- **PNG export**: the current frame is saved next to the source PAG file, so that directory must be writable
- **Editable layer preview**: text/image replacement in the Structure panel changes the live preview for inspection only and is not written back to the PAG file
- **PAG markers**: marker data carried by layers in the PAG (for example After Effects layer markers) is shown both as small yellow diamonds on the progress bar and as an independent, collapsible **Markers** category at the top of the File Structure panel, with comment and start time per row; hover shows the comment and time, and clicking either the marker row or diamond seeks to that point. The File Structure search box also filters markers. Composition-level markers in After Effects are not exported into the PAG file by the libpag exporter, so they cannot be displayed
- **System language**: the interface follows the system language (Chinese/English)

## Requirements

- Windows 10/11
- [QuickLook](https://github.com/QL-Win/QuickLook) 4.x
- [WebView2 Runtime](https://developer.microsoft.com/en-us/microsoft-edge/webview2/) (usually pre-installed on Windows 10/11)

## Build from source

```powershell
git clone https://github.com/yancongya/QuickLook.Plugin.PagViewer.git
cd QuickLook.Plugin.PagViewer
dotnet build -c Release
powershell -ExecutionPolicy Bypass -File Scripts/build.ps1
```

The package is `QuickLook.Plugin.PagViewer.qlplugin`. `Samples/` contains sample PAG files from the official libpag assets for manual preview checks.

## Project structure

```
├── Plugin.cs                       # IViewer entry (Priority 0; .pag + PAG header)
├── PagViewerPanel.xaml(.cs)        # WebView2 player panel
├── Native/                         # P/Invoke stubs
├── Resources/Web/                  # libpag Web SDK + pag-player.html UI
├── Samples/                        # Sample PAG files for manual testing
├── Translations.config             # Chinese/English translations
├── Scripts/                        # build.ps1 / update-version.ps1
└── docs/                           # Landing page and docs/assets
```

## Feedback

Please open an [issue](https://github.com/yancongya/QuickLook.Plugin.PagViewer/issues) — Chinese or English is welcome.

## Changelog

See [CHANGELOG.md](CHANGELOG.md)

## Credits & License

- [QuickLook](https://github.com/QL-Win/QuickLook) by QL-Win
- [libpag](https://github.com/Tencent/libpag) by Tencent
- UI design references official QuickLook plugins (VideoViewer, ImageViewer)
- License: [GPL-3.0](LICENSE)
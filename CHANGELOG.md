# Changelog

## [1.4.0] - 2026-12-31

### Added
- Added the F-key layer inspector to filter and sort layers by name, pick layers on the canvas, and preview editable text/image replacements

### Changed
- Migrated the WPF shell and common web player controls onto shared MotionCore (`MotionShell`, `motion-layout.js`, `motion-ui.js`, `motion-interactions.js`), removing ~300 lines from `PagViewerPanel.xaml.cs` and unifying toolbar/menu/background interactions across the player family
- Replaced Windows icon font glyphs with inline SVG icons

### Documentation
- Updated bilingual READMEs, unified plugin navigation links, and improved mobile layout and in-panel scrolling for long guides

# Changelog

## [1.3.5] - 2026-12-29

### Changed
- Background button now matches the rest of the QuickLook player family: a short click cycles default → checker → white → black, while holding for ~450 ms (or right-clicking) opens the full color palette; releasing a long press does not trigger an extra cycle

## [1.3.4] - 2026-12-23

### Added
- Performance panel now reads per-stage timings from the libpag Web player (`renderingTime` / `imageDecodingTime` / `presentingTime`, microseconds) and shows **Render / Image / Present** rows with current, AVG and MAX values, matching official PAGViewer's `PAGPlayer` metrics
- Per-frame profiler timeline aligned with official PAGViewer: bars are recorded by animation frame across the whole clip (not a 64-sample rolling window), stacked as Present (bottom, `#DDB259`) / Image (`#74AD59`) / Render (`#0096D8`), with columns aggregated to `max(60, (width+1)/4)` and AVG/MAX computed over recorded frames
- Frame over budget turns the whole bar red (`#E00F42`): total of the three stages above 30 ms (first frame 60 ms), mirroring `Profiler.qml`; hovering a bar shows `R / I / P` microseconds and a warning mark
- File Info grid adds **Graphics** (graphics memory from `PAGPlayer.graphicsMemory()`) and keeps file size in the sub row

### Changed
- Progress bar and status dot color now follow the frame-budget rule instead of fixed 10/20 ms flush thresholds
- Frame counter in the panel header uses 0-based frame index clamped to `totalFrames - 1` (e.g. `143 / 144`), matching official PAGViewer
- Removed the fixed 16.7 ms reference line and the rolling sample buffer; `flushTime` remains only as a fallback when the Web player exposes no stage getters
- Top-bar panels and popups are now mutually exclusive: pinning File Info & Performance automatically closes File Structure (and vice versa), and opening Render & Debug options or the background color picker closes any pinned panel
- Hover preview for File Info & Performance is suppressed while File Structure is open, so the two overlays no longer stack on top of each other

## [1.3.3] - 2026-12-17

### Added
- Markers are shown as an independent, collapsible `Markers` category at the top of the File Structure panel, with comment/time rows, click-to-seek, search filtering, and selected-marker footer details
- PAG marker support is also shown on the progress bar with hover tooltips and click-to-seek
- Official `Samples/AudioMarker.pag` sample for manual marker verification
- Editorial release notes and CI coverage gate for tag releases

### Fixed
- PAG markers never appeared on the progress bar: libpag Web returns `Marker` vectors with `size()` / `get(i)` (not JS `Array.length`) and frame-based `startTime`; markers are now read from layer `markers()` and composition `audioMarkers()` and mapped to the global timeline.

### Changed
- README split into bilingual `README.md` / `README.zh-CN.md` with updated showcase video and marker documentation
- Synced `quicklook-plugin-ship` skill to v2.4.2

## [1.3.2] - 2026-11-25

### Changed
- Unified monochrome spinning Loading indicator and localized initial loading text in `PagViewerPanel.xaml(.cs)`

## [1.3.1] - 2026-11-25

### Added
- Render & Debug options menu (`#btnOpts`): `setCacheEnabled`, `setVideoEnabled`, `setCacheScale`, `setMaxFrameRate`, playback speed (`setDuration`), `setScaleMode` (None/Fit/Zoom/Fill), `setTimeStretchMode`, and `freeCache()`
- AE timeline markers (`markers()`) rendered on progress bar with hover tooltips and click-to-seek
- Single-panel File Structure table with sortable column headers (`Name`, `Type`, `Duration`, `Size / Idx`), live name/type filter, semantic type badges, hierarchy guides, left-edge resize, and double-click inline editing
- Performance profiler enhancements: top-left/edge resize with safe bounds, frame budget reference line (`16.7ms`), bar hover readout, status dot & colored metrics, hover backdrop, double-click header reset, and one-click summary copy

### Changed
- Removed top-left `#info` overlay (consolidated into bottom-right Info & Performance panel)
- Restored native monochrome gray/white accent styling and full bilingual i18n across all menus and panels
- Exact current frame index via `currentFrame()`
- Fixed `setScaleMode` canvas sizing (`updateSize`) and native WebGL alpha PNG capture (removed black-pixel threshold stripping)
- Raised control bar `z-index` above profiler overlay to prevent overlap

## [1.3.0] - 2026-11-25

### Added
- Frame-by-frame stepping controls (previous/next frame buttons and Left/Right arrow keys, Space to play/pause)
- Frame counter in playback bar (`currentFrame/totalFrames`) and top-left dimensions info
- Enhanced File Info panel (`fileSize`, `numVideos`, `tagLevel`, `maxSupportedTagLevel`, `timeStretchMode`)
- Unified bottom-right transparent Info & Performance panel via Info button or `L` key (File Info grid + live FPS/Flush waveform chart, draggable, text shadow for readability over bright animations)
- Independent File Structure & Layer Inspector drawer (toggle via Structure button or `F` key, full bilingual i18n)
- Canvas click layer picking (`getLayersUnderPoint`) and live text/image replacement preview for editable layers

### Fixed
- Removed stale `perfOverlay` / `perfDrag` references in auto-hide logic

## [1.2.0] - 2026-08-24

### Added
- Performance monitoring: FPS display in top-left corner with color coding
- Progress bar color changes based on render pressure (green/yellow/red)
- Sample PAG files for testing (from Tencent/libpag official assets)
- Issue templates (bug report, feature request)
- Pull request template
- Version management script (update-version.ps1)

### Changed
- Simplified performance display (removed OSD overlay)
- FPS shown below dimensions info (green ≥50, yellow ≥30, red <30)
- Progress bar color reflects flushTime (green ≤10ms, yellow ≤20ms, red >20ms)

### Fixed
- btnPerf declaration order causing applyI18n error
- i18n default translations fallback

## [1.1.0] - 2026-08-24

### Added
- i18n bilingual support (Chinese/English) from Translations.config
- Metadata panel (dimensions, duration, FPS, layers, images, texts)
- Save image as PNG (saves next to PAG file)
- Copy file to clipboard
- Window drag (click background area to drag)
- Canvas zoom (Ctrl+Scroll, 0.1x ~ 5x)
- Canvas pan (left-click drag)
- Double-click to reset view
- Background switcher (default/checkerboard/white/black/custom color)
- Volume control (button, slider, mouse wheel)
- Loop toggle button
- Toast notifications
- WebView2 availability check with download fallback
- DPI change handling
- GitHub Actions CI/CD workflow

### Changed
- UI redesigned to match official VideoViewer style
- Segoe Fluent Icons for all buttons
- Auto-hide control bar (show on mouse move, fade after 1.5s)
- Progress bar thin line style with hover thumb
- Settings persisted via localStorage

### Fixed
- WebGL canvas frame capture (preserveDrawingBuffer)
- Transparent PNG export (remove black background)
- Dispose NullReferenceException
- Build exclusion for QuickLook subdirectory

## [1.0.0] - 2026-08-24

### Added
- Initial release
- PAG file preview using WebView2 + libpag WebAssembly
- Basic playback controls (play/pause, progress bar)
- QuickLook plugin structure (IViewer implementation)

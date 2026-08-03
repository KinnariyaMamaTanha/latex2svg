# Changelog

All notable changes to this project are documented in this file. The project follows [Semantic Versioning](https://semver.org/).

## [2.1.2] - 2026-08-03

### Changed

- Restricted plugin capabilities to the supported `dankbar-widget` registry value.
- Shortened the automatic image-copy descriptions in both supported languages.

### Removed

- Removed the local-conversion safety note from the settings interface in both supported languages.

## [2.1.1] - 2026-08-03

### Fixed

- Kept CI compatible with Qt releases whose `qmlformat` accepts QML files but not standalone QML JavaScript library files.

## [2.1.0] - 2026-08-03

### Added

- Automatic Chinese or English plugin UI based on the DMS interface locale, with a system-locale fallback.
- Complete English and Simplified Chinese README files.
- Runtime checks for both localized settings variants and the high-resolution preview raster.

### Changed

- SVG previews now rasterize at four times their logical width for sharper rendering on HiDPI displays.
- Clipboard actions now publish `image/svg+xml`, so applications receive an SVG image instead of source-code text.
- The README screenshot is captured from the real workbench at high resolution.

## [2.0.0] - 2026-08-03

### Added

- Dank Bar display modes for text only, icon only, or text with icon.
- Independent automatic save and automatic clipboard-copy settings.
- Manual save support when automatic saving is disabled.
- Runtime SVG preview cache for unsaved conversions.
- Repository privacy checks for personal home-directory paths.

### Changed

- The default output directory is now `~/Pictures/latex2svg`.
- Successful conversion can save and copy the SVG source in one operation.
- User-home paths shown in status messages are abbreviated with `~`.

### Removed

- The desktop widget surface. The plugin is now a Dank Bar widget only.

## [1.0.0] - 2026-08-03

### Added

- Initial Dank Bar and desktop widget surfaces.
- Local LaTeX-to-SVG conversion, preview, saving, and manual source copy.

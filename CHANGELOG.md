# Changelog

All notable changes to this project are documented in this file. The project follows [Semantic Versioning](https://semver.org/).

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

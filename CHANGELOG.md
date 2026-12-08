## Unreleased

- Add a glyph icon variant (`FileExtIconVariant.glyph`) from Extension Icon pack 2. The original icons remain the default.

## 1.0.5

- Guarantee all SVGs ship on pub.dev: safe `.pubignore` / `.gitignore`, `tool/verify_pub_publish_assets.dart`, CI check.
- Document that pub releases before 1.0.5 may have empty `assets/icons/` in the pub cache.

## 1.0.4

- Fix macOS/desktop icon loading: `FileExtIcon` loads SVGs via full `packages/...` asset keys and `DefaultAssetBundle` (reliable on macOS).
- README: macOS desktop setup and file_picker entitlements.

## 1.0.1

- Ship `assets/icons/` SVGs on pub.dev (`.pubignore` no longer excludes them).

## 1.0.0

- Initial Flutter release: extension map, SVG assets, `FileExtIcon` widget, and load helpers.
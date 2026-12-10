## 1.0.2

- Add glyph icon variant (`FileExtIconVariant.glyph`) and bundled `assets/glyph/` SVGs.
- Fix macOS and desktop icon loading via full `packages/...` asset keys and `DefaultAssetBundle`.
- Ship all SVG assets on pub.dev (safe `.pubignore` / `.gitignore`, `tool/verify_pub_publish_assets.dart`).
- Add `example/` demo app for pub.dev.
- Exclude local `build/` and other artifacts from the pub.dev tarball.

## 1.0.0

- Initial Flutter release: extension map, SVG assets, `FileExtIcon` widget, and load helpers.
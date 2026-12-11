## 1.0.4

- **Fix pub.dev score regression in 1.0.3:** `.pubignore` no longer uses `src/`, which accidentally omitted `lib/src/` from the published package (0 platform points, broken analysis). Use `/src/` for legacy root folder only.
- `tool/verify_pub_publish_assets.dart` fails if ignore rules would drop `lib/src/`.

## 1.0.3

- Add an `example/` app that shows the standard icons next to the glyph icons.
- Keep `build/` and other local artifacts out of the pub.dev package.
- Count glyph SVGs in the publish asset check.

## 1.0.2

- Add glyph icon variant (`FileExtIconVariant.glyph`) and bundled `assets/glyph/` SVGs.
- Fix macOS and desktop icon loading via full `packages/...` asset keys and `DefaultAssetBundle`.
- Ship all SVG assets on pub.dev (safe `.pubignore` / `.gitignore`, `tool/verify_pub_publish_assets.dart`).

## 1.0.0

- Initial Flutter release: extension map, SVG assets, `FileExtIcon` widget, and load helpers.
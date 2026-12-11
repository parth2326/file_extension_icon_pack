# File extension icons (Flutter package)

**Open-source, MIT** file type icons by extension for **Flutter**. Add a dependency, use one widget or helper, and get the right SVG for any filename or extension.

## Identifiers

| Kind | Value | Where |
|------|--------|--------|
| **pub.dev / Dart package** | `file_extension_icon_pack` | `pubspec.yaml` → `name:` |
| **Bundle ID / application id** | `com.arpan.fileextentionicon` | Use in **your app** (`AndroidManifest`, Xcode, etc.) — this repo is a **library** and has no app bundle of its own |
| **Import** | `package:file_extension_icon_pack/file_extension_icon_pack.dart` | Your Flutter code |
| **Constants** | `kDartPackageName`, `kBundleIdentifier` | Exported from the package |

The pub package name (`file_extension_icon_pack`) is separate from your app bundle id (`com.arpan.fileextentionicon`).

- MIT licensed — use anywhere, commercially or not
- **Governed by you:** public can use freely; changes only via **Pull Requests** you review ([CONTRIBUTING.md](./CONTRIBUTING.md))
- SVG assets under `assets/icons/` (default) and `assets/glyph/` (glyph variant)

## Supported platforms

Works on every Flutter embedder — **no native plugin code**:

| Platform | Supported |
|----------|-----------|
| Android | Yes |
| iOS | Yes |
| Web | Yes |
| Windows | Yes |
| macOS | Yes |
| Linux | Yes |

APIs use bundled SVG assets and `flutter_svg` only. Check programmatically with `supportedPlatforms` / `isSupportedPlatform()` from this package.

### macOS (desktop)

1. Enable macOS on your **app** (not just this package):

   ```bash
   flutter config --enable-macos-desktop
   flutter create --platforms=macos .
   ```

2. After adding this dependency, run:

   ```bash
   flutter pub get
   flutter clean
   flutter run -d macos
   ```

3. Icons load via full `packages/file_extension_icon_pack/...` asset keys (same as iOS/Android/Windows).

4. If you also use **file_picker** for uploads, add to `macos/Runner/DebugProfile.entitlements` and `Release.entitlements`:

   ```xml
   <key>com.apple.security.files.user-selected.read-only</key>
   <true/>
   ```

   Without that, the picker may say it is not supported on macOS (that message comes from the picker plugin, not from this icon package).

## Install

```yaml
dependencies:
  file_extension_icon_pack: ^1.0.4
```

> **pub.dev:** Use **1.0.4 or newer**. Avoid **1.0.3** (broken publish: `lib/src/` was missing). **1.0.0** may have empty `assets/icons/` in the cache.

## Example

See the [`example/`](example/) app (standard vs glyph icons):

```bash
cd example
flutter pub get
flutter run
```

> Repository: [github.com/parth2326/file_extension_icon_pack](https://github.com/parth2326/file_extension_icon_pack). For local development, use `path` or `git` until the package is on pub.dev.

## Usage

### Widget

```dart
import 'package:file_extension_icon_pack/file_extension_icon_pack.dart';

FileExtIcon('quarterly-report.xlsx', size: 40);
FileExtIcon('pdf', size: 24, color: Colors.red);
```

Leave `variant` unset to keep the original icon set.

### Glyph icons

Glyph icons are a second artwork set in `assets/glyph/`. Pass `FileExtIconVariant.glyph` to load them. The same filename or extension still picks the icon; only the artwork changes.

```dart
FileExtIcon(
  'report.pdf',
  variant: FileExtIconVariant.glyph,
  size: 40,
);

FileExtIcon('slides.pptx', variant: FileExtIconVariant.glyph);
```

The load helpers take the same variant:

```dart
iconAssetKey('photo.png', variant: FileExtIconVariant.glyph);
// packages/file_extension_icon_pack/assets/glyph/png.svg

iconPackageAssetPath('photo.png', variant: FileExtIconVariant.glyph);
// assets/glyph/png.svg

final svg = await loadIconSvg(
  'report.pdf',
  variant: FileExtIconVariant.glyph,
);
final dataUrl = await loadIconDataUrl(
  'report.pdf',
  variant: FileExtIconVariant.glyph,
);
```

`SvgPicture.asset` uses the relative path plus the package name:

```dart
SvgPicture.asset(
  iconPackageAssetPath('report.pdf', variant: FileExtIconVariant.glyph),
  package: kPackageName,
  width: 32,
  height: 32,
);
```

If a glyph file is missing for that extension, the widget falls back to the original icon for the same type, then to the generic file icon. Unknown extensions such as `.xyz` use `assets/icons/file.svg`, because the glyph pack has no generic file icon.

```dart
listGlyphIconIds(); // ids shipped under assets/glyph/
```

### Resolve paths and load SVG

```dart
iconAssetKey('photo.png'); // packages/file_extension_icon_pack/assets/icons/...

final svg = await loadIconSvg('report.pdf');
final dataUrl = await loadIconDataUrl('report.pdf');

resolveIconId('archive.tar.gz'); // gz → archive
```

### Lists

```dart
listSupportedExtensions();
listIconIds();
listGlyphIconIds();
```

## API

| API | Description |
|-----|-------------|
| `FileExtIcon(name, …)` | Widget showing the icon. Default artwork is the original set |
| `FileExtIconVariant.glyph` | Pass as `variant:` to load glyph icons from `assets/glyph/` |
| `resolveIconId(name)` | Icon id without loading assets |
| `iconAssetKey(name, {variant})` | Flutter asset key. Glyph variant points at `assets/glyph/` |
| `iconPackageAssetPath(name, {variant})` | Path for `SvgPicture.asset` plus `package: kPackageName` |
| `loadIconSvg` / `loadIconDataUrl` | Load asset content. Both accept `variant:` |
| `listGlyphIconIds()` | Glyph icon ids shipped in this package |
| `normalizeExtension(input)` | `foo.bar.pdf` → `pdf` |
| `extensionToIcon` | Extension → icon id map |

## Publish to pub.dev

See [PUBLISHING.md](./PUBLISHING.md).

## Development

This project uses [FVM](https://fvm.app) (see `.fvmrc`).

```bash
fvm flutter pub get
fvm flutter analyze
fvm flutter test
```

## Governance summary

| Who | Can use | Can change the repo | Can publish |
|-----|---------|---------------------|-------------|
| Public | Yes (MIT) | No — PR only | No |
| Maintainer (you) | Yes | Merge/reject PRs | Yes (pub.dev) |

## License

MIT — see [LICENSE](./LICENSE).
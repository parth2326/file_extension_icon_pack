# Publishing to pub.dev

**pub.dev** is the registry Flutter apps use (`flutter pub add file_extension_icon_pack`).

## Before first publish

1. Repository: https://github.com/parth2326/file_extension_icon_pack
2. Confirm `file_extension_icon_pack` is available on [pub.dev](https://pub.dev) (or change `name:` in `pubspec.yaml`).
3. Log in at [pub.dev](https://pub.dev) and complete publisher verification (GitHub or domain).

## Validate locally

From the repository root:

```bash
fvm flutter pub get
fvm flutter analyze
fvm flutter test
dart pub publish --dry-run
```

Fix analyzer issues, missing files, or oversized assets reported by `--dry-run`.

**Verify icons are in the archive** (required — empty `assets/icons/` breaks every platform):

```bash
dart run tool/verify_pub_publish_assets.dart
flutter pub publish --dry-run
```

In the dry-run listing, you must see many files under `assets/icons/*.svg` (124+).  
Never add `icons/`, `assets/`, or `*.svg` to `.pubignore` (that pattern also matches `assets/icons/`).

Consumers should use **1.0.4+** on pub.dev. **Do not use 1.0.3** — bare `src/` in `.pubignore` dropped `lib/src/`. **1.0.0** may have shipped without SVG assets.

Never add `src/` to `.pubignore` (use `/src/` for a legacy root folder only).

Target **160/160** pub points: `CHANGELOG.md` must match `version:` in `pubspec.yaml`, include an `example/` package, and keep `build/` out of the tarball (see `.pubignore`).

```bash
dart pub global run pana . --flutter-sdk <path-to-flutter-sdk>
```

## Publish

```bash
dart pub publish
```

Bump `version` in `pubspec.yaml` and update `CHANGELOG.md` for each release after merging to `main`.

## Consumers

```yaml
dependencies:
  file_extension_icon_pack: ^1.0.4
```

```dart
import 'package:file_extension_icon_pack/file_extension_icon_pack.dart';

FileExtIcon('document.pdf');
```
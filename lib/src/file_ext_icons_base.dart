import 'dart:convert';

import 'package:flutter/services.dart';

import 'extension_map.dart';
import 'icon_fallback.dart';
import 'icon_ids.dart';
import 'icon_variant.dart';
import 'parse.dart';

/// Icon id used when no extension matches or the asset is missing.
const String defaultIconId = 'file';

/// Maps an icon id to a bundled asset id (case-insensitive).
String resolveBundledIconId(String iconId) {
  final normalized = iconId.toLowerCase();
  for (final id in kIconIds) {
    if (id.toLowerCase() == normalized) {
      return id;
    }
  }
  return fallbackBundledIconId(normalized);
}

/// Resolves the icon id from a path, filename, and/or bare extension.
///
/// Same resolution order as [FileExtIcon] — see [filenameForIconResolution].
String resolveIconIdFrom({
  String name = '',
  String? path,
  String? extension,
}) {
  return resolveIconId(
    filenameForIconResolution(
      name: name,
      path: path,
      extension: extension,
    ),
  );
}

/// Resolves the icon id for [extensionOrFilename] without loading assets.
///
/// Accepts a full path, filename (`report.pdf`), bare extension (`pdf` / `.pdf`),
/// or any string [normalizeExtension] understands.
String resolveIconId(String extensionOrFilename) {
  final ext = normalizeExtension(extensionOrFilename);
  if (ext.isEmpty) return defaultIconId;
  final mapped = (extensionToIcon[ext] ?? ext).toLowerCase();
  return resolveBundledIconId(mapped);
}

/// Full Flutter asset key from [name], [path], and/or [extension].
String iconAssetKeyFrom({
  String name = '',
  String? path,
  String? extension,
  FileExtIconVariant variant = FileExtIconVariant.standard,
}) {
  return iconAssetKeyForId(
    resolveIconIdFrom(name: name, path: path, extension: extension),
    variant: variant,
  );
}

/// Full Flutter asset key for the icon (use with [RootBundle.loadString]).
String iconAssetKey(
  String extensionOrFilename, {
  FileExtIconVariant variant = FileExtIconVariant.standard,
}) {
  final iconId = resolveIconId(extensionOrFilename);
  return iconAssetKeyForId(iconId, variant: variant);
}

/// Full asset key for a specific [iconId] (for [RootBundle]).
///
/// [FileExtIconVariant.glyph] uses `assets/glyph/` when that id is shipped
/// there. Otherwise the original icon in `assets/icons/` is used.
String iconAssetKeyForId(
  String iconId, {
  FileExtIconVariant variant = FileExtIconVariant.standard,
}) {
  final id = resolveBundledIconId(iconId);
  final directory = _directoryFor(id, variant);
  return 'packages/$kPackageName/$directory/$id.svg';
}

/// Relative asset path from [name], [path], and/or [extension].
String iconPackageAssetPathFrom({
  String name = '',
  String? path,
  String? extension,
  FileExtIconVariant variant = FileExtIconVariant.standard,
}) {
  return iconPackageAssetPathForId(
    resolveIconIdFrom(name: name, path: path, extension: extension),
    variant: variant,
  );
}

/// Path relative to this package root (use with `SvgPicture.asset` and [kPackageName]).
String iconPackageAssetPath(
  String extensionOrFilename, {
  FileExtIconVariant variant = FileExtIconVariant.standard,
}) {
  final iconId = resolveIconId(extensionOrFilename);
  return iconPackageAssetPathForId(iconId, variant: variant);
}

/// Relative asset path for a specific [iconId] (for `SvgPicture.asset` + `package:`).
String iconPackageAssetPathForId(
  String iconId, {
  FileExtIconVariant variant = FileExtIconVariant.standard,
}) {
  final id = resolveBundledIconId(iconId);
  final directory = _directoryFor(id, variant);
  return '$directory/$id.svg';
}

String _directoryFor(String iconId, FileExtIconVariant variant) {
  if (variant == FileExtIconVariant.glyph && _hasGlyph(iconId)) {
    return kGlyphIconsAssetDirectory;
  }
  return kIconsAssetDirectory;
}

bool _hasGlyph(String iconId) {
  final key = iconId.toLowerCase();
  for (final id in kGlyphIconIds) {
    if (id.toLowerCase() == key) return true;
  }
  return false;
}

/// Loads raw SVG markup from [name], [path], and/or [extension].
Future<String> loadIconSvgFrom({
  String name = '',
  String? path,
  String? extension,
  FileExtIconVariant variant = FileExtIconVariant.standard,
}) {
  return loadIconSvgForId(
    resolveIconIdFrom(name: name, path: path, extension: extension),
    variant: variant,
  );
}

/// Loads raw SVG markup for [extensionOrFilename].
Future<String> loadIconSvg(
  String extensionOrFilename, {
  FileExtIconVariant variant = FileExtIconVariant.standard,
}) {
  return loadIconSvgForId(
    resolveIconId(extensionOrFilename),
    variant: variant,
  );
}

/// Loads raw SVG markup for [iconId].
///
/// Uses the full `packages/...` asset key so loading works on macOS and all
/// Flutter desktop/mobile targets when this library is a dependency.
///
/// Glyph loads fall back to the original icon for the same id, then to the
/// generic file icon.
Future<String> loadIconSvgForId(
  String iconId, {
  FileExtIconVariant variant = FileExtIconVariant.standard,
}) async {
  final resolved = resolveBundledIconId(iconId);
  final keys = <String>[
    iconAssetKeyForId(resolved, variant: variant),
    if (variant == FileExtIconVariant.glyph)
      iconAssetKeyForId(resolved, variant: FileExtIconVariant.standard),
    iconAssetKeyForId(defaultIconId),
  ];
  for (final key in keys.toSet()) {
    try {
      return await rootBundle.loadString(key);
    } catch (_) {}
  }
  return rootBundle.loadString(iconAssetKeyForId(defaultIconId));
}

/// Returns whether [assetKey] exists in the current asset bundle (for debugging).
Future<bool> iconAssetExists(String assetKey) async {
  try {
    await rootBundle.load(assetKey);
    return true;
  } catch (_) {
    return false;
  }
}

/// Returns a `data:image/svg+xml;base64,...` URL for [extensionOrFilename].
Future<String> loadIconDataUrl(
  String extensionOrFilename, {
  FileExtIconVariant variant = FileExtIconVariant.standard,
}) async {
  final svg = await loadIconSvg(extensionOrFilename, variant: variant);
  final base64 = base64Encode(utf8.encode(svg));
  return 'data:image/svg+xml;base64,$base64';
}

/// Extension keys supported by [extensionToIcon] (lowercase, no dot).
List<String> listSupportedExtensions() {
  return extensionToIcon.keys.toList()..sort();
}

/// Icon asset ids available in this package.
List<String> listIconIds() => List<String>.from(kIconIds)..sort();

/// Glyph icon asset ids shipped under [kGlyphIconsAssetDirectory].
List<String> listGlyphIconIds() => List<String>.from(kGlyphIconIds)..sort();
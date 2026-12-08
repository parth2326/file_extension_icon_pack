import 'dart:convert';

import 'package:flutter/services.dart';

import 'extension_map.dart';
import 'icon_fallback.dart';
import 'icon_ids.dart';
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
}) {
  return iconAssetKeyForId(
    resolveIconIdFrom(name: name, path: path, extension: extension),
  );
}

/// Full Flutter asset key for the icon (use with [RootBundle.loadString]).
String iconAssetKey(String extensionOrFilename) {
  final iconId = resolveIconId(extensionOrFilename);
  return iconAssetKeyForId(iconId);
}

/// Full asset key for a specific [iconId] (for [RootBundle]).
String iconAssetKeyForId(String iconId) {
  final id = resolveBundledIconId(iconId);
  return 'packages/$kPackageName/$kIconsAssetDirectory/$id.svg';
}

/// Relative asset path from [name], [path], and/or [extension].
String iconPackageAssetPathFrom({
  String name = '',
  String? path,
  String? extension,
}) {
  return iconPackageAssetPathForId(
    resolveIconIdFrom(name: name, path: path, extension: extension),
  );
}

/// Path relative to this package root (use with `SvgPicture.asset` and [kPackageName]).
String iconPackageAssetPath(String extensionOrFilename) {
  final iconId = resolveIconId(extensionOrFilename);
  return iconPackageAssetPathForId(iconId);
}

/// Relative asset path for a specific [iconId] (for `SvgPicture.asset` + `package:`).
String iconPackageAssetPathForId(String iconId) {
  final id = resolveBundledIconId(iconId);
  return '$kIconsAssetDirectory/$id.svg';
}

/// Loads raw SVG markup from [name], [path], and/or [extension].
Future<String> loadIconSvgFrom({
  String name = '',
  String? path,
  String? extension,
}) {
  return loadIconSvgForId(
    resolveIconIdFrom(name: name, path: path, extension: extension),
  );
}

/// Loads raw SVG markup for [extensionOrFilename].
Future<String> loadIconSvg(String extensionOrFilename) {
  return loadIconSvgForId(resolveIconId(extensionOrFilename));
}

/// Loads raw SVG markup for [iconId].
///
/// Uses the full `packages/...` asset key so loading works on macOS and all
/// Flutter desktop/mobile targets when this library is a dependency.
Future<String> loadIconSvgForId(String iconId) async {
  final key = iconAssetKeyForId(iconId);
  try {
    return await rootBundle.loadString(key);
  } catch (_) {
    return rootBundle.loadString(iconAssetKeyForId(defaultIconId));
  }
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
Future<String> loadIconDataUrl(String extensionOrFilename) async {
  final svg = await loadIconSvg(extensionOrFilename);
  final base64 = base64Encode(utf8.encode(svg));
  return 'data:image/svg+xml;base64,$base64';
}

/// Extension keys supported by [extensionToIcon] (lowercase, no dot).
List<String> listSupportedExtensions() {
  return extensionToIcon.keys.toList()..sort();
}

/// Icon asset ids available in this package.
List<String> listIconIds() => List<String>.from(kIconIds)..sort();
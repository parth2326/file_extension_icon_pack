// Regenerates lib/src/icon_ids.dart and lib/src/extension_map.dart from
// tool/figma_icon_manifest.json after icons are downloaded.
//
//   dart run tool/generate_icon_registry.dart

import 'dart:convert';
import 'dart:io';

void main() {
  final manifestFile = File('tool/figma_icon_manifest.json');
  if (!manifestFile.existsSync()) {
    stderr.writeln('Missing tool/figma_icon_manifest.json');
    exit(1);
  }

  final list = (jsonDecode(manifestFile.readAsStringSync()) as List)
      .cast<Map<String, dynamic>>();

  final extensionToAsset = <String, String>{};
  final seenExt = <String>{};

  for (final entry in list) {
    final ext = (entry['ext'] as String).toLowerCase();
    final nodeId = entry['nodeId'] as String;

    if (nodeId == '260:7663') continue; // duplicate .mp3 frame

    final asset = nodeId == '260:7199' ? 'key_ssl' : ext;

    if (seenExt.contains(ext) && nodeId != '260:7199') continue;
    seenExt.add(ext);

    extensionToAsset[ext] = asset;
  }

  const aliases = <String, String>{
    'md': 'txt',
    'markdown': 'txt',
    'tex': 'txt',
    'mjs': 'js',
    'cjs': 'js',
    'jsx': 'js',
    'tsx': 'ts',
    'mts': 'ts',
    'cts': 'ts',
    'scss': 'css',
    'sass': 'css',
    'less': 'css',
    'h': 'cpp',
    'hpp': 'cpp',
    'cc': 'cpp',
    'cxx': 'cpp',
    'kts': 'kt',
    'kt': 'java',
    'sh': 'bat',
    'bash': 'bat',
    'zsh': 'bat',
    'ps1': 'bat',
    'dockerfile': 'exe',
    'yml': 'xml',
    'yaml': 'xml',
    'toml': 'ini',
    'env': 'ini',
    'deb': 'tar',
    'rpm': 'tar',
    'ipa': 'app',
    'wasm': 'dll',
    'woff': 'woff2',
    'sqlite3': 'sqlite',
  };

  for (final e in aliases.entries) {
    extensionToAsset.putIfAbsent(e.key, () => e.value);
  }

  final iconsDir = Directory('assets/icons');
  final onDisk = iconsDir.existsSync()
      ? iconsDir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.svg'))
          .map((f) => f.uri.pathSegments.last.replaceAll('.svg', ''))
          .toSet()
      : <String>{};

  // Only list assets that exist on disk so runtime resolution matches bundles.
  final ids = onDisk.toList()..sort();
  if (!ids.contains('file')) {
    ids.insert(0, 'file');
  }

  File('lib/src/icon_ids.dart').writeAsStringSync(_iconIdsFile(ids));
  File('lib/src/extension_map.dart')
      .writeAsStringSync(_extensionMapFile(extensionToAsset));

  stdout.writeln(
    'Wrote ${ids.length} icon ids, ${extensionToAsset.length} extensions.',
  );
}

String _iconIdsFile(List<String> ids) {
  final body = ids.map((id) => "  '$id',").join('\n');
  return '''
/// SVG icon ids shipped under [kIconsAssetDirectory].
/// Generated from Figma — see [tool/figma_icon_manifest.json].
const List<String> kIconIds = [
$body
];

/// Package name as declared in [pubspec.yaml].
const String kPackageName = 'file_extension_icon_pack';

/// Asset directory relative to the package root (see `pubspec.yaml` `flutter.assets`).
const String kIconsAssetDirectory = 'assets/icons';
''';
}

String _extensionMapFile(Map<String, String> map) {
  final keys = map.keys.toList()..sort();
  final lines = keys.map((k) => "  '$k': '${map[k]}',").join('\n');
  return '''
/// Maps normalized file extensions to icon asset ids (filename without `.svg`).
///
/// Primary icons from Figma Teamlocus Tank — Extension Icon pack.
const Map<String, String> extensionToIcon = {
$lines
};
''';
}
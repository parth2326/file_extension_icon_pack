import 'icon_ids.dart';

/// Picks a shipped icon when the mapped Figma id is not bundled yet.
///
/// Keeps previews meaningful until all SVGs are downloaded (see `tool/FIGMA.md`).
String fallbackBundledIconId(String mappedIconId) {
  final id = mappedIconId.toLowerCase();
  if (_hasBundled(id)) return _canonical(id);

  for (final entry in _categoryFallback.entries) {
    final bundled = entry.key;
    if (!_hasBundled(bundled)) continue;
    if (entry.value.contains(id)) return bundled;
  }

  // Alias targets from generate_icon_registry.dart (values that may not be on disk).
  var cursor = id;
  for (var depth = 0; depth < 8; depth++) {
    final alias = _aliasTargets[cursor];
    if (alias == null) break;
    if (_hasBundled(alias)) return _canonical(alias);
    cursor = alias;
  }

  return 'file';
}

bool _hasBundled(String id) {
  final key = id.toLowerCase();
  for (final bundled in kIconIds) {
    if (bundled.toLowerCase() == key) return true;
  }
  return false;
}

String _canonical(String id) {
  final key = id.toLowerCase();
  for (final bundled in kIconIds) {
    if (bundled.toLowerCase() == key) return bundled;
  }
  return 'file';
}

/// Unbundled icon id → first alias hop (from the generator’s alias table).
const Map<String, String> _aliasTargets = {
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

/// Bundled category representatives for common unbundled ids.
const Map<String, Set<String>> _categoryFallback = {
  'jpg': {'svg'},
  'gif': {'bmp', 'tiff', 'ico', 'heic'},
  'png': {'png'},
  'mp4': {
    'aac',
    'ogg',
    'wma',
    'opus',
    'm4a',
    'wav',
    'flac',
    'wmv',
    'webm',
    'mkv',
    'flv',
    'mpeg',
    '3gp',
  },
  'zip': {'gz', 'bz2', 'xz', 'iso'},
  'xlsx': {'xlsm', 'ods'},
  'csv': {'tsv'},
  'txt': {'md', 'markdown'},
  'html': {'htm'},
  'js': {'mjs', 'cjs', 'jsx'},
  'docx': {'ppt', 'odt', 'rtf', 'pps', 'ppsx', 'odp', 'key'},
  'pptx': {'pptx'},
  'doc': {'doc'},
  'pdf': {'epub', 'djvu', 'azw', 'azw3', 'mobi'},
};
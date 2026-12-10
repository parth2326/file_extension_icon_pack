// Fails if SVG assets would not ship to pub.dev (run in CI before release).
//
//   dart run tool/verify_pub_publish_assets.dart

import 'dart:io';

const _minSvgCount = 100;

void main() {
  final errors = <String>[];

  final iconsDir = Directory('assets/icons');
  if (!iconsDir.existsSync()) {
    errors.add('Missing directory assets/icons/');
  } else {
    final svgs = iconsDir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.svg'))
        .toList();
    if (svgs.length < _minSvgCount) {
      errors.add(
        'Expected at least $_minSvgCount SVG files in assets/icons/, found ${svgs.length}.',
      );
    }
  }

  final glyphDir = Directory('assets/glyph');
  if (!glyphDir.existsSync()) {
    errors.add('Missing directory assets/glyph/');
  } else {
    final glyphSvgs = glyphDir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.svg'))
        .length;
    if (glyphSvgs < _minSvgCount) {
      errors.add(
        'Expected at least $_minSvgCount SVG files in assets/glyph/, found $glyphSvgs.',
      );
    }
  }

  _checkIgnoreFile('.pubignore', errors);
  _checkIgnoreFile('.gitignore', errors);

  if (errors.isNotEmpty) {
    stderr.writeln('Pub asset verification FAILED:');
    for (final e in errors) {
      stderr.writeln('  - $e');
    }
    stderr.writeln('');
    stderr.writeln(
      'Do not add patterns like icons/, *.svg, or assets/ to .pubignore — '
      'they remove assets/icons/ from the pub.dev archive.',
    );
    exit(1);
  }

  final count = iconsDir
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.svg'))
      .length;
  final glyphCount = glyphDir
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.svg'))
      .length;
  stdout.writeln(
    'OK: $count SVG(s) in assets/icons/, $glyphCount in assets/glyph/; '
    'ignore rules safe for pub publish.',
  );
}

void _checkIgnoreFile(String path, List<String> errors) {
  final file = File(path);
  if (!file.existsSync()) return;

  const sample = 'assets/icons/pdf.svg';
  for (final raw in file.readAsLinesSync()) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    if (_patternWouldExcludePackageIcons(line, sample)) {
      errors.add('$path contains "$line" which can exclude $sample from pub publish.');
    }
  }
}

bool _patternWouldExcludePackageIcons(String pattern, String assetPath) {
  final p = pattern.replaceAll(r'\', '/');

  if (p == 'icons' || p == 'icons/' || p == '**/icons' || p == '**/icons/**') {
    return assetPath.contains('/icons/');
  }
  if (p == 'assets/' || p == 'assets/**' || p == '**/assets/**') {
    return assetPath.startsWith('assets/');
  }
  if (p == '*.svg' || p == '**/*.svg') {
    return assetPath.endsWith('.svg');
  }
  if (p == '/icons/' || p == '/icons') {
    return false;
  }
  return false;
}
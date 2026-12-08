// Removes the Figma export canvas background from all icons in assets/icons/.
//
//   dart run tool/strip_svg_canvas_background.dart

import 'dart:io';

/// Figma export canvas fill on some frames (74×74 or 74×80).
final _canvasBackground = RegExp(
  r'\s*<rect\s+width="74"\s+height="\d+"\s+fill="#1[eE]1[eE]1[eE]"\s*/>\s*',
);

void main() {
  var changed = 0;
  for (final path in ['assets/icons', 'assets/glyph']) {
    final dir = Directory(path);
    if (!dir.existsSync()) continue;
    for (final file in dir.listSync().whereType<File>()) {
      if (!file.path.endsWith('.svg')) continue;
      var text = file.readAsStringSync();
      final original = text;
      text = text.replaceAll(_canvasBackground, '\n');
      if (text != original) {
        file.writeAsStringSync(text);
        changed++;
        stdout.writeln('Stripped background: $path/${file.uri.pathSegments.last}');
      }
    }
  }

  stdout.writeln('Done. Updated $changed file(s).');
}
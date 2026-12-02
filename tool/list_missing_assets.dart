// Lists icon asset ids from the manifest that are not on disk yet.
//   dart run tool/list_missing_assets.dart

import 'dart:convert';
import 'dart:io';

void main() {
  final manifest = (jsonDecode(
    File('tool/figma_icon_manifest.json').readAsStringSync(),
  ) as List)
      .cast<Map<String, dynamic>>();

  final onDisk = Directory('assets/icons')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.svg'))
      .map((f) => f.uri.pathSegments.last.replaceAll('.svg', ''))
      .toSet();

  final missing = <Map<String, String>>[];
  for (final entry in manifest) {
    final nodeId = entry['nodeId'] as String;
    if (nodeId == '260:7663') continue;
    var asset = entry['ext'] as String;
    if (nodeId == '260:7199') asset = 'key_ssl';
    if (onDisk.contains(asset)) continue;
    missing.add({'asset': asset, 'nodeId': nodeId});
  }

  stdout.writeln('On disk: ${onDisk.length}, missing: ${missing.length}');
  for (final row in missing) {
    stdout.writeln('${row['asset']}\t${row['nodeId']}');
  }
}
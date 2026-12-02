// Downloads only SVG assets that are not yet on disk (requires FIGMA_TOKEN).
//
//   set FIGMA_TOKEN=figd_...
//   dart run tool/fetch_missing_figma_icons.dart
//   dart run tool/generate_icon_registry.dart

import 'dart:convert';
import 'dart:io';

const _fileKey = 'IpO8Uu3xfjwsn1a3m6BdnD';

Future<void> main() async {
  final token = Platform.environment['FIGMA_TOKEN'];
  if (token == null || token.isEmpty) {
    stderr.writeln('Set FIGMA_TOKEN to a Figma personal access token.');
    exit(1);
  }

  final manifest = (jsonDecode(
    File('tool/figma_icon_manifest.json').readAsStringSync(),
  ) as List)
      .cast<Map<String, dynamic>>();

  final outDir = Directory('assets/icons');
  outDir.createSync(recursive: true);

  final onDisk = outDir
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.svg'))
      .map((f) => f.uri.pathSegments.last.replaceAll('.svg', ''))
      .toSet();

  final pending = <({String nodeId, String asset})>[];
  for (final entry in manifest) {
    final nodeId = entry['nodeId'] as String;
    if (nodeId == '260:7663') continue;
    var asset = entry['ext'] as String;
    if (nodeId == '260:7199') asset = 'key_ssl';
    if (onDisk.contains(asset)) continue;
    pending.add((nodeId: nodeId, asset: asset));
  }

  if (pending.isEmpty) {
    stdout.writeln('All manifest icons are already on disk.');
    return;
  }

  stdout.writeln('Fetching ${pending.length} missing icons...');
  final client = HttpClient();

  const batchSize = 40;
  for (var i = 0; i < pending.length; i += batchSize) {
    final batch = pending.skip(i).take(batchSize).toList();
    final ids = batch.map((e) => e.nodeId).join(',');
    final uri = Uri.parse(
      'https://api.figma.com/v1/images/$_fileKey?ids=$ids&format=svg',
    );
    final request = await client.getUrl(uri);
    request.headers.set('X-Figma-Token', token);
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    if (response.statusCode != 200) {
      stderr.writeln('Figma API ${response.statusCode}: $body');
      exit(1);
    }
    final decoded = jsonDecode(body) as Map<String, dynamic>;
    final err = decoded['err'];
    if (err != null) {
      stderr.writeln('Figma error: $err');
      exit(1);
    }
    final images = (decoded['images'] as Map).cast<String, String?>();

    for (final item in batch) {
      final url = images[item.nodeId];
      if (url == null) {
        stderr.writeln('No export for ${item.asset} (${item.nodeId})');
        continue;
      }
      final file = File('${outDir.path}/${item.asset}.svg');
      final svgRequest = await client.getUrl(Uri.parse(url));
      final svgResponse = await svgRequest.close();
      await file.writeAsBytes(await svgResponse.fold<List<int>>(
        <int>[],
        (previous, element) => previous..addAll(element),
      ));
      stdout.writeln('Wrote ${item.asset}.svg');
    }

    await Future<void>.delayed(const Duration(milliseconds: 400));
  }

  client.close(force: true);
  stdout.writeln(
    'Done. Run: dart run tool/strip_svg_canvas_background.dart '
    '&& dart run tool/generate_icon_registry.dart',
  );
}
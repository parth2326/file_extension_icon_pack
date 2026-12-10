import 'package:file_extension_icon_pack/file_extension_icon_pack.dart';
import 'package:flutter/widgets.dart';

void main() {
  runApp(
    const Directionality(
      textDirection: TextDirection.ltr,
      child: FileExtensionIconPackExampleApp(),
    ),
  );
}

/// Small gallery of standard and glyph file-type icons.
class FileExtensionIconPackExampleApp extends StatelessWidget {
  const FileExtensionIconPackExampleApp({super.key});

  static const _samples = <({String label, String lookup})>[
    (label: 'PDF', lookup: 'report.pdf'),
    (label: 'Word', lookup: 'draft.docx'),
    (label: 'Excel', lookup: 'data.xlsx'),
    (label: 'Image', lookup: 'photo.png'),
    (label: 'Archive', lookup: 'backup.zip'),
    (label: 'Code', lookup: 'main.dart'),
  ];

  @override
  Widget build(BuildContext context) {
    const titleStyle = TextStyle(fontSize: 18, fontWeight: FontWeight.w600);
    const labelStyle = TextStyle(fontSize: 14, fontWeight: FontWeight.w500);
    const bodyStyle = TextStyle(fontSize: 13);
    const captionStyle = TextStyle(fontSize: 12, color: Color(0xFF616161));

    return ColoredBox(
      color: const Color(0xFFFAFAFA),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('File extension icons', style: titleStyle),
            const SizedBox(height: 8),
            Text(
              'resolveIconId: ${resolveIconId('notes.pdf')}',
              style: captionStyle,
            ),
            const SizedBox(height: 16),
            for (final sample in _samples) ...[
              Text(sample.label, style: labelStyle),
              const SizedBox(height: 8),
              Row(
                children: [
                  FileExtIcon(sample.lookup, size: 40),
                  const SizedBox(width: 16),
                  FileExtIcon(
                    sample.lookup,
                    size: 40,
                    variant: FileExtIconVariant.glyph,
                  ),
                  const SizedBox(width: 16),
                  Text(sample.lookup, style: bodyStyle),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ],
        ),
      ),
    );
  }
}
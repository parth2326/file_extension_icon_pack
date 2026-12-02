import 'package:file_extension_icon_pack/file_extension_icon_pack.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('normalizeExtension', () {
    test('parses dotted extension', () {
      expect(normalizeExtension('report.pdf'), 'pdf');
    });

    test('parses bare extension', () {
      expect(normalizeExtension('pdf'), 'pdf');
      expect(normalizeExtension('.PDF'), 'pdf');
    });

    test('parses full file paths', () {
      expect(normalizeExtension(r'D:\Users\a\report.pdf'), 'pdf');
      expect(normalizeExtension('/var/data/notes.docx'), 'docx');
    });

    test('uses last segment for tar.gz style names', () {
      expect(normalizeExtension('archive.tar.gz'), 'gz');
    });

    test('ignores casing in filenames and paths', () {
      expect(normalizeExtension('Report.PDF'), 'pdf');
      expect(normalizeExtension(r'D:\Docs\INVOICE.PdF'), 'pdf');
      expect(normalizeExtension('photo.PNG'), 'png');
    });
  });

  group('filenameForIconResolution', () {
    test('uses path when name lacks extension', () {
      expect(
        filenameForIconResolution(
          name: 'readme',
          path: r'C:\data\readme.DOCX',
          extension: 'pdf',
        ),
        r'C:\data\readme.DOCX',
      );
    });

    test('uses uppercase extension from picker metadata', () {
      expect(
        resolveIconId(
          filenameForIconResolution(name: 'unnamed', extension: 'PDF'),
        ),
        'pdf',
      );
    });
  });

  group('resolveIconIdFrom', () {
    test('resolves from path only', () {
      expect(
        resolveIconIdFrom(path: r'C:\files\budget.xlsx'),
        'xlsx',
      );
    });

    test('resolves from extension only with or without dot', () {
      expect(resolveIconIdFrom(extension: 'pdf'), 'pdf');
      expect(resolveIconIdFrom(extension: '.PDF'), 'pdf');
    });

    test('resolves from filename in name', () {
      expect(resolveIconIdFrom(name: 'invoice.PDF'), 'pdf');
    });

    test('prefers path over conflicting extension metadata', () {
      expect(
        resolveIconIdFrom(
          name: 'upload',
          path: r'D:\x\slide.pptx',
          extension: 'pdf',
        ),
        'pptx',
      );
    });
  });

  group('resolveIconId', () {
    test('maps known extensions', () {
      expect(resolveIconId('report.pdf'), 'pdf');
      expect(resolveIconId('archive.zip'), 'zip');
    });

    test('resolves via alias to bundled icon', () {
      expect(resolveIconId('notes.md'), 'txt');
    });

    test('resolves bundled figma extensions', () {
      expect(resolveIconId('model.blend'), 'blend');
    });

    test('category fallback uses closest bundled icon', () {
      expect(resolveIconId('sheet.xlsx'), 'xlsx');
      expect(resolveIconId('clip.mov'), 'mov');
      expect(resolveIconId('pic.gif'), 'gif');
      expect(resolveIconId('data.tsv'), 'tsv');
    });

    test('falls back to generic file icon', () {
      expect(resolveIconId('unknown.xyz'), 'file');
    });

    test('maps extensions regardless of casing', () {
      expect(resolveIconId('BUDGET.XLSX'), 'xlsx');
      expect(resolveIconId('archive.ZIP'), 'zip');
      expect(resolveIconId('PHOTO.JpEg'), 'jpeg');
      expect(resolveIconId('notes.DOCX'), 'docx');
    });

    test('uses bundled jpg mp4 and csv assets', () {
      expect(resolveIconId('photo.jpg'), 'jpg');
      expect(resolveIconId('clip.JPEG'), 'jpeg');
      expect(resolveIconId('movie.mp4'), 'mp4');
      expect(resolveIconId('data.CSV'), 'csv');
    });
  });

  group('iconAssetKey', () {
    test('uses package asset path', () {
      expect(
        iconAssetKey('report.pdf'),
        'packages/file_extension_icon_pack/assets/icons/pdf.svg',
      );
    });

    test('iconPackageAssetPath is relative for SvgPicture', () {
      expect(
        iconPackageAssetPath('report.pdf'),
        'assets/icons/pdf.svg',
      );
    });
  });

  group('FileExtIcon widget', () {
    testWidgets('loads bundled pdf svg from package', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: FileExtIcon('report.pdf', size: 48),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('loads jpg mp4 csv bundled icons', (tester) async {
      for (final name in ['a.jpg', 'b.mp4', 'c.csv']) {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: FileExtIcon(name, size: 48),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('loads pdf icon via uppercase extension metadata', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: FileExtIcon('upload', extension: 'PDF', size: 48),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('lists', () {
    test('listIconIds reflects bundled assets', () {
      expect(listIconIds(), contains('pdf'));
      expect(listIconIds(), contains('file'));
      expect(listIconIds().length, greaterThanOrEqualTo(6));
    });

    test('listSupportedExtensions is sorted', () {
      final keys = listSupportedExtensions();
      expect(keys, equals([...keys]..sort()));
      expect(keys, contains('pdf'));
    });
  });
}
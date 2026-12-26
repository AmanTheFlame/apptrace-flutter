import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:apptrace_flutter/apptrace_flutter.dart';

void main() {
  group('AppFileBrowser', () {
    test('lists directories first, previews truncated text, formats size, deletes', () {
      final dir = Directory.systemTemp.createTempSync('apptrace_flutter_browser_');
      try {
        final sub = Directory('${dir.path}/sub')..createSync();
        final file = File('${dir.path}/alpha.txt')..writeAsStringSync('0123456789');

        final entries = AppFileBrowser.listEntries(dir);
        expect(entries.length, 2);
        expect(entries.first.isDirectory, isTrue);
        expect(entries.first.name, 'sub');
        expect(entries.last.name, 'alpha.txt');

        final preview = AppFileBrowser.readPreview(file, maxChars: 5);
        expect(preview, startsWith('01234'));
        expect(preview, contains('truncated'));

        expect(AppFileBrowser.formatSize(512), '512 B');
        expect(AppFileBrowser.formatSize(2048), '2.0 KB');
        expect(AppFileBrowser.formatSize(1048576), '1.0 MB');

        expect(AppFileBrowser.deleteEntry(sub.path), isTrue);
        expect(sub.existsSync(), isFalse);
      } finally {
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      }
    });
  });

  group('LayoutInspectorHelper', () {
    test('handles null context and formats tree with indentation', () {
      expect(LayoutInspectorHelper.captureTree(null), isEmpty);
      final formatted = LayoutInspectorHelper.formatTree(const [
        LayoutNodeSnapshot(depth: 0, widgetName: 'Scaffold', widthPx: 390, heightPx: 844),
        LayoutNodeSnapshot(depth: 1, widgetName: 'Text', widthPx: 120, heightPx: 24),
      ]);
      expect(formatted, contains('Scaffold (390x844dp)'));
      expect(formatted, contains('  Text (120x24dp)'));
    });

    testWidgets('captures live widget tree nodes', (tester) async {
      List<LayoutNodeSnapshot> captured = const [];
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              captured = LayoutInspectorHelper.captureTree(context, maxNodes: 10);
              return const Text('hi');
            },
          ),
        ),
      );
      expect(captured, isNotEmpty);
      expect(captured.first.widgetName, 'Builder');
    });
  });

  group('AppTraceDbTableDetailScreen', () {
    testWidgets('expands row accordion and filters rows by search', (tester) async {
      final table = DbTable(
        name: 'users',
        type: DbStoreType.sqlite,
        columns: const ['id', 'name'],
        updatedAt: DateTime.now(),
        rows: const [
          {'id': 1, 'name': 'Amina'},
          {'id': 2, 'name': 'Rahim'},
        ],
      );
      await tester.pumpWidget(
        MaterialApp(
          home: AppTraceDbTableDetailScreen(
            table: table,
            palette: AppTracePalette.light,
          ),
        ),
      );

      expect(find.text('#1'), findsOneWidget);
      expect(find.text('#2'), findsOneWidget);

      await tester.tap(find.text('#1'));
      await tester.pump();
      expect(find.text('Amina'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'rahim');
      await tester.pump();
      expect(find.text('Amina'), findsNothing);
      expect(find.text('Rahim'), findsOneWidget);
    });
  });
}

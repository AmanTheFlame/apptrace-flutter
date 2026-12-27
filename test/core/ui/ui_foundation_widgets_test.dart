import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apptrace_flutter/src/core/common/l10n/apptrace_strings.dart';
import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

const _s = AppTraceStrings.english;
const _p = AppTracePalette.light;

Widget _host(Widget child) => MaterialApp(
  home: Scaffold(body: Padding(padding: const EdgeInsets.all(8), child: child)),
);

void main() {
  testWidgets('CommonShimmer shows its builder output after the delay', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        CommonShimmer(
          palette: _p,
          builder: (context, barColor) => const Text('Loading rows'),
        ),
      ),
    );
    expect(find.text('Loading rows'), findsNothing);

    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Loading rows'), findsOneWidget);
  });

  testWidgets('CommonShimmerBar keeps the requested height', (tester) async {
    await tester.pumpWidget(
      _host(
        const SizedBox(
          width: 300,
          child: CommonShimmerBar(
            color: Colors.grey,
            height: 12,
            widthFactor: 0.5,
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byType(CommonShimmerBar)).height, 12);
  });

  testWidgets('CommonFeedListShimmer and CommonCardListShimmer render bars', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const Column(
          children: [
            CommonFeedListShimmer(palette: _p, itemCount: 2),
            CommonCardListShimmer(palette: _p, itemCount: 2),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(CommonShimmerBar), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('CommonJsonShimmer renders skeleton lines', (tester) async {
    await tester.pumpWidget(
      _host(const CommonJsonShimmer(palette: _p, lineCount: 3)),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(CommonShimmerBar), findsNWidgets(3));
  });

  testWidgets('CommonBadge shows its text and icon', (tester) async {
    await tester.pumpWidget(
      _host(
        const CommonBadge(
          contentColor: Colors.blue,
          containerColor: Colors.white,
          borderColor: Colors.blue,
          text: 'GET',
          icon: Icons.bolt,
        ),
      ),
    );

    expect(find.text('GET'), findsOneWidget);
    expect(find.byIcon(Icons.bolt), findsOneWidget);
  });

  testWidgets('CommonPagedBodyEditor exposes the full small body for editing', (
    tester,
  ) async {
    String? changed;
    await tester.pumpWidget(
      _host(
        CommonPagedBodyEditor(
          value: '{"ok":true}',
          onValueChange: (v) => changed = v,
          palette: _p,
        ),
      ),
    );

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, '{"ok":true}');

    await tester.enterText(find.byType(TextField), '{"ok":false}');
    expect(changed, '{"ok":false}');
  });

  testWidgets('CommonFormatPillRow labels every item and reports taps', (
    tester,
  ) async {
    String? selected;
    await tester.pumpWidget(
      _host(
        CommonFormatPillRow<String>(
          palette: _p,
          items: const ['JSON', 'XML'],
          selected: 'JSON',
          labelOf: (item) => item,
          onSelect: (item) => selected = item,
        ),
      ),
    );

    expect(find.text('JSON'), findsOneWidget);
    expect(find.text('XML'), findsOneWidget);

    await tester.tap(find.text('XML'));
    expect(selected, 'XML');
  });

  testWidgets('CommonExpandableGroupCard shows header and toggles child', (
    tester,
  ) async {
    var toggles = 0;
    await tester.pumpWidget(
      _host(
        CommonExpandableGroupCard(
          palette: _p,
          title: 'Headers',
          countLabel: '4',
          expanded: true,
          onToggle: () => toggles++,
          child: const Text('Accept: json'),
        ),
      ),
    );

    expect(find.text('Headers'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('Accept: json'), findsOneWidget);

    await tester.tap(find.text('Headers'));
    expect(toggles, 1);
  });

  testWidgets('CommonJsonModeToggle shows Tree and Raw and reports the mode', (
    tester,
  ) async {
    bool? isTree;
    await tester.pumpWidget(
      _host(
        CommonJsonModeToggle(
          palette: _p,
          isTree: true,
          onChanged: (v) => isTree = v,
          strings: _s,
        ),
      ),
    );

    expect(find.text(_s.jsonTreeLabel), findsOneWidget);
    expect(find.text(_s.jsonRawLabel), findsOneWidget);

    await tester.tap(find.text(_s.jsonRawLabel));
    expect(isTree, isFalse);
  });

  testWidgets('CommonScaffold renders title, subtitle, actions and body', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CommonScaffold(
          palette: _p,
          title: 'Transaction',
          subtitle: 'GET /users',
          actions: [Icon(Icons.share)],
          child: Text('Body content'),
        ),
      ),
    );

    expect(find.text('Transaction'), findsOneWidget);
    expect(find.text('GET /users'), findsOneWidget);
    expect(find.byIcon(Icons.share), findsOneWidget);
    expect(find.text('Body content'), findsOneWidget);
  });

  testWidgets('AppTracePayloadBodyCard collapses nested containers by default', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const AppTracePayloadBodyCard(
          title: 'Response',
          rawBody: '{"a":{"b":{"c":1,"d":2}}}',
          palette: _p,
        ),
      ),
    );

    expect(find.textContaining('{ 2 keys }'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apptrace_flutter/src/core/ui/theme/apptrace_theme.dart';
import 'package:apptrace_flutter/src/feature/compose/app_trace_compose.dart';
import 'package:apptrace_flutter/src/feature/compose/compose_tab.dart';
import 'package:apptrace_flutter/src/feature/compose/recomposition_tracker.dart';

class _Host extends StatefulWidget {
  const _Host({super.key});

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  int clearTrigger = 0;

  void updateClearTrigger(int value) => setState(() => clearTrigger = value);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: ProviderScope(
          child: ComposeTab(
            palette: AppTracePalette.light,
            searchVisible: false,
            clearTrigger: clearTrigger,
          ),
        ),
      ),
    );
  }
}

void main() {
  setUp(RecompositionTracker.clear);
  tearDown(RecompositionTracker.clear);

  testWidgets('shows empty state when nothing is tracked', (tester) async {
    await tester.pumpWidget(const _Host());
    await tester.pump();

    expect(find.text('No Recompositions Tracked'), findsOneWidget);
    expect(
      find.textContaining('AppTraceCompose.track("ScreenName")'),
      findsOneWidget,
    );
  });

  testWidgets('lists tracked composables with summary counts', (tester) async {
    await tester.pumpWidget(const _Host());
    for (var i = 0; i < 3; i++) {
      AppTraceCompose.track('ProductCard', tag: 'Home');
    }
    await tester.pump();
    await tester.pump();

    expect(find.text('1 composables tracked'), findsOneWidget);
    expect(find.text('1 unstable'), findsOneWidget);
    expect(find.text('ProductCard'), findsOneWidget);
    expect(find.text('UNSTABLE'), findsOneWidget);
    expect(find.text('3×'), findsOneWidget);
  });

  testWidgets('clear trigger opens confirmation and clears on confirm', (
    tester,
  ) async {
    final key = GlobalKey<_HostState>();
    await tester.pumpWidget(_Host(key: key));
    AppTraceCompose.track('CardA');
    await tester.pump();
    await tester.pump();

    key.currentState!.updateClearTrigger(1);
    await tester.pumpAndSettle();

    expect(find.text('Clear recompositions?'), findsOneWidget);
    expect(
      find.text(
        'This will reset recomposition counts for all 1 tracked composables.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    await tester.pump();

    expect(RecompositionTracker.entries.value, isEmpty);
    expect(find.text('No Recompositions Tracked'), findsOneWidget);
  });
}

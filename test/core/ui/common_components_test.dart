import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apptrace_flutter/src/core/common/l10n/apptrace_strings.dart';
import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

const _s = AppTraceStrings.english;
const _p = AppTracePalette.light;

Widget _host(Widget child) => MaterialApp(
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  testWidgets('CommonEmptyState shows title and subtitle', (tester) async {
    await tester.pumpWidget(
      _host(
        const CommonEmptyState(
          icon: Icons.storage_rounded,
          title: 'No mock rules yet',
          subtitle: 'Create a mock rule to intercept requests.',
          palette: _p,
        ),
      ),
    );

    expect(find.text('No mock rules yet'), findsOneWidget);
    expect(
      find.text('Create a mock rule to intercept requests.'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.storage_rounded), findsOneWidget);
  });

  testWidgets('CommonSelectionBar shows All and Delete when not all selected', (
    tester,
  ) async {
    var toggled = 0;
    var deleted = 0;
    await tester.pumpWidget(
      _host(
        CommonSelectionBar(
          selectedCount: 3,
          allSelected: false,
          palette: _p,
          onToggleSelectAll: () => toggled++,
          onDeleteClick: () => deleted++,
        ),
      ),
    );

    expect(find.text(_s.selectedCount(3)), findsOneWidget);
    expect(find.text(_s.actionAll), findsOneWidget);
    expect(find.text(_s.actionClear), findsNothing);

    await tester.tap(find.text(_s.actionAll));
    await tester.tap(find.text(_s.actionDelete));
    expect(toggled, 1);
    expect(deleted, 1);
  });

  testWidgets('CommonSelectionBar shows Clear when all selected', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        CommonSelectionBar(
          selectedCount: 8,
          allSelected: true,
          palette: _p,
          onToggleSelectAll: () {},
          onDeleteClick: () {},
        ),
      ),
    );

    expect(find.text(_s.actionClear), findsOneWidget);
    expect(find.text(_s.actionAll), findsNothing);
  });

  testWidgets('CommonSummaryBar renders title, subtitle and trailing', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const CommonSummaryBar(
          title: 'Local Database',
          subtitle: '4 tables · 128 rows',
          palette: _p,
          useMonospaceTitle: true,
          trailing: [Text('SQLite')],
        ),
      ),
    );

    expect(find.text('Local Database'), findsOneWidget);
    expect(find.text('4 tables · 128 rows'), findsOneWidget);
    expect(find.text('SQLite'), findsOneWidget);
  });

  testWidgets('CommonTabBar shows labels with counts and reports taps', (
    tester,
  ) async {
    int? tapped;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 390,
            child: CommonTabBar(
              tabs: const [
                CommonTabItem(label: 'All', count: 12),
                CommonTabItem(label: 'HTTP', count: 9),
                CommonTabItem(label: 'Crashes', count: 1),
                CommonTabItem(label: 'ANR', count: 1),
              ],
              selectedIndex: 0,
              palette: _p,
              onTabSelected: (i) => tapped = i,
            ),
          ),
        ),
      ),
    );

    expect(find.text('HTTP'), findsOneWidget);
    expect(find.text(' (9)'), findsOneWidget);

    await tester.tap(find.text('HTTP'));
    expect(tapped, 1);
  });

  testWidgets('CommonScrollJumpControls is hidden when list does not scroll', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              ListView(controller: controller, children: const [Text('short')]),
              Positioned(
                right: 8,
                bottom: 8,
                child: CommonScrollJumpControls(
                  controller: controller,
                  palette: _p,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.keyboard_double_arrow_up_rounded), findsNothing);
    expect(find.byIcon(Icons.keyboard_double_arrow_down_rounded), findsNothing);
  });

  testWidgets('CommonScrollJumpControls offers jump-to-bottom on a long list', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              ListView(
                controller: controller,
                children: List.generate(
                  60,
                  (i) => SizedBox(height: 60, child: Text('row $i')),
                ),
              ),
              Positioned(
                right: 8,
                bottom: 8,
                child: CommonScrollJumpControls(
                  controller: controller,
                  palette: _p,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pump();

    expect(
      find.byIcon(Icons.keyboard_double_arrow_down_rounded),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.keyboard_double_arrow_up_rounded), findsOneWidget);
  });

  testWidgets('Failed status sheet shows message and returns true on retry', (
    tester,
  ) async {
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showCommonFailedBottomSheet(
                  context,
                  title: 'Request failed',
                  message: 'Connection timed out',
                  palette: _p,
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Request failed'), findsOneWidget);
    expect(find.text('Connection timed out'), findsOneWidget);
    expect(find.text(_s.actionRetry), findsOneWidget);
    expect(find.text(_s.actionClose), findsOneWidget);

    await tester.tap(find.text(_s.actionRetry));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('Clear feed sheet shows title, counts and confirms with Clear', (
    tester,
  ) async {
    ClearFeedConfirmResult? confirm;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                confirm = await showClearFeedConfirmSheet(
                  context,
                  palette: _p,
                  logCount: 12,
                  eventCount: 3,
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text(_s.clearFeedTitle), findsOneWidget);
    expect(find.text(_s.clearFeedMessage), findsOneWidget);
    expect(
      find.text(_s.countsPair(_s.apiCallCount(12), _s.eventCount(3))),
      findsOneWidget,
    );

    await tester.tap(find.text(_s.actionClear));
    await tester.pumpAndSettle();
    expect(confirm?.doNotAskAgain, isFalse);
  });

  testWidgets('Clear feed sheet reports the Do not ask again choice', (
    tester,
  ) async {
    ClearFeedConfirmResult? confirm;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                confirm = await showClearFeedConfirmSheet(
                  context,
                  palette: _p,
                  logCount: 1,
                  eventCount: 0,
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_s.actionClear));
    await tester.pumpAndSettle();

    expect(confirm?.doNotAskAgain, isTrue);
  });

  testWidgets('Action sheet dismisses before running the tapped action', (
    tester,
  ) async {
    var ran = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showCommonActionSheet(
                context,
                title: 'Actions',
                subtitle: 'Choose one',
                palette: _p,
                actions: [
                  CommonSheetAction(
                    title: 'Copy URL',
                    subtitle: 'Copy endpoint URL',
                    icon: Icons.copy_rounded,
                    onClick: () => ran = true,
                  ),
                ],
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Actions'), findsOneWidget);
    expect(find.text('Choose one'), findsOneWidget);
    expect(find.text('Copy URL'), findsOneWidget);
    expect(find.text('Copy endpoint URL'), findsOneWidget);

    await tester.tap(find.text('Copy URL'));
    await tester.pumpAndSettle();
    expect(ran, isTrue);
    expect(find.text('Actions'), findsNothing);
  });

  testWidgets('Share sheet lists the four standard share options', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showCommonShareSheet(
                context,
                subtitle: 'GET /api/v1/items',
                palette: _p,
                onShareText: () {},
                onShareCurl: () {},
                onShareFile: () {},
                onShareHar: () {},
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text(_s.shareTitle), findsOneWidget);
    expect(find.text(_s.shareTextTitle), findsOneWidget);
    expect(find.text(_s.shareCurlTitle), findsOneWidget);
    expect(find.text(_s.shareFileTitle), findsOneWidget);
    expect(find.text(_s.shareHarTitle), findsOneWidget);
  });
}

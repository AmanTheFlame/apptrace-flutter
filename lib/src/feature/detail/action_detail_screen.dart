import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/common/apptrace_core_common.dart';
import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';
import 'package:apptrace_flutter/src/feature/detail/event_stack_tab.dart';
import 'package:apptrace_flutter/src/feature/detail/event_summary_tab.dart';
import 'package:apptrace_flutter/src/feature/detail/logic/network_mock_logic.dart';
import 'package:apptrace_flutter/src/feature/detail/logic/detail_json_helpers.dart';
import 'package:apptrace_flutter/src/feature/detail/mvi/detail_tab_memory_notifier.dart';
import 'package:apptrace_flutter/src/feature/detail/mvi/event_detail_notifier.dart';
import 'package:apptrace_flutter/src/feature/detail/mvi/network_detail_notifier.dart';
import 'package:apptrace_flutter/src/feature/detail/network_mock_tab.dart';
import 'package:apptrace_flutter/src/feature/detail/network_overview_tab.dart';
import 'package:apptrace_flutter/src/feature/detail/network_replay_tab.dart';
import 'package:apptrace_flutter/src/feature/detail/network_request_tab.dart';
import 'package:apptrace_flutter/src/feature/detail/network_response_tab.dart';
import 'package:apptrace_flutter/src/feature/detail/network_search_bar.dart';

enum _NetworkTab { overview, request, response, mock, replay }

/// Detail screen for a captured HTTP transaction or a crash, ANR, or custom event.
///
/// Network tabs: Overview, Request, Response, Mock, Replay.
/// Event tabs: Summary, plus Stack when a stack trace exists or the event is a crash/ANR.
class AppTraceActionDetailScreen extends ConsumerStatefulWidget {
  final NetworkLog? networkLog;
  final TraceEvent? traceEvent;
  final AppTracePalette palette;
  final int feedCount;
  final AppTraceStrings? strings;

  const AppTraceActionDetailScreen._({
    super.key,
    required this.palette,
    required this.feedCount,
    this.networkLog,
    this.traceEvent,
    this.strings,
  });

  factory AppTraceActionDetailScreen.network({
    Key? key,
    required NetworkLog log,
    required AppTracePalette palette,
    int feedCount = 0,
    AppTraceStrings? strings,
  }) => AppTraceActionDetailScreen._(
    key: key,
    networkLog: log,
    palette: palette,
    feedCount: feedCount,
    strings: strings,
  );

  factory AppTraceActionDetailScreen.event({
    Key? key,
    required TraceEvent event,
    required AppTracePalette palette,
    int feedCount = 0,
    AppTraceStrings? strings,
  }) => AppTraceActionDetailScreen._(
    key: key,
    traceEvent: event,
    palette: palette,
    feedCount: feedCount,
    strings: strings,
  );

  @override
  ConsumerState<AppTraceActionDetailScreen> createState() =>
      _AppTraceActionDetailScreenState();
}

class _AppTraceActionDetailScreenState
    extends ConsumerState<AppTraceActionDetailScreen> {
  AppTraceStrings get _s => widget.strings ?? AppTraceStrings.english;

  final TextEditingController _searchController = TextEditingController();
  late int _selectedIndex;

  NetworkLog? get _log => widget.networkLog;
  TraceEvent? get _event => widget.traceEvent;

  bool get _showEventStack {
    final event = _event!;
    final hasTrace = (event.stackTrace ?? '').trim().isNotEmpty;
    return hasTrace ||
        event.type == TraceEventType.crash ||
        event.type == TraceEventType.anr;
  }

  int get _tabCount => _log != null ? _NetworkTab.values.length : (_showEventStack ? 2 : 1);

  @override
  void initState() {
    super.initState();
    final memory = ref.read(detailTabMemoryProvider);
    final log = _log;
    final event = _event;
    if (event != null) {
      ref.read(eventDetailProvider.notifier).loadEvent(event);
    }
    final saved = log != null
        ? memory.networkDetailTabs[log.id]
        : memory.eventDetailTabs[event!.id];
    _selectedIndex = (saved ?? 0).clamp(0, _tabCount - 1);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
    final log = _log;
    final event = _event;
    final memory = ref.read(detailTabMemoryProvider.notifier);
    if (log != null) {
      memory.rememberNetworkTab(log.id, index);
    } else if (event != null) {
      memory.rememberEventTab(event.id, index);
    }
  }

  List<MockRule> _currentRules() =>
      ref.watch(mockRulesProvider).valueOrNull ??
      ref.watch(mockRuleRepositoryProvider).rules;

  int _countNetworkMatches(NetworkLog log, String query) {
    final needle = query.trim();
    if (needle.isEmpty) return 0;
    final haystack = [
      log.url,
      ...log.requestHeaders.entries.map((e) => '${e.key}: ${e.value}'),
      ...log.responseHeaders.entries.map((e) => '${e.key}: ${e.value}'),
      log.formattedRequestBody ?? '',
      log.formattedResponseBody ?? '',
      log.error ?? '',
      log.stackTrace ?? '',
    ].join('\n');
    return findAllMatchOffsets(haystack, needle).length;
  }

  void _toggleSearch() {
    final notifier = ref.read(networkDetailProvider.notifier);
    if (ref.read(networkDetailProvider).showSearch) {
      _searchController.clear();
    }
    notifier.toggleSearch();
  }

  void _copyCurl(NetworkLog log) {
    Clipboard.setData(ClipboardData(text: log.toCurl()));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(_s.copiedToClipboard(_s.curlCommandLabel)),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _openShareSheet() async {
    final networkNotifier = ref.read(networkDetailProvider.notifier);
    final eventNotifier = ref.read(eventDetailProvider.notifier);
    if (_log != null) {
      networkNotifier.openShareSheet();
    } else {
      eventNotifier.openShareSheet();
    }
    await showAppTraceShareSheet(
      context,
      palette: widget.palette,
      networkLog: _log,
      traceEvent: _event,
      redactedHeaders: AppTraceCore.instance.config.redactedHeaders,
      strings: widget.strings,
    );
    if (!mounted) return;
    networkNotifier.dismissShareSheet();
    eventNotifier.dismissShareSheet();
  }

  void _createMockFromResponse(NetworkLog log) {
    ref.read(networkDetailProvider.notifier).createMockFromResponse(log);
    _selectTab(_NetworkTab.mock.index);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final log = _log;
    final event = _event;
    final headerTitle = log != null ? '${log.method} ${log.path}' : event!.title;
    final headerSubtitle = log != null
        ? '${log.host.isNotEmpty ? '${log.host} · ' : ''}${AppTraceFormat.time(log.requestTime)}'
        : '${event!.subtitle.isNotEmpty ? '${event.subtitle} · ' : ''}${AppTraceFormat.time(event.timestamp)}';

    final tabItems = log != null
        ? _networkTabItems(log)
        : [
            const CommonTabItem(label: DetailStrings.tabSummary),
            if (_showEventStack)
              const CommonTabItem(label: DetailStrings.tabStack),
          ];

    final networkState = log != null ? ref.watch(networkDetailProvider) : null;
    final showSearch = networkState?.showSearch ?? false;
    final query = networkState?.searchQuery ?? '';
    final activeMatch = networkState?.activeMatchIndex ?? 0;
    final matchCount = log != null ? _countNetworkMatches(log, query) : 0;

    return AppTraceEdgeToEdge(
      palette: p,
      child: CommonScaffold(
        palette: p,
        title: headerTitle,
        subtitle: headerSubtitle,
        strings: widget.strings,
        onBack: () => Navigator.of(context).pop(),
        actions: [
          if (log != null) ...[
            AppTraceHeaderIconButton(
              icon: Icons.search,
              tooltip: DetailStrings.searchHint,
              palette: p,
              active: showSearch,
              onPressed: _toggleSearch,
            ),
            AppTraceHeaderIconButton(
              icon: Icons.terminal,
              tooltip: DetailStrings.copyCurl,
              palette: p,
              onPressed: () => _copyCurl(log),
            ),
          ],
          AppTraceHeaderIconButton(
            icon: Icons.ios_share,
            tooltip: DetailStrings.shareDetail,
            palette: p,
            onPressed: _openShareSheet,
          ),
        ],
        headerBottomContent: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (log != null && showSearch)
              NetworkSearchBar(
                controller: _searchController,
                palette: p,
                query: query,
                matchCount: matchCount,
                activeMatchIndex: activeMatch,
                onChanged: ref
                    .read(networkDetailProvider.notifier)
                    .updateSearchQuery,
                onPrevious: () => ref
                    .read(networkDetailProvider.notifier)
                    .previousMatch(matchCount),
                onNext: () => ref
                    .read(networkDetailProvider.notifier)
                    .nextMatch(matchCount),
              ),
            CommonTabBar(
              tabs: tabItems,
              selectedIndex: _selectedIndex.clamp(0, tabItems.length - 1),
              palette: p,
              onTabSelected: _selectTab,
            ),
          ],
        ),
        child: log != null
            ? _buildNetworkBody(log, query, networkState!.pendingMockDraft)
            : _buildEventBody(event!),
      ),
    );
  }

  List<CommonTabItem> _networkTabItems(NetworkLog log) {
    final mockCount = mocksForEndpoint(log, _currentRules()).length;
    return [
      const CommonTabItem(label: DetailStrings.tabOverview),
      const CommonTabItem(label: DetailStrings.tabRequest),
      const CommonTabItem(label: DetailStrings.tabResponse),
      CommonTabItem(label: DetailStrings.tabMock, count: mockCount),
      const CommonTabItem(label: DetailStrings.tabReplay),
    ];
  }

  Widget _buildNetworkBody(NetworkLog log, String query, MockRule? draft) {
    final p = widget.palette;
    final tab = _NetworkTab.values[_selectedIndex.clamp(0, _NetworkTab.values.length - 1)];
    switch (tab) {
      case _NetworkTab.overview:
        return NetworkOverviewTab(log: log, palette: p);
      case _NetworkTab.request:
        return NetworkRequestTab(log: log, searchQuery: query, palette: p);
      case _NetworkTab.response:
        return NetworkResponseTab(
          log: log,
          searchQuery: query,
          palette: p,
          onCreateMock: () => _createMockFromResponse(log),
        );
      case _NetworkTab.mock:
        return NetworkMockTab(
          log: log,
          rules: _currentRules(),
          draft: draft,
          palette: p,
        );
      case _NetworkTab.replay:
        return NetworkReplayTab(log: log, palette: p);
    }
  }

  Widget _buildEventBody(TraceEvent event) {
    final p = widget.palette;
    if (_selectedIndex == 1 && _showEventStack) {
      return EventStackTab(stackTrace: event.stackTrace, palette: p);
    }
    return EventSummaryTab(event: event, palette: p);
  }
}

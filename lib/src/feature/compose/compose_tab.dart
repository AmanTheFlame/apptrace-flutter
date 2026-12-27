import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ui/apptrace_core_ui.dart';
import '../../data/di/apptrace_providers.dart';
import 'compose_clear_confirm_sheet.dart';
import 'compose_colors.dart';
import 'compose_detail_sheet.dart';
import 'compose_filter_row.dart';
import 'compose_group_card.dart';
import 'compose_notifier.dart';
import 'compose_row.dart';
import 'compose_strings.dart';
import 'compose_summary_strip.dart';
import 'recomposition_tracker.dart';

/// Compose recomposition tab. Mirrors Android's `RecompositionContent`.
///
/// [searchVisible] shows the name filter field and clears it when hidden.
/// Each change of [clearTrigger] (ignoring the initial value) opens the clear
/// confirmation sheet when there are tracked entries.
class ComposeTab extends ConsumerStatefulWidget {
  const ComposeTab({
    super.key,
    required this.palette,
    required this.searchVisible,
    required this.clearTrigger,
  });

  final AppTracePalette palette;
  final bool searchVisible;
  final int clearTrigger;

  @override
  ConsumerState<ComposeTab> createState() => _ComposeTabState();
}

class _ComposeTabState extends ConsumerState<ComposeTab> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _listController = ScrollController();
  final Map<String, bool> _expandedGroups = {};

  ComposeStrings get _strings =>
      ComposeStrings.of(ref.read(appTraceSettingsProvider).language);

  @override
  void initState() {
    super.initState();
    if (!widget.searchVisible) _resetSearch();
  }

  @override
  void didUpdateWidget(covariant ComposeTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchVisible && !widget.searchVisible) _resetSearch();
    if (widget.clearTrigger != oldWidget.clearTrigger) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _maybeShowClearConfirm();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _listController.dispose();
    super.dispose();
  }

  void _resetSearch() {
    _searchController.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(composeProvider.notifier).setQuery('');
    });
  }

  void _maybeShowClearConfirm() {
    final count = ref.read(composeProvider).entries.length;
    if (count == 0) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => ComposeClearConfirmSheet(
        trackedCount: count,
        palette: widget.palette,
        strings: _strings,
        onCancel: () => Navigator.of(sheetContext).pop(),
        onConfirm: () {
          Navigator.of(sheetContext).pop();
          ref.read(composeProvider.notifier).clearAll();
        },
      ),
    );
  }

  void _copyEntry(RecompositionEntry entry) {
    Clipboard.setData(ClipboardData(text: composeCopyText(entry)));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(_strings.copied(entry.name))),
      );
  }

  void _showDetail(RecompositionEntry entry) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => ComposeDetailSheet(
        entry: entry,
        palette: widget.palette,
        strings: _strings,
        onCopy: () {
          Navigator.of(sheetContext).pop();
          _copyEntry(entry);
        },
      ),
    );
  }

  List<List<RecompositionEntry>> _units(
    List<RecompositionEntry> filtered,
    bool groupEnabled,
  ) {
    if (!groupEnabled) {
      return [
        for (final e in filtered) [e],
      ];
    }
    final groups = <String, List<RecompositionEntry>>{};
    for (final e in filtered) {
      final key = e.tag.trim().isEmpty ? _strings.defaultTag : e.tag;
      groups.putIfAbsent(key, () => []).add(e);
    }
    return groups.values.toList();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = ComposeStrings.of(
      ref.watch(appTraceSettingsProvider.select((x) => x.language)),
    );
    final state = ref.watch(composeProvider);
    final notifier = ref.read(composeProvider.notifier);
    final groupEnabled = ref.watch(
      appTraceSettingsProvider.select((s) => s.groupRecompositionItemsEnabled),
    );
    final entries = state.entries;
    final filtered = state.filtered;
    final units = _units(filtered, groupEnabled);

    return ColoredBox(
      color: p.surface,
      child: Column(
        children: [
          ComposeFilterRow(
            filters: RecompositionTracker.filters,
            activeFilter: state.filter,
            palette: p,
            filterCount: state.countFor,
            onSelectFilter: notifier.setFilter,
            allLabel: s.filterAll,
          ),
          if (widget.searchVisible)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: CommonSearchField(
                controller: _searchController,
                palette: p,
                placeholder: s.searchHint,
                onChanged: notifier.setQuery,
                autoFocus: true,
              ),
            ),
          if (entries.isNotEmpty) ...[
            ComposeSummaryStrip(
              trackedCount: entries.length,
              unstableCount: state.unstableCount,
              palette: p,
              strings: s,
            ),
            Divider(height: 1, thickness: 1, color: p.outlineVariant),
          ],
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: CommonEmptyState(
                        icon: Icons.speed_rounded,
                        title: s.emptyTitle,
                        subtitle: s.emptySubtitle,
                        palette: p,
                      ),
                    ),
                  )
                : Stack(
                    children: [
                      ListView.builder(
                        controller: _listController,
                        itemCount: units.length,
                        itemBuilder: (context, index) {
                          final unit = units[index];
                          if (groupEnabled && unit.length > 1) {
                            final tag = unit.first.tag.trim().isEmpty
                                ? s.defaultTag
                                : unit.first.tag;
                            return ComposeGroupCard(
                              groupTitle: tag,
                              entries: unit,
                              expanded: _expandedGroups[tag] ?? false,
                              palette: p,
                              strings: s,
                              onToggle: () => setState(() {
                                _expandedGroups[tag] =
                                    !(_expandedGroups[tag] ?? false);
                              }),
                              onEntryTap: _showDetail,
                              onEntryCopy: _copyEntry,
                            );
                          }
                          final entry = unit.first;
                          return Column(
                            children: [
                              ComposeRow(
                                entry: entry,
                                palette: p,
                                onTap: () => _showDetail(entry),
                                onCopy: () => _copyEntry(entry),
                              ),
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: p.outlineVariant.withValues(alpha: 0.6),
                              ),
                            ],
                          );
                        },
                      ),
                      Positioned.fill(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: CommonScrollJumpControls(
                              controller: _listController,
                              palette: p,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

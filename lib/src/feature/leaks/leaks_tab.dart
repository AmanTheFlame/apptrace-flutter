import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ui/apptrace_core_ui.dart';
import '../../data/di/apptrace_providers.dart';
import 'leak_report.dart';
import 'leak_report_row.dart';
import 'leaks_action_text.dart';
import 'leaks_grouped_list.dart';
import 'leaks_notifier.dart';
import 'leaks_strings.dart';

/// Leaks tab for the AppTrace devtools. Leaks has no search or clear-feed
/// support in Android, so [searchVisible] and [clearTrigger] are accepted for
/// host compatibility and do not change behavior.
class LeaksTab extends ConsumerStatefulWidget {
  final AppTracePalette palette;
  final bool searchVisible;
  final int clearTrigger;

  const LeaksTab({
    super.key,
    required this.palette,
    required this.searchVisible,
    required this.clearTrigger,
  });

  @override
  ConsumerState<LeaksTab> createState() => _LeaksTabState();
}

class _LeaksTabState extends ConsumerState<LeaksTab> {
  final ScrollController _scrollController = ScrollController();
  final Map<String, bool> _expandedGroups = {};

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  LeaksStrings get _readStrings =>
      LeaksStrings.of(ref.read(appTraceSettingsProvider).language);

  void _copy(LeakReport report) {
    Clipboard.setData(ClipboardData(text: report.toSummary()));
    final s = _readStrings;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text(s.copied(s.reportLabel))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final state = ref.watch(leaksNotifierProvider);
    final notifier = ref.read(leaksNotifierProvider.notifier);
    final groupEnabled = ref.watch(
      appTraceSettingsProvider.select((s) => s.groupLeaksItemsEnabled),
    );
    final s = LeaksStrings.of(
      ref.watch(appTraceSettingsProvider.select((settings) => settings.language)),
    );
    final leaks = state.leaks;

    return Column(
      children: [
        CommonSummaryBar(
          title: s.watchingTitle(state.watchingCount, leaks.length),
          titleColor: leaks.isNotEmpty ? p.error : p.onSurfaceVariant,
          palette: p,
          trailing: [
            LeaksActionText(
              label: s.checkNow,
              color: p.primary,
              onPressed: notifier.checkNow,
            ),
            if (leaks.isNotEmpty)
              LeaksActionText(
                label: s.clear,
                color: p.onSurfaceVariant,
                onPressed: notifier.clear,
              ),
          ],
        ),
        Divider(
          height: 1,
          thickness: 1,
          color: p.outlineVariant.withValues(alpha: 0.6),
        ),
        Expanded(
          child: leaks.isEmpty
              ? Center(
                  child: CommonEmptyState(
                    icon: Icons.bug_report_rounded,
                    title: s.emptyTitle,
                    subtitle: s.emptySubtitle,
                    palette: p,
                    padding: const EdgeInsets.all(24),
                  ),
                )
              : Stack(
                  children: [
                    Positioned.fill(
                      child: groupEnabled
                          ? LeaksGroupedList(
                              controller: _scrollController,
                              leaks: leaks,
                              palette: p,
                              strings: s,
                              expandedGroups: _expandedGroups,
                              onToggleGroup: (className, expanded) =>
                                  setState(() {
                                    _expandedGroups[className] = !expanded;
                                  }),
                              onCopy: _copy,
                            )
                          : ListView.builder(
                              controller: _scrollController,
                              padding: EdgeInsets.zero,
                              itemCount: leaks.length,
                              itemBuilder: (_, index) => LeakReportRow(
                                key: ValueKey(leaks[index].id),
                                report: leaks[index],
                                palette: p,
                                strings: s,
                                onCopy: () => _copy(leaks[index]),
                              ),
                            ),
                    ),
                    Positioned(
                      right: AppTraceTokens.gutterXs,
                      bottom: AppTraceTokens.gutterXs,
                      child: CommonScrollJumpControls(
                        controller: _scrollController,
                        palette: p,
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

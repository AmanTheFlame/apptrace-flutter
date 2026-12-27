import 'package:apptrace_flutter/src/core/common/apptrace_core_common.dart';
import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/di/apptrace_providers.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'mock_conflict_flow.dart';
import 'mock_endpoint_grouping.dart';
import 'mock_list_toolbar.dart';
import 'mock_quick_composer.dart';
import 'mock_rule_editor_screen.dart';
import 'mock_rule_group_card.dart';
import 'mock_rule_row.dart';
import 'mock_strings.dart';
import 'mocks_tab_notifier.dart';

/// API Mocks tab matching `apptrace-android` 1:1:
/// - Endpoint-grouped collapsible cards (collapsed by default; expanded when active)
/// - Strictly one active mock per endpoint path regardless of HTTP method
/// - Long-press multi-select with a selection bar, Delete confirmation, and
///   back-press to exit selection mode.
class AppTraceMocksTab extends ConsumerWidget {
  final AppTracePalette palette;
  final List<MockRule> rules;
  final EdgeInsetsGeometry? padding;
  final AppTraceStrings strings;

  const AppTraceMocksTab({
    super.key,
    required this.palette,
    required this.rules,
    this.padding,
    this.strings = AppTraceStrings.english,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = palette;
    final s = MockStrings.of(ref.watch(appTraceSettingsProvider).language);
    final tabState = ref.watch(mocksTabProvider);
    final tab = ref.read(mocksTabProvider.notifier);
    final actions = ref.read(mocksActionsProvider);
    final selected = tabState.selectedIds;
    final allIds = rules.map((rule) => rule.id).toSet();
    final groups = groupRulesByEndpoint(rules);
    final activeCount = activeMockCount(rules);
    final isSelecting = tabState.isSelecting;

    ref.listen(mockRulesProvider, (_, next) {
      final latest = next.value;
      if (latest == null) return;
      tab.pruneStale(latest.map((rule) => rule.id).toSet());
    });

    Future<void> onSwitch(MockRule rule, bool wantEnabled) async {
      if (!wantEnabled) {
        actions.onEvent(ToggleRuleEvent(rule.id));
        return;
      }
      final proceed = await confirmMockActivation(
        context,
        target: rule,
        allRules: rules,
        palette: p,
        disableRule: ref.read(mockRulesControllerProvider).upsert,
      );
      if (proceed) actions.onEvent(ToggleRuleEvent(rule.id));
    }

    Future<void> deleteSelected() async {
      final count = selected.length;
      if (count == 0) return;
      final confirmed = await showDeleteConfirmBottomSheet(
        context,
        title: s.deleteTitle(count),
        message: s.deleteMessage,
        palette: p,
      );
      if (confirmed != true) return;
      for (final id in selected) {
        actions.onEvent(DeleteRuleEvent(id));
      }
      tab.clearSelection();
    }

    final summaryTitle = activeCount > 0
        ? s.activeSummary(activeCount, rules.length)
        : s.ruleCount(rules.length);

    void pauseAll() {
      final controller = ref.read(mockRulesControllerProvider);
      if (activeCount > 0) {
        for (final rule in rules.where((rule) => rule.enabled)) {
          controller.upsert(rule.copyWith(enabled: false));
        }
        return;
      }
      // Re-enable only the first rule per endpoint to keep one active mock per path.
      for (final group in groups.values) {
        controller.upsert(group.first.copyWith(enabled: true));
      }
    }

    return PopScope(
      canPop: !isSelecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) tab.clearSelection();
      },
      child: ColoredBox(
        color: p.surface,
        child: ListView(
          padding: padding ?? const EdgeInsets.only(bottom: 24),
          children: [
            if (isSelecting)
              CommonSelectionBar(
                selectedCount: selected.length,
                allSelected: allIds.isNotEmpty && selected.containsAll(allIds),
                palette: p,
                strings: strings,
                onToggleSelectAll: () => tab.toggleSelectAll(allIds),
                onDeleteClick: deleteSelected,
              )
            else ...[
              MockListToolbar(
                title: summaryTitle,
                addTooltip: s.addRuleTooltip,
                pauseTooltip: activeCount > 0
                    ? s.pauseAllTooltip
                    : s.resumeAllTooltip,
                palette: p,
                onAdd: () => tab.setComposerOpen(!tabState.composerOpen),
                onPauseAll: pauseAll,
              ),
              if (tabState.composerOpen)
                MockQuickComposer(
                  palette: p,
                  cancelLabel: strings.actionCancel,
                  onClose: () => tab.setComposerOpen(false),
                ),
            ],
            if (groups.isEmpty)
              CommonEmptyState(
                icon: Icons.science_rounded,
                title: s.emptyTitle,
                subtitle: s.emptySubtitle,
                palette: p,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 48,
                ),
              )
            else
              for (final entry in groups.entries)
                _endpointCard(
                  context: context,
                  ref: ref,
                  endpointKey: entry.key,
                  groupRules: entry.value,
                  expandedOverride: tabState.expandedOverrides[entry.key],
                  selected: selected,
                  onSwitch: onSwitch,
                ),
          ],
        ),
      ),
    );
  }

  Widget _endpointCard({
    required BuildContext context,
    required WidgetRef ref,
    required String endpointKey,
    required List<MockRule> groupRules,
    required bool? expandedOverride,
    required Set<String> selected,
    required Future<void> Function(MockRule rule, bool wantEnabled) onSwitch,
  }) {
    final hasActive = activeMockCount(groupRules) > 0;
    final expanded = expandedOverride ?? hasActive;
    final tab = ref.read(mocksTabProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MockRuleGroupCard(
          palette: palette,
          endpointPath: groupRules.first.pathPattern.trim(),
          rules: groupRules,
          expanded: expanded,
          onToggle: () => tab.setExpanded(endpointKey, !expanded),
          children: [
            for (var i = 0; i < groupRules.length; i++) ...[
              if (i > 0) Divider(height: 1, color: palette.outlineVariant),
              _ruleRow(context, ref, groupRules[i], selected, onSwitch),
            ],
          ],
        ),
        Divider(height: 1, color: palette.outlineVariant),
      ],
    );
  }

  Widget _ruleRow(
    BuildContext context,
    WidgetRef ref,
    MockRule rule,
    Set<String> selected,
    Future<void> Function(MockRule rule, bool wantEnabled) onSwitch,
  ) {
    final tab = ref.read(mocksTabProvider.notifier);
    final isSelecting = selected.isNotEmpty;

    return MockRuleRow(
      rule: rule,
      palette: palette,
      selected: selected.contains(rule.id),
      onTap: () {
        if (isSelecting) {
          tab.toggleSelection(rule.id);
        } else {
          openMockRuleEditor(context, palette: palette, existingRule: rule);
        }
      },
      onLongPress: () => tab.toggleSelection(rule.id),
      onToggle: (next) => onSwitch(rule, next),
    );
  }
}

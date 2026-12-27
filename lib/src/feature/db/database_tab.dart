import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/common/l10n/apptrace_strings.dart';
import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

import 'database_notifier.dart';
import 'db_table_detail_screen.dart';
import 'db_table_logic.dart';
import 'db_table_row.dart';

/// Local DB and Preference inspector tab with Refresh and a summary bar.
class AppTraceDatabaseTab extends ConsumerStatefulWidget {
  final AppTracePalette palette;
  final List<DbTable> tables;
  final EdgeInsetsGeometry? padding;
  final AppTraceStrings strings;
  final int initialTabIndex;
  final ValueChanged<int>? onTabChanged;

  const AppTraceDatabaseTab({
    super.key,
    required this.palette,
    required this.tables,
    this.padding,
    required this.strings,
    this.initialTabIndex = 0,
    this.onTabChanged,
  });

  @override
  ConsumerState<AppTraceDatabaseTab> createState() =>
      _AppTraceDatabaseTabState();
}

class _AppTraceDatabaseTabState extends ConsumerState<AppTraceDatabaseTab> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      ref.read(databaseProvider.notifier).seedLocalIndex(widget.initialTabIndex);
    });
  }

  void _selectTab(bool preference) {
    ref.read(databaseProvider.notifier).selectTab(preference: preference);
  }

  void _openTable(DbTable table, bool preference) {
    final index = preference
        ? preferenceTablesOf(widget.tables).indexOf(table)
        : localTablesOf(widget.tables).indexOf(table);
    ref.read(databaseProvider.notifier).selectTable(index);
    if (!preference) widget.onTabChanged?.call(index);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Consumer(
          builder: (context, ref, _) {
            final current = ref.watch(databaseProvider);
            final live = _liveTable(table.name);
            return AppTraceDbTableDetailScreen(
              table: live,
              palette: widget.palette,
              revealed: current.revealedTables.contains(live.name),
              onToggleReveal: () => ref
                  .read(databaseProvider.notifier)
                  .toggleReveal(live.name),
              onCopyJson: () {
                final json = ref
                    .read(databaseProvider.notifier)
                    .copyTableJson(live);
                Clipboard.setData(ClipboardData(text: json));
              },
              onClear: () => ref
                  .read(localDbControllerProvider)
                  .clearTableRows(live.name),
            );
          },
        ),
      ),
    );
  }

  DbTable _liveTable(String name) {
    final live = ref.read(localDbTablesProvider).valueOrNull ?? widget.tables;
    return live.firstWhere(
      (t) => t.name == name,
      orElse: () => widget.tables.firstWhere((t) => t.name == name),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final state = ref.watch(databaseProvider);
    final tables = ref.watch(localDbTablesProvider).valueOrNull ?? widget.tables;
    final locals = localTablesOf(tables);
    final prefs = preferenceTablesOf(tables);

    ref.listen<DatabaseState>(databaseProvider, (previous, next) {
      final label = next.lastCopiedLabel;
      if (label == null || label == previous?.lastCopiedLabel) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$label copied')),
      );
      ref.read(databaseProvider.notifier).clearCopiedEvent();
    });

    final visible = state.preferenceTab ? prefs : locals;
    final rowCount = visible.fold<int>(0, (sum, t) => sum + t.rowCount);

    return Padding(
      padding: widget.padding ?? EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CommonTabBar(
            palette: p,
            selectedIndex: state.preferenceTab ? 1 : 0,
            onTabSelected: (index) => _selectTab(index == 1),
            tabs: [
              CommonTabItem(label: 'Local DB', count: locals.length),
              CommonTabItem(label: 'Preference', count: prefs.length),
            ],
          ),
          CommonSummaryBar(
            palette: p,
            title: state.preferenceTab
                ? 'SharedPreferences / DataStore'
                : 'Local Database',
            subtitle: '${visible.length} tables • $rowCount rows',
            trailing: [
              CommonBadge(
                contentColor: p.primary,
                containerColor: p.surfaceContainerHigh,
                borderColor: p.outlineVariant,
                text: state.preferenceTab ? 'Prefs' : 'SQLite',
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: CommonOutlinedButton(
                label: 'Refresh',
                palette: p,
                onClick: () => ref.invalidate(localDbTablesProvider),
              ),
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? (state.preferenceTab
                    ? CommonEmptyState(
                        icon: Icons.key_outlined,
                        title: 'No preferences found',
                        subtitle:
                            'No readable SharedPreferences, DataStore, or secure preference entries found yet.',
                        palette: p,
                      )
                    : CommonEmptyState(
                        icon: Icons.storage_outlined,
                        title: 'No local DB tables registered yet.',
                        subtitle:
                            'No readable SQLite or Room tables found yet. Tap Refresh or call AppTrace.registerDbTable(…).',
                        palette: p,
                      ))
                : ListView.separated(
                    itemCount: visible.length,
                    separatorBuilder: (_, _) =>
                        Divider(height: 1, color: p.outlineVariant),
                    itemBuilder: (context, index) => DbTableRow(
                      palette: p,
                      table: visible[index],
                      onTap: () =>
                          _openTable(visible[index], state.preferenceTab),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

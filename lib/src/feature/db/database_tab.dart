import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/common/l10n/apptrace_strings.dart';
import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

import 'database_notifier.dart';
import 'db_info_strip.dart';
import 'db_mode_tab_bar.dart';
import 'db_pref_key_row.dart';
import 'db_strings.dart';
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
      ref
          .read(databaseProvider.notifier)
          .seedLocalIndex(widget.initialTabIndex);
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
              language: widget.strings.language,
              revealed: current.revealedTables.contains(live.name),
              onToggleReveal: () =>
                  ref.read(databaseProvider.notifier).toggleReveal(live.name),
              onCopyJson: () {
                final json = ref
                    .read(databaseProvider.notifier)
                    .copyTableJson(live);
                Clipboard.setData(ClipboardData(text: json));
              },
              onClear: () =>
                  ref.read(localDbControllerProvider).clearTableRows(live.name),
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
    final tables =
        ref.watch(localDbTablesProvider).valueOrNull ?? widget.tables;
    final locals = localTablesOf(tables);
    final prefs = preferenceTablesOf(tables);

    ref.listen<DatabaseState>(databaseProvider, (previous, next) {
      final label = next.lastCopiedLabel;
      if (label == null || label == previous?.lastCopiedLabel) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(DbStrings.of(widget.strings.language).copied(label)),
        ),
      );
      ref.read(databaseProvider.notifier).clearCopiedEvent();
    });

    final visible = state.preferenceTab ? prefs : locals;
    final prefEntries = [
      for (final table in prefs)
        for (final row in table.rows)
          if (row['key'] != null) (table, row),
    ];
    final rowCount = visible.fold<int>(0, (sum, t) => sum + t.rowCount);
    final s = DbStrings.of(widget.strings.language);

    return Padding(
      padding: widget.padding ?? EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DbModeTabBar(
            palette: p,
            preferenceSelected: state.preferenceTab,
            localLabel: s.localDbTab,
            preferenceLabel: s.preferenceTab,
            onSelected: _selectTab,
          ),
          DbInfoStrip(
            palette: p,
            title: state.preferenceTab
                ? (prefs.length == 1
                      ? prefs.first.name
                      : s.preferenceStoreTitle)
                : s.localDatabaseTitle,
            subtitle: state.preferenceTab
                ? null
                : s.tablesAndRows(visible.length, rowCount),
            badge: state.preferenceTab ? s.prefsBadge : s.sqliteBadge,
          ),
          Divider(height: 1, color: _dividerColor(p)),
          Expanded(
            child: RefreshIndicator(
              color: p.primary,
              onRefresh: () async => ref.invalidate(localDbTablesProvider),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isEmpty = state.preferenceTab
                      ? prefEntries.isEmpty
                      : visible.isEmpty;
                  if (isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: constraints.maxHeight,
                          child: _emptyState(p, s, state.preferenceTab),
                        ),
                      ],
                    );
                  }
                  return ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: state.preferenceTab
                        ? prefEntries.length
                        : visible.length,
                    separatorBuilder: (_, _) =>
                        Divider(height: 1, color: _dividerColor(p)),
                    itemBuilder: (context, index) {
                      if (state.preferenceTab) {
                        final (table, row) = prefEntries[index];
                        return DbPrefKeyRow(
                          palette: p,
                          prefKey: '${row['key']}',
                          value: displayValue(
                            row['value'],
                            masked: isMasked(table, state.revealedTables),
                          ),
                          onTap: () => _openTable(table, true),
                        );
                      }
                      return DbTableRow(
                        palette: p,
                        table: visible[index],
                        rowsLabel: s.rowsCount(visible[index].rowCount),
                        onTap: () => _openTable(visible[index], false),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _dividerColor(AppTracePalette p) =>
      p.outlineVariant.withValues(alpha: 0.6);

  Widget _emptyState(AppTracePalette p, DbStrings s, bool preference) {
    if (preference) {
      return CommonEmptyState(
        icon: Icons.key_outlined,
        title: s.noPreferencesTitle,
        subtitle: s.noPreferencesSubtitle,
        palette: p,
      );
    }
    return CommonEmptyState(
      icon: Icons.storage_outlined,
      title: s.noLocalTablesTitle,
      subtitle: s.noLocalTablesSubtitle,
      palette: p,
    );
  }
}

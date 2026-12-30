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
  PageController? _pageController;
  PageController get _effectivePageController =>
      _pageController ??= PageController(
        initialPage: widget.initialTabIndex.clamp(0, 1),
      );

  @override
  void initState() {
    super.initState();
    final initialPage = widget.initialTabIndex.clamp(0, 1);
    Future.microtask(() {
      if (!mounted) return;
      ref
          .read(databaseProvider.notifier)
          .selectTab(preference: initialPage == 1);
    });
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  void _selectTab(bool preference) {
    final page = preference ? 1 : 0;
    ref.read(databaseProvider.notifier).selectTab(preference: preference);
    widget.onTabChanged?.call(page);
    final controller = _effectivePageController;
    if (controller.hasClients &&
        (controller.page?.round() ?? controller.initialPage) !=
            page) {
      controller.animateToPage(
        page,
        duration: AppTraceTokens.surfaceEnter,
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _openTable(DbTable table, bool preference) {
    final index = preference
        ? preferenceTablesOf(widget.tables).indexOf(table)
        : localTablesOf(widget.tables).indexOf(table);
    ref.read(databaseProvider.notifier).selectTable(index);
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

    ref.listen<bool>(
      databaseProvider.select((s) => s.preferenceTab),
      (_, isPreference) {
        final page = isPreference ? 1 : 0;
        final controller = _effectivePageController;
        if (!controller.hasClients) return;
        if ((controller.page ?? controller.initialPage).round() ==
            page) {
          return;
        }
        controller.animateToPage(
          page,
          duration: AppTraceTokens.surfaceEnter,
          curve: Curves.easeOutCubic,
        );
      },
    );

    final prefEntries = [
      for (final table in prefs)
        for (final row in table.rows)
          if (row['key'] != null) (table, row),
    ];
    final localRowCount = locals.fold<int>(0, (sum, t) => sum + t.rowCount);
    final s = DbStrings.of(widget.strings.language);
    final localStoreLabels = _storeLabels(locals);
    final prefStoreLabels = _storeLabels(prefs);
    final localStoreSummary = localStoreLabels.join(', ');
    final prefStoreSummary = prefStoreLabels.join(', ');

    final resolvedPadding = (widget.padding ?? EdgeInsets.zero).resolve(
      Directionality.of(context),
    );

    return Padding(
      padding: EdgeInsets.only(
        top: resolvedPadding.top,
        bottom: resolvedPadding.bottom,
      ),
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
                ? (prefStoreSummary.isEmpty ? null : prefStoreSummary)
                : [
                    s.tablesAndRows(locals.length, localRowCount),
                    if (localStoreSummary.isNotEmpty) localStoreSummary,
                  ].join(' • '),
            badge: state.preferenceTab
                ? (prefStoreLabels.isEmpty
                      ? s.prefsBadge
                      : prefStoreLabels.first)
                : (localStoreLabels.isEmpty
                      ? s.sqliteBadge
                      : localStoreLabels.first),
          ),
          Divider(height: 1, color: _dividerColor(p)),
          Expanded(
            child: PageView(
              controller: _effectivePageController,
              onPageChanged: (index) {
                final preference = index == 1;
                ref
                    .read(databaseProvider.notifier)
                    .selectTab(preference: preference);
                widget.onTabChanged?.call(index);
              },
              children: [
                _localList(
                  palette: p,
                  strings: s,
                  locals: locals,
                ),
                _preferenceList(
                  palette: p,
                  strings: s,
                  prefEntries: prefEntries,
                  revealedTables: state.revealedTables,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _localList({
    required AppTracePalette palette,
    required DbStrings strings,
    required List<DbTable> locals,
  }) {
    return RefreshIndicator(
      color: palette.primary,
      onRefresh: () async => ref.invalidate(localDbTablesProvider),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (locals.isEmpty) {
            return ListView(
              padding: EdgeInsets.zero,
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: constraints.maxHeight,
                  child: _emptyState(palette, strings, false),
                ),
              ],
            );
          }
          return ListView.separated(
            padding: EdgeInsets.zero,
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: locals.length,
            separatorBuilder: (_, _) =>
                Divider(height: 1, color: _dividerColor(palette)),
            itemBuilder: (context, index) {
              return DbTableRow(
                palette: palette,
                table: locals[index],
                rowsLabel: strings.rowsCount(locals[index].rowCount),
                storeLabel: _storeLabel(locals[index].type),
                onTap: () => _openTable(locals[index], false),
              );
            },
          );
        },
      ),
    );
  }

  Widget _preferenceList({
    required AppTracePalette palette,
    required DbStrings strings,
    required List<(DbTable, Map<String, Object?>)> prefEntries,
    required Set<String> revealedTables,
  }) {
    return RefreshIndicator(
      color: palette.primary,
      onRefresh: () async => ref.invalidate(localDbTablesProvider),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (prefEntries.isEmpty) {
            return ListView(
              padding: EdgeInsets.zero,
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: constraints.maxHeight,
                  child: _emptyState(palette, strings, true),
                ),
              ],
            );
          }
          return ListView.separated(
            padding: EdgeInsets.zero,
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: prefEntries.length,
            separatorBuilder: (_, _) =>
                Divider(height: 1, color: _dividerColor(palette)),
            itemBuilder: (context, index) {
              final (table, row) = prefEntries[index];
              return DbPrefKeyRow(
                palette: palette,
                prefKey: '${row['key']}',
                value: displayValue(
                  row['value'],
                  masked: isMasked(table, revealedTables),
                ),
                storeLabel: _storeLabel(table.type),
                onTap: () => _openTable(table, true),
              );
            },
          );
        },
      ),
    );
  }

  Color _dividerColor(AppTracePalette p) =>
      p.outlineVariant.withValues(alpha: 0.6);

  List<String> _storeLabels(List<DbTable> tables) {
    final labels = <String>{};
    for (final table in tables) {
      labels.add(_storeLabel(table.type));
    }
    return labels.toList(growable: false);
  }

  String _storeLabel(DbStoreType type) {
    switch (type) {
      case DbStoreType.room:
        return 'Room/SQLite';
      case DbStoreType.sharedPrefs:
        return 'SharedPrefs';
      default:
        return type.label;
    }
  }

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

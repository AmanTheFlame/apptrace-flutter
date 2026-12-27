import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

import 'package:apptrace_flutter/src/core/common/l10n/apptrace_strings.dart';

import 'db_entry_row.dart';
import 'db_strings.dart';
import 'db_table_logic.dart';

/// Shows the rows of one table (or one preference store) with search and
/// accordion expansion. Store/reveal/copy/clear are injected by the caller.
class AppTraceDbTableDetailScreen extends StatefulWidget {
  final DbTable table;
  final AppTracePalette palette;
  final bool revealed;
  final VoidCallback? onToggleReveal;
  final VoidCallback? onCopyJson;
  final VoidCallback? onClear;
  final VoidCallback? onBack;
  final AppTraceLanguage language;

  const AppTraceDbTableDetailScreen({
    super.key,
    required this.table,
    required this.palette,
    this.language = AppTraceLanguage.english,
    this.revealed = false,
    this.onToggleReveal,
    this.onCopyJson,
    this.onClear,
    this.onBack,
  });

  @override
  State<AppTraceDbTableDetailScreen> createState() =>
      _AppTraceDbTableDetailScreenState();
}

class _AppTraceDbTableDetailScreenState
    extends State<AppTraceDbTableDetailScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  int? _expandedIndex;

  bool get _isPreference => isPreferenceTable(widget.table);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final table = widget.table;
    final s = DbStrings.of(widget.language);
    final shared = AppTraceStrings.of(widget.language);
    final masked = isMasked(table, widget.revealed ? {table.name} : {});
    final rows = filterRows(table.rows, _query);
    final placeholder =
        _isPreference ? s.searchKeysHint : s.filterRowsHint;
    final hint = _isPreference ? s.tapKeyHint : s.tapRowHint;

    return CommonScaffold(
      palette: p,
      title: table.name,
      subtitle: s.rowsCount(table.rowCount),
      onBack: widget.onBack ?? () => Navigator.of(context).maybePop(),
      actions: [
        if (widget.onToggleReveal != null)
          IconButton(
            tooltip: widget.revealed ? s.hideValues : s.revealValues,
            onPressed: widget.onToggleReveal,
            icon: Icon(
              widget.revealed ? Icons.visibility_off : Icons.visibility,
              color: p.onPrimary,
            ),
          ),
        if (widget.onCopyJson != null)
          IconButton(
            tooltip: s.copyJson,
            onPressed: widget.onCopyJson,
            icon: Icon(Icons.copy, color: p.onPrimary),
          ),
        if (widget.onClear != null)
          IconButton(
            tooltip: shared.actionClear,
            onPressed: widget.onClear,
            icon: Icon(Icons.delete_outline, color: p.onPrimary),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: CommonSearchField(
              controller: _searchController,
              palette: p,
              placeholder: placeholder,
              onChanged: (value) => setState(() {
                _query = value;
                _expandedIndex = null;
              }),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(hint, style: AppTraceTokens.labelSm(p.onSurfaceVariant)),
          ),
          Expanded(
            child: table.rows.isEmpty
                ? CommonEmptyState(
                    icon: Icons.table_rows_outlined,
                    title: _isPreference
                        ? s.noKeysStored
                        : s.noRowsInTable,
                    subtitle: s.emptyTableSubtitle,
                    palette: p,
                  )
                : rows.isEmpty
                    ? CommonEmptyState(
                        icon: Icons.search_off,
                        title: _isPreference
                            ? s.noMatchingKeys
                            : s.noMatchingRows,
                        subtitle: s.clearFilterSubtitle,
                        palette: p,
                      )
                    : ListView.separated(
                        itemCount: rows.length,
                        separatorBuilder: (_, _) =>
                            Divider(height: 1, color: p.outlineVariant),
                        itemBuilder: (context, index) => DbEntryRow(
                          palette: p,
                          position: index + 1,
                          row: rows[index],
                          masked: masked,
                          expanded: _expandedIndex == index,
                          onTap: () => setState(() {
                            _expandedIndex =
                                _expandedIndex == index ? null : index;
                          }),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

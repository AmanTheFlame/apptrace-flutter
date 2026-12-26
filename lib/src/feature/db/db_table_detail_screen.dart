import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

/// Full-screen DB Table / Preferences detail drill-down matching Android's
/// `DbTableDetailScreen` with search, expandable row accordions, JSON copy,
/// and inline JSON tree preview.
class AppTraceDbTableDetailScreen extends StatefulWidget {
  final DbTable table;
  final AppTracePalette palette;

  const AppTraceDbTableDetailScreen({
    super.key,
    required this.table,
    required this.palette,
  });

  static Future<void> open(
    BuildContext context, {
    required DbTable table,
    required AppTracePalette palette,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            AppTraceDbTableDetailScreen(table: table, palette: palette),
      ),
    );
  }

  @override
  State<AppTraceDbTableDetailScreen> createState() =>
      _AppTraceDbTableDetailScreenState();
}

class _AppTraceDbTableDetailScreenState
    extends State<AppTraceDbTableDetailScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<int> _expandedRows = <int>{};
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final table = widget.table;
    final q = _query.trim().toLowerCase();
    final rows = table.rows
        .where((row) {
          if (q.isEmpty) return true;
          return row.entries.any(
            (e) =>
                e.key.toLowerCase().contains(q) ||
                (e.value?.toString().toLowerCase().contains(q) ?? false),
          );
        })
        .toList(growable: false);

    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.isDark ? p.surface : p.primary,
        foregroundColor: p.isDark ? p.onSurface : p.onPrimary,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              table.name,
              style: AppTraceTokens.titleMd(
                p.isDark ? p.onSurface : p.onPrimary,
              ),
            ),
            Text(
              '${table.type.label} • ${table.rows.length} row(s)',
              style: AppTraceTokens.bodySm(
                p.isDark
                    ? p.onSurfaceVariant
                    : p.onPrimary.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Copy table JSON',
            icon: const Icon(Icons.copy_rounded, size: 20),
            onPressed: () {
              final pretty = const JsonEncoder.withIndent('  ').convert(
                table.rows,
              );
              Clipboard.setData(ClipboardData(text: pretty));
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(
                    content: Text('Table JSON copied'),
                    duration: Duration(seconds: 2),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              style: AppTraceTokens.bodyMd(p.onSurface),
              decoration: InputDecoration(
                hintText: 'Search rows...',
                hintStyle: AppTraceTokens.bodyMd(p.onSurfaceVariant),
                prefixIcon: Icon(
                  Icons.search,
                  size: 18,
                  color: p.onSurfaceVariant,
                ),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: p.surface,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
                  borderSide: BorderSide(color: p.outlineVariant),
                ),
              ),
            ),
          ),
          Expanded(
            child: rows.isEmpty
                ? CommonEmptyState(
                    icon: Icons.storage_rounded,
                    title: 'No matching rows',
                    subtitle: 'Try clearing the search query.',
                    palette: p,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                    itemCount: rows.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final row = rows[index];
                      final expanded = _expandedRows.contains(index);
                      final firstCol = table.columns.isNotEmpty
                          ? table.columns.first
                          : (row.keys.isNotEmpty ? row.keys.first : '');
                      final titleVal =
                          firstCol.isEmpty ? '—' : '${row[firstCol] ?? 'null'}';

                      return Container(
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(
                            AppTraceTokens.radiusMd,
                          ),
                          border: Border.all(color: p.outlineVariant),
                        ),
                        child: Column(
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(
                                AppTraceTokens.radiusMd,
                              ),
                              onTap: () => setState(() {
                                if (expanded) {
                                  _expandedRows.remove(index);
                                } else {
                                  _expandedRows.add(index);
                                }
                              }),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      '#${index + 1}',
                                      style: AppTraceTokens.monoSm(p.primary),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        titleVal,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTraceTokens.monoMd(
                                          p.onSurface,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      expanded
                                          ? Icons.keyboard_arrow_up_rounded
                                          : Icons.keyboard_arrow_down_rounded,
                                      color: p.primary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (expanded) ...[
                              Divider(
                                height: 1,
                                color: p.outlineVariant.withValues(alpha: 0.6),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    for (final entry in row.entries) ...[
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(
                                            width: 110,
                                            child: Text(
                                              entry.key,
                                              style: AppTraceTokens.monoSm(
                                                p.onSurfaceVariant,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: SelectableText(
                                              '${entry.value ?? 'null'}',
                                              style: AppTraceTokens.monoSm(
                                                p.primary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

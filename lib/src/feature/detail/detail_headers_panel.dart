import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_header_row.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_panel.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';

/// Header list panel. When [collapsible] is true it starts collapsed and
/// expands on tap; otherwise rows are always visible.
class DetailHeadersPanel extends StatefulWidget {
  final String title;
  final Map<String, String> headers;
  final String searchQuery;
  final AppTracePalette palette;
  final DetailStrings strings;
  final bool collapsible;

  const DetailHeadersPanel({
    super.key,
    required this.title,
    required this.headers,
    required this.searchQuery,
    required this.palette,
    required this.strings,
    this.collapsible = false,
  });

  @override
  State<DetailHeadersPanel> createState() => _DetailHeadersPanelState();
}

class _DetailHeadersPanelState extends State<DetailHeadersPanel> {
  late bool _expanded = !widget.collapsible;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = widget.strings;
    final header = Row(
      children: [
        Expanded(
          child: Text(
            s.countLabel(widget.title, widget.headers.length),
            style: AppTraceTokens.titleMd(p.onSurface),
          ),
        ),
        if (widget.collapsible && !_expanded)
          Text(
            s.tapToExpand,
            style: AppTraceTokens.labelXs(p.onSurfaceVariant),
          ),
        if (widget.collapsible)
          Icon(
            _expanded ? Icons.expand_less : Icons.expand_more,
            size: 18,
            color: p.onSurfaceVariant,
          ),
      ],
    );
    final rows = [
      for (final entry in widget.headers.entries)
        DetailHeaderRow(
          name: entry.key,
          value: entry.value,
          searchQuery: widget.searchQuery,
          palette: p,
          strings: s,
        ),
    ];
    return DetailPanel(
      palette: p,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.collapsible)
            InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: header,
              ),
            )
          else ...[
            header,
            Text(
              s.longPressToCopy,
              style: AppTraceTokens.bodySm(p.onSurfaceVariant),
            ),
          ],
          if (_expanded) ...[
            const SizedBox(height: AppTraceTokens.gutterSm),
            for (final row in rows) ...[
              row,
              Divider(
                height: 1,
                color: p.outlineVariant.withValues(alpha: 0.4),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

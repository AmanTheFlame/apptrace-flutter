import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_panel.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_text_helpers.dart';

/// Body panel with a title row, a copy action, and a mono text block.
class DetailBodyBlock extends StatelessWidget {
  final String title;
  final String body;
  final String searchQuery;
  final AppTracePalette palette;
  final DetailStrings strings;

  const DetailBodyBlock({
    super.key,
    required this.title,
    required this.body,
    required this.searchQuery,
    required this.palette,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return DetailPanel(
      palette: p,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, style: AppTraceTokens.titleMd(p.onSurface)),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: p.primary,
                ),
                onPressed: () => copyDetailText(
                  context,
                  body,
                  strings.copiedToClipboardToast,
                ),
                icon: const Icon(Icons.content_copy, size: 14),
                label: Text(
                  strings.copyJson,
                  style: AppTraceTokens.labelXs(p.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTraceTokens.gutterSm),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppTraceTokens.gutterMd),
            decoration: BoxDecoration(
              color: p.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppTraceTokens.radiusDefault),
            ),
            child: SelectableText.rich(
              buildHighlightedSpan(
                body,
                searchQuery,
                AppTraceTokens.monoMd(p.onSurface),
                p,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

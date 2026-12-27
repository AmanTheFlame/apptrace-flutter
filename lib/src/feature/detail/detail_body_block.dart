import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_text_helpers.dart';

/// Body card: bordered header with a title and copy action, then a mono block.
/// When [paginate] is true only the first [_pageSize] lines are shown and a
/// "Load next 20" control reveals more of the already-loaded text.
class DetailBodyBlock extends StatefulWidget {
  final String title;
  final String body;
  final String copyLabel;
  final String searchQuery;
  final AppTracePalette palette;
  final DetailStrings strings;
  final bool paginate;

  const DetailBodyBlock({
    super.key,
    required this.title,
    required this.body,
    required this.copyLabel,
    required this.searchQuery,
    required this.palette,
    required this.strings,
    this.paginate = false,
  });

  @override
  State<DetailBodyBlock> createState() => _DetailBodyBlockState();
}

class _DetailBodyBlockState extends State<DetailBodyBlock> {
  static const int _pageSize = 20;

  late int _visibleLines = _pageSize;

  @override
  void didUpdateWidget(covariant DetailBodyBlock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.body != widget.body) _visibleLines = _pageSize;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = widget.strings;
    final lines = widget.body.split('\n');
    final total = lines.length;
    final shown = widget.paginate && total > _visibleLines
        ? lines.take(_visibleLines).join('\n')
        : widget.body;
    final shownCount = widget.paginate ? _visibleLines.clamp(0, total) : total;
    final hasMore = widget.paginate && shownCount < total;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTraceTokens.gutterMd),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
        border: Border.all(color: p.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: AppTraceTokens.titleMd(p.onSurface),
                ),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: p.primary,
                ),
                onPressed: () => copyDetailText(
                  context,
                  widget.body,
                  s.copiedToClipboardToast,
                ),
                icon: const Icon(Icons.content_copy, size: 14),
                label: Text(
                  widget.copyLabel,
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
                shown,
                widget.searchQuery,
                AppTraceTokens.monoMd(p.onSurface),
                p,
              ),
            ),
          ),
          if (widget.paginate) ...[
            const SizedBox(height: AppTraceTokens.gutterSm),
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.showingLines(shownCount, total),
                    style: AppTraceTokens.labelXs(p.onSurfaceVariant),
                  ),
                ),
                if (hasMore)
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      foregroundColor: p.primary,
                    ),
                    onPressed: () =>
                        setState(() => _visibleLines += _pageSize),
                    child: Text(
                      s.loadNextTwenty,
                      style: AppTraceTokens.labelXs(p.primary),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

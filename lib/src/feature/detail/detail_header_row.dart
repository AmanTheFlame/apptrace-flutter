import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_text_helpers.dart';

/// One copyable header row: key label above a mono value. Values longer than
/// [_clampThreshold] characters clamp to two lines with a show-full toggle.
class DetailHeaderRow extends StatefulWidget {
  final String name;
  final String value;
  final String searchQuery;
  final AppTracePalette palette;
  final DetailStrings strings;

  const DetailHeaderRow({
    super.key,
    required this.name,
    required this.value,
    required this.searchQuery,
    required this.palette,
    required this.strings,
  });

  @override
  State<DetailHeaderRow> createState() => _DetailHeaderRowState();
}

class _DetailHeaderRowState extends State<DetailHeaderRow> {
  static const int _clampThreshold = 120;

  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = widget.strings;
    final clampable = widget.value.length > _clampThreshold;
    final clamped = clampable && !_expanded;
    return InkWell(
      onLongPress: () => copyDetailText(
        context,
        '${widget.name}: ${widget.value}',
        s.copiedToClipboardToast,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppTraceTokens.gutterSm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.name,
              style: AppTraceTokens.labelSm(p.onSurfaceVariant),
            ),
            const SizedBox(height: 2),
            DetailHighlightedText(
              text: widget.value,
              query: widget.searchQuery,
              style: AppTraceTokens.monoSm(p.onSurface),
              palette: p,
              maxLines: clamped ? 2 : null,
            ),
            if (clampable)
              TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => setState(() => _expanded = !_expanded),
                child: Text(
                  _expanded ? s.showLess : s.showFull,
                  style: AppTraceTokens.labelXs(p.primary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

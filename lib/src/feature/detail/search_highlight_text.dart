import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/detail/logic/detail_json_helpers.dart';

/// Read-only text block with search highlights; the only place selection is enabled.
class SearchHighlightText extends StatelessWidget {
  final String text;
  final String searchQuery;
  final int activeMatchIndex;
  final AppTracePalette palette;
  final TextStyle? style;

  const SearchHighlightText({
    super.key,
    required this.text,
    required this.searchQuery,
    required this.palette,
    this.activeMatchIndex = -1,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final base = style ?? TextStyle(color: palette.onSurface, fontSize: 13);
    final ranges = findSearchHighlights(
      text,
      searchQuery,
      activeMatchIndex: activeMatchIndex,
    );
    final spans = <TextSpan>[];
    var cursor = 0;
    for (final range in ranges) {
      if (range.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, range.start)));
      }
      spans.add(
        TextSpan(
          text: text.substring(range.start, range.end),
          style: TextStyle(
            backgroundColor: range.active
                ? palette.primary
                : palette.warning.withValues(alpha: 0.35),
            color: range.active ? palette.onPrimary : Colors.black,
            fontWeight: range.active ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      );
      cursor = range.end;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }
    return SelectionArea(
      child: Text.rich(TextSpan(style: base, children: spans)),
    );
  }
}

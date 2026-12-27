import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/detail/logic/detail_json_helpers.dart';

/// Copies [text] to the clipboard and shows the localized copied toast.
void copyDetailText(BuildContext context, String text, String message) {
  Clipboard.setData(ClipboardData(text: text));
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
}

/// Text that highlights every occurrence of [query] in [text].
class DetailHighlightedText extends StatelessWidget {
  final String text;
  final String query;
  final TextStyle style;
  final AppTracePalette palette;
  final int? maxLines;

  const DetailHighlightedText({
    super.key,
    required this.text,
    required this.query,
    required this.style,
    required this.palette,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      buildHighlightedSpan(text, query, style, palette),
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}

/// Builds a styled span for [text] with every match of [query] highlighted.
TextSpan buildHighlightedSpan(
  String text,
  String query,
  TextStyle style,
  AppTracePalette palette,
) {
  final ranges = query.trim().isEmpty
      ? const <SearchHighlightRange>[]
      : findSearchHighlights(text, query);
  if (ranges.isEmpty) return TextSpan(text: text, style: style);
  final highlight = palette.primary.withValues(alpha: 0.25);
  final spans = <TextSpan>[];
  var cursor = 0;
  for (final range in ranges) {
    if (range.start < cursor) continue;
    if (range.start > cursor) {
      spans.add(TextSpan(text: text.substring(cursor, range.start)));
    }
    spans.add(
      TextSpan(
        text: text.substring(range.start, range.end),
        style: TextStyle(backgroundColor: highlight),
      ),
    );
    cursor = range.end;
  }
  if (cursor < text.length) {
    spans.add(TextSpan(text: text.substring(cursor)));
  }
  return TextSpan(style: style, children: spans);
}

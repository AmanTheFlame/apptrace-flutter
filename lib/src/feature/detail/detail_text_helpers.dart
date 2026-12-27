import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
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

/// Formats [value] with thousands separators, e.g. 5140 -> 5,140.
String groupDigits(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer(value < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// Header title for ANR events, e.g. "ANR • Main Thread Blocked (5,140 ms)".
String eventHeaderTitle(TraceEvent event) {
  if (event.type != TraceEventType.anr) return event.title;
  final grouped = event.title.replaceFirstMapped(
    RegExp(r'\((\d+) ms\)'),
    (m) => '(${groupDigits(int.parse(m.group(1)!))} ms)',
  );
  return 'ANR • $grouped';
}

/// Timestamp as shown in the mockups, e.g. "Wed Dec 23 07:01:12 GMT+06:00 2026".
String formatMockupTimestamp(DateTime time) {
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  String two(int v) => v.toString().padLeft(2, '0');
  final t = time.toLocal();
  final offset = t.timeZoneOffset;
  final offsetMinutes = offset.inMinutes.abs();
  final sign = offset.isNegative ? '-' : '+';
  final hms = '${two(t.hour)}:${two(t.minute)}:${two(t.second)}';
  return '${weekdays[t.weekday - 1]} ${months[t.month - 1]} ${two(t.day)} '
      '$hms GMT$sign${two(offsetMinutes ~/ 60)}:${two(offsetMinutes % 60)} '
      '${t.year}';
}

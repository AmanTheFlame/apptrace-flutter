import 'package:flutter/material.dart';

import '../../common/l10n/apptrace_strings.dart';
import '../theme/apptrace_theme.dart';
import 'clear_feed_confirm_content.dart';
import 'clear_feed_confirm_result.dart';
import 'common_bottom_sheet.dart';

/// Confirmation sheet shown before clearing captured network logs and trace
/// events. Matches `apptrace-android`'s `ClearFeedConfirmSheet`. Resolves to a
/// [ClearFeedConfirmResult] when Clear is tapped (carrying "Don't ask again"),
/// or `null` when the sheet is cancelled or dismissed.
Future<ClearFeedConfirmResult?> showClearFeedConfirmSheet(
  BuildContext context, {
  required AppTracePalette palette,
  int logCount = 0,
  int eventCount = 0,
  AppTraceStrings? strings,
}) {
  final s = strings ?? AppTraceStrings.english;
  return showModalBottomSheet<ClearFeedConfirmResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => CommonBottomSheet(
      title: s.clearFeedTitle,
      subtitle: s.countsPair(
        s.apiCallCount(logCount),
        s.eventCount(eventCount),
      ),
      palette: palette,
      strings: s,
      child: ClearFeedConfirmContent(palette: palette, strings: s),
    ),
  );
}

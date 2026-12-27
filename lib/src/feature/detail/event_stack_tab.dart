import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';
import 'package:apptrace_flutter/src/feature/detail/search_highlight_text.dart';

/// Stack tab: selectable stack trace, or the empty state when none was captured.
class EventStackTab extends ConsumerWidget {
  final String? stackTrace;
  final AppTracePalette palette;

  const EventStackTab({
    super.key,
    required this.stackTrace,
    required this.palette,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = DetailStrings.of(ref.watch(appTraceSettingsProvider).language);
    final trace = stackTrace;
    if (trace == null || trace.trim().isEmpty) {
      return CommonEmptyState(
        icon: Icons.bug_report_outlined,
        title: s.noStackTrace,
        subtitle: s.noStackTraceHint,
        palette: palette,
      );
    }
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        CommonCard(
          palette: palette,
          title: s.tabStack,
          contentPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: SearchHighlightText(
            text: trace,
            searchQuery: '',
            palette: palette,
            style: TextStyle(
              color: palette.onSurface,
              fontFamily: 'monospace',
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

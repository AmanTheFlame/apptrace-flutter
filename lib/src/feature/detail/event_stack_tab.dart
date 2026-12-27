import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';
import 'package:apptrace_flutter/src/feature/detail/logic/event_stack_frames.dart';

/// Stack tab: selectable stack trace with application frames highlighted, or
/// the empty state when none was captured.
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
    final highlighted = topAppStackFrames(trace, limit: 2).toSet();
    final lines = trace.split('\n');
    final baseStyle = AppTraceTokens.monoSm(
      palette.onSurface,
    ).copyWith(height: 1.625);
    final errorStyle = baseStyle.copyWith(color: palette.error);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTraceTokens.gutterLg),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SelectableText.rich(
          TextSpan(
            children: [
              for (var i = 0; i < lines.length; i++)
                TextSpan(
                  text: i == lines.length - 1 ? lines[i] : '${lines[i]}\n',
                  style: highlighted.contains(lines[i].trim())
                      ? errorStyle
                      : baseStyle,
                ),
            ],
          ),
        ),
      ),
    );
  }
}


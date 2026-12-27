import 'package:flutter/material.dart';

import '../../core/ui/apptrace_core_ui.dart';
import 'compose_detail_field.dart';
import 'compose_strings.dart';
import 'compose_colors.dart';
import 'recomposition_tracker.dart';

class ComposeDetailSheet extends StatelessWidget {
  final RecompositionEntry entry;
  final AppTracePalette palette;
  final VoidCallback onCopy;
  final ComposeStrings strings;

  const ComposeDetailSheet({
    super.key,
    required this.entry,
    required this.palette,
    required this.onCopy,
    required this.strings,
  });

  static String formatTime(int millis) {
    final t = DateTime.fromMillisecondsSinceEpoch(millis);
    String two(int v) => v.toString().padLeft(2, '0');
    final ms = t.millisecond.toString().padLeft(3, '0');
    return '${two(t.hour)}:${two(t.minute)}:${two(t.second)}.$ms';
  }

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final s = strings;
    return CommonBottomSheet(
      title: entry.name,
      subtitle: '${s.tabLabel} • ${entry.stability.label}',
      palette: p,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              ComposeDetailField(
                label: s.tagLabel,
                value: entry.tag.trim().isEmpty ? s.defaultTag : entry.tag,
                palette: p,
              ),
              ComposeDetailField(
                label: s.recompositionsLabel,
                value: '${entry.count}×',
                palette: p,
              ),
              ComposeDetailField(
                label: s.rateLabel,
                value: composeRateLabel(entry.ratePerSecond),
                palette: p,
              ),
              if (entry.avgIntervalMs > 0)
                ComposeDetailField(
                  label: s.averageIntervalLabel,
                  value: '${entry.avgIntervalMs} ms',
                  palette: p,
                ),
              ComposeDetailField(
                label: s.firstSeenLabel,
                value: formatTime(entry.firstTimestampMillis),
                palette: p,
              ),
              ComposeDetailField(
                label: s.lastSeenLabel,
                value: formatTime(entry.lastTimestampMillis),
                palette: p,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: CommonButton(
              label: s.copyDetails,
              palette: p,
              onClick: onCopy,
            ),
          ),
        ],
      ),
    );
  }
}

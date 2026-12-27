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

  const ComposeDetailSheet({
    super.key,
    required this.entry,
    required this.palette,
    required this.onCopy,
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
    return CommonBottomSheet(
      title: entry.name,
      subtitle: '${ComposeStrings.tabLabel} • ${entry.stability.label}',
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
                label: ComposeStrings.tagLabel,
                value: entry.tag.trim().isEmpty
                    ? ComposeStrings.defaultTag
                    : entry.tag,
                palette: p,
              ),
              ComposeDetailField(
                label: ComposeStrings.recompositionsLabel,
                value: '${entry.count}×',
                palette: p,
              ),
              ComposeDetailField(
                label: ComposeStrings.rateLabel,
                value: composeRateLabel(entry.ratePerSecond),
                palette: p,
              ),
              if (entry.avgIntervalMs > 0)
                ComposeDetailField(
                  label: ComposeStrings.averageIntervalLabel,
                  value: '${entry.avgIntervalMs} ms',
                  palette: p,
                ),
              ComposeDetailField(
                label: ComposeStrings.firstSeenLabel,
                value: formatTime(entry.firstTimestampMillis),
                palette: p,
              ),
              ComposeDetailField(
                label: ComposeStrings.lastSeenLabel,
                value: formatTime(entry.lastTimestampMillis),
                palette: p,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: CommonButton(
              label: ComposeStrings.copyDetails,
              palette: p,
              onClick: onCopy,
            ),
          ),
        ],
      ),
    );
  }
}

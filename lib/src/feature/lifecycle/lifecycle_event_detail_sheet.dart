import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/lifecycle_clipboard.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/lifecycle_detail_field.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/lifecycle_strings.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/lifecycle_style.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/tracker/lifecycle_event_entry.dart';
import 'package:flutter/material.dart';

/// Opens the lifecycle event detail sheet for [entry].
Future<void> showLifecycleEventDetailSheet(
  BuildContext context, {
  required LifecycleEventEntry entry,
  required AppTracePalette palette,
  required LifecycleStrings strings,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => LifecycleEventDetailSheet(
      entry: entry,
      palette: palette,
      strings: strings,
      onCopy: () => copyLifecycleEntry(sheetContext, entry, strings),
    ),
  );
}

/// Detail sheet with full name, timestamp, and foreground duration for one event.
class LifecycleEventDetailSheet extends StatelessWidget {
  const LifecycleEventDetailSheet({
    super.key,
    required this.entry,
    required this.palette,
    required this.strings,
    required this.onCopy,
  });

  final LifecycleEventEntry entry;
  final AppTracePalette palette;
  final LifecycleStrings strings;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final duration = entry.durationMs;
    return CommonBottomSheet(
      title: entry.activityName,
      subtitle: '${entry.kind} • ${entry.event}',
      palette: palette,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SelectionArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                LifecycleDetailField(
                  label: strings.fullNameLabel,
                  value: entry.fullName,
                  palette: palette,
                ),
                LifecycleDetailField(
                  label: strings.timestampLabel,
                  value: formatLifecycleTime(entry.timestampMillis),
                  palette: palette,
                ),
                if (duration != null)
                  LifecycleDetailField(
                    label: strings.durationLabel,
                    value: '$duration ms',
                    palette: palette,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: CommonButton(
              label: strings.copyDetails,
              palette: palette,
              onClick: onCopy,
            ),
          ),
        ],
      ),
    );
  }
}

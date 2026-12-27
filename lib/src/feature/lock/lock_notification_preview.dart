import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

import 'lock_strings.dart';

/// Compact dark card that previews the recording notification.
class LockNotificationPreview extends StatelessWidget {
  final LockStrings strings;

  const LockNotificationPreview({super.key, required this.strings});

  @override
  Widget build(BuildContext context) {
    const d = AppTracePalette.dark;
    final s = strings;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: d.surface,
        borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTraceTokens.gutterMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.previewMeta,
                    style: AppTraceTokens.labelSm(d.onSurfaceVariant),
                  ),
                ),
                Text(
                  s.previewClear,
                  style: AppTraceTokens.labelXs(d.primary),
                ),
              ],
            ),
            const SizedBox(height: AppTraceTokens.gutterXs),
            Text(s.previewTitle, style: AppTraceTokens.titleMd(d.onSurface)),
            const SizedBox(height: AppTraceTokens.gutterXs),
            Text(
              s.previewRequestLine,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTraceTokens.monoSm(d.onSurfaceVariant),
            ),
            Text(
              s.previewNonceLine,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTraceTokens.monoSm(d.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

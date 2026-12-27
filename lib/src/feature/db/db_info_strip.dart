import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

/// Summary line above the list: mono title, muted subtitle, and an accent
/// label (for example "SQLite") aligned to the trailing edge.
class DbInfoStrip extends StatelessWidget {
  final AppTracePalette palette;
  final String title;
  final String? subtitle;
  final String badge;

  const DbInfoStrip({
    super.key,
    required this.palette,
    required this.title,
    this.subtitle,
    required this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final subtitleText = subtitle;
    return ColoredBox(
      color: p.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTraceTokens.gutterLg,
          vertical: AppTraceTokens.gutterMd,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTraceTokens.monoMd(p.onSurface)),
                  if (subtitleText != null)
                    Text(
                      subtitleText,
                      style: AppTraceTokens.bodySm(p.onSurfaceVariant).copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppTraceTokens.gutterMd),
            Text(badge, style: AppTraceTokens.labelSm(p.primary)),
          ],
        ),
      ),
    );
  }
}

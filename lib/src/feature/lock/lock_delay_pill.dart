import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

/// Rounded pill describing the configured re-lock delay.
class LockDelayPill extends StatelessWidget {
  final AppTracePalette palette;
  final String text;

  const LockDelayPill({super.key, required this.palette, required this.text});

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.isDark ? p.surfaceContainer : p.surfaceContainerLow,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTraceTokens.gutterMd,
          vertical: AppTraceTokens.gutterXs,
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: AppTraceTokens.monoSm(
            p.onSurfaceVariant,
          ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/ui/theme/apptrace_theme.dart';
import 'recomposition_tracker.dart';

/// Accent color for a stability filter. `ALL` and unknown filters use primary.
Color composeStabilityColor(AppTracePalette palette, String filter) {
  return switch (filter) {
    'UNSTABLE' => palette.error,
    'WARM' => palette.warning,
    'STABLE' => palette.success,
    _ => palette.primary,
  };
}

Color composeBadgeColor(
  AppTracePalette palette,
  RecompositionStability stability,
) {
  return composeStabilityColor(palette, stability.label);
}

String composeRateLabel(double ratePerSecond) =>
    '${ratePerSecond.toStringAsFixed(1)}/s';

/// Text copied to the clipboard for a recomposition entry.
String composeCopyText(RecompositionEntry entry) =>
    '${entry.name}: ${entry.count}x (${composeRateLabel(entry.ratePerSecond)}, ${entry.stability.label})';

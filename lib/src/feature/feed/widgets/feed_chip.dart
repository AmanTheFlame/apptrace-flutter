import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

/// Pill-shaped filter chip shared by the feed filter, method, and source rows.
class FeedChip extends StatelessWidget {
  final AppTracePalette palette;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const FeedChip({
    super.key,
    required this.palette,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Material(
      color: selected ? p.primary : p.surfaceContainerLow,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            label,
            style: AppTraceTokens.labelXs(
              selected ? p.onPrimary : p.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/ui/apptrace_core_ui.dart';

/// Single metric card with label, monospace value, and subtitle.
class ProfilerMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String subtitle;
  final Color valueColor;
  final AppTracePalette palette;

  const ProfilerMetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.valueColor,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: p.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: p.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

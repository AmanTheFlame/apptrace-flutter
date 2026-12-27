import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

class SettingsSegmentPill extends StatelessWidget {
  final AppTracePalette palette;
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const SettingsSegmentPill({
    super.key,
    required this.palette,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final fg = selected ? p.onPrimary : p.onSurfaceVariant;
    return Material(
      color: selected ? p.primary : p.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: fg),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: AppTraceTokens.labelSm(fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

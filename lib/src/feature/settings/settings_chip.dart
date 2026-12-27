import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

class SettingsChip extends StatelessWidget {
  final AppTracePalette palette;
  final String label;
  final bool selected;
  final bool monospace;
  final VoidCallback onTap;

  const SettingsChip({
    super.key,
    required this.palette,
    required this.label,
    required this.selected,
    required this.onTap,
    this.monospace = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final textStyle = monospace
        ? AppTraceTokens.monoSm(selected ? p.onPrimary : p.onSurface)
        : AppTraceTokens.labelSm(selected ? p.onPrimary : p.onSurface);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTraceTokens.radiusSm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? p.primary : p.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(AppTraceTokens.radiusSm),
        ),
        child: Text(label, style: textStyle),
      ),
    );
  }
}

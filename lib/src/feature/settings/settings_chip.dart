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
    final textColor = selected ? p.onPrimary : p.onSurfaceVariant;
    final textStyle = monospace
        ? AppTraceTokens.monoSm(textColor)
        : AppTraceTokens.labelSm(textColor);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTraceTokens.radiusDefault),
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: AppTraceTokens.gutterXs),
        decoration: BoxDecoration(
          color: selected ? p.primary : null,
          border: Border.all(color: selected ? p.primary : p.outlineVariant),
          borderRadius: BorderRadius.circular(AppTraceTokens.radiusDefault),
        ),
        child: Text(label, style: textStyle, textAlign: TextAlign.center),
      ),
    );
  }
}

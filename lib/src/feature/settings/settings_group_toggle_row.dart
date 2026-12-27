import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

class SettingsGroupToggleRow extends StatelessWidget {
  final AppTracePalette palette;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const SettingsGroupToggleRow({
    super.key,
    required this.palette,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTraceTokens.labelMd(p.onSurface)),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTraceTokens.bodySm(p.onSurfaceVariant)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AppTraceSwitch(value: value, onChanged: onChanged, palette: p),
        ],
      ),
    );
  }
}

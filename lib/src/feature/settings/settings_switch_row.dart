import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

class SettingsSwitchRow extends StatelessWidget {
  final AppTracePalette palette;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? statusLabel;
  final Color? statusColor;

  const SettingsSwitchRow({
    super.key,
    required this.palette,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.statusLabel,
    this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTraceTokens.labelMd(p.onSurface)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: AppTraceTokens.bodySm(p.onSurfaceVariant)),
                ],
                if (statusLabel != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    statusLabel!,
                    style: AppTraceTokens.labelSm(statusColor ?? p.onSurfaceVariant),
                  ),
                ],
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

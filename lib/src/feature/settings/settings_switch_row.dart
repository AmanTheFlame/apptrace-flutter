import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

import 'settings_row.dart';
import 'settings_switch.dart';

class SettingsSwitchRow extends StatelessWidget {
  final AppTracePalette palette;
  final String title;
  final String? subtitle;
  final bool monospaceSubtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? statusLabel;
  final Color? statusColor;
  final Widget? footer;

  const SettingsSwitchRow({
    super.key,
    required this.palette,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.monospaceSubtitle = false,
    this.statusLabel,
    this.statusColor,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final status = statusLabel;
    return SettingsRow(
      palette: p,
      title: title,
      subtitle: subtitle,
      monospaceSubtitle: monospaceSubtitle,
      footer: footer,
      badge: status == null
          ? null
          : Text(
              status,
              style: AppTraceTokens.labelXs(statusColor ?? p.onSurfaceVariant),
            ),
      trailing: SettingsSwitch(palette: p, value: value, onChanged: onChanged),
    );
  }
}

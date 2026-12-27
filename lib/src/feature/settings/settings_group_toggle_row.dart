import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

import 'settings_row.dart';
import 'settings_switch.dart';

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
    return SettingsRow(
      palette: p,
      title: title,
      subtitle: subtitle,
      trailing: SettingsSwitch(palette: p, value: value, onChanged: onChanged),
    );
  }
}

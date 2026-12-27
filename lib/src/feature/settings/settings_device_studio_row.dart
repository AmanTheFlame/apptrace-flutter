import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

import 'settings_row.dart';
import 'settings_strings.dart';

class SettingsDeviceStudioRow extends StatelessWidget {
  final AppTracePalette palette;
  final AppTraceLanguage language;
  final VoidCallback onOpen;

  const SettingsDeviceStudioRow({
    super.key,
    required this.palette,
    required this.language,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final s = SettingsStrings.of(language);
    return InkWell(
      onTap: onOpen,
      child: SettingsRow(
        palette: p,
        title: s.deviceStudioTitle,
        subtitle: s.deviceStudioSubtitle,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              s.deviceStudioAction,
              style: AppTraceTokens.labelSm(p.primary),
            ),
            Icon(Icons.chevron_right, size: 18, color: p.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

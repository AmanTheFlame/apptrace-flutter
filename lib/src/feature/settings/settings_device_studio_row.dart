import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

import 'settings_labels.dart';

class SettingsDeviceStudioRow extends StatelessWidget {
  final AppTracePalette palette;
  final VoidCallback onOpen;

  const SettingsDeviceStudioRow({
    super.key,
    required this.palette,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    SettingsLabels.deviceStudioTitle,
                    style: AppTraceTokens.labelMd(p.onSurface),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    SettingsLabels.deviceStudioSubtitle,
                    style: AppTraceTokens.bodySm(p.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Text(
              SettingsLabels.deviceStudioAction,
              style: AppTraceTokens.labelSm(p.primary),
            ),
            Icon(Icons.chevron_right, size: 18, color: p.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

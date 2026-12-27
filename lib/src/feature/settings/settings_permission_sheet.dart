import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';


/// Rationale sheet shown when a bubble or notification permission is missing.
class SettingsPermissionSheet extends StatelessWidget {
  final AppTracePalette palette;
  final String title;
  final VoidCallback onDismiss;

  const SettingsPermissionSheet({
    super.key,
    required this.palette,
    required this.title,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTraceTokens.titleMd(p.onSurface)),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: CommonOutlinedButton(
                label: 'Dismiss',
                palette: p,
                onClick: onDismiss,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

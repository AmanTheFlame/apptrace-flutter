import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

import 'lock_notification_permission_row.dart';
import 'lock_notification_preview.dart';
import 'lock_overlay_permission_row.dart';
import 'lock_strings.dart';

/// Permissions block with the overlay and notification rows and the notification preview.
class LockPermissionsSection extends StatelessWidget {
  final AppTracePalette palette;
  final LockStrings strings;
  final bool overlayGranted;
  final bool notificationsGranted;
  final VoidCallback onOpenOverlaySettings;
  final VoidCallback onNotificationTap;

  const LockPermissionsSection({
    super.key,
    required this.palette,
    required this.strings,
    required this.overlayGranted,
    required this.notificationsGranted,
    required this.onOpenOverlaySettings,
    required this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.requiredPermissionsTitle.toUpperCase(),
          style: AppTraceTokens.labelSm(p.primary),
        ),
        const SizedBox(height: AppTraceTokens.gutterMd),
        LockOverlayPermissionRow(
          palette: p,
          strings: strings,
          granted: overlayGranted,
          onOpenSettings: onOpenOverlaySettings,
        ),
        const SizedBox(height: AppTraceTokens.gutterMd),
        LockNotificationPermissionRow(
          palette: p,
          strings: strings,
          granted: notificationsGranted,
          onTap: onNotificationTap,
        ),
        const SizedBox(height: AppTraceTokens.gutterMd),
        LockNotificationPreview(strings: strings),
      ],
    );
  }
}

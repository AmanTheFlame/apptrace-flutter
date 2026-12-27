import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

import 'lock_permission_header.dart';
import 'lock_strings.dart';

/// "Notifications (Android 13+)" status row. Tapping it explains the permission when not granted.
class LockNotificationPermissionRow extends StatelessWidget {
  final AppTracePalette palette;
  final LockStrings strings;
  final bool granted;
  final VoidCallback onTap;

  const LockNotificationPermissionRow({
    super.key,
    required this.palette,
    required this.strings,
    required this.granted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final s = strings;
    return InkWell(
      onTap: granted ? null : onTap,
      child: LockPermissionHeader(
        palette: p,
        title: s.notificationsTitle,
        permissionKey: s.notificationsKey,
        status: granted ? s.granted : s.required,
        statusColor: granted ? p.success : p.warning,
      ),
    );
  }
}

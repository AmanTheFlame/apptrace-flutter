import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

/// Permission name, manifest key, and right-aligned status badge.
class LockPermissionHeader extends StatelessWidget {
  final AppTracePalette palette;
  final String title;
  final String permissionKey;
  final String status;
  final Color statusColor;

  const LockPermissionHeader({
    super.key,
    required this.palette,
    required this.title,
    required this.permissionKey,
    required this.status,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTraceTokens.titleMd(p.onSurface)),
              Text(
                permissionKey,
                style: AppTraceTokens.monoSm(p.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppTraceTokens.gutterMd),
        Text(status, style: AppTraceTokens.labelXs(statusColor)),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

import 'lock_permission_header.dart';
import 'lock_strings.dart';

/// "Display Over Other Apps" row with its explanation and settings action.
class LockOverlayPermissionRow extends StatelessWidget {
  final AppTracePalette palette;
  final LockStrings strings;
  final bool granted;
  final VoidCallback onOpenSettings;

  const LockOverlayPermissionRow({
    super.key,
    required this.palette,
    required this.strings,
    required this.granted,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final s = strings;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: p.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppTraceTokens.gutterMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LockPermissionHeader(
              palette: p,
              title: s.overlayTitle,
              permissionKey: s.overlayKey,
              status: granted ? s.granted : s.overlayRequired,
              statusColor: granted ? p.success : p.warning,
            ),
            const SizedBox(height: AppTraceTokens.gutterSm),
            Text(
              s.overlayBody,
              style: AppTraceTokens.bodySm(p.onSurfaceVariant),
            ),
            const SizedBox(height: AppTraceTokens.gutterSm),
            FilledButton(
              onPressed: onOpenSettings,
              style: FilledButton.styleFrom(
                backgroundColor: p.primary,
                foregroundColor: p.onPrimary,
                elevation: 0,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTraceTokens.gutterMd,
                  vertical: AppTraceTokens.gutterXs,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppTraceTokens.radiusDefault,
                  ),
                ),
              ),
              child: Text(
                s.openOverlaySettings,
                style: AppTraceTokens.labelSm(p.onPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

/// Fingerprint and face glyphs plus the unlock and device-credential actions.
class LockBiometricActions extends StatelessWidget {
  final AppTracePalette palette;
  final String unlockLabel;
  final String pinLabel;
  final VoidCallback? onUnlockWithBiometric;
  final VoidCallback? onUsePinOrPattern;

  const LockBiometricActions({
    super.key,
    required this.palette,
    required this.unlockLabel,
    required this.pinLabel,
    this.onUnlockWithBiometric,
    this.onUsePinOrPattern,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AppTraceTokens.gutterXs),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.fingerprint, size: 32, color: p.primary),
              const SizedBox(width: AppTraceTokens.gutterLg),
              Icon(Icons.face, size: 32, color: p.primary),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppTraceTokens.gutterXs),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onUnlockWithBiometric,
              style: FilledButton.styleFrom(
                backgroundColor: p.primary,
                foregroundColor: p.onPrimary,
                disabledBackgroundColor: p.disabledContainerColor,
                disabledForegroundColor: p.disabledContentColor,
                elevation: 0,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(
                  vertical: AppTraceTokens.gutterMd,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppTraceTokens.radiusDefault,
                  ),
                ),
              ),
              child: Text(
                unlockLabel,
                textAlign: TextAlign.center,
                style: AppTraceTokens.labelMd(
                  onUnlockWithBiometric == null
                      ? p.disabledContentColor
                      : p.onPrimary,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppTraceTokens.gutterSm),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: onUsePinOrPattern,
            style: TextButton.styleFrom(
              foregroundColor: p.onSurfaceVariant,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(
                vertical: AppTraceTokens.gutterSm,
              ),
            ),
            child: Text(
              pinLabel,
              style: AppTraceTokens.labelSm(p.onSurfaceVariant),
            ),
          ),
        ),
      ],
    );
  }
}

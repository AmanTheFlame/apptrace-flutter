import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/di/apptrace_providers.dart';
import 'package:apptrace_flutter/src/feature/settings/settings_bubble_notifier.dart';
import 'package:apptrace_flutter/src/feature/settings/settings_strings.dart';

import 'biometric_lock_notifier.dart';
import 'lock_authenticator.dart';
import 'lock_biometric_actions.dart';
import 'lock_delay_pill.dart';
import 'lock_permission_sheet.dart';
import 'lock_permissions_section.dart';
import 'lock_strings.dart';
import 'lock_top_bar.dart';
import 'lock_verify_header.dart';

/// "Security & Permissions" screen: biometric unlock plus required permissions.
///
/// Set [showBackButton] to false when shown as the app lock overlay.
class BiometricLockScreen extends ConsumerWidget {
  final bool showBackButton;

  const BiometricLockScreen({super.key, this.showBackButton = true});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appTraceSettingsProvider);
    final lang = settings.language;
    final s = LockStrings.of(lang);
    final settingsStrings = SettingsStrings.of(lang);
    final p = AppTracePalette.of(context);
    final supported = ref.watch(biometricLockSupportedProvider);
    final lock = ref.watch(biometricLockProvider);
    final bubble = ref.watch(settingsBubbleProvider);
    final notifier = ref.read(biometricLockProvider.notifier);

    final canAuthenticate = supported &&
        lock.availability != null &&
        lock.availability != LockAvailability.none;

    return Scaffold(
      backgroundColor: p.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LockTopBar(
              palette: p,
              title: s.screenTitle,
              backLabel: s.backToSettings,
              onBack: showBackButton
                  ? () => Navigator.of(context).maybePop()
                  : null,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppTraceTokens.gutterLg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Hero(
                      palette: p,
                      strings: s,
                      supported: supported,
                      hasBiometrics: lock.hasBiometrics,
                      canAuthenticate: canAuthenticate,
                      graceSeconds: settings.biometricGraceSeconds,
                      onUnlockWithBiometric: () => notifier.unlock(
                        reason: s.authReason,
                        biometricOnly: true,
                      ),
                      onUsePinOrPattern: () => notifier.unlock(
                        reason: s.authReason,
                        biometricOnly: false,
                      ),
                    ),
                    const SizedBox(height: AppTraceTokens.gutterXl),
                    LockPermissionsSection(
                      palette: p,
                      strings: s,
                      overlayGranted: bubble.overlayGranted,
                      notificationsGranted: bubble.notifGranted,
                      onOpenOverlaySettings: () => showLockPermissionSheet(
                        context,
                        palette: p,
                        title: settingsStrings.bubbleTitle,
                        dismissLabel: settingsStrings.dismiss,
                      ),
                      onNotificationTap: () => showLockPermissionSheet(
                        context,
                        palette: p,
                        title: settingsStrings.notificationsTitle,
                        dismissLabel: settingsStrings.dismiss,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final AppTracePalette palette;
  final LockStrings strings;
  final bool supported;
  final bool hasBiometrics;
  final bool canAuthenticate;
  final int graceSeconds;
  final VoidCallback onUnlockWithBiometric;
  final VoidCallback onUsePinOrPattern;

  const _Hero({
    required this.palette,
    required this.strings,
    required this.supported,
    required this.hasBiometrics,
    required this.canAuthenticate,
    required this.graceSeconds,
    required this.onUnlockWithBiometric,
    required this.onUsePinOrPattern,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final s = strings;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: p.outlineVariant.withValues(alpha: 0.6)),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppTraceTokens.gutterXl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LockVerifyHeader(
              palette: p,
              headline: s.verifyHeadline,
              subtitle: s.verifySubtitle,
            ),
            const SizedBox(height: AppTraceTokens.gutterMd),
            Center(
              child: supported
                  ? LockDelayPill(
                      palette: p,
                      text: s.relockDelayTemplate.replaceFirst(
                        '%s',
                        s.relockDelay(graceSeconds),
                      ),
                    )
                  : Text(
                      s.unsupportedPlatform,
                      textAlign: TextAlign.center,
                      style: AppTraceTokens.bodySm(p.onSurfaceVariant),
                    ),
            ),
            const SizedBox(height: AppTraceTokens.gutterLg),
            LockBiometricActions(
              palette: p,
              unlockLabel: s.unlockWithBiometric,
              pinLabel: s.usePinOrPattern,
              onUnlockWithBiometric:
                  canAuthenticate && hasBiometrics ? onUnlockWithBiometric : null,
              onUsePinOrPattern: canAuthenticate ? onUsePinOrPattern : null,
            ),
            if (supported && canAuthenticate && !hasBiometrics) ...[
              const SizedBox(height: AppTraceTokens.gutterSm),
              Text(
                s.noBiometricsHint,
                textAlign: TextAlign.center,
                style: AppTraceTokens.bodySm(p.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

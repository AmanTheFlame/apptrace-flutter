import 'package:apptrace_flutter/src/feature/lock/biometric_lock_notifier.dart';
import 'package:apptrace_flutter/src/feature/lock/lock_authenticator.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuthenticator implements LockAuthenticator {
  LockAvailability availabilityResult = LockAvailability.biometrics;
  bool authenticateResult = true;
  int authenticateCalls = 0;
  bool? lastBiometricOnly;

  @override
  Future<LockAvailability> availability() async => availabilityResult;

  @override
  Future<bool> authenticate({
    required String reason,
    required bool biometricOnly,
  }) async {
    authenticateCalls++;
    lastBiometricOnly = biometricOnly;
    return authenticateResult;
  }
}

void main() {
  late _FakeAuthenticator auth;
  late DateTime now;
  late ProviderContainer container;

  BiometricLockNotifier notifier() =>
      container.read(biometricLockProvider.notifier);
  BiometricLockState state() => container.read(biometricLockProvider);

  setUp(() {
    auth = _FakeAuthenticator();
    now = DateTime(2024, 1, 1, 12);
    container = ProviderContainer(
      overrides: [
        lockAuthenticatorProvider.overrideWithValue(auth),
        lockClockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
  });

  group('isBiometricLockSupported', () {
    test('is true only for Android and iOS', () {
      expect(
        isBiometricLockSupported(
          isWeb: false,
          platform: TargetPlatform.android,
        ),
        isTrue,
      );
      expect(
        isBiometricLockSupported(isWeb: false, platform: TargetPlatform.iOS),
        isTrue,
      );
      for (final platform in [
        TargetPlatform.macOS,
        TargetPlatform.windows,
        TargetPlatform.linux,
        TargetPlatform.fuchsia,
      ]) {
        expect(
          isBiometricLockSupported(isWeb: false, platform: platform),
          isFalse,
        );
      }
    });

    test('is false on web regardless of platform', () {
      expect(
        isBiometricLockSupported(isWeb: true, platform: TargetPlatform.android),
        isFalse,
      );
    });
  });

  group('app start', () {
    test('locks when enabled and biometrics are available', () async {
      await notifier().onAppStarted(enabled: true);
      expect(state().locked, isTrue);
      expect(state().availability, LockAvailability.biometrics);
    });

    test('does not lock when disabled', () async {
      await notifier().onAppStarted(enabled: false);
      expect(state().locked, isFalse);
    });

    test('never locks out a device without any device lock', () async {
      auth.availabilityResult = LockAvailability.none;
      await notifier().onAppStarted(enabled: true);
      expect(state().locked, isFalse);
    });
  });

  group('resume grace period', () {
    test('locks when background time reaches the grace period', () async {
      notifier().onBackgrounded(enabled: true);
      now = now.add(const Duration(seconds: 60));
      await notifier().onForegrounded(enabled: true, graceSeconds: 60);
      expect(state().locked, isTrue);
    });

    test('stays unlocked before the grace period elapses', () async {
      notifier().onBackgrounded(enabled: true);
      now = now.add(const Duration(seconds: 59));
      await notifier().onForegrounded(enabled: true, graceSeconds: 60);
      expect(state().locked, isFalse);
    });

    test('immediate grace of zero locks on every resume', () async {
      notifier().onBackgrounded(enabled: true);
      await notifier().onForegrounded(enabled: true, graceSeconds: 0);
      expect(state().locked, isTrue);
    });

    test('unlocks when the lock is disabled on resume', () async {
      await notifier().onAppStarted(enabled: true);
      notifier().onBackgrounded(enabled: false);
      await notifier().onForegrounded(enabled: false, graceSeconds: 0);
      expect(state().locked, isFalse);
    });

    test('a resume without a prior background does not lock', () async {
      await notifier().onForegrounded(enabled: true, graceSeconds: 0);
      expect(state().locked, isFalse);
    });
  });

  group('unlock', () {
    setUp(() async {
      await notifier().onAppStarted(enabled: true);
    });

    test('clears the lock on successful authentication', () async {
      await notifier().unlock(reason: 'r', biometricOnly: true);
      expect(auth.authenticateCalls, 1);
      expect(auth.lastBiometricOnly, isTrue);
      expect(state().locked, isFalse);
      expect(state().authenticating, isFalse);
    });

    test('stays locked when authentication fails', () async {
      auth.authenticateResult = false;
      await notifier().unlock(reason: 'r', biometricOnly: false);
      expect(auth.lastBiometricOnly, isFalse);
      expect(state().locked, isTrue);
      expect(state().authenticating, isFalse);
    });

    test('biometric-only unlock is skipped without biometrics', () async {
      auth.availabilityResult = LockAvailability.deviceCredential;
      await notifier().unlock(reason: 'r', biometricOnly: true);
      expect(auth.authenticateCalls, 0);
      expect(state().locked, isTrue);
    });

    test('device credential unlock works without biometrics', () async {
      auth.availabilityResult = LockAvailability.deviceCredential;
      await notifier().unlock(reason: 'r', biometricOnly: false);
      expect(auth.authenticateCalls, 1);
      expect(state().locked, isFalse);
    });
  });
}

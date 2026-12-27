import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'lock_authenticator.dart';

class BiometricLockState {
  final bool locked;
  final bool authenticating;

  /// Null until the first availability check completes.
  final LockAvailability? availability;

  const BiometricLockState({
    this.locked = false,
    this.authenticating = false,
    this.availability,
  });

  bool get hasBiometrics => availability == LockAvailability.biometrics;

  BiometricLockState copyWith({
    bool? locked,
    bool? authenticating,
    LockAvailability? availability,
  }) {
    return BiometricLockState(
      locked: locked ?? this.locked,
      authenticating: authenticating ?? this.authenticating,
      availability: availability ?? this.availability,
    );
  }
}

final lockAuthenticatorProvider = Provider<LockAuthenticator>(
  (ref) => LocalAuthLockAuthenticator(),
);

final lockClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final biometricLockSupportedProvider = Provider<bool>(
  (ref) => isBiometricLockSupported(
    isWeb: kIsWeb,
    platform: defaultTargetPlatform,
  ),
);

/// Locks the app on launch and when it returns from background after the
/// grace period. Without any device lock the app is never locked out.
class BiometricLockNotifier extends Notifier<BiometricLockState> {
  DateTime? _backgroundedAt;

  @override
  BiometricLockState build() => const BiometricLockState();

  Future<void> onAppStarted({required bool enabled}) async {
    if (!enabled) {
      state = state.copyWith(locked: false);
      return;
    }
    await _lock();
  }

  void onBackgrounded({required bool enabled}) {
    _backgroundedAt = enabled ? ref.read(lockClockProvider)() : null;
  }

  Future<void> onForegrounded({
    required bool enabled,
    required int graceSeconds,
  }) async {
    final since = _backgroundedAt;
    _backgroundedAt = null;
    if (!enabled) {
      state = state.copyWith(locked: false);
      return;
    }
    if (since == null) return;
    final elapsed = ref.read(lockClockProvider)().difference(since);
    if (elapsed < Duration(seconds: graceSeconds)) return;
    await _lock();
  }

  Future<void> unlock({
    required String reason,
    required bool biometricOnly,
  }) async {
    if (state.authenticating || !state.locked) return;
    state = state.copyWith(authenticating: true);
    try {
      final availability = await _checkAvailability();
      if (availability == LockAvailability.none) {
        state = state.copyWith(locked: false);
        return;
      }
      if (biometricOnly && availability != LockAvailability.biometrics) {
        return;
      }
      final authenticated = await ref
          .read(lockAuthenticatorProvider)
          .authenticate(reason: reason, biometricOnly: biometricOnly);
      if (authenticated) state = state.copyWith(locked: false);
    } finally {
      state = state.copyWith(authenticating: false);
    }
  }

  Future<void> _lock() async {
    final availability = await _checkAvailability();
    state = state.copyWith(
      availability: availability,
      locked: availability != LockAvailability.none,
    );
  }

  Future<LockAvailability> _checkAvailability() async {
    final availability = await ref.read(lockAuthenticatorProvider).availability();
    state = state.copyWith(availability: availability);
    return availability;
  }
}

final biometricLockProvider =
    NotifierProvider<BiometricLockNotifier, BiometricLockState>(
      BiometricLockNotifier.new,
    );

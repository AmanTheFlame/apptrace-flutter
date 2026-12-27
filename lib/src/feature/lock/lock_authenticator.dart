import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

/// What the device can use to unlock AppTrace.
enum LockAvailability { biometrics, deviceCredential, none }

/// Biometric lock is only offered on Android and iOS.
bool isBiometricLockSupported({
  required bool isWeb,
  required TargetPlatform platform,
}) {
  if (isWeb) return false;
  return platform == TargetPlatform.android || platform == TargetPlatform.iOS;
}

abstract interface class LockAuthenticator {
  Future<LockAvailability> availability();

  Future<bool> authenticate({
    required String reason,
    required bool biometricOnly,
  });
}

class LocalAuthLockAuthenticator implements LockAuthenticator {
  final LocalAuthentication _auth;

  LocalAuthLockAuthenticator({LocalAuthentication? auth})
    : _auth = auth ?? LocalAuthentication();

  @override
  Future<LockAvailability> availability() async {
    try {
      final biometrics = await _auth.getAvailableBiometrics();
      if (biometrics.isNotEmpty) return LockAvailability.biometrics;
      if (await _auth.isDeviceSupported()) {
        return LockAvailability.deviceCredential;
      }
    } catch (_) {
      // Platform channel failures mean the lock cannot be enforced.
    }
    return LockAvailability.none;
  }

  @override
  Future<bool> authenticate({
    required String reason,
    required bool biometricOnly,
  }) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: biometricOnly,
      );
    } catch (_) {
      return false;
    }
  }
}

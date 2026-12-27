import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/data/di/apptrace_providers.dart';

import 'biometric_lock_notifier.dart';
import 'biometric_lock_screen.dart';

/// Covers its [child] with [BiometricLockScreen] while the app is locked.
class BiometricLockGate extends ConsumerStatefulWidget {
  final Widget child;

  const BiometricLockGate({super.key, required this.child});

  @override
  ConsumerState<BiometricLockGate> createState() => _BiometricLockGateState();
}

class _BiometricLockGateState extends ConsumerState<BiometricLockGate>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        ref
            .read(biometricLockProvider.notifier)
            .onAppStarted(enabled: _lockEnabled),
      );
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  bool get _lockEnabled =>
      ref.read(appTraceSettingsProvider).biometricLockEnabled &&
      ref.read(biometricLockSupportedProvider);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final notifier = ref.read(biometricLockProvider.notifier);
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        notifier.onBackgrounded(enabled: _lockEnabled);
      case AppLifecycleState.resumed:
        unawaited(
          notifier.onForegrounded(
            enabled: _lockEnabled,
            graceSeconds: ref.read(appTraceSettingsProvider).biometricGraceSeconds,
          ),
        );
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final locked = ref.watch(biometricLockProvider.select((s) => s.locked));
    return Stack(
      children: [
        widget.child,
        if (locked) const Positioned.fill(
          child: BiometricLockScreen(showBackButton: false),
        ),
      ],
    );
  }
}

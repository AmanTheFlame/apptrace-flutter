import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/settings/settings_bubble_notifier.dart';

void main() {
  test('bubble permission flow gates enabling on notification and overlay access', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    var settings = const AppTraceSettings();
    void update(AppTraceSettings Function(AppTraceSettings) transform) {
      settings = transform(settings);
    }

    final notifier = container.read(settingsBubbleProvider.notifier);

    notifier.toggleBubble(
      enable: true,
      hasNotifPermission: false,
      hasOverlayPermission: false,
      bubbleModeOnEnable: FloatingMode.systemBubble,
      updateSettings: update,
    );
    expect(container.read(settingsBubbleProvider).showOverlayPermissionSheet, isTrue);
    expect(settings.floatingBubbleEnabled, isFalse);

    notifier.syncPermissions(
      notifGranted: true,
      overlayGranted: false,
      bubbleModeOnEnable: FloatingMode.systemBubble,
      updateSettings: update,
    );
    expect(settings.floatingBubbleEnabled, isFalse);

    notifier.syncPermissions(
      notifGranted: true,
      overlayGranted: true,
      bubbleModeOnEnable: FloatingMode.systemBubble,
      updateSettings: update,
    );
    expect(settings.floatingBubbleEnabled, isTrue);
    expect(settings.floatingMode, FloatingMode.systemBubble);
    expect(container.read(settingsBubbleProvider).pendingEnableBubble, isFalse);

    notifier.toggleBubble(
      enable: false,
      hasNotifPermission: true,
      hasOverlayPermission: true,
      bubbleModeOnEnable: FloatingMode.systemBubble,
      updateSettings: update,
    );
    expect(settings.floatingBubbleEnabled, isFalse);

    notifier.toggleBubble(
      enable: true,
      hasNotifPermission: true,
      hasOverlayPermission: true,
      bubbleModeOnEnable: FloatingMode.systemBubble,
      updateSettings: update,
    );
    expect(settings.floatingBubbleEnabled, isTrue);
    expect(container.read(settingsBubbleProvider).showOverlayPermissionSheet, isFalse);
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

/// Permission and bubble-gating state for the Settings tab, mirroring
/// `SettingsViewModel` in `apptrace-android`.
class SettingsBubbleState {
  final bool notifGranted;
  final bool overlayGranted;
  final bool pendingEnableBubble;
  final bool pendingEnableNotification;
  final bool showOverlayPermissionSheet;
  final bool showNotificationPermissionSheet;

  const SettingsBubbleState({
    this.notifGranted = true,
    this.overlayGranted = true,
    this.pendingEnableBubble = false,
    this.pendingEnableNotification = false,
    this.showOverlayPermissionSheet = false,
    this.showNotificationPermissionSheet = false,
  });

  SettingsBubbleState copyWith({
    bool? notifGranted,
    bool? overlayGranted,
    bool? pendingEnableBubble,
    bool? pendingEnableNotification,
    bool? showOverlayPermissionSheet,
    bool? showNotificationPermissionSheet,
  }) {
    return SettingsBubbleState(
      notifGranted: notifGranted ?? this.notifGranted,
      overlayGranted: overlayGranted ?? this.overlayGranted,
      pendingEnableBubble: pendingEnableBubble ?? this.pendingEnableBubble,
      pendingEnableNotification:
          pendingEnableNotification ?? this.pendingEnableNotification,
      showOverlayPermissionSheet:
          showOverlayPermissionSheet ?? this.showOverlayPermissionSheet,
      showNotificationPermissionSheet:
          showNotificationPermissionSheet ?? this.showNotificationPermissionSheet,
    );
  }
}

/// Applies a settings transform; supplied by the caller so the notifier stays
/// independent of the persistence provider.
typedef SettingsUpdater =
    void Function(AppTraceSettings Function(AppTraceSettings current) transform);

class SettingsBubbleNotifier extends Notifier<SettingsBubbleState> {
  @override
  SettingsBubbleState build() => const SettingsBubbleState();

  void syncPermissions({
    required bool notifGranted,
    required bool overlayGranted,
    required FloatingMode bubbleModeOnEnable,
    SettingsUpdater? updateSettings,
  }) {
    final autoEnableNotif = state.pendingEnableNotification && notifGranted;
    final autoEnableBubble =
        state.pendingEnableBubble && notifGranted && overlayGranted;
    state = state.copyWith(
      notifGranted: notifGranted,
      overlayGranted: overlayGranted,
      pendingEnableNotification: !autoEnableNotif && state.pendingEnableNotification,
      pendingEnableBubble: !autoEnableBubble && state.pendingEnableBubble,
      showOverlayPermissionSheet: (notifGranted && overlayGranted)
          ? false
          : state.showOverlayPermissionSheet,
    );
    if (updateSettings != null && (autoEnableNotif || autoEnableBubble)) {
      updateSettings(
        (cur) => cur.copyWith(
          persistentNotificationEnabled:
              autoEnableNotif ? true : cur.persistentNotificationEnabled,
          floatingBubbleEnabled: autoEnableBubble ? true : cur.floatingBubbleEnabled,
          floatingMode: autoEnableBubble ? bubbleModeOnEnable : cur.floatingMode,
        ),
      );
    }
  }

  void markPendingEnableBubble() {
    state = state.copyWith(pendingEnableBubble: true);
  }

  void openNotificationPermissionSheet() {
    state = state.copyWith(
      showNotificationPermissionSheet: true,
      pendingEnableNotification: true,
    );
  }

  void dismissNotificationPermissionSheet() {
    state = state.copyWith(showNotificationPermissionSheet: false);
  }

  void dismissOverlayPermissionSheet() {
    state = state.copyWith(showOverlayPermissionSheet: false);
  }

  void toggleBubble({
    required bool enable,
    required bool hasNotifPermission,
    required bool hasOverlayPermission,
    required FloatingMode bubbleModeOnEnable,
    required SettingsUpdater updateSettings,
  }) {
    if (!enable) {
      state = state.copyWith(pendingEnableBubble: false);
      updateSettings((cur) => cur.copyWith(floatingBubbleEnabled: false));
      return;
    }
    if (!hasNotifPermission || !hasOverlayPermission) {
      state = state.copyWith(
        notifGranted: hasNotifPermission,
        overlayGranted: hasOverlayPermission,
        pendingEnableBubble: true,
        showOverlayPermissionSheet: true,
      );
      return;
    }
    state = state.copyWith(
      notifGranted: true,
      overlayGranted: true,
      pendingEnableBubble: false,
      showOverlayPermissionSheet: false,
    );
    updateSettings(
      (cur) => cur.copyWith(
        floatingBubbleEnabled: true,
        floatingMode: bubbleModeOnEnable,
      ),
    );
  }
}

final settingsBubbleProvider =
    NotifierProvider<SettingsBubbleNotifier, SettingsBubbleState>(
      SettingsBubbleNotifier.new,
    );

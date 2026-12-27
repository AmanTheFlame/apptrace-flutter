import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

/// Persists [AppTraceSettings] in SharedPreferences under the same keys and
/// file name (`apptrace_settings`) that the Android `SharedPrefsSettingsRepository` uses.
class SharedPrefsSettingsRepository implements SettingsRepository {
  static const String preferencesName = 'apptrace_settings';

  /// Keys this repository writes into the shared preferences store, excluded
  /// from the inspector's local DB scan.
  static final Set<String> storageKeys = {
    _Keys.themeMode,
    _Keys.language,
    _Keys.compactFeed,
    _Keys.floatingBubbleEnabled,
    _Keys.autoCloseBubbleOnTaskRemoved,
    _Keys.floatingMode,
    _Keys.bubbleSize,
    _Keys.bubbleViewMode,
    _Keys.biometricLockEnabled,
    _Keys.biometricGraceSeconds,
    _Keys.blockScreenshots,
    _Keys.anrThresholdMinutes,
    _Keys.logRetentionMinutes,
    _Keys.persistentNotificationEnabled,
    _Keys.vibrateOnAlert,
    _Keys.confirmBeforeClear,
    _Keys.redactSensitiveHeaders,
    _Keys.groupHttp,
    _Keys.groupEvent,
    _Keys.groupCrash,
    _Keys.groupAnr,
    _Keys.groupMock,
    _Keys.groupLifecycle,
    _Keys.groupRecomposition,
    _Keys.groupLeaks,
    _Keys.groupLogcat,
    _Keys.bubbleDockPosition,
  };

  final SharedPreferences _prefs;
  final ValueNotifier<AppTraceSettings> _notifier;

  SharedPrefsSettingsRepository._(this._prefs)
    : _notifier = ValueNotifier<AppTraceSettings>(_read(_prefs));

  static Future<SharedPrefsSettingsRepository> open() async {
    final prefs = await SharedPreferences.getInstance();
    return SharedPrefsSettingsRepository._(prefs);
  }

  /// Wraps already-loaded [prefs]; used by tests and hosts that manage the instance.
  factory SharedPrefsSettingsRepository.withPreferences(
    SharedPreferences prefs,
  ) => SharedPrefsSettingsRepository._(prefs);

  @override
  ValueListenable<AppTraceSettings> get listenable => _notifier;

  @override
  AppTraceSettings get current => _notifier.value;

  @override
  void update(AppTraceSettings Function(AppTraceSettings current) transform) {
    final next = transform(_notifier.value);
    _notifier.value = next;
    _write(next);
  }

  static AppTraceSettings _read(SharedPreferences prefs) {
    const d = AppTraceSettings();
    T enumValue<T extends Enum>(String key, List<T> values, T fallback) {
      final raw = prefs.getString(key);
      for (final value in values) {
        if (value.name == raw) return value;
      }
      return fallback;
    }

    final anrMinutes = prefs.getInt(_Keys.anrThresholdMinutes);
    final retentionMinutes = prefs.getInt(_Keys.logRetentionMinutes);
    return AppTraceSettings(
      themeMode: enumValue(_Keys.themeMode, ThemeMode.values, d.themeMode),
      language: AppTraceLanguage.values.firstWhere(
        (item) => item.code == prefs.getString(_Keys.language),
        orElse: () => d.language,
      ),
      compactDensity: prefs.getBool(_Keys.compactFeed) ?? d.compactDensity,
      floatingBubbleEnabled:
          prefs.getBool(_Keys.floatingBubbleEnabled) ??
          d.floatingBubbleEnabled,
      autoCloseBubbleOnTaskRemoved:
          prefs.getBool(_Keys.autoCloseBubbleOnTaskRemoved) ??
          d.autoCloseBubbleOnTaskRemoved,
      floatingMode: enumValue(
        _Keys.floatingMode,
        FloatingMode.values,
        d.floatingMode,
      ),
      bubbleSize: enumValue(_Keys.bubbleSize, BubbleSize.values, d.bubbleSize),
      bubbleViewMode: enumValue(
        _Keys.bubbleViewMode,
        BubbleViewMode.values,
        d.bubbleViewMode,
      ),
      persistentNotificationEnabled:
          prefs.getBool(_Keys.persistentNotificationEnabled) ??
          d.persistentNotificationEnabled,
      vibrateOnAlert: prefs.getBool(_Keys.vibrateOnAlert) ?? d.vibrateOnAlert,
      confirmBeforeClear:
          prefs.getBool(_Keys.confirmBeforeClear) ?? d.confirmBeforeClear,
      redactSensitiveHeaders:
          prefs.getBool(_Keys.redactSensitiveHeaders) ??
          d.redactSensitiveHeaders,
      bubbleDockPosition: enumValue(
        _Keys.bubbleDockPosition,
        BubbleDockPosition.values,
        d.bubbleDockPosition,
      ),
      biometricLockEnabled:
          prefs.getBool(_Keys.biometricLockEnabled) ?? d.biometricLockEnabled,
      biometricGraceSeconds: prefs.getInt(_Keys.biometricGraceSeconds) ??
          d.biometricGraceSeconds,
      blockScreenshots:
          prefs.getBool(_Keys.blockScreenshots) ?? d.blockScreenshots,
      anrThresholdMinutes: anrMinutes == null
          ? d.anrThresholdMinutes
          : (anrMinutes < 1 ? 1 : anrMinutes),
      logRetentionMinutes: retentionMinutes == null
          ? d.logRetentionMinutes
          : (retentionMinutes < 1 ? 1 : retentionMinutes),
      groupHttpItemsEnabled:
          prefs.getBool(_Keys.groupHttp) ?? d.groupHttpItemsEnabled,
      groupEventItemsEnabled:
          prefs.getBool(_Keys.groupEvent) ?? d.groupEventItemsEnabled,
      groupCrashItemsEnabled:
          prefs.getBool(_Keys.groupCrash) ?? d.groupCrashItemsEnabled,
      groupAnrItemsEnabled:
          prefs.getBool(_Keys.groupAnr) ?? d.groupAnrItemsEnabled,
      groupMockItemsEnabled:
          prefs.getBool(_Keys.groupMock) ?? d.groupMockItemsEnabled,
      groupLifecycleItemsEnabled:
          prefs.getBool(_Keys.groupLifecycle) ?? d.groupLifecycleItemsEnabled,
      groupRecompositionItemsEnabled:
          prefs.getBool(_Keys.groupRecomposition) ??
          d.groupRecompositionItemsEnabled,
      groupLeaksItemsEnabled:
          prefs.getBool(_Keys.groupLeaks) ?? d.groupLeaksItemsEnabled,
      groupLogcatItemsEnabled:
          prefs.getBool(_Keys.groupLogcat) ?? d.groupLogcatItemsEnabled,
    );
  }

  void _write(AppTraceSettings s) {
    _prefs
      ..setString(_Keys.themeMode, s.themeMode.name)
      ..setString(_Keys.language, s.language.code)
      ..setBool(_Keys.compactFeed, s.compactDensity)
      ..setBool(_Keys.floatingBubbleEnabled, s.floatingBubbleEnabled)
      ..setBool(
        _Keys.autoCloseBubbleOnTaskRemoved,
        s.autoCloseBubbleOnTaskRemoved,
      )
      ..setString(_Keys.floatingMode, s.floatingMode.name)
      ..setString(_Keys.bubbleSize, s.bubbleSize.name)
      ..setString(_Keys.bubbleViewMode, s.bubbleViewMode.name)
      ..setBool(
        _Keys.persistentNotificationEnabled,
        s.persistentNotificationEnabled,
      )
      ..setBool(_Keys.vibrateOnAlert, s.vibrateOnAlert)
      ..setBool(_Keys.confirmBeforeClear, s.confirmBeforeClear)
      ..setBool(_Keys.redactSensitiveHeaders, s.redactSensitiveHeaders)
      ..setString(_Keys.bubbleDockPosition, s.bubbleDockPosition.name)
      ..setBool(_Keys.biometricLockEnabled, s.biometricLockEnabled)
      ..setInt(_Keys.biometricGraceSeconds, s.biometricGraceSeconds)
      ..setBool(_Keys.blockScreenshots, s.blockScreenshots)
      ..setInt(_Keys.anrThresholdMinutes, s.anrThresholdMinutes)
      ..setInt(_Keys.logRetentionMinutes, s.logRetentionMinutes)
      ..setBool(_Keys.groupHttp, s.groupHttpItemsEnabled)
      ..setBool(_Keys.groupEvent, s.groupEventItemsEnabled)
      ..setBool(_Keys.groupCrash, s.groupCrashItemsEnabled)
      ..setBool(_Keys.groupAnr, s.groupAnrItemsEnabled)
      ..setBool(_Keys.groupMock, s.groupMockItemsEnabled)
      ..setBool(_Keys.groupLifecycle, s.groupLifecycleItemsEnabled)
      ..setBool(_Keys.groupRecomposition, s.groupRecompositionItemsEnabled)
      ..setBool(_Keys.groupLeaks, s.groupLeaksItemsEnabled)
      ..setBool(_Keys.groupLogcat, s.groupLogcatItemsEnabled);
  }
}

abstract final class _Keys {
  static const themeMode = 'theme_mode';
  static const language = 'language';
  static const compactFeed = 'compact_feed_enabled';
  static const floatingBubbleEnabled = 'floating_bubble_enabled';
  static const autoCloseBubbleOnTaskRemoved =
      'auto_close_bubble_on_task_removed';
  static const floatingMode = 'floating_mode';
  static const bubbleSize = 'bubble_size';
  static const bubbleViewMode = 'bubble_view_mode';
  static const biometricLockEnabled = 'biometric_lock_enabled';
  static const biometricGraceSeconds = 'biometric_grace_seconds';
  static const blockScreenshots = 'block_screenshots';
  static const anrThresholdMinutes = 'anr_threshold_minutes';
  static const logRetentionMinutes = 'log_retention_minutes';
  static const persistentNotificationEnabled = 'persistent_notification_enabled';
  static const vibrateOnAlert = 'vibrate_on_alert';
  static const confirmBeforeClear = 'confirm_before_clear';
  static const redactSensitiveHeaders = 'redact_sensitive_headers';
  static const groupHttp = 'group_http_items_enabled';
  static const groupEvent = 'group_event_items_enabled';
  static const groupCrash = 'group_crash_items_enabled';
  static const groupAnr = 'group_anr_items_enabled';
  static const groupMock = 'group_mock_items_enabled';
  static const groupLifecycle = 'group_lifecycle_items_enabled';
  static const groupRecomposition = 'group_recomposition_items_enabled';
  static const groupLeaks = 'group_leaks_items_enabled';
  static const groupLogcat = 'group_logcat_items_enabled';
  static const bubbleDockPosition = 'bubble_dock_position';
}

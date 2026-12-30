import 'package:flutter/material.dart';

/// Dock edge for the floating in-app launcher bubble.
enum BubbleDockPosition {
  bottomRight('Bottom Right'),
  bottomLeft('Bottom Left'),
  rightEdge('Right Edge');

  final String label;
  const BubbleDockPosition(this.label);
}

/// Where the floating launcher is rendered.
enum FloatingMode {
  inAppOverlay('In-app overlay'),
  systemBubble('System bubble');

  final String label;
  const FloatingMode(this.label);
}

/// Floating inspector height as a fraction of the available screen height.
enum BubbleSize {
  small(0.4),
  medium(0.6),
  large(0.8);

  final double heightFraction;
  const BubbleSize(this.heightFraction);
}

/// Floating bubble content density.
enum BubbleViewMode { compact, full }

/// Supported display languages for the Inspector Hub.
enum AppTraceLanguage {
  english('en', 'English'),
  bangla('bn', 'বাংলা');

  final String code;
  final String label;
  const AppTraceLanguage(this.code, this.label);
}

/// Simulated network condition applied by `AppTraceDioInterceptor`.
enum NetworkSimulationMode {
  none('Off'),
  fast4g('4G', latencyMs: 250),
  slow3g('Slow 3G', latencyMs: 1500),
  highLatency('3s Lag', latencyMs: 3000),
  server500('HTTP 500', failStatusCode: 500),
  offline('Offline', failOffline: true);

  final String label;
  final int latencyMs;
  final bool failOffline;
  final int? failStatusCode;

  const NetworkSimulationMode(
    this.label, {
    this.latencyMs = 0,
    this.failOffline = false,
    this.failStatusCode,
  });
}

/// UI and behavior preferences for the Inspector Hub.
///
/// Defaults mirror the Android `AppTraceSettings` model.
class AppTraceSettings {
  final ThemeMode themeMode;
  final AppTraceLanguage language;
  final bool compactDensity;
  final bool floatingBubbleEnabled;
  final bool autoCloseBubbleOnTaskRemoved;
  final FloatingMode floatingMode;
  final BubbleSize bubbleSize;
  final BubbleViewMode bubbleViewMode;
  final bool persistentNotificationEnabled;
  final bool vibrateOnAlert;
  final bool confirmBeforeClear;
  final bool redactSensitiveHeaders;
  final BubbleDockPosition bubbleDockPosition;
  final bool biometricLockEnabled;
  final int biometricGraceSeconds;
  final bool blockScreenshots;
  final int anrThresholdMinutes;
  final int logRetentionMinutes;
  final bool groupHttpItemsEnabled;
  final bool groupEventItemsEnabled;
  final bool groupCrashItemsEnabled;
  final bool groupAnrItemsEnabled;
  final bool groupMockItemsEnabled;
  final bool groupLifecycleItemsEnabled;
  final bool groupRecompositionItemsEnabled;
  final bool groupLeaksItemsEnabled;
  final bool groupLogcatItemsEnabled;
  final NetworkSimulationMode networkSimulationMode;

  const AppTraceSettings({
    this.themeMode = ThemeMode.system,
    this.language = AppTraceLanguage.english,
    this.compactDensity = false,
    this.floatingBubbleEnabled = false,
    this.autoCloseBubbleOnTaskRemoved = false,
    this.floatingMode = FloatingMode.systemBubble,
    this.bubbleSize = BubbleSize.large,
    this.bubbleViewMode = BubbleViewMode.full,
    this.persistentNotificationEnabled = true,
    this.vibrateOnAlert = true,
    this.confirmBeforeClear = true,
    this.redactSensitiveHeaders = true,
    this.bubbleDockPosition = BubbleDockPosition.bottomRight,
    this.biometricLockEnabled = false,
    this.biometricGraceSeconds = 120,
    this.blockScreenshots = false,
    this.anrThresholdMinutes = 3,
    this.logRetentionMinutes = 1440,
    this.groupHttpItemsEnabled = false,
    this.groupEventItemsEnabled = false,
    this.groupCrashItemsEnabled = false,
    this.groupAnrItemsEnabled = false,
    this.groupMockItemsEnabled = true,
    this.groupLifecycleItemsEnabled = false,
    this.groupRecompositionItemsEnabled = false,
    this.groupLeaksItemsEnabled = false,
    this.groupLogcatItemsEnabled = false,
    this.networkSimulationMode = NetworkSimulationMode.none,
  });

  /// Log retention window as a [Duration], derived from [logRetentionMinutes].
  Duration get retentionPeriod => Duration(minutes: logRetentionMinutes);

  /// ANR threshold in milliseconds, derived from [anrThresholdMinutes].
  int get anrThresholdMs => anrThresholdMinutes * 60000;

  /// Copies settings. [retentionPeriod] and [anrThresholdMs] are accepted as
  /// convenience aliases and converted to the stored minute values.
  AppTraceSettings copyWith({
    ThemeMode? themeMode,
    AppTraceLanguage? language,
    bool? compactDensity,
    bool? floatingBubbleEnabled,
    bool? autoCloseBubbleOnTaskRemoved,
    FloatingMode? floatingMode,
    BubbleSize? bubbleSize,
    BubbleViewMode? bubbleViewMode,
    bool? persistentNotificationEnabled,
    bool? vibrateOnAlert,
    bool? confirmBeforeClear,
    bool? redactSensitiveHeaders,
    BubbleDockPosition? bubbleDockPosition,
    bool? biometricLockEnabled,
    int? biometricGraceSeconds,
    bool? blockScreenshots,
    int? anrThresholdMinutes,
    int? logRetentionMinutes,
    bool? groupHttpItemsEnabled,
    bool? groupEventItemsEnabled,
    bool? groupCrashItemsEnabled,
    bool? groupAnrItemsEnabled,
    bool? groupMockItemsEnabled,
    bool? groupLifecycleItemsEnabled,
    bool? groupRecompositionItemsEnabled,
    bool? groupLeaksItemsEnabled,
    bool? groupLogcatItemsEnabled,
    NetworkSimulationMode? networkSimulationMode,
    Duration? retentionPeriod,
    int? anrThresholdMs,
  }) {
    return AppTraceSettings(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      compactDensity: compactDensity ?? this.compactDensity,
      floatingBubbleEnabled:
          floatingBubbleEnabled ?? this.floatingBubbleEnabled,
      autoCloseBubbleOnTaskRemoved:
          autoCloseBubbleOnTaskRemoved ?? this.autoCloseBubbleOnTaskRemoved,
      floatingMode: floatingMode ?? this.floatingMode,
      bubbleSize: bubbleSize ?? this.bubbleSize,
      bubbleViewMode: bubbleViewMode ?? this.bubbleViewMode,
      persistentNotificationEnabled:
          persistentNotificationEnabled ?? this.persistentNotificationEnabled,
      vibrateOnAlert: vibrateOnAlert ?? this.vibrateOnAlert,
      confirmBeforeClear: confirmBeforeClear ?? this.confirmBeforeClear,
      redactSensitiveHeaders:
          redactSensitiveHeaders ?? this.redactSensitiveHeaders,
      bubbleDockPosition: bubbleDockPosition ?? this.bubbleDockPosition,
      biometricLockEnabled: biometricLockEnabled ?? this.biometricLockEnabled,
      biometricGraceSeconds:
          biometricGraceSeconds ?? this.biometricGraceSeconds,
      blockScreenshots: blockScreenshots ?? this.blockScreenshots,
      anrThresholdMinutes: anrThresholdMs != null
          ? minutesFromMs(anrThresholdMs)
          : (anrThresholdMinutes ?? this.anrThresholdMinutes),
      logRetentionMinutes: retentionPeriod != null
          ? minutesFromDuration(retentionPeriod)
          : (logRetentionMinutes ?? this.logRetentionMinutes),
      groupHttpItemsEnabled:
          groupHttpItemsEnabled ?? this.groupHttpItemsEnabled,
      groupEventItemsEnabled:
          groupEventItemsEnabled ?? this.groupEventItemsEnabled,
      groupCrashItemsEnabled:
          groupCrashItemsEnabled ?? this.groupCrashItemsEnabled,
      groupAnrItemsEnabled: groupAnrItemsEnabled ?? this.groupAnrItemsEnabled,
      groupMockItemsEnabled:
          groupMockItemsEnabled ?? this.groupMockItemsEnabled,
      groupLifecycleItemsEnabled:
          groupLifecycleItemsEnabled ?? this.groupLifecycleItemsEnabled,
      groupRecompositionItemsEnabled:
          groupRecompositionItemsEnabled ?? this.groupRecompositionItemsEnabled,
      groupLeaksItemsEnabled:
          groupLeaksItemsEnabled ?? this.groupLeaksItemsEnabled,
      groupLogcatItemsEnabled:
          groupLogcatItemsEnabled ?? this.groupLogcatItemsEnabled,
      networkSimulationMode:
          networkSimulationMode ?? this.networkSimulationMode,
    );
  }

  /// Converts milliseconds to whole minutes, with a floor of one minute.
  static int minutesFromMs(int ms) {
    final minutes = (ms / 60000).ceil();
    return minutes < 1 ? 1 : minutes;
  }

  /// Converts a [Duration] to whole minutes, with a floor of one minute.
  static int minutesFromDuration(Duration duration) {
    final minutes = duration.inMinutes;
    return minutes < 1 ? 1 : minutes;
  }
}

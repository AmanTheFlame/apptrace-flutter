import 'package:flutter/material.dart';

/// Dock edge for the floating in-app launcher bubble.
enum BubbleDockPosition {
  bottomRight('Bottom Right'),
  bottomLeft('Bottom Left'),
  rightEdge('Right Edge');

  final String label;
  const BubbleDockPosition(this.label);
}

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
class AppTraceSettings {
  final ThemeMode themeMode;
  final AppTraceLanguage language;
  final bool compactDensity;
  final bool floatingBubbleEnabled;
  final bool persistentNotificationEnabled;
  final bool vibrateOnAlert;
  final BubbleDockPosition bubbleDockPosition;
  final Duration retentionPeriod;
  final int anrThresholdMs;
  final bool biometricLockEnabled;
  final int biometricGraceSeconds;
  final NetworkSimulationMode networkSimulationMode;

  const AppTraceSettings({
    this.themeMode = ThemeMode.system,
    this.language = AppTraceLanguage.english,
    this.compactDensity = false,
    this.floatingBubbleEnabled = true,
    this.persistentNotificationEnabled = true,
    this.vibrateOnAlert = true,
    this.bubbleDockPosition = BubbleDockPosition.bottomRight,
    this.retentionPeriod = const Duration(hours: 24),
    this.anrThresholdMs = 5000,
    this.biometricLockEnabled = false,
    this.biometricGraceSeconds = 120,
    this.networkSimulationMode = NetworkSimulationMode.none,
  });

  AppTraceSettings copyWith({
    ThemeMode? themeMode,
    AppTraceLanguage? language,
    bool? compactDensity,
    bool? floatingBubbleEnabled,
    bool? persistentNotificationEnabled,
    bool? vibrateOnAlert,
    BubbleDockPosition? bubbleDockPosition,
    Duration? retentionPeriod,
    int? anrThresholdMs,
    bool? biometricLockEnabled,
    int? biometricGraceSeconds,
    NetworkSimulationMode? networkSimulationMode,
  }) {
    return AppTraceSettings(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      compactDensity: compactDensity ?? this.compactDensity,
      floatingBubbleEnabled:
          floatingBubbleEnabled ?? this.floatingBubbleEnabled,
      persistentNotificationEnabled:
          persistentNotificationEnabled ?? this.persistentNotificationEnabled,
      vibrateOnAlert: vibrateOnAlert ?? this.vibrateOnAlert,
      bubbleDockPosition: bubbleDockPosition ?? this.bubbleDockPosition,
      retentionPeriod: retentionPeriod ?? this.retentionPeriod,
      anrThresholdMs: anrThresholdMs ?? this.anrThresholdMs,
      biometricLockEnabled: biometricLockEnabled ?? this.biometricLockEnabled,
      biometricGraceSeconds:
          biometricGraceSeconds ?? this.biometricGraceSeconds,
      networkSimulationMode:
          networkSimulationMode ?? this.networkSimulationMode,
    );
  }
}

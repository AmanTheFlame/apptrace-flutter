import 'dart:async';
import 'dart:io';

import 'package:apptrace_flutter/src/core/common/apptrace_core_common.dart';
import 'package:apptrace_flutter/src/data/repositories/shared_prefs_settings_repository.dart';
import 'package:apptrace_flutter/src/data/scanner/shared_prefs_db_scanner.dart';
import 'package:apptrace_flutter/src/data/security/apptrace_crypto.dart';
import 'package:apptrace_flutter/src/data/service/crash/apptrace_crash_handler.dart';
import 'package:apptrace_flutter/src/data/service/watchdog/apptrace_anr_watchdog.dart';
import 'package:apptrace_flutter/src/data/storage/apptrace_json_store.dart';
import 'package:apptrace_flutter/src/data/storage/network_log_storage.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'notifications/apptrace_notification_service.dart';
import 'repositories/in_memory_local_db_repository.dart';
import 'repositories/in_memory_mock_rule_repository.dart';
import 'repositories/in_memory_network_log_repository.dart';
import 'repositories/in_memory_settings_repository.dart';
import 'repositories/in_memory_trace_event_repository.dart';

/// Core runtime hub for AppTrace inspection, mocking, and telemetry.
///
/// Lives in `apptrace_core_data` so feature modules and network adapters can
/// interact with the shared stores without depending on the root umbrella
/// package or creating circular module dependencies.
class AppTraceCore {
  static final AppTraceCore instance = AppTraceCore._();

  AppTraceCore._();

  AppTraceConfig _config = const AppTraceConfig();
  final ValueNotifier<AppTraceConfig> configListenable =
      ValueNotifier<AppTraceConfig>(const AppTraceConfig());
  late final AppTraceStore networkStore = AppTraceStore(
    maxLogs: _config.maxLogs,
  );
  NetworkLogRepository get store => networkStore;
  late final TraceEventRepository eventStore = InMemoryTraceEventRepository(
    maxEvents: _config.maxLogs,
  );
  final MockRuleRepository mockStore = InMemoryMockRuleRepository();
  final LocalDbRepository dbStore = InMemoryLocalDbRepository();
  SettingsRepository settingsRepository = InMemorySettingsRepository();
  final AppTraceNotificationService notifications =
      AppTraceNotificationService();
  final LocalDbScanner dbScanner = SharedPrefsDbScanner();
  AppTraceCrashListener? onCrashListener;

  late final CrashHandler _crashHandler = AppTraceCrashHandler(
    onCrash: (error, stackTrace) =>
        logCrash(error, stackTrace, subtitle: 'main isolate'),
  );
  late final AnrWatchdog _anrWatchdog = AppTraceAnrWatchdog(
    thresholdMsProvider: () =>
        AppTraceAnrWatchdog.thresholdMsFromMinutes(
          settingsRepository.current.anrThresholdMinutes,
        ),
    onAnr: (blockedMs) => logAnr(
      'Main Thread Blocked ($blockedMs ms)',
      blockedMs: blockedMs,
    ),
  );

  /// Enables on-device persistence, equivalent to Android's file-backed stores.
  ///
  /// Settings go to SharedPreferences (`apptrace_settings`). Network logs and
  /// bodies go to encrypted files under `<support dir>/apptrace/`, matching
  /// Android's `filesDir/apptrace` layout. Mock rules and trace events remain
  /// in memory.
  static Future<void> enablePersistence({Directory? directory}) async {
    final core = instance;
    final root =
        directory ??
        Directory(
          '${(await getApplicationSupportDirectory()).path}/apptrace',
        );
    core.settingsRepository = await SharedPrefsSettingsRepository.open();
    final crypto = AppTraceCrypto(root);
    await core.networkStore.attachStorage(
      NetworkLogStorage(
        index: AppTraceJsonStore(
          File('${root.path}/network_logs.json'),
          crypto,
        ),
        bodies: NetworkBodyStore(
          Directory('${root.path}/network_bodies'),
          crypto,
        ),
      ),
    );
  }

  /// Reactive Inspector Hub UI settings.
  ValueListenable<AppTraceSettings> get settings =>
      settingsRepository.listenable;

  /// Reactive pause state for live capturing.
  final ValueNotifier<bool> paused = ValueNotifier<bool>(false);

  int _counter = 0;

  /// Optional test hook overriding native vibration for crash/ANR alerts.
  @visibleForTesting
  VoidCallback? onAlertVibrate;

  void _triggerAlertVibration() {
    if (!settingsRepository.current.vibrateOnAlert) return;
    final override = onAlertVibrate;
    if (override != null) {
      override();
      return;
    }
    if (kIsWeb) return;
    try {
      unawaited(HapticFeedback.vibrate().catchError((_) {}));
      unawaited(HapticFeedback.heavyImpact().catchError((_) {}));
    } catch (_) {
      // Ignore when platform services binding is unavailable (e.g. unit tests).
    }
  }

  /// Current configuration.
  AppTraceConfig get config => _config;

  /// Whether capturing is currently enabled and not paused.
  bool get isCapturing => _config.enabled && !paused.value;

  /// Initializes or updates [AppTraceCore] configuration.
  ///
  /// [enableCrashHandler] and [enableAnrWatchdog] install or remove the global
  /// crash hook and the main-isolate watchdog, matching Android's `init` flags.
  static void init({
    AppTraceConfig config = const AppTraceConfig(),
    bool enableCrashHandler = true,
    bool enableAnrWatchdog = true,
    AppTraceCrashListener? onCrashListener,
  }) {
    instance.onCrashListener = onCrashListener;
    instance._applyConfig(config);
    instance._applyRuntimeHooks(
      enableCrashHandler: enableCrashHandler,
      enableAnrWatchdog: enableAnrWatchdog,
    );
  }

  /// Sets or clears the custom crash listener callback.
  static void setOnCrashListener(AppTraceCrashListener? listener) {
    instance.onCrashListener = listener;
  }

  /// Updates the live configuration using [transform].
  static void updateConfig(
    AppTraceConfig Function(AppTraceConfig current) transform,
  ) {
    instance._applyConfig(transform(instance._config));
  }

  /// Stops the ANR watchdog and removes the crash hook.
  static Future<void> shutdown() async {
    instance.onCrashListener = null;
    instance._crashHandler.uninstall();
    await instance._anrWatchdog.stop();
  }

  /// Re-scans local storage through [dbScanner] and upserts the discovered tables.
  static Future<void> refreshDbTables() async {
    final tables = await instance.dbScanner.scan();
    for (final table in tables) {
      instance.dbStore.upsertTable(table);
    }
  }

  void _applyConfig(AppTraceConfig config) {
    _config = config;
    configListenable.value = config;
    store.maxLogs = config.maxLogs;
    eventStore.maxEvents = config.maxLogs;
  }

  void _applyRuntimeHooks({
    required bool enableCrashHandler,
    required bool enableAnrWatchdog,
  }) {
    if (enableCrashHandler) {
      _crashHandler.install();
    } else {
      _crashHandler.uninstall();
    }
    if (enableAnrWatchdog) {
      unawaited(_anrWatchdog.start());
    } else {
      unawaited(_anrWatchdog.stop());
    }
  }

  /// Updates Inspector Hub UI settings using [transform].
  static void updateSettings(
    AppTraceSettings Function(AppTraceSettings current) transform,
  ) {
    instance.settingsRepository.update(transform);
  }

  /// Pauses capturing new network logs and events.
  static void pause() => instance.paused.value = true;

  /// Resumes capturing new network logs and events.
  static void resume() => instance.paused.value = false;

  /// Toggles the pause state.
  static void togglePause() => instance.paused.value = !instance.paused.value;

  /// Enables Chucker-style live notifications summarizing API calls, crashes,
  /// ANRs, and events with a **Clear** action button and tap-to-open support.
  static Future<void> enableNotifications({VoidCallback? onOpenInspector}) =>
      instance.notifications.init(
        trace: instance,
        onOpenInspector: onOpenInspector,
      );

  /// Current captured network logs ordered newest-first.
  static List<NetworkLog> get logs => instance.store.logs;

  /// Stream emitting updated network log lists on every change.
  static Stream<List<NetworkLog>> get stream => instance.store.stream;

  /// Current captured non-HTTP events ordered newest-first.
  static List<TraceEvent> get events => instance.eventStore.events;

  /// Stream emitting updated event lists on every change.
  static Stream<List<TraceEvent>> get eventStream => instance.eventStore.stream;

  /// Current API mock rules ordered newest-first.
  static List<MockRule> get mockRules => instance.mockStore.rules;

  /// Records a custom analytics or debug event.
  static void logEvent(
    String title, {
    String subtitle = '',
    String meta = 'Analytics',
    Object? details,
  }) {
    if (!instance.isCapturing) return;
    instance.eventStore.add(
      TraceEvent(
        id: instance.nextId(),
        type: TraceEventType.event,
        title: title,
        subtitle: subtitle,
        meta: meta,
        timestamp: DateTime.now(),
        details: details,
      ),
    );
  }

  /// Records a crash or uncaught exception.
  static void logCrash(
    Object error,
    StackTrace? stackTrace, {
    String subtitle = '',
    String meta = 'Uncaught Exception',
  }) {
    if (!instance.isCapturing) return;
    final event = TraceEvent(
      id: instance.nextId(),
      type: TraceEventType.crash,
      title: error.toString(),
      subtitle: subtitle,
      meta: meta,
      timestamp: DateTime.now(),
      details: error.toString(),
      stackTrace: stackTrace?.toString(),
    );
    instance.eventStore.add(event);
    instance._triggerAlertVibration();
    try {
      instance.onCrashListener?.call(error, stackTrace, event);
    } catch (_) {}
  }

  /// Records an ANR / main-thread stall event.
  static void logAnr(
    String title, {
    int? blockedMs,
    String subtitle = '',
    String meta = 'Main Thread Watchdog',
    String? stackTrace,
  }) {
    if (!instance.isCapturing) return;
    instance.eventStore.add(
      TraceEvent(
        id: instance.nextId(),
        type: TraceEventType.anr,
        title: title,
        subtitle: subtitle,
        meta: meta,
        timestamp: DateTime.now(),
        blockedMs: blockedMs,
        stackTrace: stackTrace,
      ),
    );
    instance._triggerAlertVibration();
  }

  /// Current registered local DB tables / key-value stores.
  static List<DbTable> get dbTables => instance.dbStore.tables;

  /// Registers or updates a local database table snapshot for inspection.
  static void registerDbTable(DbTable table) =>
      instance.dbStore.upsertTable(table);

  /// Clears rows inside a registered local database table.
  static void clearDbTable(String name) =>
      instance.dbStore.clearTableRows(name);

  /// Removes all registered local database snapshots.
  static void clearDb() => instance.dbStore.clearAll();

  /// Adds an API mock rule.
  static void addMockRule(MockRule rule) => instance.mockStore.add(rule);

  /// Toggles an API mock rule by [id].
  static void toggleMockRule(String id) => instance.mockStore.toggle(id);

  /// Removes an API mock rule by [id].
  static void removeMockRule(String id) => instance.mockStore.remove(id);

  /// Removes network logs and trace events older than the configured
  /// [AppTraceSettings.retentionPeriod]. Returns the total number of removed items.
  static int pruneExpiredLogs() {
    return PruneExpiredLogsUseCase(
      networkLogRepository: instance.store,
      traceEventRepository: instance.eventStore,
      settingsRepository: instance.settingsRepository,
    )();
  }

  /// Clears all captured network logs.
  static void clear() => instance.store.clear();

  /// Clears both captured network logs and trace events.
  static void clearAll() {
    instance.store.clear();
    instance.eventStore.clear();
  }

  /// Generates a unique monotonic identifier.
  String nextId() {
    _counter += 1;
    return '${DateTime.now().microsecondsSinceEpoch}_$_counter';
  }
}

import 'package:apptrace_flutter/src/data/repositories/shared_prefs_settings_repository.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lists the app's local key-value storage as inspector tables.
///
/// Flutter equivalent of Android's `AndroidLocalDbScanner` with two gaps:
/// * SQLite databases are not scanned because Flutter has no SQLite driver in
///   this package (`sqflite` is not a dependency). Hosts that use sqflite,
///   Drift, or Hive should register their tables with `AppTrace.registerDbTable`.
/// * `shared_preferences` exposes a single store, so the table is named
///   `prefs.flutter_shared_preferences` instead of one table per file.
///
/// AppTrace's own settings keys are excluded, matching Android's exclusion of
/// the `apptrace_settings` preferences file.
class SharedPrefsDbScanner implements LocalDbScanner {
  static const String tableName = 'prefs.flutter_shared_preferences';

  static const List<String> _sensitiveMarkers = [
    'secure',
    'secret',
    'token',
    'auth',
    'encrypted',
    'key',
  ];

  final Future<SharedPreferences> Function() _loadPreferences;
  final DateTime Function() _now;

  SharedPrefsDbScanner({
    Future<SharedPreferences> Function()? loadPreferences,
    DateTime Function()? now,
  }) : _loadPreferences = loadPreferences ?? SharedPreferences.getInstance,
       _now = now ?? DateTime.now;

  @override
  Future<List<DbTable>> scan() async {
    final prefs = await _loadPreferences();
    final keys =
        prefs
            .getKeys()
            .where(
              (key) => !SharedPrefsSettingsRepository.storageKeys.contains(key),
            )
            .toList()
          ..sort();
    if (keys.isEmpty) return const [];

    final rows = <Map<String, Object?>>[
      for (final key in keys)
        {'key': key, 'value': prefs.get(key)?.toString() ?? 'null'},
    ];
    final sensitive = keys.any(_isSensitiveKey);
    return [
      DbTable(
        name: tableName,
        type: DbStoreType.sharedPrefs,
        columns: const ['key', 'value'],
        rows: rows,
        updatedAt: _now(),
        sensitive: sensitive,
      ),
    ];
  }

  static bool _isSensitiveKey(String key) {
    final lower = key.toLowerCase();
    return _sensitiveMarkers.any(lower.contains);
  }
}

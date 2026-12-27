import 'package:apptrace_flutter/src/data/scanner/shared_prefs_db_scanner.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final now = DateTime(2024, 1, 1);

  Future<List<DbTable>> scanWith(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    final scanner = SharedPrefsDbScanner(now: () => now);
    return scanner.scan();
  }

  test('lists app preferences sorted by key and skips AppTrace settings', () async {
    final tables = await scanWith({
      'zeta': 'last',
      'alpha': 1,
      'theme_mode': 'dark',
      'anr_threshold_minutes': 3,
    });

    expect(tables, hasLength(1));
    final table = tables.single;
    expect(table.name, SharedPrefsDbScanner.tableName);
    expect(table.type, DbStoreType.sharedPrefs);
    expect(table.updatedAt, now);
    expect(table.rows, [
      {'key': 'alpha', 'value': '1'},
      {'key': 'zeta', 'value': 'last'},
    ]);
    expect(table.sensitive, isFalse);
  });

  test('flags the table as sensitive when a key looks like a credential', () async {
    final tables = await scanWith({'session_token': 'abc', 'name': 'a'});

    expect(tables.single.sensitive, isTrue);
  });

  test('returns no tables when only AppTrace settings are stored', () async {
    final tables = await scanWith({'theme_mode': 'dark'});

    expect(tables, isEmpty);
  });
}

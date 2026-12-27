import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/db/database_notifier.dart';
import 'package:apptrace_flutter/src/feature/db/db_table_logic.dart';

DbTable _table(
  String name, {
  DbStoreType type = DbStoreType.sqlite,
  List<Map<String, Object?>> rows = const [],
  bool sensitive = false,
}) {
  return DbTable(
    name: name,
    type: type,
    columns: const ['id', 'value'],
    rows: rows,
    updatedAt: DateTime(2024),
    sensitive: sensitive,
  );
}

void main() {
  group('DatabaseNotifier', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() => container.dispose());

    test('splits tables into Local and Preference tabs by store type', () {
      final tables = [
        _table('users'),
        _table('auth', type: DbStoreType.sharedPrefs),
        _table('orders'),
        _table('session', type: DbStoreType.secureStorage),
      ];

      expect(localTablesOf(tables).map((t) => t.name), ['users', 'orders']);
      expect(preferenceTablesOf(tables).map((t) => t.name), ['auth', 'session']);

      container.read(databaseProvider.notifier).selectTab(preference: true);
      expect(container.read(databaseProvider).preferenceTab, isTrue);
    });

    test('clamps a stale table index to the available tables', () {
      final notifier = container.read(databaseProvider.notifier);
      notifier.selectTable(5);

      expect(container.read(databaseProvider).localTableIndex, 5);
      expect(clampTableIndex(container.read(databaseProvider).localTableIndex, 2), 1);
      expect(clampTableIndex(0, 0), 0);
    });

    test('filters rows by key or value, case-insensitively', () {
      final rows = [
        {'name': 'Amina', 'city': 'Dhaka'},
        {'name': 'Rahim', 'city': 'Sylhet'},
      ];

      expect(filterRows(rows, '  rahim  ').single['name'], 'Rahim');
      expect(filterRows(rows, 'CITY'), hasLength(2));
      expect(filterRows(rows, 'nobody'), isEmpty);
    });

    test('masks preference values until revealed and records copy events', () {
      final notifier = container.read(databaseProvider.notifier);
      final table = _table(
        'auth',
        type: DbStoreType.sharedPrefs,
        sensitive: true,
        rows: [
          {'token': 'secret'},
        ],
      );

      expect(isMasked(table, container.read(databaseProvider).revealedTables), isTrue);
      expect(displayValue('secret', masked: true), maskedValuePlaceholder);

      notifier.toggleReveal(table.name);
      expect(isMasked(table, container.read(databaseProvider).revealedTables), isFalse);

      final json = notifier.copyTableJson(table);
      expect(json, contains('secret'));
      expect(container.read(databaseProvider).lastCopiedLabel, 'auth');

      notifier.clearCopiedEvent();
      expect(container.read(databaseProvider).lastCopiedLabel, isNull);
    });
  });
}

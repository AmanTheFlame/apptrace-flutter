import 'dart:convert';

import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

/// Store kinds shown on the Preference tab; every other kind is a local DB.
const Set<DbStoreType> preferenceStoreTypes = {
  DbStoreType.sharedPrefs,
  DbStoreType.dataStore,
  DbStoreType.secureStorage,
  DbStoreType.userDefaults,
  DbStoreType.keychain,
  DbStoreType.localStorage,
  DbStoreType.sessionStorage,
  DbStoreType.cookies,
  DbStoreType.cacheStorage,
};

const String maskedValuePlaceholder = '••••••';

bool isPreferenceTable(DbTable table) =>
    preferenceStoreTypes.contains(table.type);

List<DbTable> localTablesOf(List<DbTable> tables) =>
    tables.where((t) => !isPreferenceTable(t)).toList(growable: false);

List<DbTable> preferenceTablesOf(List<DbTable> tables) =>
    tables.where(isPreferenceTable).toList(growable: false);

/// Clamps a stored selection to the valid range; returns 0 when [count] is 0.
int clampTableIndex(int index, int count) {
  if (count <= 0) return 0;
  if (index < 0) return 0;
  if (index >= count) return count - 1;
  return index;
}

/// Filters rows by a trimmed, case-insensitive match on any key or value.
/// An empty query returns every row.
List<Map<String, Object?>> filterRows(
  List<Map<String, Object?>> rows,
  String query,
) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) return rows;
  return rows
      .where(
        (row) => row.entries.any(
          (e) =>
              e.key.toLowerCase().contains(needle) ||
              '${e.value}'.toLowerCase().contains(needle),
        ),
      )
      .toList(growable: false);
}

/// Whether values of [table] must be hidden given the revealed table names.
bool isMasked(DbTable table, Set<String> revealedTables) =>
    table.sensitive && !revealedTables.contains(table.name);

/// Text shown for a cell, honouring masking.
String displayValue(Object? value, {required bool masked}) =>
    masked ? maskedValuePlaceholder : '$value';

/// Pretty-printed JSON for a single row, used by the expand-and-copy view.
String prettyRowJson(Map<String, Object?> row) =>
    const JsonEncoder.withIndent('  ').convert(row);

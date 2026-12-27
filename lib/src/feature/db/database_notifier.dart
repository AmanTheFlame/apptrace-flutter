import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

/// UI state for the DB tab. Selections are stored raw and clamped on read.
class DatabaseState {
  final bool preferenceTab;
  final int localTableIndex;
  final int preferenceTableIndex;
  final Set<String> revealedTables;

  /// Name of the table whose JSON was last copied; consumed by the UI.
  final String? lastCopiedLabel;

  const DatabaseState({
    this.preferenceTab = false,
    this.localTableIndex = 0,
    this.preferenceTableIndex = 0,
    this.revealedTables = const {},
    this.lastCopiedLabel,
  });

  DatabaseState copyWith({
    bool? preferenceTab,
    int? localTableIndex,
    int? preferenceTableIndex,
    Set<String>? revealedTables,
    String? lastCopiedLabel,
    bool clearCopiedLabel = false,
  }) {
    return DatabaseState(
      preferenceTab: preferenceTab ?? this.preferenceTab,
      localTableIndex: localTableIndex ?? this.localTableIndex,
      preferenceTableIndex: preferenceTableIndex ?? this.preferenceTableIndex,
      revealedTables: revealedTables ?? this.revealedTables,
      lastCopiedLabel: clearCopiedLabel
          ? null
          : (lastCopiedLabel ?? this.lastCopiedLabel),
    );
  }
}

class DatabaseNotifier extends Notifier<DatabaseState> {
  @override
  DatabaseState build() => const DatabaseState();

  void selectTab({required bool preference}) {
    state = state.copyWith(preferenceTab: preference);
  }

  /// Selects a table within the active tab. Out-of-range values are clamped
  /// when read.
  void selectTable(int index) {
    if (state.preferenceTab) {
      state = state.copyWith(preferenceTableIndex: index);
    } else {
      state = state.copyWith(localTableIndex: index);
    }
  }

  /// Seeds the local selection from the hub's initial tab index.
  void seedLocalIndex(int index) {
    state = state.copyWith(localTableIndex: index);
  }

  void toggleReveal(String tableName) {
    final next = {...state.revealedTables};
    if (!next.add(tableName)) next.remove(tableName);
    state = state.copyWith(revealedTables: next);
  }

  /// Returns the pretty JSON for [table] and records a copy event.
  String copyTableJson(DbTable table) {
    state = state.copyWith(lastCopiedLabel: table.name);
    return table.toJson();
  }

  void clearCopiedEvent() {
    state = state.copyWith(clearCopiedLabel: true);
  }
}

final databaseProvider = NotifierProvider<DatabaseNotifier, DatabaseState>(
  DatabaseNotifier.new,
);

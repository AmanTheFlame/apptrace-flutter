import '../model/db_entry.dart';

/// Contract for discovering local database tables / key-value stores that can
/// be shown in the inspector DB tab.
abstract interface class LocalDbScanner {
  Future<List<DbTable>> scan();
}

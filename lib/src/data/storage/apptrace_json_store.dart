import 'dart:convert';
import 'dart:io';

import 'package:apptrace_flutter/src/data/security/apptrace_crypto.dart';

/// Encrypted JSON list file. Missing or unreadable files read as empty lists,
/// and writes go through a temp file plus rename so a crash never leaves a
/// half-written file behind. Ports Android `AppTraceJsonStore`.
class AppTraceJsonStore {
  final File file;
  final AppTraceCrypto _crypto;

  AppTraceJsonStore(this.file, this._crypto);

  Future<List<Map<String, dynamic>>> readList() async {
    try {
      if (!await file.exists()) return const [];
      final bytes = await _crypto.decrypt(await file.readAsBytes());
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<dynamic, dynamic>>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList(growable: false);
    } on Object {
      return const [];
    }
  }

  Future<void> writeList(List<Map<String, dynamic>> items) async {
    await file.parent.create(recursive: true);
    final encrypted = await _crypto.encrypt(utf8.encode(jsonEncode(items)));
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsBytes(encrypted, flush: true);
    await tmp.rename(file.path);
  }
}

/// Stores request and response bodies as `<safeId>.req` and `<safeId>.res`
/// files inside [directory], so the log index stays small. Ports Android `NetworkBodyStore`.
class NetworkBodyStore {
  final Directory directory;
  final AppTraceCrypto _crypto;

  NetworkBodyStore(this.directory, this._crypto);

  Future<void> write(String id, {Object? request, Object? response}) async {
    await directory.create(recursive: true);
    final base = _safeId(id);
    if (request != null) {
      await _writeFile('$base.req', _encodeBody(request));
    }
    if (response != null) {
      await _writeFile('$base.res', _encodeBody(response));
    }
  }

  Future<String?> readRequest(String id) => _readFile('${_safeId(id)}.req');

  Future<String?> readResponse(String id) => _readFile('${_safeId(id)}.res');

  Future<void> delete(String id) async {
    final base = _safeId(id);
    for (final suffix in const ['req', 'res']) {
      final file = File('${directory.path}${Platform.pathSeparator}$base.$suffix');
      if (await file.exists()) await file.delete();
    }
  }

  Future<void> clearAll() async {
    if (await directory.exists()) await directory.delete(recursive: true);
  }

  Future<void> _writeFile(String name, String text) async {
    final encrypted = await _crypto.encrypt(utf8.encode(text));
    final file = File('${directory.path}${Platform.pathSeparator}$name');
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsBytes(encrypted, flush: true);
    await tmp.rename(file.path);
  }

  Future<String?> _readFile(String name) async {
    final file = File('${directory.path}${Platform.pathSeparator}$name');
    if (!await file.exists()) return null;
    try {
      final bytes = await _crypto.decrypt(await file.readAsBytes());
      return utf8.decode(bytes);
    } on Object {
      return null;
    }
  }

  static String _safeId(String id) => id.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');

  static String _encodeBody(Object body) =>
      body is String ? body : jsonEncode(body);
}

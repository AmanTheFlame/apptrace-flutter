// ignore_for_file: prefer_initializing_formals

import 'package:apptrace_flutter/src/data/storage/apptrace_json_store.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

/// Persists network logs as an index (`network_logs.json`) without bodies, plus
/// body files in `network_bodies/`. Bodies are hydrated on demand. Ports the
/// Android `InMemoryNetworkLogRepository` persistence split.
class NetworkLogStorage {
  final AppTraceJsonStore _index;
  final NetworkBodyStore _bodies;
  final Map<String, (Object?, Object?)> _written = {};

  NetworkLogStorage({
    required AppTraceJsonStore index,
    required NetworkBodyStore bodies,
  }) : _index = index,
       _bodies = bodies;

  /// Loads the index with bodies stripped. Legacy inline bodies stay in memory
  /// and are moved to body files on the next [save].
  Future<List<NetworkLog>> load() async {
    final entries = await _index.readList();
    final logs = <NetworkLog>[];
    for (final entry in entries) {
      try {
        final log = NetworkLog.fromJson(entry);
        logs.add(log);
        _written[log.id] = (null, null);
      } on Object {
        continue;
      }
    }
    return logs;
  }

  /// Returns [log] with request and response bodies read from disk.
  Future<NetworkLog> hydrate(NetworkLog log) async {
    final request = log.requestBody ?? await _bodies.readRequest(log.id);
    final response = log.responseBody ?? await _bodies.readResponse(log.id);
    return log.copyWith(requestBody: request, responseBody: response);
  }

  Future<void> save(List<NetworkLog> logs) async {
    for (final log in logs) {
      final body = (log.requestBody, log.responseBody);
      if (_written[log.id] == body) continue;
      if (body.$1 == null && body.$2 == null) continue;
      await _bodies.write(log.id, request: body.$1, response: body.$2);
      _written[log.id] = body;
    }

    final liveIds = logs.map((log) => log.id).toSet();
    final removed = _written.keys.where((id) => !liveIds.contains(id)).toList();
    for (final id in removed) {
      await _bodies.delete(id);
      _written.remove(id);
    }

    await _index.writeList(
      logs
          .map((log) => log.toJson(includeBodies: false))
          .toList(growable: false),
    );
  }

  Future<void> clear() async {
    _written.clear();
    await _bodies.clearAll();
    await _index.writeList(const []);
  }
}

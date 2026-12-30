// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:apptrace_flutter/src/data/storage/network_log_storage.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

/// Default ring-buffer implementation of [NetworkLogRepository]. When a
/// [NetworkLogStorage] is supplied, changes are persisted with a 250 ms debounce.
class AppTraceStore implements NetworkLogRepository {
  static const Duration _saveDebounce = Duration(milliseconds: 250);

  int _maxLogs;
  NetworkLogStorage? _storage;
  final List<NetworkLog> _logs = <NetworkLog>[];
  Timer? _saveTimer;
  final StreamController<List<NetworkLog>> _controller =
      StreamController<List<NetworkLog>>.broadcast();

  AppTraceStore({int maxLogs = 500, NetworkLogStorage? storage})
    : _maxLogs = maxLogs,
      _storage = storage;

  /// Attaches persistent storage to the network log buffer, then loads saved logs.
  Future<void> attachStorage(NetworkLogStorage storage) async {
    _storage = storage;
    await restore();
  }

  /// Loads persisted logs (bodies stripped) into the ring buffer.
  Future<void> restore() async {
    final storage = _storage;
    if (storage == null) return;
    final loaded = await storage.load();
    _logs
      ..clear()
      ..addAll(loaded.take(_maxLogs));
    _emit(persist: false);
  }

  @override
  int get maxLogs => _maxLogs;

  @override
  set maxLogs(int value) {
    _maxLogs = value < 1 ? 1 : value;
    if (_logs.length > _maxLogs) {
      _logs.removeRange(_maxLogs, _logs.length);
      _emit();
    }
  }

  @override
  List<NetworkLog> get logs => List<NetworkLog>.unmodifiable(_logs);

  @override
  Stream<List<NetworkLog>> get stream => _controller.stream;

  @override
  void add(NetworkLog log) {
    _logs.insert(0, log);
    if (_logs.length > _maxLogs) {
      _logs.removeRange(_maxLogs, _logs.length);
    }
    _emit();
  }

  @override
  void upsert(NetworkLog log) {
    final index = _logs.indexWhere((item) => item.id == log.id);
    if (index >= 0) {
      _logs[index] = log;
    } else {
      _logs.insert(0, log);
      if (_logs.length > _maxLogs) {
        _logs.removeRange(_maxLogs, _logs.length);
      }
    }
    _emit();
  }

  @override
  void updateById(
    String id,
    NetworkLog Function(NetworkLog current) transform,
  ) {
    final index = _logs.indexWhere((item) => item.id == id);
    if (index < 0) return;
    _logs[index] = transform(_logs[index]);
    _emit();
  }

  @override
  NetworkLog? findById(String id) {
    for (final item in _logs) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  List<NetworkLog> filtered(NetworkLogFilter filter) {
    return _logs.where(filter.matches).toList(growable: false);
  }

  @override
  void removeByIds(Set<String> ids) {
    if (ids.isEmpty) return;
    final before = _logs.length;
    _logs.removeWhere((item) => ids.contains(item.id));
    if (_logs.length != before) {
      _emit();
    }
  }

  @override
  void clear() {
    if (_logs.isEmpty) return;
    _logs.clear();
    _emit();
  }

  void _emit({bool persist = true}) {
    if (!_controller.isClosed) {
      _controller.add(logs);
    }
    if (persist) _scheduleSave();
  }

  void _scheduleSave() {
    final storage = _storage;
    if (storage == null) return;
    _saveTimer?.cancel();
    _saveTimer = Timer(_saveDebounce, () {
      _saveTimer = null;
      storage.save(List<NetworkLog>.of(_logs));
    });
  }

  @override
  Future<void> dispose() async {
    final pending = _saveTimer;
    final storage = _storage;
    if (pending != null && storage != null) {
      pending.cancel();
      _saveTimer = null;
      await storage.save(List<NetworkLog>.of(_logs));
    }
    await _controller.close();
  }
}

/// Alias highlighting the Clean Architecture data-layer naming.
typedef InMemoryNetworkLogRepository = AppTraceStore;

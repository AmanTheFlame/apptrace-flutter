import 'dart:convert';
import 'dart:io';

import 'package:apptrace_flutter/src/data/repositories/in_memory_network_log_repository.dart';
import 'package:apptrace_flutter/src/data/security/apptrace_crypto.dart';
import 'package:apptrace_flutter/src/data/storage/apptrace_json_store.dart';
import 'package:apptrace_flutter/src/data/storage/network_log_storage.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:flutter_test/flutter_test.dart';

Directory _scratchDir(String name) {
  final dir = Directory(
    '${Directory.current.path}/.dart_tool/apptrace_test/'
    '${name}_${DateTime.now().microsecondsSinceEpoch}',
  );
  dir.createSync(recursive: true);
  addTearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });
  return dir;
}

NetworkLogStorage _storageIn(Directory dir) {
  final crypto = AppTraceCrypto(dir);
  return NetworkLogStorage(
    index: AppTraceJsonStore(File('${dir.path}/network_logs.json'), crypto),
    bodies: NetworkBodyStore(Directory('${dir.path}/network_bodies'), crypto),
  );
}

void main() {
  group('AppTraceCrypto', () {
    test('round-trips unicode payloads and writes ciphertext to disk', () async {
      final dir = _scratchDir('crypto');
      final crypto = AppTraceCrypto(dir);
      const payload = 'line1\nবাংলা টেক্সট\n{"ok":true}';

      final encrypted = await crypto.encrypt(utf8.encode(payload));
      expect(utf8.decode(encrypted.sublist(0, 6)), 'ATENC1');
      expect(utf8.decode(await crypto.decrypt(encrypted)), payload);

      final reopened = AppTraceCrypto(dir);
      expect(
        utf8.decode(await reopened.decrypt(encrypted)),
        payload,
        reason: 'key must persist across instances',
      );
    });

    test('reads legacy plaintext without the ATENC1 header unchanged', () async {
      final dir = _scratchDir('crypto_legacy');
      final crypto = AppTraceCrypto(dir);
      final legacy = utf8.encode('[{"id":"legacy"}]');

      expect(await crypto.decrypt(legacy), legacy);
    });
  });

  group('AppTraceJsonStore', () {
    test('round-trips a list and tolerates corrupt or missing files', () async {
      final dir = _scratchDir('json_store');
      final store = AppTraceJsonStore(
        File('${dir.path}/mocks.json'),
        AppTraceCrypto(dir),
      );
      final items = [
        {'id': 'r1', 'pathPattern': '/v1/ping'},
      ];
      await store.writeList(items);
      expect(await store.readList(), items);

      File('${dir.path}/mocks.json').writeAsStringSync('{not valid json');
      expect(await store.readList(), isEmpty);

      final missing = AppTraceJsonStore(
        File('${dir.path}/missing.json'),
        AppTraceCrypto(dir),
      );
      expect(await missing.readList(), isEmpty);
    });
  });

  group('NetworkLogStorage and NetworkBodyStore', () {
    test('stores bodies separately and hydrates them lazily', () async {
      final dir = _scratchDir('network_storage');
      final storage = _storageIn(dir);
      final log = NetworkLog(
        id: 'log-1',
        method: 'POST',
        url: 'https://api.example.com/demo/large',
        requestTime: DateTime.fromMillisecondsSinceEpoch(1000),
        statusCode: 200,
        requestBody: '{"request":"big-payload"}',
        responseBody: '{"response":"huge-catalog"}',
      );

      await storage.save([log]);

      final index = utf8.decode(
        File('${dir.path}/network_logs.json').readAsBytesSync(),
        allowMalformed: true,
      );
      expect(index, isNot(contains('big-payload')));
      expect(index, isNot(contains('huge-catalog')));
      expect(File('${dir.path}/network_bodies/log-1.req').existsSync(), isTrue);
      expect(File('${dir.path}/network_bodies/log-1.res').existsSync(), isTrue);

      final reloaded = (await _storageIn(dir).load()).single;
      expect(reloaded.requestBody, isNull);
      expect(reloaded.responseBody, isNull);

      final hydrated = await _storageIn(dir).hydrate(reloaded);
      expect(hydrated.requestBody, '{"request":"big-payload"}');
      expect(hydrated.responseBody, '{"response":"huge-catalog"}');
    });

    test('removes body files for logs that are no longer saved', () async {
      final dir = _scratchDir('network_removal');
      final storage = _storageIn(dir);
      final log = NetworkLog(
        id: 'a/b:c',
        method: 'GET',
        url: 'https://api.example.com/x',
        requestTime: DateTime.fromMillisecondsSinceEpoch(1000),
        responseBody: 'res-body',
      );
      await storage.save([log]);
      expect(
        File('${dir.path}/network_bodies/a_b_c.res').existsSync(),
        isTrue,
        reason: 'ids are sanitized for file names',
      );

      await storage.save(const []);
      expect(File('${dir.path}/network_bodies/a_b_c.res').existsSync(), isFalse);
      expect(await storage.load(), isEmpty);
    });
  });

  group('AppTraceStore persistence', () {
    test('flushes on dispose and restores logs into a fresh store', () async {
      final dir = _scratchDir('store_restore');
      final writer = AppTraceStore(storage: _storageIn(dir));
      writer.add(
        NetworkLog(
          id: 'l1',
          method: 'GET',
          url: 'https://api.example.com/ping',
          requestTime: DateTime.fromMillisecondsSinceEpoch(1000),
          statusCode: 200,
          responseBody: 'pong',
        ),
      );
      await writer.dispose();

      final reader = AppTraceStore(storage: _storageIn(dir));
      await reader.restore();
      expect(reader.logs.map((log) => log.id), ['l1']);
      expect(reader.logs.single.responseBody, isNull);
      await reader.dispose();
    });
  });
}

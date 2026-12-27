import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/domain/format/app_trace_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('String extensions', () {
    test('startsWithIgnoreCase is case-insensitive', () {
      expect('HTTPS://Example.com'.startsWithIgnoreCase('https://'), isTrue);
      expect('ftp://example.com'.startsWithIgnoreCase('http://'), isFalse);
    });

    test('isHttpUrl accepts only http and https after trimming', () {
      expect('https://api.example.com'.isHttpUrl, isTrue);
      expect('  HTTP://localhost:8080/test  '.isHttpUrl, isTrue);
      expect(''.isHttpUrl, isFalse);
      expect('ftp://example.com'.isHttpUrl, isFalse);
    });

    test('isHtmlCandidate detects doctype and html tag', () {
      expect('<!doctype html><html></html>'.isHtmlCandidate, isTrue);
      expect('   <HTML><body>hi</body></html>'.isHtmlCandidate, isTrue);
      expect('{"ok":true}'.isHtmlCandidate, isFalse);
    });

    test('safeFileSlug and escapeSingleQuotes produce shell and file safe text', () {
      expect('GET /users!'.safeFileSlug(), 'get_users');
      expect('!!!'.safeFileSlug(fallback: 'x'), 'x');
      expect("it's".escapeSingleQuotes(), "it'\\''s");
    });
  });

  group('sanitizeExportFileName', () {
    test('prevents traversal and resolves an allowed extension', () {
      final name = sanitizeExportFileName(
        '../secret/../../session.har',
        'application/json',
      );
      expect(name, isNot(contains('..')));
      expect(name, isNot(contains('/')));
      expect(name, endsWith('.har'));
    });

    test('falls back to the default base and mime-derived extension', () {
      expect(sanitizeExportFileName('////', 'text/plain'), 'apptrace_export.txt');
    });
  });

  group('DomainUtils.mergeEffectiveDomains', () {
    test('unions configured, legacy, and captured hosts without blanks', () {
      final merged = DomainUtils.mergeEffectiveDomains(
        configuredDomains: {'api.example.com', 'cdn.example.com'},
        legacyDomain: 'legacy.example.com',
        capturedHosts: {'m.example.com', ''},
        fallbackDomain: 'pkg.name',
      );
      expect(merged, {
        'api.example.com',
        'cdn.example.com',
        'legacy.example.com',
        'm.example.com',
      });
    });

    test('falls back to the package domain when nothing is available', () {
      final fallbackOnly = DomainUtils.mergeEffectiveDomains(
        configuredDomains: const {},
        legacyDomain: ' ',
        capturedHosts: const {},
        fallbackDomain: 'pkg.name',
      );
      expect(fallbackOnly, {'pkg.name'});
    });
  });

  group('UrlUtils', () {
    const url = 'https://api.example.com/v1/items?a=1';

    test('extracts host, raw path with query, and query params', () {
      expect(UrlUtils.extractHost(url), 'api.example.com');
      expect(UrlUtils.extractPathWithQuery(url), '/v1/items?a=1');
      expect(UrlUtils.parseQueryParams(url), [('a', '1')]);
    });
  });

  group('AppTraceFormat', () {
    test('formats durations and byte sizes', () {
      expect(AppTraceFormat.duration(450), '450 ms');
      expect(AppTraceFormat.duration(1250), '1.25 s');
      expect(AppTraceFormat.bytes(512), '512 B');
      expect(AppTraceFormat.bytes(2048), '2.0 KB');
    });

    test('builds traversal-free export file names with the given extension', () {
      final name = AppTraceFormat.safeFilename(
        'GET /v1/users!',
        'har',
        nowMillis: 1700000000000,
      );
      expect(name, 'apptrace_get_v1_users_1700000000000.har');
    });
  });

  group('NetworkLog and TraceEvent helpers', () {
    test('derive host, path, total size, and status classification', () {
      final log = NetworkLog(
        id: '1',
        method: 'POST',
        url: 'https://shop.example.com/cart?item=2',
        requestTime: DateTime.fromMillisecondsSinceEpoch(1000),
        statusCode: 404,
        requestSize: 50,
        responseSize: 150,
      );
      expect(log.host, 'shop.example.com');
      expect(log.path, '/cart');
      expect(log.totalSizeBytes, 200);
      expect(log.isSuccess, isFalse);
      expect(log.isError, isTrue);
    });

    test('ANR events expose blocked duration labels', () {
      final anr = TraceEvent(
        id: 'a1',
        type: TraceEventType.anr,
        title: 'Freeze',
        timestamp: DateTime.fromMillisecondsSinceEpoch(1),
        blockedMs: 4500,
      );
      expect(anr.secondaryLabel, '4.5s');
    });
  });
}

import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

/// Result of replaying or sending a cURL request through [NetworkReplayClient].
class NetworkReplayResult {
  final int? statusCode;
  final String statusMessage;
  final int durationMs;
  final String? error;

  const NetworkReplayResult({
    this.statusCode,
    this.statusMessage = '',
    this.durationMs = 0,
    this.error,
  });

  bool get isSuccess => error == null && statusCode != null;

  String summary() {
    if (error != null) return 'Replay failed: $error';
    if (statusCode != null) {
      final msg = statusMessage.isEmpty ? 'OK' : statusMessage;
      return 'Replayed: $statusCode $msg (${durationMs}ms)';
    }
    return 'Replay finished';
  }
}

/// Lightweight on-device HTTP request replayer & cURL runner.
/// Automatically strips redacted `••••••` & hop-by-hop headers and records
/// the call directly into [AppTraceCore.instance.store].
class NetworkReplayClient {
  NetworkReplayClient._();

  static const Set<String> _skipHeaders = {
    'content-length',
    'host',
    'accept-encoding',
  };

  static const Set<String> _bodyMethods = {'POST', 'PUT', 'PATCH', 'DELETE'};

  static Map<String, String> sanitizeReplayHeaders(
    Map<String, String> headers,
  ) {
    final result = <String, String>{};
    for (final entry in headers.entries) {
      final key = entry.key.trim();
      if (key.isEmpty || _skipHeaders.contains(key.toLowerCase())) continue;
      if (entry.value == '••••••') continue;
      result[key] = entry.value;
    }
    return result;
  }

  static Future<NetworkReplayResult> replay({
    required String method,
    required String url,
    Map<String, String> headers = const {},
    String? body,
    http.Client? clientOverride,
    AppTraceCore? trace,
  }) async {
    final resolvedTrace = trace ?? AppTraceCore.instance;
    final upperMethod = method.toUpperCase();
    final cleanHeaders = sanitizeReplayHeaders(headers);
    final start = DateTime.now();
    final client = clientOverride ?? http.Client();
    final shouldClose = clientOverride == null;
    final logId = resolvedTrace.nextId();

    try {
      final uri = Uri.parse(url.trim());
      final req = http.Request(upperMethod, uri);
      req.headers.addAll(cleanHeaders);
      final permitsBody = _bodyMethods.contains(upperMethod);
      if (permitsBody && body != null && body.isNotEmpty) {
        req.body = body;
      }

      if (resolvedTrace.isCapturing) {
        resolvedTrace.store.add(
          NetworkLog(
            id: logId,
            method: upperMethod,
            url: uri.toString(),
            requestTime: start,
            requestHeaders: resolvedTrace.config.sanitizeHeaders(cleanHeaders),
            requestBody: permitsBody
                ? resolvedTrace.config.sanitizeBody(body)
                : null,
            requestSize: permitsBody && body != null
                ? utf8.encode(body).length
                : null,
          ),
        );
      }

      final streamed = await client.send(req);
      final resp = await http.Response.fromStream(streamed);
      final elapsed = DateTime.now().difference(start).inMilliseconds;

      if (resolvedTrace.isCapturing) {
        resolvedTrace.store.updateById(
          logId,
          (cur) => cur.copyWith(
            statusCode: resp.statusCode,
            statusMessage: resp.reasonPhrase ?? 'OK',
            responseTime: DateTime.now(),
            responseHeaders: resolvedTrace.config.sanitizeHeaders(resp.headers),
            responseBody: resolvedTrace.config.sanitizeBody(resp.body),
            responseSize: resp.bodyBytes.length,
          ),
        );
      }

      return NetworkReplayResult(
        statusCode: resp.statusCode,
        statusMessage: resp.reasonPhrase ?? 'OK',
        durationMs: elapsed < 0 ? 0 : elapsed,
      );
    } catch (err) {
      final elapsed = DateTime.now().difference(start).inMilliseconds;
      if (resolvedTrace.isCapturing) {
        resolvedTrace.store.updateById(
          logId,
          (cur) => cur.copyWith(
            responseTime: DateTime.now(),
            error: err.toString(),
          ),
        );
      }
      return NetworkReplayResult(
        durationMs: elapsed < 0 ? 0 : elapsed,
        error: err.toString(),
      );
    } finally {
      if (shouldClose) client.close();
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/network/apptrace_core_network.dart';
import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';

/// Threshold above which inline body text editing is guarded to prevent lag/crashes.
const int maxInlineReplayBodyChars = 32768;

/// Returns true when [body] exceeds [maxInlineReplayBodyChars].
bool isLargeReplayBody(String? body) =>
    (body?.length ?? 0) > maxInlineReplayBodyChars;

/// Parses multi-line `"Header: Value"` text into a header map.
Map<String, String> parseReplayHeaders(String raw) {
  final result = <String, String>{};
  for (final line in raw.split('\n')) {
    final sep = line.indexOf(':');
    if (sep > 0) {
      final key = line.substring(0, sep).trim();
      final value = line.substring(sep + 1).trim();
      if (key.isNotEmpty) result[key] = value;
    }
  }
  return result;
}

const List<String> _httpMethods = [
  'GET',
  'POST',
  'PUT',
  'PATCH',
  'DELETE',
  'HEAD',
  'OPTIONS',
];

/// Bottom sheet allowing developers to edit Method (dropdown), URL, Headers,
/// and Body (with >32 KB large-body safety) before replaying a request.
class ReplayEditSheet extends ConsumerStatefulWidget {
  final NetworkLog log;
  final AppTracePalette palette;

  const ReplayEditSheet({super.key, required this.log, required this.palette});

  static Future<void> show(
    BuildContext context, {
    required NetworkLog log,
    required AppTracePalette palette,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ReplayEditSheet(log: log, palette: palette),
      ),
    );
  }

  @override
  ConsumerState<ReplayEditSheet> createState() => _ReplayEditSheetState();
}

class _ReplayEditSheetState extends ConsumerState<ReplayEditSheet> {
  late final List<String> _methodOptions;
  late String _method;
  late final TextEditingController _urlController;
  late final TextEditingController _headersController;
  late final TextEditingController _bodyController;
  late final bool _isLargeBody;
  late bool _useOriginalLargeBody;
  bool _isSending = false;
  NetworkReplayResult? _lastResult;

  @override
  void initState() {
    super.initState();
    final currentMethod = widget.log.method.toUpperCase();
    _methodOptions = _httpMethods.contains(currentMethod)
        ? _httpMethods
        : [currentMethod, ..._httpMethods];
    _method = currentMethod;
    _urlController = TextEditingController(text: widget.log.url);
    final headerLines = widget.log.requestHeaders.entries
        .where((e) => e.value != '••••••')
        .map((e) => '${e.key}: ${e.value}')
        .join('\n');
    _headersController = TextEditingController(text: headerLines);
    final rawBody = widget.log.formattedRequestBody;
    _isLargeBody = isLargeReplayBody(rawBody);
    _useOriginalLargeBody = _isLargeBody;
    _bodyController = TextEditingController(
      text: _isLargeBody ? '' : (rawBody ?? ''),
    );
  }

  @override
  void dispose() {
    _urlController.dispose();
    _headersController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  bool get _canSend {
    final trimmed = _urlController.text.trim().toLowerCase();
    return !_isSending &&
        (trimmed.startsWith('http://') || trimmed.startsWith('https://'));
  }

  Future<void> _send() async {
    if (!_canSend) return;
    setState(() => _isSending = true);
    final bodyToSend = (_isLargeBody && _useOriginalLargeBody)
        ? widget.log.formattedRequestBody
        : (_bodyController.text.isEmpty ? null : _bodyController.text);
    final result = await NetworkReplayClient.replay(
      method: _method,
      url: _urlController.text.trim(),
      headers: parseReplayHeaders(_headersController.text),
      body: bodyToSend,
    );
    if (!mounted) return;
    setState(() {
      _lastResult = result;
      _isSending = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = DetailStrings.of(ref.watch(appTraceSettingsProvider).language);
    final prevStatus =
        widget.log.statusCode?.toString() ?? widget.log.error ?? s.pending;
    final rawSize = widget.log.formattedRequestBody?.length ?? 0;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.replayEditTitle,
                style: AppTraceTokens.titleLg(p.onSurface),
              ),
              const SizedBox(height: 2),
              Text(
                s.previousStatus(prevStatus, widget.log.durationMs ?? 0),
                style: AppTraceTokens.bodySm(p.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: _method,
                        dropdownColor: p.surface,
                        style: AppTraceTokens.monoMd(p.onSurface),
                        decoration: InputDecoration(
                          labelText: s.methodLabel,
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: [
                          for (final m in _methodOptions)
                            DropdownMenuItem<String>(value: m, child: Text(m)),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _method = v);
                        },
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _urlController,
                        onChanged: (_) => setState(() {}),
                        style: AppTraceTokens.bodyMd(p.onSurface),
                        decoration: InputDecoration(
                          labelText: s.urlLabel,
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _headersController,
                        minLines: 2,
                        maxLines: 5,
                        style: AppTraceTokens.monoSm(p.onSurface),
                        decoration: InputDecoration(
                          labelText: s.headersLabel,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (_isLargeBody && _useOriginalLargeBody)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: p.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: p.outlineVariant),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.largeBodyAttached(
                                  AppTraceFormat.bytes(rawSize),
                                ),
                                style: AppTraceTokens.labelMd(p.onSurface),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                s.largeBodyNotice,
                                style: AppTraceTokens.bodySm(
                                  p.onSurfaceVariant,
                                ),
                              ),
                              TextButton(
                                onPressed: () => setState(
                                  () => _useOriginalLargeBody = false,
                                ),
                                child: Text(
                                  s.replaceWithCustomBody,
                                  style: AppTraceTokens.labelMd(p.primary),
                                ),
                              ),
                            ],
                          ),
                        )
                      else ...[
                        TextField(
                          controller: _bodyController,
                          minLines: 3,
                          maxLines: 6,
                          style: AppTraceTokens.monoSm(p.onSurface),
                          decoration: InputDecoration(
                            labelText: s.bodyLabel,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        if (_isLargeBody)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: () =>
                                  setState(() => _useOriginalLargeBody = true),
                              child: Text(
                                s.restoreOriginalLargeBody,
                                style: AppTraceTokens.labelMd(p.primary),
                              ),
                            ),
                          ),
                      ],
                      if (_lastResult != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          _lastResult!.summary(),
                          style: AppTraceTokens.labelMd(
                            _lastResult!.isSuccess ? p.success : p.error,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _canSend ? _send : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: p.primary,
                  foregroundColor: p.onPrimary,
                  disabledBackgroundColor: p.surfaceContainerLow,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(_isSending ? s.sending : s.sendReplay),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/network/apptrace_core_network.dart';
import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

/// Dedicated **cURL** runner bottom tab matching `apptrace-android` 1:1.
/// Paste any `curl ...` command, preview the parsed method/URL/headers, and
/// send it directly into the Activity feed.
class AppTraceCurlTab extends StatefulWidget {
  final AppTracePalette palette;
  final EdgeInsets padding;

  const AppTraceCurlTab({
    super.key,
    required this.palette,
    required this.padding,
  });

  @override
  State<AppTraceCurlTab> createState() => _AppTraceCurlTabState();
}

class _AppTraceCurlTabState extends State<AppTraceCurlTab> {
  final TextEditingController _controller = TextEditingController();
  bool _isSending = false;
  NetworkReplayResult? _lastResult;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send(ParsedCurlRequest parsed) async {
    if (_isSending) return;
    setState(() => _isSending = true);
    final result = await NetworkReplayClient.replay(
      method: parsed.method,
      url: parsed.url,
      headers: parsed.headers,
      body: parsed.body,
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
    final parsed = CurlParser.parse(_controller.text);
    final canSend = !_isSending && parsed != null;

    return Padding(
      padding: widget.padding,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Text(
                  'Paste cURL Command',
                  style: AppTraceTokens.labelMd(p.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _controller,
                  onChanged: (_) => setState(() {}),
                  minLines: 8,
                  maxLines: 18,
                  style: AppTraceTokens.monoSm(p.onSurface),
                  decoration: InputDecoration(
                    hintText:
                        "curl -X POST https://api.example.com/items -H \"Content-Type: application/json\" -d '{\"a\":1}'",
                    hintStyle: AppTraceTokens.monoSm(p.onSurfaceVariant),
                    filled: true,
                    fillColor: p.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        AppTraceTokens.radiusMd,
                      ),
                      borderSide: BorderSide(color: p.outlineVariant),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        AppTraceTokens.radiusMd,
                      ),
                      borderSide: BorderSide(color: p.outlineVariant),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                if (parsed != null)
                  Text(
                    '${parsed.method} ${parsed.url} • ${parsed.headers.length} header(s)',
                    style: AppTraceTokens.monoSm(p.success),
                  )
                else if (_controller.text.trim().isNotEmpty)
                  Text(
                    'Could not find a valid http/https URL in cURL',
                    style: AppTraceTokens.bodySm(p.error),
                  ),
                if (_lastResult != null) ...[
                  const SizedBox(height: 8),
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
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: canSend ? () => _send(parsed) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: p.primary,
                foregroundColor: p.onPrimary,
                disabledBackgroundColor: p.surfaceContainerLow,
                disabledForegroundColor: p.onSurfaceVariant,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
                ),
              ),
              child: Text(
                _isSending ? 'Sending...' : 'Send cURL',
                style: AppTraceTokens.labelMd(
                  canSend ? p.onPrimary : p.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

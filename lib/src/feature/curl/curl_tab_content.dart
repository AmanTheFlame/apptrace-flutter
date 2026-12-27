import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

import 'curl_input_field.dart';
import 'curl_notifier.dart';
import 'curl_strings.dart';

/// Body of the cURL tab: input, parsed preview, last replay result, and the
/// full-width send button pinned to the bottom.
class CurlTabContent extends ConsumerWidget {
  final AppTracePalette palette;

  const CurlTabContent({super.key, required this.palette});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = palette;
    final state = ref.watch(curlNotifierProvider);
    final notifier = ref.read(curlNotifierProvider.notifier);
    final parsed = state.parsedCurl;
    final lastResult = state.lastResult;
    final canSend = state.canSend;

    return ColoredBox(
      color: p.background,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CurlInputField(palette: p, onChanged: notifier.updateInput),
                  if (parsed != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      CurlStrings.parsedSummary(
                        method: parsed.method,
                        url: parsed.url,
                        headerCount: parsed.headers.length,
                      ),
                      style: AppTraceTokens.monoSm(p.success),
                    ),
                  ] else if (state.input.trim().isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      CurlStrings.invalidCommand,
                      style: TextStyle(fontSize: 11, color: p.error),
                    ),
                  ],
                  if (lastResult != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      lastResult.summary(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: lastResult.isSuccess ? p.success : p.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: SizedBox(
              width: double.infinity,
              child: CommonButton(
                label: state.isSending
                    ? CurlStrings.sending
                    : CurlStrings.sendCurl,
                palette: p,
                enabled: canSend,
                onClick: canSend ? () => notifier.send() : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

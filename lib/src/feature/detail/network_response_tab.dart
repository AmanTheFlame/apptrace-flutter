import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_body_block.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_headers_panel.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';

/// Response tab: collapsible response headers, response body, and a
/// mock-from-response action.
class NetworkResponseTab extends ConsumerWidget {
  final NetworkLog log;
  final String searchQuery;
  final AppTracePalette palette;
  final VoidCallback onCreateMock;

  const NetworkResponseTab({
    super.key,
    required this.log,
    required this.searchQuery,
    required this.palette,
    required this.onCreateMock,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = DetailStrings.of(ref.watch(appTraceSettingsProvider).language);
    final body = log.formattedResponseBody;
    return ListView(
      padding: const EdgeInsets.all(AppTraceTokens.gutterMd),
      children: [
        if (log.responseHeaders.isEmpty)
          CommonEmptyState(
            icon: Icons.http,
            title: s.responseHeaders,
            subtitle: s.noResponseHeaders,
            palette: palette,
          )
        else
          DetailHeadersPanel(
            title: s.responseHeaders,
            headers: log.responseHeaders,
            searchQuery: searchQuery,
            palette: palette,
            strings: s,
            collapsible: true,
          ),
        const SizedBox(height: AppTraceTokens.gutterMd),
        if (body == null || body.isEmpty)
          CommonEmptyState(
            icon: Icons.data_object,
            title: s.responseBody,
            subtitle: s.noResponseBody,
            palette: palette,
          )
        else
          DetailBodyBlock(
            title: s.bodyWithSize(
              s.bodyLabel,
              AppTraceFormat.bytes(body.length),
            ),
            body: body,
            copyLabel: s.copyAll,
            searchQuery: searchQuery,
            palette: palette,
            strings: s,
            paginate: true,
          ),
        const SizedBox(height: AppTraceTokens.gutterMd),
        CommonButton(
          label: s.createMockForEndpoint,
          palette: palette,
          onClick: onCreateMock,
        ),
      ],
    );
  }
}

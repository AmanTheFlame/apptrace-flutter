import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_body_block.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_headers_panel.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';

/// Request tab: copyable request headers and the request body.
class NetworkRequestTab extends ConsumerWidget {
  final NetworkLog log;
  final String searchQuery;
  final AppTracePalette palette;

  const NetworkRequestTab({
    super.key,
    required this.log,
    required this.searchQuery,
    required this.palette,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = DetailStrings.of(ref.watch(appTraceSettingsProvider).language);
    final body = log.formattedRequestBody;
    return ListView(
      padding: const EdgeInsets.all(AppTraceTokens.gutterMd),
      children: [
        if (log.requestHeaders.isEmpty)
          CommonEmptyState(
            icon: Icons.http,
            title: s.requestHeaders,
            subtitle: s.noRequestHeaders,
            palette: palette,
          )
        else
          DetailHeadersPanel(
            title: s.headersOnly,
            headers: log.requestHeaders,
            searchQuery: searchQuery,
            palette: palette,
            strings: s,
          ),
        const SizedBox(height: AppTraceTokens.gutterMd),
        if (body == null || body.isEmpty)
          CommonEmptyState(
            icon: Icons.data_object,
            title: s.requestBody,
            subtitle: s.noRequestBody,
            palette: palette,
          )
        else
          DetailBodyBlock(
            title: s.bodyWithSize(
              s.bodyLabel,
              AppTraceFormat.bytes(body.length),
            ),
            body: body,
            copyLabel: s.copyJson,
            searchQuery: searchQuery,
            palette: palette,
            strings: s,
          ),
      ],
    );
  }
}

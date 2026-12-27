import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';

/// Response tab: response headers, response body, and a mock-from-response action.
class NetworkResponseTab extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final body = log.formattedResponseBody;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (log.responseHeaders.isEmpty)
          CommonEmptyState(
            icon: Icons.http,
            title: DetailStrings.responseHeaders,
            subtitle: DetailStrings.noResponseHeaders,
            palette: palette,
          )
        else
          AppTraceCollapsibleHeadersCard(
            title: DetailStrings.responseHeaders,
            headers: log.responseHeaders,
            searchQuery: searchQuery,
            palette: palette,
          ),
        const SizedBox(height: 12),
        if (body == null || body.isEmpty)
          CommonEmptyState(
            icon: Icons.data_object,
            title: DetailStrings.responseBody,
            subtitle: DetailStrings.noResponseBody,
            palette: palette,
          )
        else
          AppTracePayloadBodyCard(
            title: DetailStrings.responseBody,
            rawBody: body,
            searchQuery: searchQuery,
            palette: palette,
          ),
        const SizedBox(height: 12),
        CommonButton(
          label: DetailStrings.createMockForEndpoint,
          palette: palette,
          onClick: onCreateMock,
        ),
      ],
    );
  }
}

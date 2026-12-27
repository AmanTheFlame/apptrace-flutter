import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';

/// Request tab: request headers and request body.
class NetworkRequestTab extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final body = log.formattedRequestBody;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (log.requestHeaders.isEmpty)
          CommonEmptyState(
            icon: Icons.http,
            title: DetailStrings.requestHeaders,
            subtitle: DetailStrings.noRequestHeaders,
            palette: palette,
          )
        else
          AppTraceCollapsibleHeadersCard(
            title: DetailStrings.requestHeaders,
            headers: log.requestHeaders,
            searchQuery: searchQuery,
            palette: palette,
          ),
        const SizedBox(height: 12),
        if (body == null || body.isEmpty)
          CommonEmptyState(
            icon: Icons.data_object,
            title: DetailStrings.requestBody,
            subtitle: DetailStrings.noRequestBody,
            palette: palette,
          )
        else
          AppTracePayloadBodyCard(
            title: DetailStrings.requestBody,
            rawBody: body,
            searchQuery: searchQuery,
            palette: palette,
          ),
      ],
    );
  }
}

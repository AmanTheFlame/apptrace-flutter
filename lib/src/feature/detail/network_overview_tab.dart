import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_info_row.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_section_card.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';

/// Overview tab: latency, connection, security, and size sections.
class NetworkOverviewTab extends StatelessWidget {
  final NetworkLog log;
  final AppTracePalette palette;

  const NetworkOverviewTab({super.key, required this.log, required this.palette});

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final hasTls = log.tlsVersion != null || log.cipherSuite != null;
    final responseTime = log.responseTime;
    final totalSize = (log.requestSize ?? 0) + (log.responseSize ?? 0);
    const na = DetailStrings.notAvailable;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        DetailSectionCard(
          title: DetailStrings.latency,
          palette: p,
          children: [
            DetailInfoRow(
              label: DetailStrings.duration,
              value: AppTraceFormat.duration(log.durationMs),
              palette: p,
            ),
            DetailInfoRow(
              label: DetailStrings.requestTime,
              value: AppTraceFormat.time(log.requestTime),
              palette: p,
            ),
            DetailInfoRow(
              label: DetailStrings.responseTime,
              value: responseTime == null
                  ? na
                  : AppTraceFormat.time(responseTime),
              palette: p,
            ),
          ],
        ),
        const SizedBox(height: 12),
        DetailSectionCard(
          title: DetailStrings.connectionDetails,
          palette: p,
          children: [
            DetailInfoRow(
              label: DetailStrings.statusCode,
              value: log.statusCode?.toString() ?? na,
              palette: p,
            ),
            DetailInfoRow(
              label: DetailStrings.protocol,
              value: log.protocol ?? na,
              palette: p,
            ),
            if (log.error != null)
              DetailInfoRow(
                label: DetailStrings.badgeError,
                value: log.error!,
                palette: p,
              ),
          ],
        ),
        if (hasTls) ...[
          const SizedBox(height: 12),
          DetailSectionCard(
            title: DetailStrings.securityTls,
            palette: p,
            children: [
              DetailInfoRow(
                label: DetailStrings.tlsVersion,
                value: log.tlsVersion ?? na,
                palette: p,
              ),
              DetailInfoRow(
                label: DetailStrings.cipherSuite,
                value: log.cipherSuite ?? na,
                palette: p,
              ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        DetailSectionCard(
          title: DetailStrings.timingAndSize,
          palette: p,
          children: [
            DetailInfoRow(
              label: DetailStrings.requestSize,
              value: AppTraceFormat.bytes(log.requestSize),
              palette: p,
            ),
            DetailInfoRow(
              label: DetailStrings.responseSize,
              value: AppTraceFormat.bytes(log.responseSize),
              palette: p,
            ),
            DetailInfoRow(
              label: DetailStrings.totalSize,
              value: AppTraceFormat.bytes(totalSize),
              palette: p,
            ),
          ],
        ),
      ],
    );
  }
}

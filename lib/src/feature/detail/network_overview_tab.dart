import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_info_row.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_section_card.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';

/// Overview tab: latency, connection, security, and size sections.
class NetworkOverviewTab extends ConsumerWidget {
  final NetworkLog log;
  final AppTracePalette palette;

  const NetworkOverviewTab({
    super.key,
    required this.log,
    required this.palette,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = DetailStrings.of(ref.watch(appTraceSettingsProvider).language);
    final p = palette;
    final hasTls = log.tlsVersion != null || log.cipherSuite != null;
    final responseTime = log.responseTime;
    final totalSize = (log.requestSize ?? 0) + (log.responseSize ?? 0);
    final na = s.notAvailable;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        DetailSectionCard(
          title: s.latency,
          palette: p,
          children: [
            DetailInfoRow(
              label: s.duration,
              value: AppTraceFormat.duration(log.durationMs),
              palette: p,
            ),
            DetailInfoRow(
              label: s.requestTime,
              value: AppTraceFormat.time(log.requestTime),
              palette: p,
            ),
            DetailInfoRow(
              label: s.responseTime,
              value: responseTime == null
                  ? na
                  : AppTraceFormat.time(responseTime),
              palette: p,
            ),
          ],
        ),
        const SizedBox(height: 12),
        DetailSectionCard(
          title: s.connectionDetails,
          palette: p,
          children: [
            DetailInfoRow(
              label: s.statusCode,
              value: log.statusCode?.toString() ?? na,
              palette: p,
            ),
            DetailInfoRow(
              label: s.protocol,
              value: log.protocol ?? na,
              palette: p,
            ),
            if (log.error != null)
              DetailInfoRow(label: s.badgeError, value: log.error!, palette: p),
          ],
        ),
        if (hasTls) ...[
          const SizedBox(height: 12),
          DetailSectionCard(
            title: s.securityTls,
            palette: p,
            children: [
              DetailInfoRow(
                label: s.tlsVersion,
                value: log.tlsVersion ?? na,
                palette: p,
              ),
              DetailInfoRow(
                label: s.cipherSuite,
                value: log.cipherSuite ?? na,
                palette: p,
              ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        DetailSectionCard(
          title: s.timingAndSize,
          palette: p,
          children: [
            DetailInfoRow(
              label: s.requestSize,
              value: AppTraceFormat.bytes(log.requestSize),
              palette: p,
            ),
            DetailInfoRow(
              label: s.responseSize,
              value: AppTraceFormat.bytes(log.responseSize),
              palette: p,
            ),
            DetailInfoRow(
              label: s.totalSize,
              value: AppTraceFormat.bytes(totalSize),
              palette: p,
            ),
          ],
        ),
      ],
    );
  }
}

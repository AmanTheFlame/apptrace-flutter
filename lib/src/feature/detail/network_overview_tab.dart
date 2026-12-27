import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_definition_row.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_panel.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';

/// Overview tab: one definition panel with request, connection, TLS, timing,
/// and size details.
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
      padding: const EdgeInsets.all(AppTraceTokens.gutterMd),
      children: [
        DetailPanel(
          palette: p,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DetailDefinitionRow(
                label: s.urlLabel,
                value: log.url,
                palette: p,
                mono: true,
              ),
              DetailDefinitionRow(
                label: s.methodLabel,
                value: log.method,
                palette: p,
              ),
              DetailDefinitionRow(
                label: s.protocol,
                value: log.protocol ?? na,
                palette: p,
              ),
              DetailDefinitionRow(
                label: s.statusLabel,
                value: log.responseTime != null ? s.statusComplete : s.pending,
                palette: p,
              ),
              DetailDefinitionRow(
                label: s.responseLabel,
                value: log.statusCode?.toString() ?? na,
                palette: p,
              ),
              if (log.error != null)
                DetailDefinitionRow(
                  label: s.badgeError,
                  value: log.error!,
                  palette: p,
                ),
              DetailDefinitionRow(
                label: s.ssl,
                value: hasTls ? s.yes : s.no,
                palette: p,
              ),
              if (hasTls) ...[
                DetailDefinitionRow(
                  label: s.tlsVersion,
                  value: log.tlsVersion ?? na,
                  palette: p,
                ),
                DetailDefinitionRow(
                  label: s.cipherSuite,
                  value: log.cipherSuite ?? na,
                  palette: p,
                  mono: true,
                ),
              ],
              DetailDefinitionRow(
                label: s.requestTime,
                value: AppTraceFormat.time(log.requestTime),
                palette: p,
              ),
              DetailDefinitionRow(
                label: s.responseTime,
                value: responseTime == null
                    ? na
                    : AppTraceFormat.time(responseTime),
                palette: p,
              ),
              DetailDefinitionRow(
                label: s.duration,
                value: AppTraceFormat.duration(log.durationMs),
                palette: p,
              ),
              DetailDefinitionRow(
                label: s.requestSize,
                value: AppTraceFormat.bytes(log.requestSize),
                palette: p,
              ),
              DetailDefinitionRow(
                label: s.responseSize,
                value: AppTraceFormat.bytes(log.responseSize),
                palette: p,
              ),
              DetailDefinitionRow(
                label: s.totalSize,
                value: AppTraceFormat.bytes(totalSize),
                palette: p,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

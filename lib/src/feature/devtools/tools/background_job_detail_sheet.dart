import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:apptrace_flutter/src/core/ui/theme/apptrace_theme.dart';
import 'package:apptrace_flutter/src/core/ui/widgets/common_bottom_sheet.dart';

import 'background_jobs_registry.dart';
import 'tools_snackbar.dart';
import '../devtools_strings.dart';

Future<void> showBackgroundJobDetailSheet(
  BuildContext context, {
  required BackgroundJobRecord job,
  required AppTracePalette palette,
  required DevtoolsStrings strings,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BackgroundJobDetailSheet(
      job: job,
      palette: palette,
      strings: strings,
    ),
  );
}

class BackgroundJobDetailSheet extends StatelessWidget {
  final BackgroundJobRecord job;
  final AppTracePalette palette;
  final DevtoolsStrings strings;

  const BackgroundJobDetailSheet({
    super.key,
    required this.job,
    required this.palette,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final s = strings;
    final labelStyle = TextStyle(fontSize: 12, color: p.onSurfaceVariant);
    final valueStyle = TextStyle(fontSize: 13, color: p.onSurface);
    return CommonBottomSheet(
      title: job.name,
      palette: p,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _detailField(s.jobId, job.id, labelStyle, valueStyle),
          _detailField(s.jobRetries, '${job.retryCount}', labelStyle, valueStyle),
          _detailField(
            s.jobUpdated,
            formatJobReportTime(job.updatedAt),
            labelStyle,
            valueStyle,
          ),
          _detailField(
            s.jobLastError,
            job.lastError ?? '-',
            labelStyle,
            valueStyle,
          ),
          const SizedBox(height: 12),
          Text(s.workerInfo, style: labelStyle),
          for (final entry in job.details.entries)
            Text('${entry.key}: ${entry.value}', style: valueStyle),
          const SizedBox(height: 12),
          Text(s.workerLogs(job.logs.length), style: labelStyle),
          if (job.logs.isEmpty)
            Text(s.noExecutionLogs, style: valueStyle)
          else
            for (final line in job.logs)
              Text(line, style: TextStyle(fontSize: 12, fontFamily: 'monospace', color: p.onSurface)),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: job.toReportText()));
              showToolsMessage(context, s.copiedWorkerReport);
            },
            child: Text(s.copyReport),
          ),
        ],
      ),
    );
  }
}

Widget _detailField(
  String label,
  String value,
  TextStyle labelStyle,
  TextStyle valueStyle,
) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: labelStyle),
        Text(value, style: valueStyle),
      ],
    ),
  );
}

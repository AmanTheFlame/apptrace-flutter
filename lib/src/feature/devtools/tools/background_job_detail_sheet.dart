import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:apptrace_flutter/src/core/ui/theme/apptrace_theme.dart';
import 'package:apptrace_flutter/src/core/ui/widgets/common_bottom_sheet.dart';

import 'background_jobs_registry.dart';
import 'tools_snackbar.dart';
import 'tools_strings.dart';

Future<void> showBackgroundJobDetailSheet(
  BuildContext context, {
  required BackgroundJobRecord job,
  required AppTracePalette palette,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BackgroundJobDetailSheet(job: job, palette: palette),
  );
}

class BackgroundJobDetailSheet extends StatelessWidget {
  final BackgroundJobRecord job;
  final AppTracePalette palette;

  const BackgroundJobDetailSheet({
    super.key,
    required this.job,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final labelStyle = TextStyle(fontSize: 12, color: p.onSurfaceVariant);
    final valueStyle = TextStyle(fontSize: 13, color: p.onSurface);
    return CommonBottomSheet(
      title: job.name,
      palette: p,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _detailField(ToolsStrings.jobId, job.id, labelStyle, valueStyle),
          _detailField(ToolsStrings.jobRetries, '${job.retryCount}', labelStyle, valueStyle),
          _detailField(
            ToolsStrings.jobUpdated,
            formatJobReportTime(job.updatedAt),
            labelStyle,
            valueStyle,
          ),
          _detailField(
            ToolsStrings.jobLastError,
            job.lastError ?? '-',
            labelStyle,
            valueStyle,
          ),
          const SizedBox(height: 12),
          Text(ToolsStrings.workerInfo, style: labelStyle),
          for (final entry in job.details.entries)
            Text('${entry.key}: ${entry.value}', style: valueStyle),
          const SizedBox(height: 12),
          Text(ToolsStrings.workerLogs(job.logs.length), style: labelStyle),
          if (job.logs.isEmpty)
            Text(ToolsStrings.noExecutionLogs, style: valueStyle)
          else
            for (final line in job.logs)
              Text(line, style: TextStyle(fontSize: 12, fontFamily: 'monospace', color: p.onSurface)),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: job.toReportText()));
              showToolsMessage(context, ToolsStrings.copiedWorkerReport);
            },
            child: const Text(ToolsStrings.copyReport),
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

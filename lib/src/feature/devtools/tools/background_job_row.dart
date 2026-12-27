import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/theme/apptrace_theme.dart';

import 'background_jobs_registry.dart';
import 'tools_strings.dart';

class BackgroundJobRow extends StatelessWidget {
  final BackgroundJobRecord job;
  final AppTracePalette palette;
  final VoidCallback onTap;

  const BackgroundJobRow({
    super.key,
    required this.job,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final detail = [
      job.source,
      'retries: ${job.retryCount}',
      '${job.logs.length} logs',
      if (job.lastError != null) job.lastError!,
    ].join(' • ');
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '[${job.status.label}] ${job.name}',
              style: TextStyle(fontSize: 13, color: p.onSurface),
            ),
            Text(
              detail,
              style: TextStyle(
                fontSize: 11,
                color: job.lastError != null ? p.error : p.onSurfaceVariant,
              ),
            ),
            Text(
              ToolsStrings.openWorkerDetails,
              style: TextStyle(fontSize: 11, color: p.primary),
            ),
          ],
        ),
      ),
    );
  }
}

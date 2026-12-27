import 'package:flutter/material.dart';

import '../../core/ui/apptrace_core_ui.dart' hide AppTraceFormat;
import '../../domain/format/app_trace_format.dart';
import 'leak_report.dart';
import 'leaks_strings.dart';

class LeakReportRow extends StatelessWidget {
  final LeakReport report;
  final AppTracePalette palette;
  final LeaksStrings strings;
  final VoidCallback onCopy;

  const LeakReportRow({
    super.key,
    required this.report,
    required this.palette,
    required this.strings,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTraceTokens.gutterLg,
            vertical: AppTraceTokens.gutterMd,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppTraceTokens.gutterXs,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        right: AppTraceTokens.gutterSm,
                      ),
                      child: Text(
                        report.simpleName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: p.error,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    strings.retained,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: p.error,
                    ),
                  ),
                ],
              ),
              Text(
                report.className,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: p.onSurfaceVariant,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        right: AppTraceTokens.gutterSm,
                      ),
                      child: Text(
                        '${report.reason} · ${AppTraceFormat.time(report.detectedAtMillis)} · ${strings.heapDetail(report.heapUsedMb)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: p.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: onCopy,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTraceTokens.gutterSm,
                        vertical: AppTraceTokens.gutterXs,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.content_copy_rounded,
                          size: 14,
                          color: p.primary,
                        ),
                        const SizedBox(width: AppTraceTokens.gutterXs),
                        Text(
                          strings.copy,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: p.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Divider(
          height: 1,
          thickness: 1,
          color: p.outlineVariant.withValues(alpha: 0.6),
        ),
      ],
    );
  }
}

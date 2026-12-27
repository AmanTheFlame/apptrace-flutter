import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/ui/theme/apptrace_theme.dart';
import 'package:apptrace_flutter/src/core/ui/widgets/common_status_bottom_sheet.dart';

import '../devtools_strings.dart';
import 'background_job_detail_sheet.dart';
import 'background_job_row.dart';
import 'background_jobs_registry.dart';
import 'device_tools_notifier.dart';
import 'tools_section_card.dart';

class BackgroundJobsSection extends ConsumerStatefulWidget {
  final AppTracePalette palette;
  final DevtoolsStrings strings;

  const BackgroundJobsSection({
    super.key,
    required this.palette,
    required this.strings,
  });

  @override
  ConsumerState<BackgroundJobsSection> createState() => _BackgroundJobsSectionState();
}

class _BackgroundJobsSectionState extends ConsumerState<BackgroundJobsSection> {
  Future<void> _confirmClear() async {
    final s = widget.strings;
    final confirmed = await showDeleteConfirmBottomSheet(
      context,
      title: s.clearBackgroundJobsTitle,
      message: s.clearBackgroundJobsMessage,
      palette: widget.palette,
      confirmLabel: s.core.actionClear,
    );
    if (confirmed == true && mounted) {
      ref.read(deviceToolsProvider.notifier).clearBackgroundJobs();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = widget.strings;
    return ToolsSectionCard(
      title: s.backgroundJobsTitle,
      palette: p,
      child: ValueListenableBuilder<List<BackgroundJobRecord>>(
        valueListenable: BackgroundJobsRegistry.notifier,
        builder: (context, jobs, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  OutlinedButton(
                    onPressed: () => setState(() {}),
                    child: Text(s.refresh),
                  ),
                  if (jobs.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: _confirmClear,
                      child: Text(s.core.actionClear),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              if (jobs.isEmpty)
                Text(
                  s.backgroundJobsEmpty,
                  style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
                )
              else
                for (final job in jobs)
                  BackgroundJobRow(
                    job: job,
                    palette: p,
                    strings: s,
                    onTap: () => showBackgroundJobDetailSheet(
                      context,
                      job: job,
                      palette: p,
                      strings: s,
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

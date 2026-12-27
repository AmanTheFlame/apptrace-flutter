import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import 'package:apptrace_flutter/src/core/ui/theme/apptrace_theme.dart';
import 'package:apptrace_flutter/src/core/ui/widgets/common_bottom_sheet.dart';
import 'package:apptrace_flutter/src/core/ui/widgets/common_status_bottom_sheet.dart';
import 'package:apptrace_flutter/src/data/apptrace_data.dart';

import '../widget_rebuild_tracker.dart';
import '../devtools_strings.dart';
import 'background_jobs_registry.dart';
import 'bug_snapshot_builder.dart';
import 'device_info_collector.dart';
import 'device_tools_notifier.dart';
import 'tools_section_card.dart';
import 'tools_snackbar.dart';

class QuickAppActionsSection extends ConsumerWidget {
  final AppTracePalette palette;
  final DevtoolsStrings strings;

  const QuickAppActionsSection({
    super.key,
    required this.palette,
    required this.strings,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = palette;
    final s = strings;
    return ToolsSectionCard(
      title: s.quickActionsTitle,
      palette: p,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton(
            onPressed: () => _showAppInfo(context),
            child: Text(s.appInfo),
          ),
          OutlinedButton(
            onPressed: () => _clearCache(context, ref),
            child: Text(s.clearCache),
          ),
          OutlinedButton(
            onPressed: () => _shareBugSnapshot(context, ref),
            child: Text(s.bugSnapshot),
          ),
          OutlinedButton(
            onPressed: () => _restart(context),
            child: Text(s.restartApp),
          ),
        ],
      ),
    );
  }

  void _showAppInfo(BuildContext context) {
    final report = DeviceInfoCollector.collect(context).toReportText();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CommonBottomSheet(
        title: strings.appInfo,
        palette: palette,
        child: SelectableText(
          report,
          style: TextStyle(fontSize: 12, color: palette.onSurface),
        ),
      ),
    );
  }

  Future<void> _clearCache(BuildContext context, WidgetRef ref) async {
    final confirmed = await showCommonWarningBottomSheet(
      context,
      title: strings.clearCacheTitle,
      message: strings.clearCacheMessage,
      palette: palette,
      primaryLabel: strings.clearCache,
      secondaryLabel: strings.core.actionCancel,
      useErrorButtonColor: true,
    );
    if (confirmed != true || !context.mounted) return;
    final deleted = await ref.read(deviceToolsProvider.notifier).clearCache();
    if (!context.mounted) return;
    showToolsMessage(context, strings.clearCacheResult(deleted));
  }

  Future<void> _shareBugSnapshot(BuildContext context, WidgetRef ref) async {
    final logs = ref.read(networkLogsProvider).valueOrNull ??
        ref.read(networkLogRepositoryProvider).logs;
    final events = ref.read(traceEventsProvider).valueOrNull ??
        ref.read(traceEventRepositoryProvider).events;
    final markdown = BugSnapshotBuilder.buildMarkdown(
      deviceInfo: DeviceInfoCollector.collect(context).toMap(),
      logs: logs,
      events: events,
      rebuilds: WidgetRebuildTracker.entries,
      jobs: BackgroundJobsRegistry.jobs,
    );
    final file = XFile.fromData(
      Uint8List.fromList(utf8.encode(markdown)),
      name: bugSnapshotFileName,
      mimeType: 'text/markdown',
    );
    await SharePlus.instance.share(
      ShareParams(files: [file], subject: strings.bugSnapshotSubject),
    );
  }

  Future<void> _restart(BuildContext context) async {
    final confirmed = await showCommonWarningBottomSheet(
      context,
      title: strings.restartTitle,
      message: strings.restartMessage,
      palette: palette,
      primaryLabel: strings.restart,
      secondaryLabel: strings.core.actionCancel,
      useErrorButtonColor: false,
    );
    if (confirmed != true || !context.mounted) return;
    // Flutter cannot kill and relaunch the process, so this returns to the app's first route.
    Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
  }
}

const String bugSnapshotFileName = 'apptrace-bug-snapshot.md';

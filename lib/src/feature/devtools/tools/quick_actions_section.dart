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
import 'background_jobs_registry.dart';
import 'bug_snapshot_builder.dart';
import 'device_info_collector.dart';
import 'device_tools_notifier.dart';
import 'tools_section_card.dart';
import 'tools_snackbar.dart';
import 'tools_strings.dart';

class QuickAppActionsSection extends ConsumerWidget {
  final AppTracePalette palette;

  const QuickAppActionsSection({super.key, required this.palette});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = palette;
    return ToolsSectionCard(
      title: ToolsStrings.quickActionsTitle,
      palette: p,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton(
            onPressed: () => _showAppInfo(context),
            child: const Text(ToolsStrings.appInfo),
          ),
          OutlinedButton(
            onPressed: () => _clearCache(context, ref),
            child: const Text(ToolsStrings.clearCache),
          ),
          OutlinedButton(
            onPressed: () => _shareBugSnapshot(context, ref),
            child: const Text(ToolsStrings.bugSnapshot),
          ),
          OutlinedButton(
            onPressed: () => _restart(context),
            child: const Text(ToolsStrings.restartApp),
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
        title: ToolsStrings.appInfo,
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
      title: ToolsStrings.clearCacheTitle,
      message: ToolsStrings.clearCacheMessage,
      palette: palette,
      primaryLabel: ToolsStrings.clearCache,
      secondaryLabel: ToolsStrings.cancel,
      useErrorButtonColor: true,
    );
    if (confirmed != true || !context.mounted) return;
    final deleted = await ref.read(deviceToolsProvider.notifier).clearCache();
    if (!context.mounted) return;
    showToolsMessage(context, ToolsStrings.clearCacheResult(deleted));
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
      name: ToolsStrings.bugSnapshotFileName,
      mimeType: 'text/markdown',
    );
    await SharePlus.instance.share(
      ShareParams(files: [file], subject: ToolsStrings.bugSnapshotSubject),
    );
  }

  Future<void> _restart(BuildContext context) async {
    final confirmed = await showCommonWarningBottomSheet(
      context,
      title: ToolsStrings.restartTitle,
      message: ToolsStrings.restartMessage,
      palette: palette,
      primaryLabel: ToolsStrings.restart,
      secondaryLabel: ToolsStrings.cancel,
      useErrorButtonColor: false,
    );
    if (confirmed != true || !context.mounted) return;
    // Flutter cannot kill and relaunch the process, so this returns to the app's first route.
    Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
  }
}

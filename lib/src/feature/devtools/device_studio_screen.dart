import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

import 'app_file_browser.dart';
import 'background_jobs_registry.dart';
import 'bug_snapshot_builder.dart';
import 'feature_flag_registry.dart';
import 'layout_inspector_helper.dart';
import 'widget_rebuild_tracker.dart';

/// On-device **Device Studio** screen matching AppTraceCore Android's optional
/// `Logcat`, `Profiler`, and `Memory Leaks` studio tools in pure Flutter.
class AppTraceDeviceStudioScreen extends StatefulWidget {
  final AppTracePalette palette;

  const AppTraceDeviceStudioScreen({super.key, required this.palette});

  /// Convenience helper to open Device Studio onto the nearest [Navigator].
  static Future<void> open(BuildContext context, AppTracePalette palette) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AppTraceDeviceStudioScreen(palette: palette),
      ),
    );
  }

  @override
  State<AppTraceDeviceStudioScreen> createState() =>
      _AppTraceDeviceStudioScreenState();
}

class _AppTraceDeviceStudioScreenState
    extends State<AppTraceDeviceStudioScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _flagKeyController = TextEditingController();
  final TextEditingController _flagValueController = TextEditingController();
  int _activeTab = 0;
  String _query = '';
  String _levelFilter = 'ALL';
  String? _layoutTreeText;
  String? _filePreviewTitle;
  String? _filePreviewBody;

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    _flagKeyController.dispose();
    _flagValueController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    setState(() => _activeTab = index);
    _pageController.animateToPage(
      index,
      duration: AppTraceTokens.surfaceEnter,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final logs = AppTraceCore.logs;
    final events = AppTraceCore.events;
    const tabs = ['Logs', 'Profiler', 'Leaks', 'Rebuilds', 'Tools'];

    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.surface,
        foregroundColor: p.onSurface,
        elevation: 0,
        title: Text(
          'Device Studio',
          style: AppTraceTokens.titleLg(p.onSurface),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: Row(
            children: [
              for (var i = 0; i < tabs.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => _selectTab(i),
                    child: Container(
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: _activeTab == i
                                ? p.primary
                                : p.outlineVariant.withValues(alpha: 0.4),
                            width: _activeTab == i ? 2.5 : 1,
                          ),
                        ),
                      ),
                      child: Text(
                        tabs[i],
                        style: AppTraceTokens.labelMd(
                          _activeTab == i ? p.primary : p.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) => setState(() => _activeTab = index),
        children: [
          _buildLogsTab(p, logs, events),
          _buildProfilerTab(p, logs, events),
          _buildLeaksTab(p, events),
          _buildRebuildsTab(p),
          _buildToolsTab(p, logs, events),
        ],
      ),
    );
  }

  Widget _buildLogsTab(
    AppTracePalette p,
    List<NetworkLog> logs,
    List<TraceEvent> events,
  ) {
    final entries = <({DateTime time, String level, String text})>[
      for (final l in logs)
        (
          time: l.requestTime,
          level: l.isError ? 'E' : 'I',
          text:
              '[${l.statusCode ?? (l.error != null ? 'ERR' : '...')}] '
              '${l.method} ${l.url} (${AppTraceFormat.duration(l.durationMs)})',
        ),
      for (final e in events)
        (
          time: e.timestamp,
          level: e.type == TraceEventType.crash
              ? 'E'
              : e.type == TraceEventType.anr
              ? 'W'
              : 'D',
          text: '[${e.badgeLabel}] ${e.title}'
              '${e.subtitle.isNotEmpty ? ' — ${e.subtitle}' : ''}',
        ),
    ]..sort((a, b) => b.time.compareTo(a.time));

    final q = _query.trim().toLowerCase();
    final filtered = entries
        .where((e) {
          if (_levelFilter != 'ALL' && e.level != _levelFilter) return false;
          if (q.isEmpty) return true;
          return e.text.toLowerCase().contains(q);
        })
        .toList(growable: false);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            children: [
              Row(
                children: [
                  for (final lvl in const ['ALL', 'D', 'I', 'W', 'E']) ...[
                    if (lvl != 'ALL') const SizedBox(width: 6),
                    InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => setState(() => _levelFilter = lvl),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _levelFilter == lvl ? p.primary : p.surface,
                          borderRadius: BorderRadius.circular(999),
                          border: _levelFilter == lvl
                              ? null
                              : Border.all(color: p.outlineVariant),
                        ),
                        child: Text(
                          lvl,
                          style: AppTraceTokens.labelXs(
                            _levelFilter == lvl
                                ? p.onPrimary
                                : p.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.copy, size: 18, color: p.primary),
                    onPressed: filtered.isEmpty
                        ? null
                        : () {
                            final text = filtered
                                .map(
                                  (e) =>
                                      '${AppTraceFormat.time(e.time)} ${e.level}/AppTraceCore: ${e.text}',
                                )
                                .join('\n');
                            Clipboard.setData(ClipboardData(text: text));
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                const SnackBar(
                                  content: Text('Logs copied to clipboard'),
                                  duration: Duration(seconds: 2),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                          },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v),
                style: AppTraceTokens.bodyMd(p.onSurface),
                decoration: InputDecoration(
                  hintText: 'Filter console / logcat...',
                  hintStyle: AppTraceTokens.bodyMd(p.onSurfaceVariant),
                  prefixIcon: Icon(
                    Icons.search,
                    size: 18,
                    color: p.onSurfaceVariant,
                  ),
                  filled: true,
                  fillColor: p.surface,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppTraceTokens.radiusMd,
                    ),
                    borderSide: BorderSide(color: p.outlineVariant),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    'No log entries match current filter.',
                    style: AppTraceTokens.bodySm(p.onSurfaceVariant),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    final e = filtered[index];
                    final tone = e.level == 'E'
                        ? AppTraceTone.error
                        : e.level == 'W'
                        ? AppTraceTone.warning
                        : e.level == 'I'
                        ? AppTraceTone.info
                        : AppTraceTone.success;
                    return Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: p.toneBg(tone),
                        borderRadius: BorderRadius.circular(
                          AppTraceTokens.radiusSm,
                        ),
                        border: Border.all(
                          color: p.toneFg(tone).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppTraceToneBadge(
                            label: e.level,
                            tone: tone,
                            palette: p,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.text,
                                  style: AppTraceTokens.monoSm(p.onSurface),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  AppTraceFormat.time(e.time),
                                  style: AppTraceTokens.labelXs(
                                    p.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildProfilerTab(
    AppTracePalette p,
    List<NetworkLog> logs,
    List<TraceEvent> events,
  ) {
    final completed = logs.where((l) => l.durationMs != null).toList();
    final avgMs = completed.isEmpty
        ? 0
        : (completed.map((l) => l.durationMs!).reduce((a, b) => a + b) /
                  completed.length)
              .round();
    final totalBytes = logs.fold<int>(
      0,
      (sum, l) => sum + (l.requestSize ?? 0) + (l.responseSize ?? 0),
    );
    final errorCount = logs.where((l) => l.isError).length;
    final crashCount = events
        .where((e) => e.type == TraceEventType.crash)
        .length;
    final anrCount = events.where((e) => e.type == TraceEventType.anr).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _metricGrid(p, [
          ('API Calls', '${logs.length}', AppTraceTone.info),
          ('Avg Latency', '$avgMs ms', AppTraceTone.success),
          ('Traffic', AppTraceFormat.bytes(totalBytes), AppTraceTone.info),
          (
            'Errors',
            '$errorCount',
            errorCount > 0 ? AppTraceTone.error : AppTraceTone.success,
          ),
          (
            'Crashes',
            '$crashCount',
            crashCount > 0 ? AppTraceTone.error : AppTraceTone.success,
          ),
          (
            'ANR Stalls',
            '$anrCount',
            anrCount > 0 ? AppTraceTone.warning : AppTraceTone.success,
          ),
        ]),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
            border: Border.all(color: p.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Session Buffer Limits',
                style: AppTraceTokens.titleMd(p.onSurface),
              ),
              const SizedBox(height: 8),
              Text(
                'Max logs: ${AppTraceCore.instance.config.maxLogs} · '
                'Max body: ${AppTraceFormat.bytes(AppTraceCore.instance.config.maxBodyLength)} · '
                'ANR threshold: ${AppTraceCore.instance.settingsRepository.current.anrThresholdMs} ms',
                style: AppTraceTokens.bodySm(p.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLeaksTab(AppTracePalette p, List<TraceEvent> events) {
    final alerts = events
        .where(
          (e) =>
              e.type == TraceEventType.crash ||
              e.type == TraceEventType.anr ||
              e.meta.toLowerCase().contains('leak'),
        )
        .toList(growable: false);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
            border: Border.all(color: p.outlineVariant),
          ),
          child: Row(
            children: [
              Icon(
                alerts.isEmpty
                    ? Icons.verified_outlined
                    : Icons.warning_amber_rounded,
                color: alerts.isEmpty ? p.success : p.warning,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alerts.isEmpty
                          ? 'No memory leaks or stalls detected'
                          : '${alerts.length} alert(s) to investigate',
                      style: AppTraceTokens.titleMd(p.onSurface),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Report custom leak events with AppTraceCore.logEvent(..., meta: "Leak").',
                      style: AppTraceTokens.bodySm(p.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        for (final ev in alerts) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.toneBg(
                ev.type == TraceEventType.crash
                    ? AppTraceTone.error
                    : AppTraceTone.warning,
              ),
              borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
              border: Border.all(color: p.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ev.title, style: AppTraceTokens.monoMd(p.onSurface)),
                if (ev.subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    ev.subtitle,
                    style: AppTraceTokens.bodySm(p.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _buildRebuildsTab(AppTracePalette p) {
    return ValueListenableBuilder<List<WidgetRebuildEntry>>(
      valueListenable: WidgetRebuildTracker.notifier,
      builder: (context, entries, _) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Widget Rebuild Tracker',
                    style: AppTraceTokens.titleMd(p.onSurface),
                  ),
                ),
                TextButton(
                  onPressed: entries.isEmpty
                      ? null
                      : () => WidgetRebuildTracker.clear(),
                  child: Text(
                    'Clear',
                    style: AppTraceTokens.labelMd(
                      entries.isEmpty ? p.onSurfaceVariant : p.error,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Wrap any widget with AppTraceRebuildMonitor(name: "...", child: ...) or call WidgetRebuildTracker.record("MyWidget").',
              style: AppTraceTokens.bodySm(p.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            if (entries.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Text(
                    'No widget rebuilds recorded yet.',
                    style: AppTraceTokens.bodySm(p.onSurfaceVariant),
                  ),
                ),
              )
            else
              for (final entry in entries) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(
                      AppTraceTokens.radiusMd,
                    ),
                    border: Border.all(color: p.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.name,
                              style: AppTraceTokens.monoMd(p.onSurface),
                            ),
                            if (entry.tag.isNotEmpty)
                              Text(
                                entry.tag,
                                style: AppTraceTokens.bodySm(
                                  p.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                      AppTraceToneBadge(
                        label: '${entry.count}x',
                        tone: entry.count >= 10
                            ? AppTraceTone.warning
                            : AppTraceTone.info,
                        palette: p,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
          ],
        );
      },
    );
  }

  Widget _buildToolsTab(
    AppTracePalette p,
    List<NetworkLog> logs,
    List<TraceEvent> events,
  ) {
    final mq = MediaQuery.of(context);
    final deviceInfo = <String, String>{
      'Platform': Theme.of(context).platform.name,
      'Screen':
          '${mq.size.width.round()}x${mq.size.height.round()}dp (${mq.devicePixelRatio.toStringAsFixed(1)}x)',
      'Theme': mq.platformBrightness.name,
      'Text Scale': mq.textScaler.scale(1.0).toStringAsFixed(2),
    };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
            border: Border.all(color: p.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'DEVICE & BUG SNAPSHOT',
                    style: AppTraceTokens.labelXs(p.onSurfaceVariant),
                  ),
                  TextButton(
                    onPressed: () {
                      final md = BugSnapshotBuilder.buildMarkdown(
                        deviceInfo: deviceInfo,
                        logs: logs,
                        events: events,
                        rebuilds: WidgetRebuildTracker.entries,
                        jobs: BackgroundJobsRegistry.jobs,
                      );
                      Clipboard.setData(ClipboardData(text: md));
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text('Bug snapshot copied to clipboard'),
                            duration: Duration(seconds: 2),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                    },
                    child: Text(
                      'Copy Report',
                      style: AppTraceTokens.labelMd(p.primary),
                    ),
                  ),
                ],
              ),
              for (final entry in deviceInfo.entries) ...[
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      entry.key,
                      style: AppTraceTokens.bodySm(p.onSurfaceVariant),
                    ),
                    Text(
                      entry.value,
                      style: AppTraceTokens.monoSm(p.onSurface),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        ValueListenableBuilder<List<FeatureFlagEntry>>(
          valueListenable: FeatureFlagRegistry.notifier,
          builder: (context, flags, _) {
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
                border: Border.all(color: p.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FEATURE FLAGS (${flags.length})',
                    style: AppTraceTokens.labelXs(p.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  if (flags.isEmpty)
                    Text(
                      'Register flags with FeatureFlagRegistry.registerBoolean(...).',
                      style: AppTraceTokens.bodySm(p.onSurfaceVariant),
                    )
                  else
                    for (final flag in flags)
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              flag.key,
                              style: AppTraceTokens.monoSm(p.onSurface),
                            ),
                          ),
                          if (flag.isBoolean)
                            Switch(
                              value:
                                  flag.effectiveValue.toLowerCase() == 'true',
                              onChanged: (v) => FeatureFlagRegistry.setOverride(
                                flag.key,
                                v.toString(),
                              ),
                            )
                          else ...[
                            Text(
                              flag.effectiveValue,
                              style: AppTraceTokens.monoSm(p.primary),
                            ),
                            if (flag.isOverridden)
                              TextButton(
                                onPressed: () =>
                                    FeatureFlagRegistry.clearOverride(flag.key),
                                child: Text(
                                  'Reset',
                                  style: AppTraceTokens.labelXs(p.error),
                                ),
                              ),
                          ],
                        ],
                      ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _flagKeyController,
                          onChanged: (_) => setState(() {}),
                          style: AppTraceTokens.monoSm(p.onSurface),
                          decoration: InputDecoration(
                            hintText: 'flag_key',
                            isDense: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _flagValueController,
                          style: AppTraceTokens.monoSm(p.onSurface),
                          decoration: InputDecoration(
                            hintText: 'true / value',
                            isDense: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _flagKeyController.text.trim().isEmpty
                          ? null
                          : () {
                              final k = _flagKeyController.text.trim();
                              final v = _flagValueController.text.trim();
                              FeatureFlagRegistry.setOverride(
                                k,
                                v.isEmpty ? 'true' : v,
                              );
                              _flagKeyController.clear();
                              _flagValueController.clear();
                              setState(() {});
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: p.primary,
                        foregroundColor: p.onPrimary,
                        disabledBackgroundColor: p.surfaceContainerLow,
                      ),
                      child: const Text('Apply Override'),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        ValueListenableBuilder<List<BackgroundJobRecord>>(
          valueListenable: BackgroundJobsRegistry.notifier,
          builder: (context, jobs, _) {
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
                border: Border.all(color: p.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'BACKGROUND JOBS (${jobs.length})',
                        style: AppTraceTokens.labelXs(p.onSurfaceVariant),
                      ),
                      if (jobs.isNotEmpty)
                        TextButton(
                          onPressed: BackgroundJobsRegistry.clear,
                          child: Text(
                            'Clear',
                            style: AppTraceTokens.labelXs(p.error),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (jobs.isEmpty)
                    Text(
                      'Forward jobs with BackgroundJobsRegistry.record(...).',
                      style: AppTraceTokens.bodySm(p.onSurfaceVariant),
                    )
                  else
                    for (final job in jobs)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          '[${job.status.label}] ${job.name} (retries: ${job.retryCount})',
                          style: AppTraceTokens.monoSm(p.onSurface),
                        ),
                      ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
            border: Border.all(color: p.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'LAYOUT HIERARCHY SNAPSHOT',
                style: AppTraceTokens.labelXs(p.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        final nodes = LayoutInspectorHelper.captureTree(context);
                        setState(() {
                          _layoutTreeText = nodes.isEmpty
                              ? 'No active widget tree'
                              : LayoutInspectorHelper.formatTree(nodes);
                        });
                      },
                      child: const Text('Capture Tree'),
                    ),
                  ),
                  if (_layoutTreeText != null) ...[
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: _layoutTreeText!));
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            const SnackBar(
                              content: Text('Layout tree copied'),
                              duration: Duration(seconds: 2),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                      },
                      child: Text(
                        'Copy',
                        style: AppTraceTokens.labelMd(p.primary),
                      ),
                    ),
                  ],
                ],
              ),
              if (_layoutTreeText != null) ...[
                const SizedBox(height: 8),
                SelectableText(
                  _layoutTreeText!,
                  style: AppTraceTokens.monoSm(p.onSurface),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Builder(
          builder: (context) {
            final entries = AppFileBrowser.listEntries(Directory.systemTemp);
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
                border: Border.all(color: p.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FILE & CACHE BROWSER (${entries.length})',
                    style: AppTraceTokens.labelXs(p.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  if (entries.isEmpty)
                    Text(
                      'Empty cache directory',
                      style: AppTraceTokens.bodySm(p.onSurfaceVariant),
                    )
                  else
                    for (final entry in entries.take(20))
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: entry.isDirectory
                                  ? null
                                  : () => setState(() {
                                      _filePreviewTitle = entry.name;
                                      _filePreviewBody =
                                          AppFileBrowser.readPreview(
                                            File(entry.path),
                                          );
                                    }),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Text(
                                  '${entry.isDirectory ? '📁' : '📄'} ${entry.name}'
                                  '${entry.isDirectory ? '' : ' (${AppFileBrowser.formatSize(entry.sizeBytes)})'}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTraceTokens.monoSm(p.onSurface),
                                ),
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              if (AppFileBrowser.deleteEntry(entry.path)) {
                                setState(() {
                                  if (_filePreviewTitle == entry.name) {
                                    _filePreviewTitle = null;
                                    _filePreviewBody = null;
                                  }
                                });
                              }
                            },
                            child: Text(
                              'Delete',
                              style: AppTraceTokens.labelXs(p.error),
                            ),
                          ),
                        ],
                      ),
                  if (_filePreviewTitle != null &&
                      _filePreviewBody != null) ...[
                    Divider(color: p.outlineVariant.withValues(alpha: 0.6)),
                    Text(
                      'Preview: $_filePreviewTitle',
                      style: AppTraceTokens.labelXs(p.primary),
                    ),
                    const SizedBox(height: 4),
                    SelectableText(
                      _filePreviewBody!,
                      style: AppTraceTokens.monoSm(p.onSurface),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _metricGrid(
    AppTracePalette p,
    List<(String, String, AppTraceTone)> items,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (label, value, tone) in items)
          SizedBox(
            width: 110,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.toneBg(tone),
                borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
                border: Border.all(
                  color: p.toneFg(tone).withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTraceTokens.labelXs(p.toneFg(tone))),
                  const SizedBox(height: 4),
                  Text(value, style: AppTraceTokens.headlineMd(p.onSurface)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

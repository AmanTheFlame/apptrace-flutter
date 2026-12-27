import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ui/apptrace_core_ui.dart';
import '../../data/di/apptrace_providers.dart';
import 'profiler_metric_card.dart';
import 'profiler_notifier.dart';
import 'profiler_strings.dart';

/// Profiler tab. Samples frame timings while mounted. Profiler has no search or
/// clear support in Android, so [searchVisible] and [clearTrigger] are accepted
/// for host compatibility and do not change behavior.
class ProfilerTab extends ConsumerStatefulWidget {
  final AppTracePalette palette;
  final bool searchVisible;
  final int clearTrigger;

  const ProfilerTab({
    super.key,
    required this.palette,
    required this.searchVisible,
    required this.clearTrigger,
  });

  @override
  ConsumerState<ProfilerTab> createState() => _ProfilerTabState();
}

class _ProfilerTabState extends ConsumerState<ProfilerTab> {
  late final ProfilerNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = ref.read(profilerNotifierProvider.notifier)..start();
  }

  @override
  void dispose() {
    _notifier.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final state = ref.watch(profilerNotifierProvider);
    final s = ProfilerStrings.of(
      ref.watch(appTraceSettingsProvider.select((settings) => settings.language)),
    );
    final fpsColor = state.fps >= 50
        ? p.success
        : state.fps >= 30
        ? p.warning
        : p.error;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            ProfilerMetricCard(
              label: s.frameRateLabel,
              value: s.fpsValue(state.fps),
              subtitle: s.slowFramesSubtitle(state.droppedFrames),
              valueColor: fpsColor,
              palette: p,
            ),
            // Heap and thread metrics have no Flutter/Dart equivalent, so they show a placeholder.
            ProfilerMetricCard(
              label: s.jvmHeapLabel,
              value: ProfilerStrings.unavailableValue,
              subtitle: s.jvmHeapSubtitle,
              valueColor: p.primary,
              palette: p,
            ),
            ProfilerMetricCard(
              label: s.nativeHeapLabel,
              value: ProfilerStrings.unavailableValue,
              subtitle: s.nativeHeapSubtitle,
              valueColor: p.onSurface,
              palette: p,
            ),
            ProfilerMetricCard(
              label: s.threadsLabel,
              value: ProfilerStrings.unavailableValue,
              subtitle: s.threadsSubtitle,
              valueColor: p.onSurface,
              palette: p,
            ),
            Divider(
              height: 1,
              thickness: 1,
              color: p.outlineVariant.withValues(alpha: 0.6),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _notifier.resetJank,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                ),
                child: Text(
                  s.resetJank,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: p.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

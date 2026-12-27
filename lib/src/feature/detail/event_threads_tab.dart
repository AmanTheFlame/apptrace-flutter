import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_panel.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';
import 'package:apptrace_flutter/src/feature/detail/event_mono_block.dart';

/// Threads tab for crash and ANR traces. Only the thread that produced the
/// event is captured on Flutter, so it is shown as the main thread with its
/// stack; other threads display a clear "not captured" message.
class EventThreadsTab extends ConsumerWidget {
  final TraceEvent event;
  final AppTracePalette palette;

  const EventThreadsTab({
    super.key,
    required this.event,
    required this.palette,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = DetailStrings.of(ref.watch(appTraceSettingsProvider).language);
    final p = palette;
    final isAnr = event.type == TraceEventType.anr;
    final stack = (event.stackTrace ?? '').trim();
    final stateLabel = isAnr ? s.threadStateBlocked : '—';

    return ListView(
      padding: const EdgeInsets.all(AppTraceTokens.gutterLg),
      children: [
        Text(
          s.threadDumpHeader('main'),
          style: AppTraceTokens.labelXs(p.onSurfaceVariant),
        ),
        const SizedBox(height: AppTraceTokens.gutterSm),
        DetailPanel(
          palette: p,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'main',
                      style: AppTraceTokens.titleMd(p.onSurface),
                    ),
                  ),
                  Text(
                    stateLabel,
                    style: AppTraceTokens.labelXs(
                      isAnr ? p.error : p.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTraceTokens.gutterSm),
              if (stack.isEmpty)
                Text(
                  '—',
                  style: AppTraceTokens.monoSm(p.onSurfaceVariant),
                )
              else
                EventMonoBlock(text: stack, color: p.onSurface),
            ],
          ),
        ),
        const SizedBox(height: AppTraceTokens.gutterMd),
        Text(
          s.otherThreadsNotCaptured,
          style: AppTraceTokens.bodySm(p.onSurfaceVariant),
        ),
      ],
    );
  }
}

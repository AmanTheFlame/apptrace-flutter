import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_text_helpers.dart';
import 'package:apptrace_flutter/src/feature/detail/event_summary_row.dart';
import 'package:apptrace_flutter/src/feature/detail/event_mono_block.dart';
import 'package:apptrace_flutter/src/feature/detail/logic/event_properties_parser.dart';
import 'package:apptrace_flutter/src/feature/detail/logic/event_stack_frames.dart';

const String _missing = '—';

/// Summary tab for crash, ANR, and custom event traces.
class EventSummaryTab extends ConsumerWidget {
  final TraceEvent event;
  final AppTracePalette palette;

  const EventSummaryTab({
    super.key,
    required this.event,
    required this.palette,
  });

  bool get _isCrashOrAnr =>
      event.type == TraceEventType.crash || event.type == TraceEventType.anr;

  String _typeLabel(DetailStrings s) => switch (event.type) {
    TraceEventType.anr => s.typeAnr,
    TraceEventType.crash => s.typeCrash,
    TraceEventType.event => s.eventLabel,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = DetailStrings.of(ref.watch(appTraceSettingsProvider).language);
    final p = palette;
    final properties = parseEventProperties(event.formattedDetails);
    final frames = topAppStackFrames(event.stackTrace);
    final blocked = event.blockedMs;
    final timestamp = formatMockupTimestamp(event.timestamp);
    final typeColor = _isCrashOrAnr ? p.error : p.onSurface;
    final detailText = AppTraceTokens.bodyMd(p.onSurfaceVariant);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTraceTokens.gutterLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EventSummaryRow(
                label: s.typeLabel,
                value: _typeLabel(s),
                palette: p,
                valueStyle: AppTraceTokens.titleMd(typeColor),
              ),
              const SizedBox(height: AppTraceTokens.gutterSm),
              EventSummaryRow(
                label: _isCrashOrAnr ? s.reasonLabel : s.eventLabel,
                value: event.title,
                palette: p,
                valueStyle: detailText,
              ),
              if (event.subtitle.isNotEmpty) ...[
                const SizedBox(height: AppTraceTokens.gutterSm),
                EventSummaryRow(
                  label: _isCrashOrAnr ? s.screenLabel : s.messageLabel,
                  value: event.subtitle,
                  palette: p,
                  valueStyle: AppTraceTokens.monoSm(p.onSurfaceVariant),
                ),
              ],
              if (event.meta.isNotEmpty) ...[
                const SizedBox(height: AppTraceTokens.gutterSm),
                EventSummaryRow(
                  label: _isCrashOrAnr ? s.threadLabel : s.sourceLabel,
                  value: event.meta,
                  palette: p,
                  valueStyle: detailText,
                ),
              ],
              if (blocked != null) ...[
                const SizedBox(height: AppTraceTokens.gutterSm),
                EventSummaryRow(
                  label: s.blockedForLabel,
                  value: '${groupDigits(blocked)} ms',
                  palette: p,
                  valueStyle: detailText,
                  topPadding: AppTraceTokens.gutterSm,
                ),
                if (event.type == TraceEventType.anr) ...[
                  const SizedBox(height: AppTraceTokens.gutterSm),
                  EventSummaryRow(
                    label: s.droppedFramesLabel,
                    value: _missing,
                    palette: p,
                    valueStyle: detailText,
                  ),
                ],
              ],
              const SizedBox(height: AppTraceTokens.gutterSm),
              EventSummaryRow(
                label: s.timestamp,
                value: timestamp,
                palette: p,
                valueStyle: detailText,
              ),
              if (_isCrashOrAnr) ...[
                const SizedBox(height: AppTraceTokens.gutterSm),
                EventSummaryRow(
                  label: s.appVersionLabel,
                  value: _missing,
                  palette: p,
                  valueStyle: detailText,
                ),
                const SizedBox(height: AppTraceTokens.gutterSm),
                EventSummaryRow(
                  label: s.deviceOsLabel,
                  value: _missing,
                  palette: p,
                  valueStyle: detailText,
                ),
                const SizedBox(height: AppTraceTokens.gutterSm),
                EventSummaryRow(
                  label: s.memoryLabel,
                  value: _missing,
                  palette: p,
                  valueStyle: detailText,
                ),
              ],
            ],
          ),
          if (properties.isNotEmpty)
            _SummarySection(
              title: s.tabProperties,
              palette: p,
              children: [
                for (final (key, value) in properties)
                  EventSummaryRow(
                    label: key,
                    value: value,
                    palette: p,
                    valueStyle: AppTraceTokens.monoSm(p.onSurfaceVariant),
                  ),
              ],
            )
          else if (frames.isNotEmpty)
            _SummarySection(
              title: s.topBlockingFrame,
              palette: p,
              children: [
                EventMonoBlock(
                  text: frames.join('\n'),
                  color: p.error,
                ),
              ],
            )
          else
            CommonEmptyState(
              icon: Icons.list_alt,
              title: s.tabProperties,
              palette: p,
            ),
        ],
      ),
    );
  }
}

/// Divider-topped block used for the summary's secondary sections.
class _SummarySection extends StatelessWidget {
  final String title;
  final AppTracePalette palette;
  final List<Widget> children;

  const _SummarySection({
    required this.title,
    required this.palette,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: AppTraceTokens.gutterLg),
      padding: const EdgeInsets.only(top: AppTraceTokens.gutterMd),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: palette.outlineVariant)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: AppTraceTokens.titleMd(palette.onSurface),
          ),
          const SizedBox(height: AppTraceTokens.gutterXs),
          ...children,
        ],
      ),
    );
  }
}


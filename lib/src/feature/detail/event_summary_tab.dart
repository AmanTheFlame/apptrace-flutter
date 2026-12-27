import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_info_row.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_section_card.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';
import 'package:apptrace_flutter/src/feature/detail/logic/event_properties_parser.dart';

/// Summary tab for crash, ANR, and custom event traces.
class EventSummaryTab extends ConsumerWidget {
  final TraceEvent event;
  final AppTracePalette palette;

  const EventSummaryTab({
    super.key,
    required this.event,
    required this.palette,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = DetailStrings.of(ref.watch(appTraceSettingsProvider).language);
    final p = palette;
    final properties = parseEventProperties(event.formattedDetails);
    final blocked = event.blockedMs;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        DetailSectionCard(
          title: s.tabSummary,
          palette: p,
          children: [
            DetailInfoRow(
              label: s.typeLabel,
              value: event.type.name,
              palette: p,
            ),
            DetailInfoRow(
              label: s.timestamp,
              value: AppTraceFormat.time(event.timestamp),
              palette: p,
            ),
            if (event.subtitle.isNotEmpty)
              DetailInfoRow(
                label: s.sourceLabel,
                value: event.subtitle,
                palette: p,
              ),
            if (event.meta.isNotEmpty)
              DetailInfoRow(label: s.eventLabel, value: event.meta, palette: p),
            if (blocked != null)
              DetailInfoRow(label: s.blockedMs(blocked), value: '', palette: p),
          ],
        ),
        const SizedBox(height: 12),
        if (properties.isEmpty)
          CommonEmptyState(
            icon: Icons.list_alt,
            title: s.tabProperties,
            palette: p,
          )
        else
          DetailSectionCard(
            title: s.tabProperties,
            palette: p,
            children: [
              for (final (key, value) in properties)
                DetailInfoRow(label: key, value: value, palette: p),
            ],
          ),
      ],
    );
  }
}

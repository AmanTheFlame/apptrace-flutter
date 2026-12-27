import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/feed/feed_strings.dart';
import 'package:apptrace_flutter/src/feature/feed/mvi/feed_notifier.dart';
import 'package:apptrace_flutter/src/feature/feed/util/feed_grouping.dart';
import 'package:apptrace_flutter/src/feature/feed/widgets/feed_chip.dart';

/// Event source chips shown on the EVENT feed page when several sources exist.
class FeedEventSourceRow extends StatelessWidget {
  final AppTracePalette palette;
  final String allLabel;
  final FeedStrings strings;
  final int totalCount;
  final Map<String, int> counts;
  final String activeSource;
  final ValueChanged<String> onSelect;

  const FeedEventSourceRow({
    super.key,
    required this.palette,
    required this.allLabel,
    required this.strings,
    required this.totalCount,
    required this.counts,
    required this.activeSource,
    required this.onSelect,
  });

  String _sourceName(String key) =>
      key == feedOtherSourceKey ? strings.sourceOther : key;

  @override
  Widget build(BuildContext context) {
    final entries = <MapEntry<String, String>>[
      MapEntry(feedAllSources, '$allLabel ($totalCount)'),
      for (final entry in counts.entries)
        MapEntry(entry.key, '${_sourceName(entry.key)} (${entry.value})'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            FeedChip(
              palette: palette,
              label: entries[i].value,
              selected: activeSource == entries[i].key,
              onTap: () => onSelect(entries[i].key),
            ),
            if (i < entries.length - 1) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

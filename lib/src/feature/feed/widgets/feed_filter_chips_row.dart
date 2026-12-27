import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/feed/widgets/feed_chip.dart';

/// Horizontal row of feed page chips, each with its item count.
class FeedFilterChipsRow extends StatelessWidget {
  final AppTracePalette palette;
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const FeedFilterChipsRow({
    super.key,
    required this.palette,
    required this.labels,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            FeedChip(
              palette: palette,
              label: labels[i],
              selected: selectedIndex == i,
              onTap: () => onSelect(i),
            ),
            if (i < labels.length - 1) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

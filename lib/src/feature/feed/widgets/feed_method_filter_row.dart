import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/feed/widgets/feed_chip.dart';

/// HTTP method filter chips shown on the HTTP feed page.
class FeedMethodFilterRow extends StatelessWidget {
  final AppTracePalette palette;
  final List<String> methods;
  final Map<String, int> counts;
  final String activeMethod;
  final ValueChanged<String> onSelect;

  const FeedMethodFilterRow({
    super.key,
    required this.palette,
    required this.methods,
    required this.counts,
    required this.activeMethod,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < methods.length; i++) ...[
            FeedChip(
              palette: palette,
              label: '${methods[i]} (${counts[methods[i]] ?? 0})',
              selected: activeMethod == methods[i],
              onTap: () => onSelect(methods[i]),
            ),
            if (i < methods.length - 1) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

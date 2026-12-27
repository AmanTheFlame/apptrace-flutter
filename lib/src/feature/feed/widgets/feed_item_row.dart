import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/common/apptrace_core_common.dart';
import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/feed/widgets/feed_event_card.dart';
import 'package:apptrace_flutter/src/feature/feed/widgets/feed_network_card.dart';
import 'package:apptrace_flutter/src/feature/inspector/mvi/inspector_state.dart';

/// Renders one [UnifiedFeedItem] as a tappable, long-press-selectable feed row.
class FeedItemRow extends StatelessWidget {
  final UnifiedFeedItem item;
  final AppTracePalette palette;
  final AppTraceStrings strings;
  final bool compact;
  final bool isSeen;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const FeedItemRow({
    super.key,
    required this.item,
    required this.palette,
    required this.strings,
    required this.compact,
    required this.isSeen,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final card = switch (item) {
      NetworkFeedItem(:final log) => FeedNetworkCard(
        log: log,
        palette: palette,
        strings: strings,
        compact: compact,
        isSeen: isSeen,
        isSelected: isSelected,
      ),
      EventFeedItem(:final event) => FeedEventCard(
        event: event,
        palette: palette,
        compact: compact,
        isSeen: isSeen,
        isSelected: isSelected,
      ),
    };
    return InkWell(onTap: onTap, onLongPress: onLongPress, child: card);
  }
}

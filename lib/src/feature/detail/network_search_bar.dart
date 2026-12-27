import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';

/// Search field with match counter and previous/next controls.
class NetworkSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final AppTracePalette palette;
  final String query;
  final int matchCount;
  final int activeMatchIndex;
  final ValueChanged<String> onChanged;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const NetworkSearchBar({
    super.key,
    required this.controller,
    required this.palette,
    required this.query,
    required this.matchCount,
    required this.activeMatchIndex,
    required this.onChanged,
    required this.onPrevious,
    required this.onNext,
  });

  String get _matchLabel {
    if (query.trim().isEmpty) return '';
    if (matchCount == 0) return DetailStrings.noMatches;
    return DetailStrings.matchCount(activeMatchIndex + 1, matchCount);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: CommonSearchField(
            controller: controller,
            palette: palette,
            placeholder: DetailStrings.searchHint,
            onChanged: onChanged,
            autoFocus: true,
          ),
        ),
        if (_matchLabel.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              _matchLabel,
              style: TextStyle(color: palette.onSurfaceVariant, fontSize: 12),
            ),
          ),
        IconButton(
          tooltip: DetailStrings.previousMatch,
          icon: const Icon(Icons.keyboard_arrow_up),
          onPressed: matchCount > 0 ? onPrevious : null,
        ),
        IconButton(
          tooltip: DetailStrings.nextMatch,
          icon: const Icon(Icons.keyboard_arrow_down),
          onPressed: matchCount > 0 ? onNext : null,
        ),
      ],
    );
  }
}

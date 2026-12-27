import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';

/// Search field with match counter and previous/next controls.
class NetworkSearchBar extends ConsumerWidget {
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

  String _matchLabel(DetailStrings s) {
    if (query.trim().isEmpty) return '';
    if (matchCount == 0) return s.noMatches;
    return s.matchCount(activeMatchIndex + 1, matchCount);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = DetailStrings.of(ref.watch(appTraceSettingsProvider).language);
    final matchLabel = _matchLabel(s);
    return Row(
      children: [
        Expanded(
          child: CommonSearchField(
            controller: controller,
            palette: palette,
            placeholder: s.searchHint,
            onChanged: onChanged,
            autoFocus: true,
          ),
        ),
        if (matchLabel.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              matchLabel,
              style: TextStyle(color: palette.onSurfaceVariant, fontSize: 12),
            ),
          ),
        IconButton(
          tooltip: s.previousMatch,
          icon: const Icon(Icons.keyboard_arrow_up),
          onPressed: matchCount > 0 ? onPrevious : null,
        ),
        IconButton(
          tooltip: s.nextMatch,
          icon: const Icon(Icons.keyboard_arrow_down),
          onPressed: matchCount > 0 ? onNext : null,
        ),
      ],
    );
  }
}

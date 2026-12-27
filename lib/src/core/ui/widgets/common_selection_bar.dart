import 'package:flutter/material.dart';

import '../../common/l10n/apptrace_strings.dart';
import '../theme/apptrace_theme.dart';

/// Port of `apptrace-android`'s `CommonSelectionBar`: selected count on the
/// left, All or Clear toggle and a Delete action on the right.
class CommonSelectionBar extends StatelessWidget {
  final int selectedCount;
  final bool allSelected;
  final AppTracePalette palette;
  final VoidCallback onToggleSelectAll;
  final VoidCallback onDeleteClick;
  final AppTraceStrings? strings;

  const CommonSelectionBar({
    super.key,
    required this.selectedCount,
    required this.allSelected,
    required this.palette,
    required this.onToggleSelectAll,
    required this.onDeleteClick,
    this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final s = strings ?? AppTraceStrings.english;
    final buttonStyle = TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    return ColoredBox(
      color: p.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              s.selectedCount(selectedCount),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: p.primary,
              ),
            ),
            Row(
              children: [
                TextButton(
                  style: buttonStyle,
                  onPressed: onToggleSelectAll,
                  child: Text(
                    allSelected ? s.actionClear : s.actionAll,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: allSelected ? p.onSurfaceVariant : p.primary,
                    ),
                  ),
                ),
                TextButton(
                  style: buttonStyle,
                  onPressed: onDeleteClick,
                  child: Text(
                    s.actionDelete,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: p.error,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../common/l10n/apptrace_strings.dart';
import '../theme/apptrace_theme.dart';

/// Tree/Raw segmented toggle for JSON bodies. Mirrors Android
/// `CommonJsonModeToggle`: outer corners radius 8, 1dp border (primary when
/// selected, otherwise outlineVariant), and 12sp semibold labels.
class CommonJsonModeToggle extends StatelessWidget {
  final AppTracePalette palette;
  final bool isTree;
  final ValueChanged<bool> onChanged;
  final AppTraceStrings? strings;

  const CommonJsonModeToggle({
    super.key,
    required this.palette,
    required this.isTree,
    required this.onChanged,
    this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final s = strings ?? AppTraceStrings.english;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _segment(
          label: s.jsonTreeLabel,
          selected: isTree,
          radius: const BorderRadius.horizontal(left: Radius.circular(8)),
          onTap: () => onChanged(true),
        ),
        _segment(
          label: s.jsonRawLabel,
          selected: !isTree,
          radius: const BorderRadius.horizontal(right: Radius.circular(8)),
          onTap: () => onChanged(false),
        ),
      ],
    );
  }

  Widget _segment({
    required String label,
    required bool selected,
    required BorderRadius radius,
    required VoidCallback onTap,
  }) {
    final p = palette;
    return Material(
      color: selected ? p.primarySoft : Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: selected ? p.primary : p.outlineVariant,
            ),
          ),
          child: Text(
            label,
            style: AppTraceTokens.labelMd(
              selected ? p.primary : p.onSurfaceVariant,
            ).copyWith(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

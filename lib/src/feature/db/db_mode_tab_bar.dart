import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

import 'db_mode_tab.dart';

/// Local DB / Preferences switch. Sits on the primary band in light mode and
/// the surface in dark mode, with a full-width outline-variant bottom border.
class DbModeTabBar extends StatelessWidget {
  final AppTracePalette palette;
  final bool preferenceSelected;
  final String localLabel;
  final String preferenceLabel;
  final ValueChanged<bool> onSelected;

  const DbModeTabBar({
    super.key,
    required this.palette,
    required this.preferenceSelected,
    required this.localLabel,
    required this.preferenceLabel,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.isDark ? p.surface : p.primary,
        border: Border(bottom: BorderSide(color: p.outlineVariant)),
      ),
      child: Row(
        children: [
          Expanded(
            child: DbModeTab(
              palette: p,
              label: localLabel,
              selected: !preferenceSelected,
              onTap: () => onSelected(false),
            ),
          ),
          Expanded(
            child: DbModeTab(
              palette: p,
              label: preferenceLabel,
              selected: preferenceSelected,
              onTap: () => onSelected(true),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/theme/apptrace_theme.dart';

import 'feature_flag_registry.dart';
import '../devtools_strings.dart';

class FeatureFlagRow extends StatelessWidget {
  final FeatureFlagEntry entry;
  final AppTracePalette palette;
  final DevtoolsStrings strings;
  final ValueChanged<bool> onSetBoolean;
  final VoidCallback onReset;

  const FeatureFlagRow({
    super.key,
    required this.entry,
    required this.palette,
    required this.strings,
    required this.onSetBoolean,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final s = strings;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.key,
                  style: TextStyle(fontSize: 13, color: p.onSurface),
                ),
                Text(
                  entry.isOverridden
                      ? s.overrideValue(entry.effectiveValue)
                      : s.defaultValue(entry.defaultValue),
                  style: TextStyle(fontSize: 11, color: p.onSurfaceVariant),
                ),
              ],
            ),
          ),
          if (entry.isBoolean)
            Switch(
              value: entry.effectiveValue == 'true',
              onChanged: onSetBoolean,
            ),
          if (entry.isOverridden)
            TextButton(onPressed: onReset, child: Text(s.reset)),
        ],
      ),
    );
  }
}

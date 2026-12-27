import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

/// 36x20 track with a 16px knob, matching the mockup's peer switch.
class SettingsSwitch extends StatelessWidget {
  final AppTracePalette palette;
  final bool value;
  final ValueChanged<bool> onChanged;

  const SettingsSwitch({
    super.key,
    required this.palette,
    required this.value,
    required this.onChanged,
  });

  static const _duration = Duration(milliseconds: 150);

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Semantics(
      toggled: value,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: _duration,
          width: 36,
          height: 20,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: value ? p.primary : p.outlineVariant,
            borderRadius: BorderRadius.circular(10),
          ),
          child: AnimatedAlign(
            duration: _duration,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: SizedBox(width: 16, height: 16),
            ),
          ),
        ),
      ),
    );
  }
}

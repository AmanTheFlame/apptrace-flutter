import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:flutter/material.dart';

/// 36x20 toggle matching the mock list rows in the design mockup.
class MockSwitch extends StatelessWidget {
  final bool value;
  final AppTracePalette palette;
  final ValueChanged<bool> onChanged;

  const MockSwitch({
    super.key,
    required this.value,
    required this.palette,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final trackColor = value ? palette.primary : palette.surfaceContainerHigh;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: SizedBox(
        width: 36,
        height: 20,
        child: AnimatedContainer(
          duration: AppTraceTokens.stateChange,
          decoration: BoxDecoration(
            color: trackColor,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: value ? palette.primary : palette.outline,
            ),
          ),
          child: AnimatedAlign(
            duration: AppTraceTokens.stateChange,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: value ? palette.onPrimary : palette.outline,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

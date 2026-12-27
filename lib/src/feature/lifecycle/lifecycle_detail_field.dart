import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/lifecycle_style.dart';
import 'package:flutter/material.dart';

/// Label above a monospace value inside the lifecycle detail sheet.
class LifecycleDetailField extends StatelessWidget {
  const LifecycleDetailField({
    super.key,
    required this.label,
    required this.value,
    required this.palette,
  });

  final String label;
  final String value;
  final AppTracePalette palette;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: palette.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: lifecycleMonoStyle(color: palette.onSurface, fontSize: 12),
        ),
      ],
    );
  }
}

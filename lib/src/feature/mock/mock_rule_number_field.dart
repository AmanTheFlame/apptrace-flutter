import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Digits-only numeric input used for the mock status code and latency fields.
class MockRuleNumberField extends StatelessWidget {
  final String label;
  final AppTracePalette palette;
  final TextEditingController controller;
  final int maxLength;
  final ValueChanged<String> onChanged;

  const MockRuleNumberField({
    super.key,
    required this.label,
    required this.palette,
    required this.controller,
    required this.maxLength,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(maxLength),
      ],
      onChanged: onChanged,
      style: TextStyle(color: palette.onSurface),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: palette.onSurfaceVariant),
        isDense: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
          borderSide: BorderSide(color: palette.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
          borderSide: BorderSide(color: palette.outlineVariant),
        ),
      ),
    );
  }
}

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Borderless digits-only input for the mock status code and latency fields.
class MockRuleNumberField extends StatelessWidget {
  final AppTracePalette palette;
  final TextEditingController controller;
  final int maxLength;
  final ValueChanged<String> onChanged;
  final String? suffix;

  const MockRuleNumberField({
    super.key,
    required this.palette,
    required this.controller,
    required this.maxLength,
    required this.onChanged,
    this.suffix,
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
      style: AppTraceTokens.monoMd(palette.onSurface),
      decoration: InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
        border: InputBorder.none,
        suffixText: suffix,
        suffixStyle: AppTraceTokens.labelSm(palette.onSurfaceVariant),
      ),
    );
  }
}

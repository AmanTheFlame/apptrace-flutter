import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/di/apptrace_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'mock_rule_draft.dart';
import 'mock_strings.dart';

/// One editable response header row with key, value and remove action.
class MockRuleHeaderRow extends ConsumerStatefulWidget {
  final AppTracePalette palette;
  final MockHeaderDraft header;
  final ValueChanged<String> onKeyChanged;
  final ValueChanged<String> onValueChanged;
  final VoidCallback onRemove;

  const MockRuleHeaderRow({
    super.key,
    required this.palette,
    required this.header,
    required this.onKeyChanged,
    required this.onValueChanged,
    required this.onRemove,
  });

  @override
  ConsumerState<MockRuleHeaderRow> createState() => _MockRuleHeaderRowState();
}

class _MockRuleHeaderRowState extends ConsumerState<MockRuleHeaderRow> {
  late final TextEditingController _keyController;
  late final TextEditingController _valueController;

  @override
  void initState() {
    super.initState();
    _keyController = TextEditingController(text: widget.header.key);
    _valueController = TextEditingController(text: widget.header.value);
  }

  @override
  void dispose() {
    _keyController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = MockStrings.of(ref.watch(appTraceSettingsProvider).language);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: _headerField(
            p,
            TextField(
              controller: _keyController,
              onChanged: widget.onKeyChanged,
              style: AppTraceTokens.monoSm(p.onSurface),
              decoration: InputDecoration.collapsed(
                hintText: s.headerNamePlaceholder,
                hintStyle: AppTraceTokens.monoSm(p.onSurfaceVariant),
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: _headerField(
            p,
            TextField(
              controller: _valueController,
              onChanged: widget.onValueChanged,
              style: AppTraceTokens.monoSm(p.onSurface),
              decoration: InputDecoration.collapsed(
                hintText: s.headerValuePlaceholder,
                hintStyle: AppTraceTokens.monoSm(p.onSurfaceVariant),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: s.removeHeader,
          onPressed: widget.onRemove,
          icon: Icon(Icons.close, color: p.onSurfaceVariant, size: 18),
        ),
      ],
    );
  }

  Widget _headerField(AppTracePalette p, Widget child) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: p.outlineVariant),
        borderRadius: BorderRadius.circular(AppTraceTokens.radiusDefault),
      ),
      child: child,
    );
  }
}

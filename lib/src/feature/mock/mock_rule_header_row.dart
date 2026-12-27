import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:flutter/material.dart';

import 'mock_rule_draft.dart';
import 'mock_strings.dart';

/// One editable response header row with key, value and remove action.
class MockRuleHeaderRow extends StatefulWidget {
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
  State<MockRuleHeaderRow> createState() => _MockRuleHeaderRowState();
}

class _MockRuleHeaderRowState extends State<MockRuleHeaderRow> {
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: CommonTextField(
            label: MockStrings.headerNamePlaceholder,
            palette: p,
            controller: _keyController,
            onChanged: widget.onKeyChanged,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: CommonTextField(
            label: MockStrings.headerValuePlaceholder,
            palette: p,
            controller: _valueController,
            onChanged: widget.onValueChanged,
          ),
        ),
        IconButton(
          onPressed: widget.onRemove,
          icon: Icon(Icons.close, color: p.onSurfaceVariant),
        ),
      ],
    );
  }
}

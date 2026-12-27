import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/di/apptrace_providers.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'mock_rule_detail_row.dart';
import 'mock_rule_draft.dart';
import 'mock_rule_editor_notifier.dart';
import 'mock_rule_number_field.dart';
import 'mock_strings.dart';
import 'mock_switch.dart';

/// Rule tab of the mock editor: enable switch, method, path, status and latency.
class MockRuleRuleTab extends ConsumerStatefulWidget {
  final AppTracePalette palette;
  final MockRule? seed;

  const MockRuleRuleTab({super.key, required this.palette, required this.seed});

  @override
  ConsumerState<MockRuleRuleTab> createState() => _MockRuleRuleTabState();
}

class _MockRuleRuleTabState extends ConsumerState<MockRuleRuleTab> {
  late final TextEditingController _pathController;
  late final TextEditingController _statusController;
  late final TextEditingController _delayController;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(mockRuleEditorProvider(widget.seed));
    _pathController = TextEditingController(text: draft.pathPattern);
    _statusController = TextEditingController(text: draft.status);
    _delayController = TextEditingController(text: draft.delay);
  }

  @override
  void dispose() {
    _pathController.dispose();
    _statusController.dispose();
    _delayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = MockStrings.of(ref.watch(appTraceSettingsProvider).language);
    final notifier = ref.read(mockRuleEditorProvider(widget.seed).notifier);
    final draft = ref.watch(mockRuleEditorProvider(widget.seed));
    ref.listen(mockRuleEditorProvider(widget.seed), (previous, next) {
      if (_statusController.text != next.status) {
        _statusController.text = next.status;
      }
    });

    final presetLabel = s.statusPresets[int.tryParse(draft.status.trim())];

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      children: [
        MockRuleDetailRow(
          label: s.ruleEnabled,
          hint: s.ruleEnabledHint,
          palette: p,
          child: Align(
            alignment: Alignment.centerRight,
            child: MockSwitch(
              value: draft.enabled,
              palette: p,
              onChanged: notifier.setEnabled,
            ),
          ),
        ),
        MockRuleDetailRow(
          label: s.methodLabel,
          palette: p,
          child: CommonFormatPillRow<String>(
            palette: p,
            items: mockHttpMethods,
            selected: draft.method,
            labelOf: (method) => method,
            onSelect: notifier.setMethod,
          ),
        ),
        MockRuleDetailRow(
          label: s.pathPatternLabel,
          palette: p,
          child: TextField(
            controller: _pathController,
            onChanged: notifier.setPath,
            style: AppTraceTokens.monoMd(p.onSurface),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              border: InputBorder.none,
              hintText: s.pathPatternPlaceholder,
              hintStyle: AppTraceTokens.monoMd(p.onSurfaceVariant),
            ),
          ),
        ),
        MockRuleDetailRow(
          label: s.statusCodeLabel,
          palette: p,
          child: Row(
            children: [
              Expanded(
                child: MockRuleNumberField(
                  palette: p,
                  controller: _statusController,
                  maxLength: 3,
                  onChanged: notifier.setStatus,
                ),
              ),
              if (presetLabel != null)
                Flexible(
                  child: Text(
                    presetLabel,
                    style: AppTraceTokens.labelSm(p.onSurfaceVariant),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        ),
        MockRuleDetailRow(
          label: s.delayLabel,
          palette: p,
          child: MockRuleNumberField(
            palette: p,
            controller: _delayController,
            maxLength: 6,
            suffix: s.msUnit,
            onChanged: notifier.setDelay,
          ),
        ),
      ],
    );
  }
}

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/di/apptrace_providers.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'mock_rule_draft.dart';
import 'mock_rule_editor_notifier.dart';
import 'mock_rule_number_field.dart';
import 'mock_strings.dart';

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

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CommonCard(
          palette: p,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              s.ruleEnabled,
              style: TextStyle(color: p.onSurface, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              s.ruleEnabledHint,
              style: TextStyle(color: p.onSurfaceVariant, fontSize: 12),
            ),
            value: draft.enabled,
            activeThumbColor: p.primary,
            onChanged: notifier.setEnabled,
          ),
        ),
        const SizedBox(height: 16),
        CommonFormatPillRow<String>(
          palette: p,
          items: mockHttpMethods,
          selected: draft.method,
          labelOf: (method) => method,
          onSelect: notifier.setMethod,
        ),
        const SizedBox(height: 16),
        CommonTextField(
          label: s.pathPatternLabel,
          placeholder: s.pathPatternPlaceholder,
          palette: p,
          controller: _pathController,
          onChanged: notifier.setPath,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: MockRuleNumberField(
                label: s.statusCodeLabel,
                palette: p,
                controller: _statusController,
                maxLength: 3,
                onChanged: notifier.setStatus,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MockRuleNumberField(
                label: s.delayLabel,
                palette: p,
                controller: _delayController,
                maxLength: 6,
                onChanged: notifier.setDelay,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

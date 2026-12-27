import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/di/apptrace_providers.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'mock_conflict_flow.dart';
import 'mock_rule_draft.dart';
import 'mock_strings.dart';

const List<int> _composerStatusCodes = [200, 401, 406, 503];

/// Inline "New mock" form shown under the API Mocks toolbar. Saves a rule with
/// the chosen status and a `METHOD /path` pattern through the real rules controller.
class MockQuickComposer extends ConsumerStatefulWidget {
  final AppTracePalette palette;
  final String cancelLabel;
  final VoidCallback onClose;

  const MockQuickComposer({
    super.key,
    required this.palette,
    required this.cancelLabel,
    required this.onClose,
  });

  @override
  ConsumerState<MockQuickComposer> createState() => _MockQuickComposerState();
}

class _MockQuickComposerState extends ConsumerState<MockQuickComposer> {
  final _pathController = TextEditingController();
  int _status = _composerStatusCodes.first;

  @override
  void initState() {
    super.initState();
    _pathController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _pathController.dispose();
    super.dispose();
  }

  /// Splits an optional leading HTTP method from the path, defaulting to GET.
  MockRuleDraft _draft() {
    var input = _pathController.text.trim();
    var method = 'GET';
    final space = input.indexOf(' ');
    if (space > 0) {
      final candidate = input.substring(0, space).toUpperCase();
      if (mockHttpMethods.contains(candidate)) {
        method = candidate;
        input = input.substring(space + 1).trim();
      }
    }
    return MockRuleDraft(
      enabled: true,
      method: method,
      pathPattern: input,
      status: '$_status',
    );
  }

  Future<void> _save() async {
    final draft = _draft();
    if (!draft.isValid) return;
    final rule = draft.toRule();
    final controller = ref.read(mockRulesControllerProvider);
    final allRules = ref.read(mockRulesProvider).value ?? const <MockRule>[];
    final proceed = await confirmMockActivation(
      context,
      target: rule,
      allRules: allRules,
      palette: widget.palette,
      disableRule: controller.upsert,
    );
    if (!proceed || !mounted) return;
    controller.upsert(rule);
    _pathController.clear();
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = MockStrings.of(ref.watch(appTraceSettingsProvider).language);
    final canSave = _draft().isValid;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.surfaceContainer,
        border: Border(bottom: BorderSide(color: p.outlineVariant)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              DropdownButton<int>(
                value: _status,
                isDense: true,
                underline: const SizedBox.shrink(),
                style: AppTraceTokens.monoSm(p.onSurface),
                items: [
                  for (final code in _composerStatusCodes)
                    DropdownMenuItem(value: code, child: Text('$code')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _status = value);
                },
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _pathController,
                  style: AppTraceTokens.monoSm(p.onSurface),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: s.composerPathHint,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: widget.onClose,
                child: Text(widget.cancelLabel),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: canSave ? _save : null,
                child: Text(s.saveRule),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

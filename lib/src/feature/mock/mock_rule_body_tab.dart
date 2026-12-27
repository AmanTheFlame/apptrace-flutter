import 'dart:convert';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/di/apptrace_providers.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'mock_rule_draft.dart';
import 'mock_rule_editor_notifier.dart';
import 'mock_strings.dart';

/// Body tab of the mock editor: format pills, JSON validity, format/copy actions and the body editor.
class MockRuleBodyTab extends ConsumerWidget {
  final AppTracePalette palette;
  final MockRule? seed;

  const MockRuleBodyTab({super.key, required this.palette, required this.seed});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = palette;
    final s = MockStrings.of(ref.watch(appTraceSettingsProvider).language);
    final provider = mockRuleEditorProvider(seed);
    final draft = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final isJson = draft.format == MockBodyFormat.json;
    final jsonValid = isJson && _isValidJson(draft.body);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CommonFormatPillRow<MockBodyFormat>(
            palette: p,
            items: MockBodyFormat.values,
            selected: draft.format,
            labelOf: s.formatLabel,
            onSelect: notifier.setFormat,
          ),
          if (isJson) ...[
            const SizedBox(height: 8),
            Text(
              jsonValid ? s.validJson : s.invalidJson,
              style: TextStyle(
                color: jsonValid ? p.success : p.error,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  s.bodyPayloadTitle,
                  style: TextStyle(
                    color: p.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (isJson)
                TextButton(
                  onPressed: () =>
                      notifier.setBody(normalizePayloadForMock(draft.body)),
                  child: Text(
                    s.formatAction,
                    style: TextStyle(color: p.primary),
                  ),
                ),
              TextButton(
                onPressed: () =>
                    Clipboard.setData(ClipboardData(text: draft.body)),
                child: Text(s.copyAction, style: TextStyle(color: p.primary)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: CommonPagedBodyEditor(
              key: ValueKey(draft.format),
              value: draft.body,
              onValueChange: notifier.setBody,
              palette: p,
            ),
          ),
        ],
      ),
    );
  }

  static bool _isValidJson(String body) {
    try {
      jsonDecode(body);
      return true;
    } on FormatException {
      return false;
    }
  }
}

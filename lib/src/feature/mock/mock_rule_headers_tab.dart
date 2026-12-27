import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/di/apptrace_providers.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'mock_rule_editor_notifier.dart';
import 'mock_rule_header_row.dart';
import 'mock_strings.dart';

/// Headers tab of the mock editor: response header overrides for the mock.
class MockRuleHeadersTab extends ConsumerWidget {
  final AppTracePalette palette;
  final MockRule? seed;

  const MockRuleHeadersTab({
    super.key,
    required this.palette,
    required this.seed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = palette;
    final s = MockStrings.of(ref.watch(appTraceSettingsProvider).language);
    final provider = mockRuleEditorProvider(seed);
    final draft = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final headers = draft.headers;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${s.headersTitle} (${headers.length})',
                    style: TextStyle(
                      color: p.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    s.headersSubtitle,
                    style: TextStyle(color: p.onSurfaceVariant, fontSize: 12),
                  ),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: notifier.addHeader,
              icon: Icon(Icons.add, color: p.primary, size: 18),
              label: Text(s.headersAdd, style: TextStyle(color: p.primary)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (headers.isEmpty)
          CommonEmptyState(
            icon: Icons.http,
            title: s.noHeaders,
            subtitle: s.noHeadersSubtitle,
            palette: p,
          )
        else
          for (final header in headers)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: MockRuleHeaderRow(
                key: ValueKey(header.id),
                palette: p,
                header: header,
                onKeyChanged: (key) =>
                    notifier.updateHeader(header.id, key: key),
                onValueChanged: (value) =>
                    notifier.updateHeader(header.id, value: value),
                onRemove: () => notifier.removeHeader(header.id),
              ),
            ),
      ],
    );
  }
}

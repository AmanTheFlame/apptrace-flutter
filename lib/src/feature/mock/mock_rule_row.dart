import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/di/apptrace_providers.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'mock_strings.dart';
import 'mock_switch.dart';

/// One mock rule row: status code, method and detail, followed by the enable switch.
class MockRuleRow extends ConsumerWidget {
  final MockRule rule;
  final AppTracePalette palette;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final ValueChanged<bool> onToggle;

  const MockRuleRow({
    super.key,
    required this.rule,
    required this.palette,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = palette;
    final s = MockStrings.of(ref.watch(appTraceSettingsProvider).language);
    final statusColor = !rule.enabled
        ? p.onSurfaceVariant
        : rule.statusCode >= 500
        ? p.error
        : rule.statusCode >= 400
        ? p.warning
        : p.success;
    final bgColor = selected
        ? p.primary.withValues(alpha: p.isDark ? 0.22 : 0.10)
        : p.surface;
    final state = rule.enabled ? s.rowActive : s.rowPaused;
    final size = AppTraceFormat.bytes(rule.responseBody.length);

    return ColoredBox(
      color: bgColor,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                child: Text(
                  '${rule.statusCode}',
                  style: AppTraceTokens.monoSm(statusColor)
                      .copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rule.method.toUpperCase(),
                      style: AppTraceTokens.titleMd(p.onSurface),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.ruleDetail(rule.delayMs, size, state),
                      style: AppTraceTokens.labelSm(p.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              MockSwitch(value: rule.enabled, palette: p, onChanged: onToggle),
            ],
          ),
        ),
      ),
    );
  }
}

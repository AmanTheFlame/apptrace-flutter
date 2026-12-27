import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:flutter/material.dart';

import 'mock_strings.dart';

/// One mock rule inside an endpoint group card.
class MockRuleRow extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final p = palette;
    final statusColor = !rule.enabled
        ? p.onSurfaceVariant
        : rule.statusCode >= 500
        ? p.error
        : rule.statusCode >= 400
        ? p.warning
        : p.success;
    final bgColor = selected
        ? p.primary.withValues(alpha: p.isDark ? 0.22 : 0.10)
        : rule.enabled
        ? p.surface
        : p.surface.withValues(alpha: 0.6);
    final state = rule.enabled ? MockStrings.rowActive : MockStrings.rowPaused;
    final size = AppTraceFormat.bytes(rule.responseBody.length);

    return ColoredBox(
      color: bgColor,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              SizedBox(
                width: 40,
                child: Text(
                  '${rule.statusCode}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rule.method.toUpperCase(),
                      style: AppTraceTokens.monoMd(
                        rule.enabled && rule.statusCode >= 400
                            ? statusColor
                            : p.onSurface,
                      ).copyWith(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Delay ${rule.delayMs} ms • $size • $state',
                      style: AppTraceTokens.bodySm(p.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AppTraceSwitch(
                value: rule.enabled,
                palette: p,
                onChanged: onToggle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

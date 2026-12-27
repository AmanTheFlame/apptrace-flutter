import 'package:flutter/material.dart';

import '../theme/apptrace_theme.dart';
import 'common_button.dart';
import 'common_outlined_button.dart';

/// Body of a status bottom sheet: tone-tinted icon circle, message, optional
/// extra content, and the secondary and primary action row.
class CommonStatusBody extends StatelessWidget {
  final AppTraceTone tone;
  final IconData icon;
  final AppTracePalette palette;
  final String primaryLabel;
  final String? message;
  final String? secondaryLabel;
  final bool useErrorButtonColor;
  final Widget? extraContent;

  const CommonStatusBody({
    super.key,
    required this.tone,
    required this.icon,
    required this.palette,
    required this.primaryLabel,
    this.message,
    this.secondaryLabel,
    this.useErrorButtonColor = false,
    this.extraContent,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final accent = p.toneFg(tone);
    final msg = message;
    final secondary = secondaryLabel;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: p.toneBg(tone),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 22, color: accent),
            ),
            if (msg != null && msg.isNotEmpty) ...[
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  msg,
                  style: AppTraceTokens.bodySm(p.onSurfaceVariant),
                ),
              ),
            ],
          ],
        ),
        if (extraContent != null) ...[
          const SizedBox(height: 12),
          extraContent!,
        ],
        const SizedBox(height: 14),
        Row(
          children: [
            if (secondary != null && secondary.isNotEmpty) ...[
              Expanded(
                child: CommonOutlinedButton(
                  label: secondary,
                  palette: p,
                  onClick: () => Navigator.of(context).pop(false),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: CommonButton(
                label: primaryLabel,
                palette: p,
                containerColor: useErrorButtonColor ? p.error : accent,
                onClick: () => Navigator.of(context).pop(true),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

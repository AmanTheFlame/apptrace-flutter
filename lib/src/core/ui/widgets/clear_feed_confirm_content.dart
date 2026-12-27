import 'package:flutter/material.dart';

import '../../common/l10n/apptrace_strings.dart';
import '../theme/apptrace_theme.dart';
import 'clear_feed_confirm_result.dart';
import 'common_button.dart';
import 'common_outlined_button.dart';

/// Body of [showClearFeedConfirmSheet]: the confirmation message, the
/// "Don't ask again" checkbox, and the Cancel and Clear actions. Pops a
/// [ClearFeedConfirmResult] on Clear (carrying the checkbox state) and `null`
/// on Cancel.
class ClearFeedConfirmContent extends StatefulWidget {
  final AppTracePalette palette;
  final AppTraceStrings strings;

  const ClearFeedConfirmContent({
    super.key,
    required this.palette,
    required this.strings,
  });

  @override
  State<ClearFeedConfirmContent> createState() =>
      _ClearFeedConfirmContentState();
}

class _ClearFeedConfirmContentState extends State<ClearFeedConfirmContent> {
  bool _doNotAskAgain = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = widget.strings;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(s.clearFeedMessage, style: AppTraceTokens.bodySm(p.onSurfaceVariant)),
        const SizedBox(height: 12),
        InkWell(
          onTap: () => setState(() => _doNotAskAgain = !_doNotAskAgain),
          borderRadius: BorderRadius.circular(AppTraceTokens.radiusSm),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Checkbox(
                  value: _doNotAskAgain,
                  onChanged: (v) => setState(() => _doNotAskAgain = v ?? false),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    s.dontAskAgain,
                    style: AppTraceTokens.bodySm(p.onSurface),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            Expanded(
              child: CommonOutlinedButton(
                label: s.actionCancel,
                palette: p,
                onClick: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CommonButton(
                label: s.actionClear,
                palette: p,
                containerColor: p.error,
                onClick: () => Navigator.of(context).pop(
                  ClearFeedConfirmResult(doNotAskAgain: _doNotAskAgain),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/ui/apptrace_core_ui.dart';
import 'compose_strings.dart';

class ComposeClearConfirmSheet extends StatelessWidget {
  final int trackedCount;
  final AppTracePalette palette;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const ComposeClearConfirmSheet({
    super.key,
    required this.trackedCount,
    required this.palette,
    required this.onConfirm,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return CommonBottomSheet(
      title: ComposeStrings.clearTitle,
      palette: p,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(
            ComposeStrings.clearMessage(trackedCount),
            style: TextStyle(fontSize: 14, color: p.onSurfaceVariant),
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: CommonOutlinedButton(
                  label: ComposeStrings.cancel,
                  palette: p,
                  onClick: onCancel,
                ),
              ),
              Expanded(
                child: CommonButton(
                  label: ComposeStrings.clear,
                  palette: p,
                  containerColor: p.error,
                  onClick: onConfirm,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

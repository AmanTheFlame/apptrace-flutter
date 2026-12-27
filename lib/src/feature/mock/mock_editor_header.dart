import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:flutter/material.dart';

/// Editor top bar: back, title, and save/delete actions.
class MockEditorHeader extends StatelessWidget {
  final String title;
  final AppTracePalette palette;
  final bool canSave;
  final String backTooltip;
  final String saveTooltip;
  final String deleteTooltip;
  final VoidCallback onBack;
  final VoidCallback onSave;
  final VoidCallback onDelete;

  const MockEditorHeader({
    super.key,
    required this.title,
    required this.palette,
    required this.canSave,
    required this.backTooltip,
    required this.saveTooltip,
    required this.deleteTooltip,
    required this.onBack,
    required this.onSave,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(bottom: BorderSide(color: p.outlineVariant)),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            IconButton(
              tooltip: backTooltip,
              onPressed: onBack,
              icon: Icon(Icons.arrow_back, color: p.onSurface, size: 20),
            ),
            Expanded(
              child: Text(
                title,
                style: AppTraceTokens.titleLg(p.onSurface),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              tooltip: saveTooltip,
              onPressed: canSave ? onSave : null,
              icon: Icon(
                Icons.check,
                color: canSave ? p.primary : p.disabledContentColor,
                size: 20,
              ),
            ),
            IconButton(
              tooltip: deleteTooltip,
              onPressed: onDelete,
              icon: Icon(
                Icons.delete_outline,
                color: p.onSurfaceVariant,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

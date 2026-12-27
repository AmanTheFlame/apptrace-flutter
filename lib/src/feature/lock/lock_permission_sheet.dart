import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/settings/settings_permission_sheet.dart';

/// Shows the shared settings rationale sheet used for missing permissions.
Future<void> showLockPermissionSheet(
  BuildContext context, {
  required AppTracePalette palette,
  required String title,
  required String dismissLabel,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: palette.surfaceContainerHigh,
    builder: (sheetContext) => SettingsPermissionSheet(
      palette: palette,
      title: title,
      dismissLabel: dismissLabel,
      onDismiss: () => Navigator.of(sheetContext).pop(),
    ),
  );
}

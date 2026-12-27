import 'package:flutter/material.dart';

import '../../common/l10n/apptrace_strings.dart';
import '../theme/apptrace_theme.dart';
import 'common_action_sheet.dart';
import 'common_sheet_action.dart';

/// Port of `apptrace-android`'s `CommonShareSheet` with the four standard
/// share options: text, cURL, file, and HAR.
Future<void> showCommonShareSheet(
  BuildContext context, {
  required String subtitle,
  required AppTracePalette palette,
  required VoidCallback onShareText,
  required VoidCallback onShareCurl,
  required VoidCallback onShareFile,
  required VoidCallback onShareHar,
  AppTraceStrings? strings,
}) {
  final s = strings ?? AppTraceStrings.english;
  return showCommonActionSheet(
    context,
    title: s.shareTitle,
    subtitle: subtitle,
    palette: palette,
    strings: s,
    actions: [
      CommonSheetAction(
        title: s.shareTextTitle,
        subtitle: s.shareTextSubtitle,
        icon: Icons.notes_rounded,
        tint: palette.primary,
        onClick: onShareText,
      ),
      CommonSheetAction(
        title: s.shareCurlTitle,
        subtitle: s.shareCurlSubtitle,
        icon: Icons.terminal_rounded,
        tint: palette.info,
        onClick: onShareCurl,
      ),
      CommonSheetAction(
        title: s.shareFileTitle,
        subtitle: s.shareFileSubtitle,
        icon: Icons.description_rounded,
        tint: palette.success,
        onClick: onShareFile,
      ),
      CommonSheetAction(
        title: s.shareHarTitle,
        subtitle: s.shareHarSubtitle,
        icon: Icons.data_object_rounded,
        tint: palette.warning,
        onClick: onShareHar,
      ),
    ],
  );
}

import 'package:flutter/material.dart';

import '../theme/apptrace_theme.dart';
import '../../common/l10n/apptrace_strings.dart';
import 'common_bottom_sheet.dart';
import 'common_status_body.dart';

/// Shows a status sheet (Success, Failed, Error, Warning, Delete). Returns
/// `true` for the primary action, `false` for the secondary action or dismissal.
///
/// Matches `apptrace-android`'s `CommonStatusBottomSheet` family. Labels fall
/// back to the English catalog when [strings] is not provided.
Future<bool?> showCommonStatusBottomSheet(
  BuildContext context, {
  required String title,
  required AppTraceTone tone,
  required IconData icon,
  required AppTracePalette palette,
  String? subtitle,
  String? message,
  String? primaryLabel,
  String? secondaryLabel,
  bool useErrorButtonColor = false,
  Widget? extraContent,
  AppTraceStrings? strings,
}) {
  final s = strings ?? AppTraceStrings.english;
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => CommonBottomSheet(
      title: title,
      subtitle: subtitle,
      palette: palette,
      strings: s,
      child: CommonStatusBody(
        tone: tone,
        icon: icon,
        palette: palette,
        message: message,
        primaryLabel: primaryLabel ?? s.actionOk,
        secondaryLabel: secondaryLabel,
        useErrorButtonColor: useErrorButtonColor,
        extraContent: extraContent,
      ),
    ),
  );
}

Future<bool?> showCommonSuccessBottomSheet(
  BuildContext context, {
  required String title,
  required AppTracePalette palette,
  String? subtitle,
  String? message,
  String? primaryLabel,
  Widget? extraContent,
  AppTraceStrings? strings,
}) {
  final s = strings ?? AppTraceStrings.english;
  return showCommonStatusBottomSheet(
    context,
    title: title,
    subtitle: subtitle,
    message: message,
    tone: AppTraceTone.success,
    icon: Icons.check_circle_rounded,
    palette: palette,
    primaryLabel: primaryLabel ?? s.actionDone,
    extraContent: extraContent,
    strings: s,
  );
}

Future<bool?> showCommonFailedBottomSheet(
  BuildContext context, {
  required String title,
  required AppTracePalette palette,
  String? subtitle,
  String? message,
  String? primaryLabel,
  String? secondaryLabel,
  Widget? extraContent,
  AppTraceStrings? strings,
}) {
  final s = strings ?? AppTraceStrings.english;
  return showCommonStatusBottomSheet(
    context,
    title: title,
    subtitle: subtitle,
    message: message,
    tone: AppTraceTone.error,
    icon: Icons.cancel_rounded,
    palette: palette,
    primaryLabel: primaryLabel ?? s.actionRetry,
    secondaryLabel: secondaryLabel ?? s.actionClose,
    useErrorButtonColor: true,
    extraContent: extraContent,
    strings: s,
  );
}

Future<bool?> showCommonErrorBottomSheet(
  BuildContext context, {
  required String title,
  required AppTracePalette palette,
  String? subtitle,
  String? message,
  String? primaryLabel,
  String? secondaryLabel,
  Widget? extraContent,
  AppTraceStrings? strings,
}) {
  final s = strings ?? AppTraceStrings.english;
  return showCommonStatusBottomSheet(
    context,
    title: title,
    subtitle: subtitle,
    message: message,
    tone: AppTraceTone.error,
    icon: Icons.error_rounded,
    palette: palette,
    primaryLabel: primaryLabel ?? s.actionOk,
    secondaryLabel: secondaryLabel,
    useErrorButtonColor: true,
    extraContent: extraContent,
    strings: s,
  );
}

Future<bool?> showCommonWarningBottomSheet(
  BuildContext context, {
  required String title,
  required AppTracePalette palette,
  String? subtitle,
  String? message,
  String? primaryLabel,
  String? secondaryLabel,
  bool useErrorButtonColor = false,
  Widget? extraContent,
  AppTraceStrings? strings,
}) {
  final s = strings ?? AppTraceStrings.english;
  return showCommonStatusBottomSheet(
    context,
    title: title,
    subtitle: subtitle,
    message: message,
    tone: AppTraceTone.warning,
    icon: Icons.warning_amber_rounded,
    palette: palette,
    primaryLabel: primaryLabel ?? s.actionContinue,
    secondaryLabel: secondaryLabel ?? s.actionCancel,
    useErrorButtonColor: useErrorButtonColor,
    extraContent: extraContent,
    strings: s,
  );
}

Future<bool?> showDeleteConfirmBottomSheet(
  BuildContext context, {
  required String title,
  required String message,
  required AppTracePalette palette,
  String? confirmLabel,
  AppTraceStrings? strings,
}) {
  final s = strings ?? AppTraceStrings.english;
  return showCommonWarningBottomSheet(
    context,
    title: title,
    message: message,
    palette: palette,
    primaryLabel: confirmLabel ?? s.actionDelete,
    secondaryLabel: s.actionCancel,
    useErrorButtonColor: true,
    strings: s,
  );
}

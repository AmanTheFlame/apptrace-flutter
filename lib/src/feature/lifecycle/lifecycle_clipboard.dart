import 'package:apptrace_flutter/src/feature/lifecycle/lifecycle_strings.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/tracker/lifecycle_event_entry.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Copies [entry] to the clipboard and shows the "%s copied" feedback.
void copyLifecycleEntry(
  BuildContext context,
  LifecycleEventEntry entry,
  LifecycleStrings strings,
) {
  Clipboard.setData(ClipboardData(text: entry.copyText));
  final messenger = ScaffoldMessenger.maybeOf(context);
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(strings.copied(entry.activityName)),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
}

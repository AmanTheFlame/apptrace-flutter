import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';

/// Threads tab. Live thread snapshots are not captured on Flutter, so this
/// shows the empty state instead of thread rows.
class EventThreadsTab extends ConsumerWidget {
  final AppTracePalette palette;

  const EventThreadsTab({super.key, required this.palette});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = DetailStrings.of(ref.watch(appTraceSettingsProvider).language);
    return CommonEmptyState(
      icon: Icons.account_tree_outlined,
      title: s.noThreadSnapshot,
      subtitle: s.noThreadSnapshotHint,
      palette: palette,
    );
  }
}

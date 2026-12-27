import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';
import 'package:apptrace_flutter/src/feature/detail/replay_edit_sheet.dart';

/// Replay tab: opens the replay editor sheet for this request.
class NetworkReplayTab extends StatelessWidget {
  final NetworkLog log;
  final AppTracePalette palette;

  const NetworkReplayTab({super.key, required this.log, required this.palette});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        CommonCard(
          palette: palette,
          title: DetailStrings.replayRequest,
          contentPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                DetailStrings.replayHint,
                style: TextStyle(color: palette.onSurfaceVariant, fontSize: 13),
              ),
              const SizedBox(height: 12),
              CommonButton(
                label: DetailStrings.replayRequest,
                palette: palette,
                onClick: () => ReplayEditSheet.show(
                  context,
                  log: log,
                  palette: palette,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

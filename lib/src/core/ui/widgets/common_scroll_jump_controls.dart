import 'package:flutter/material.dart';

import '../../common/l10n/apptrace_strings.dart';
import '../theme/apptrace_theme.dart';
import 'common_jump_button.dart';

/// Port of `apptrace-android`'s `CommonScrollJumpControls` for scrollable
/// lists. Jump-to-top is enabled only when the list can scroll backward, and
/// jump-to-bottom only when it can scroll forward. Hidden when the list does
/// not scroll. Android's `ScrollState` overload maps to this same
/// [ScrollController]-based API, since a Flutter scroll view exposes its
/// position through its controller.
class CommonScrollJumpControls extends StatefulWidget {
  final ScrollController controller;
  final AppTracePalette palette;
  final AppTraceStrings? strings;

  const CommonScrollJumpControls({
    super.key,
    required this.controller,
    required this.palette,
    this.strings,
  });

  @override
  State<CommonScrollJumpControls> createState() =>
      _CommonScrollJumpControlsState();
}

class _CommonScrollJumpControlsState extends State<CommonScrollJumpControls> {
  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final p = widget.palette;
    final s = widget.strings ?? AppTraceStrings.english;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (!controller.hasClients) return const SizedBox.shrink();
        final position = controller.position;
        if (!position.hasContentDimensions) {
          // Dimensions arrive after layout, which does not notify listeners.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() {});
          });
          return const SizedBox.shrink();
        }
        final canUp = position.pixels > position.minScrollExtent;
        final canDown = position.pixels < position.maxScrollExtent;
        if (!canUp && !canDown) return const SizedBox.shrink();

        return Material(
          elevation: 4,
          color: p.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: p.onPrimary.withValues(alpha: 0.16)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CommonJumpButton(
                tooltip: s.logcatJumpTop,
                icon: Icons.keyboard_double_arrow_up_rounded,
                color: p.onPrimary.withValues(alpha: canUp ? 1 : 0.32),
                enabled: canUp,
                onTap: () => controller.jumpTo(position.minScrollExtent),
              ),
              Container(
                width: 22,
                height: 1,
                color: p.onPrimary.withValues(alpha: 0.22),
              ),
              CommonJumpButton(
                tooltip: s.logcatJumpBottom,
                icon: Icons.keyboard_double_arrow_down_rounded,
                color: p.onPrimary.withValues(alpha: canDown ? 1 : 0.32),
                enabled: canDown,
                onTap: () => controller.jumpTo(position.maxScrollExtent),
              ),
            ],
          ),
        );
      },
    );
  }
}

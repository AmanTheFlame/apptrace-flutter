import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/ui/theme/apptrace_theme.dart';
import 'package:apptrace_flutter/src/core/ui/widgets/common_button.dart';

import 'device_tools_notifier.dart';
import 'tools_section_card.dart';
import '../devtools_strings.dart';

class DeepLinkSection extends ConsumerStatefulWidget {
  final AppTracePalette palette;
  final DevtoolsStrings strings;

  const DeepLinkSection({
    super.key,
    required this.palette,
    required this.strings,
  });

  @override
  ConsumerState<DeepLinkSection> createState() => _DeepLinkSectionState();
}

class _DeepLinkSectionState extends ConsumerState<DeepLinkSection> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _launch() async {
    await ref
        .read(deviceToolsProvider.notifier)
        .launchDeeplink(_controller.text, strings: widget.strings);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = widget.strings;
    final state = ref.watch(deviceToolsProvider);
    final canLaunch = _controller.text.trim().isNotEmpty;
    return ToolsSectionCard(
      title: s.deeplinkTitle,
      palette: p,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: s.deeplinkPlaceholder,
              isDense: true,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _launch(),
          ),
          const SizedBox(height: 10),
          CommonButton(
            label: s.launchDeeplink,
            palette: p,
            enabled: canLaunch,
            onClick: canLaunch ? _launch : null,
          ),
          if (state.deeplinkError != null) ...[
            const SizedBox(height: 8),
            Text(
              state.deeplinkError!,
              style: TextStyle(fontSize: 12, color: p.error),
            ),
          ],
          for (final link in state.recentDeeplinks)
            TextButton(
              onPressed: () {
                _controller.text = link;
                setState(() {});
              },
              child: Text(
                link,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: p.primary),
              ),
            ),
        ],
      ),
    );
  }
}

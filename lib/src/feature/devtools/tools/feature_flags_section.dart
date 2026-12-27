import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/ui/theme/apptrace_theme.dart';

import 'device_tools_notifier.dart';
import 'feature_flag_registry.dart';
import 'feature_flag_row.dart';
import 'tools_section_card.dart';
import '../devtools_strings.dart';

class FeatureFlagsSection extends ConsumerStatefulWidget {
  final AppTracePalette palette;
  final DevtoolsStrings strings;

  const FeatureFlagsSection({
    super.key,
    required this.palette,
    required this.strings,
  });

  @override
  ConsumerState<FeatureFlagsSection> createState() => _FeatureFlagsSectionState();
}

class _FeatureFlagsSectionState extends ConsumerState<FeatureFlagsSection> {
  final _keyController = TextEditingController();
  final _valueController = TextEditingController();

  @override
  void dispose() {
    _keyController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  void _apply() {
    ref
        .read(deviceToolsProvider.notifier)
        .applyFlagOverride(_keyController.text, _valueController.text);
    _keyController.clear();
    _valueController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = widget.strings;
    final notifier = ref.read(deviceToolsProvider.notifier);
    return ToolsSectionCard(
      title: s.featureFlagsTitle,
      palette: p,
      child: ValueListenableBuilder<List<FeatureFlagEntry>>(
        valueListenable: FeatureFlagRegistry.notifier,
        builder: (context, flags, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (flags.isEmpty)
                Text(
                  s.featureFlagsEmpty,
                  style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
                )
              else
                for (final flag in flags)
                  FeatureFlagRow(
                    entry: flag,
                    palette: p,
                    strings: s,
                    onSetBoolean: (value) =>
                        notifier.applyFlagOverride(flag.key, value.toString()),
                    onReset: () => notifier.resetFlagOverride(flag.key),
                  ),
              const SizedBox(height: 10),
              TextField(
                controller: _keyController,
                decoration: InputDecoration(
                  hintText: s.flagKeyPlaceholder,
                  isDense: true,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _valueController,
                decoration: InputDecoration(
                  hintText: s.flagValuePlaceholder,
                  isDense: true,
                  border: const OutlineInputBorder(),
                ),
                onSubmitted: (_) => _apply(),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: _apply,
                child: Text(s.applyOverride),
              ),
            ],
          );
        },
      ),
    );
  }
}

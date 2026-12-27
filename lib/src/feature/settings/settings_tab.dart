import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/common/l10n/apptrace_strings.dart';
import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/devtools/apptrace_feature_devtools.dart';

import 'settings_bubble_notifier.dart';
import 'settings_chip_row.dart';
import 'settings_device_studio_row.dart';
import 'settings_grouping_card.dart';
import 'settings_permission_sheet.dart';
import 'settings_section_header.dart';
import 'settings_segment_pill.dart';
import 'settings_strings.dart';
import 'settings_switch_row.dart';

/// Tab 3: Settings, ported section-for-section from `SettingsContent.kt` in
/// `apptrace-android`.
class AppTraceSettingsTab extends ConsumerWidget {
  final AppTracePalette palette;
  final AppTraceSettings settings;
  final EdgeInsetsGeometry? padding;

  const AppTraceSettingsTab({
    super.key,
    required this.palette,
    required this.settings,
    this.padding,
  });

  static List<SettingsChipOption<int>> _graceOptions(SettingsStrings s) => [
    SettingsChipOption(value: 0, label: s.seconds(0)),
    SettingsChipOption(value: 30, label: s.seconds(30)),
    SettingsChipOption(value: 60, label: s.minutes(1)),
    SettingsChipOption(value: 300, label: s.minutes(5)),
    SettingsChipOption(value: 900, label: s.minutes(15)),
  ];

  static List<SettingsChipOption<int>> _anrOptions(SettingsStrings s) => [
    SettingsChipOption(value: 1, label: s.minutes(1)),
    SettingsChipOption(value: 2, label: s.minutes(2)),
    SettingsChipOption(value: 3, label: s.minutes(3)),
    SettingsChipOption(value: 5, label: s.minutes(5)),
    SettingsChipOption(value: 10, label: s.minutes(10)),
  ];

  static List<SettingsChipOption<int>> _retentionOptions(SettingsStrings s) => [
    SettingsChipOption(value: 5, label: s.minutes(5)),
    SettingsChipOption(value: 15, label: s.minutes(15)),
    SettingsChipOption(value: 30, label: s.minutes(30)),
    SettingsChipOption(value: 60, label: s.hours(1)),
    SettingsChipOption(value: 1440, label: s.hours(24)),
  ];

  static List<SettingsChipOption<BubbleSize>> _bubbleSizeOptions(
    SettingsStrings s,
  ) => [
    for (final size in BubbleSize.values)
      SettingsChipOption(value: size, label: s.bubbleSizeLabel(size)),
  ];

  static List<SettingsChipOption<ThemeMode>> _themeOptions(
    AppTraceStrings shared,
  ) => [
    SettingsChipOption(value: ThemeMode.light, label: shared.themeLight),
    SettingsChipOption(value: ThemeMode.dark, label: shared.themeDark),
    SettingsChipOption(value: ThemeMode.system, label: shared.themeSystem),
  ];

  static String _titleCaseHeaders(List<String> headers) {
    return headers
        .map(
          (header) => header
              .split('-')
              .map(
                (part) => part.isEmpty
                    ? part
                    : '${part[0].toUpperCase()}${part.substring(1)}',
              )
              .join('-'),
        )
        .join(', ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = palette;
    final s = SettingsStrings.of(settings.language);
    final shared = AppTraceStrings.of(settings.language);
    final config = ref.watch(appTraceConfigProvider);
    final bubble = ref.watch(settingsBubbleProvider);
    final bubbleController = ref.read(settingsBubbleProvider.notifier);
    final update = ref.read(appTraceSettingsProvider.notifier).update;

    ref.listen<bool>(
      settingsBubbleProvider.select((st) => st.showOverlayPermissionSheet),
      (_, show) {
        if (!show) return;
        _showPermissionSheet(
          context,
          title: s.bubbleTitle,
          dismissLabel: s.dismiss,
          onDismiss: bubbleController.dismissOverlayPermissionSheet,
        );
      },
    );
    ref.listen<bool>(
      settingsBubbleProvider.select((st) => st.showNotificationPermissionSheet),
      (_, show) {
        if (!show) return;
        _showPermissionSheet(
          context,
          title: s.notificationsTitle,
          dismissLabel: s.dismiss,
          onDismiss: bubbleController.dismissNotificationPermissionSheet,
        );
      },
    );

    final bubbleAllowed = bubble.notifGranted && bubble.overlayGranted;
    final bubbleStatus = !bubble.notifGranted && !bubble.overlayGranted
        ? s.bubbleNeedsPermissions
        : !bubble.notifGranted
        ? s.bubbleNeedsNotification
        : !bubble.overlayGranted
        ? s.bubbleNeedsOverlay
        : s.permissionAllowed;
    final bubbleStatusColor = bubbleAllowed ? p.success : p.warning;
    final notifStatus = bubble.notifGranted
        ? s.permissionAllowed
        : s.permissionOff;

    final redactHeaders = _titleCaseHeaders(config.redactedHeaders.toList());

    return ColoredBox(
      color: p.surface,
      child: ListView(
        padding: padding ?? const EdgeInsets.only(bottom: 24),
        children: [
          SettingsSectionHeader(palette: p, title: shared.themeTitle),
          _OptionBlock(
            palette: p,
            subtitle: s.themeSubtitle,
            child: _SegmentRow<ThemeMode>(
              palette: p,
              options: _themeOptions(shared),
              selected: settings.themeMode,
              onSelected: (mode) => update((c) => c.copyWith(themeMode: mode)),
            ),
          ),
          SettingsSectionHeader(palette: p, title: shared.languageTitle),
          _OptionBlock(
            palette: p,
            subtitle: s.languageSubtitle,
            child: _SegmentRow<AppTraceLanguage>(
              palette: p,
              options: [
                for (final lang in AppTraceLanguage.values)
                  SettingsChipOption(value: lang, label: lang.label),
              ],
              selected: settings.language,
              onSelected: (lang) => update((c) => c.copyWith(language: lang)),
            ),
          ),
          SettingsSwitchRow(
            palette: p,
            title: shared.compactDensityTitle,
            subtitle: s.compactDensitySubtitle,
            value: settings.compactDensity,
            onChanged: (v) => update((c) => c.copyWith(compactDensity: v)),
          ),

          SettingsSectionHeader(
            palette: p,
            title: s.permissionsSection,
          ),
          SettingsSwitchRow(
            palette: p,
            title: s.notificationsTitle,
            subtitle: s.notificationsSubtitle,
            value: bubble.notifGranted,
            statusLabel: notifStatus,
            statusColor: bubble.notifGranted ? p.success : p.warning,
            onChanged: (v) {
              if (v && !bubble.notifGranted) {
                bubbleController.openNotificationPermissionSheet();
              }
            },
          ),
          SettingsSwitchRow(
            palette: p,
            title: s.bubbleTitle,
            subtitle: s.bubbleSubtitle,
            value: settings.floatingBubbleEnabled,
            statusLabel: bubbleStatus,
            statusColor: bubbleStatusColor,
            onChanged: (v) => bubbleController.toggleBubble(
              enable: v,
              hasNotifPermission: bubble.notifGranted,
              hasOverlayPermission: bubble.overlayGranted,
              updateSettings: update,
            ),
          ),
          if (settings.floatingBubbleEnabled) ...[
            _OptionBlock(
              palette: p,
              header: s.bubbleHeight,
              subtitle: s.bubbleNote,
              child: SettingsChipRow<BubbleSize>(
                palette: p,
                options: _bubbleSizeOptions(s),
                selected: settings.bubbleSize,
                onSelected: (size) =>
                    update((c) => c.copyWith(bubbleSize: size)),
              ),
            ),
            SettingsSwitchRow(
              palette: p,
              title: s.autoCloseBubble,
              value: settings.autoCloseBubbleOnTaskRemoved,
              onChanged: (v) =>
                  update((c) => c.copyWith(autoCloseBubbleOnTaskRemoved: v)),
            ),
          ],
          SettingsSwitchRow(
            palette: p,
            title: shared.persistentNotifTitle,
            subtitle: s.persistentNotificationSubtitle,
            value: settings.persistentNotificationEnabled,
            onChanged: (v) =>
                update((c) => c.copyWith(persistentNotificationEnabled: v)),
          ),
          SettingsSwitchRow(
            palette: p,
            title: shared.vibrateOnAlertTitle,
            subtitle: s.vibrationSubtitle,
            value: settings.vibrateOnAlert,
            onChanged: (v) => update((c) => c.copyWith(vibrateOnAlert: v)),
          ),

          SettingsSectionHeader(palette: p, title: s.securitySection),
          SettingsSwitchRow(
            palette: p,
            title: shared.biometricLockTitle,
            subtitle: s.biometricSubtitle,
            value: settings.biometricLockEnabled,
            onChanged: (v) =>
                update((c) => c.copyWith(biometricLockEnabled: v)),
          ),
          if (settings.biometricLockEnabled)
            _OptionBlock(
              palette: p,
              header: s.unlockGracePeriod,
              subtitle: s.unlockGraceSubtitle,
              child: SettingsChipRow<int>(
                palette: p,
                options: _graceOptions(s),
                selected: settings.biometricGraceSeconds,
                monospace: true,
                onSelected: (seconds) =>
                    update((c) => c.copyWith(biometricGraceSeconds: seconds)),
              ),
            ),

          SettingsSectionHeader(palette: p, title: shared.capturePrivacyTitle),
          _OptionBlock(
            palette: p,
            header: s.anrThresholdTitle,
            subtitle: s.anrThresholdSubtitle,
            child: SettingsChipRow<int>(
              palette: p,
              options: _anrOptions(s),
              selected: settings.anrThresholdMinutes,
              monospace: true,
              onSelected: (minutes) =>
                  update((c) => c.copyWith(anrThresholdMinutes: minutes)),
            ),
          ),
          _OptionBlock(
            palette: p,
            header: s.logRetentionTitle,
            subtitle: s.logRetentionSubtitle,
            child: SettingsChipRow<int>(
              palette: p,
              options: _retentionOptions(s),
              selected: settings.logRetentionMinutes,
              monospace: true,
              onSelected: (minutes) =>
                  update((c) => c.copyWith(logRetentionMinutes: minutes)),
            ),
          ),
          SettingsSwitchRow(
            palette: p,
            title: s.redactHeadersTitle,
            subtitle: settings.redactSensitiveHeaders
                ? s.redactMasking(redactHeaders)
                : s.redactRaw(redactHeaders),
            value: settings.redactSensitiveHeaders,
            onChanged: (v) =>
                update((c) => c.copyWith(redactSensitiveHeaders: v)),
          ),
          SettingsSwitchRow(
            palette: p,
            title: s.confirmClearTitle,
            subtitle: s.confirmClearSubtitle,
            value: !settings.confirmBeforeClear,
            onChanged: (v) => update((c) => c.copyWith(confirmBeforeClear: !v)),
          ),

          SettingsSectionHeader(palette: p, title: s.groupingSection),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SettingsGroupingCard(
              palette: p,
              settings: settings,
              onUpdate: update,
            ),
          ),

          SettingsSectionHeader(palette: p, title: s.networkSection),
          _OptionBlock(
            palette: p,
            subtitle: s.networkSubtitle,
            child: SettingsChipRow<NetworkSimulationMode>(
              palette: p,
              options: [
                for (final mode in NetworkSimulationMode.values)
                  SettingsChipOption(value: mode, label: s.networkModeLabel(mode)),
              ],
              selected: settings.networkSimulationMode,
              perRow: 3,
              onSelected: (mode) =>
                  update((c) => c.copyWith(networkSimulationMode: mode)),
            ),
          ),

          SettingsSectionHeader(
            palette: p,
            title: s.deviceStudioSection,
          ),
          SettingsDeviceStudioRow(
            palette: p,
            language: settings.language,
            onOpen: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AppTraceDeviceStudioScreen(palette: p),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showPermissionSheet(
    BuildContext context, {
    required String title,
    required String dismissLabel,
    required VoidCallback onDismiss,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: palette.surfaceContainerHigh,
      builder: (sheetContext) => SettingsPermissionSheet(
        palette: palette,
        title: title,
        dismissLabel: dismissLabel,
        onDismiss: () {
          Navigator.of(sheetContext).pop();
          onDismiss();
        },
      ),
    );
  }
}

class _OptionBlock extends StatelessWidget {
  final AppTracePalette palette;
  final String? header;
  final String? subtitle;
  final Widget child;

  const _OptionBlock({
    required this.palette,
    required this.child,
    this.header,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null) Text(header!, style: AppTraceTokens.labelMd(p.onSurface)),
          if (subtitle != null)
            Text(subtitle!, style: AppTraceTokens.bodySm(p.onSurfaceVariant)),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _SegmentRow<T> extends StatelessWidget {
  final AppTracePalette palette;
  final List<SettingsChipOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;

  const _SegmentRow({
    required this.palette,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          Expanded(
            child: SettingsSegmentPill(
              palette: palette,
              label: options[i].label,
              selected: options[i].value == selected,
              onTap: () => onSelected(options[i].value),
            ),
          ),
          if (i < options.length - 1) const SizedBox(width: 6),
        ],
      ],
    );
  }
}

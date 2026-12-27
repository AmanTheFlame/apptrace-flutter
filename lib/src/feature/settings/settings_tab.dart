import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/devtools/apptrace_feature_devtools.dart';

import 'settings_bubble_notifier.dart';
import 'settings_chip_row.dart';
import 'settings_device_studio_row.dart';
import 'settings_grouping_card.dart';
import 'settings_labels.dart';
import 'settings_permission_sheet.dart';
import 'settings_section_header.dart';
import 'settings_segment_pill.dart';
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

  static const _graceOptions = [
    SettingsChipOption(value: 0, label: '0s'),
    SettingsChipOption(value: 30, label: '30s'),
    SettingsChipOption(value: 60, label: '1m'),
    SettingsChipOption(value: 300, label: '5m'),
    SettingsChipOption(value: 900, label: '15m'),
  ];

  static const _anrOptions = [
    SettingsChipOption(value: 1, label: '1m'),
    SettingsChipOption(value: 2, label: '2m'),
    SettingsChipOption(value: 3, label: '3m'),
    SettingsChipOption(value: 5, label: '5m'),
    SettingsChipOption(value: 10, label: '10m'),
  ];

  static const _retentionOptions = [
    SettingsChipOption(value: 5, label: '5m'),
    SettingsChipOption(value: 15, label: '15m'),
    SettingsChipOption(value: 30, label: '30m'),
    SettingsChipOption(value: 60, label: '1h'),
    SettingsChipOption(value: 1440, label: '24h'),
  ];

  static const _bubbleSizeOptions = [
    SettingsChipOption(value: BubbleSize.small, label: 'Small'),
    SettingsChipOption(value: BubbleSize.medium, label: 'Medium'),
    SettingsChipOption(value: BubbleSize.large, label: 'Large'),
  ];

  static const _themeOptions = [
    SettingsChipOption(value: ThemeMode.light, label: 'Light'),
    SettingsChipOption(value: ThemeMode.dark, label: 'Dark'),
    SettingsChipOption(value: ThemeMode.system, label: 'System'),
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
    final config = ref.watch(appTraceConfigProvider);
    final bubble = ref.watch(settingsBubbleProvider);
    final bubbleController = ref.read(settingsBubbleProvider.notifier);
    final update = ref.read(appTraceSettingsProvider.notifier).update;

    ref.listen<bool>(
      settingsBubbleProvider.select((s) => s.showOverlayPermissionSheet),
      (_, show) {
        if (!show) return;
        _showPermissionSheet(
          context,
          title: SettingsLabels.bubbleTitle,
          onDismiss: bubbleController.dismissOverlayPermissionSheet,
        );
      },
    );
    ref.listen<bool>(
      settingsBubbleProvider.select((s) => s.showNotificationPermissionSheet),
      (_, show) {
        if (!show) return;
        _showPermissionSheet(
          context,
          title: SettingsLabels.notificationsTitle,
          onDismiss: bubbleController.dismissNotificationPermissionSheet,
        );
      },
    );

    final bubbleStatus = !bubble.notifGranted && !bubble.overlayGranted
        ? SettingsLabels.bubbleNeedsPermissions
        : !bubble.notifGranted
        ? SettingsLabels.bubbleNeedsNotification
        : !bubble.overlayGranted
        ? SettingsLabels.bubbleNeedsOverlay
        : SettingsLabels.permissionAllowed;
    final bubbleStatusColor = bubbleStatus == SettingsLabels.permissionAllowed
        ? p.success
        : p.warning;
    final notifStatus = bubble.notifGranted
        ? SettingsLabels.permissionAllowed
        : SettingsLabels.permissionOff;

    final redactHeaders = _titleCaseHeaders(config.redactedHeaders.toList());

    return ColoredBox(
      color: p.surface,
      child: ListView(
        padding: padding ?? const EdgeInsets.only(bottom: 24),
        children: [
          SettingsSectionHeader(palette: p, title: SettingsLabels.themeSection),
          _OptionBlock(
            palette: p,
            subtitle: SettingsLabels.themeSubtitle,
            child: _SegmentRow<ThemeMode>(
              palette: p,
              options: _themeOptions,
              selected: settings.themeMode,
              onSelected: (mode) => update((c) => c.copyWith(themeMode: mode)),
            ),
          ),
          SettingsSectionHeader(palette: p, title: SettingsLabels.languageSection),
          _OptionBlock(
            palette: p,
            subtitle: SettingsLabels.languageSubtitle,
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
            title: SettingsLabels.compactDensityTitle,
            subtitle: SettingsLabels.compactDensitySubtitle,
            value: settings.compactDensity,
            onChanged: (v) => update((c) => c.copyWith(compactDensity: v)),
          ),

          SettingsSectionHeader(
            palette: p,
            title: SettingsLabels.permissionsSection,
          ),
          SettingsSwitchRow(
            palette: p,
            title: SettingsLabels.notificationsTitle,
            subtitle: SettingsLabels.notificationsSubtitle,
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
            title: SettingsLabels.bubbleTitle,
            subtitle: SettingsLabels.bubbleSubtitle,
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
              header: SettingsLabels.bubbleHeight,
              subtitle: SettingsLabels.bubbleNote,
              child: SettingsChipRow<BubbleSize>(
                palette: p,
                options: _bubbleSizeOptions,
                selected: settings.bubbleSize,
                onSelected: (size) =>
                    update((c) => c.copyWith(bubbleSize: size)),
              ),
            ),
            SettingsSwitchRow(
              palette: p,
              title: SettingsLabels.autoCloseBubble,
              value: settings.autoCloseBubbleOnTaskRemoved,
              onChanged: (v) =>
                  update((c) => c.copyWith(autoCloseBubbleOnTaskRemoved: v)),
            ),
          ],
          SettingsSwitchRow(
            palette: p,
            title: SettingsLabels.persistentNotificationTitle,
            subtitle: SettingsLabels.persistentNotificationSubtitle,
            value: settings.persistentNotificationEnabled,
            onChanged: (v) =>
                update((c) => c.copyWith(persistentNotificationEnabled: v)),
          ),
          SettingsSwitchRow(
            palette: p,
            title: SettingsLabels.vibrationTitle,
            subtitle: SettingsLabels.vibrationSubtitle,
            value: settings.vibrateOnAlert,
            onChanged: (v) => update((c) => c.copyWith(vibrateOnAlert: v)),
          ),

          SettingsSectionHeader(palette: p, title: SettingsLabels.securitySection),
          SettingsSwitchRow(
            palette: p,
            title: SettingsLabels.biometricTitle,
            subtitle: SettingsLabels.biometricSubtitle,
            value: settings.biometricLockEnabled,
            onChanged: (v) =>
                update((c) => c.copyWith(biometricLockEnabled: v)),
          ),
          if (settings.biometricLockEnabled)
            _OptionBlock(
              palette: p,
              header: SettingsLabels.unlockGracePeriod,
              subtitle: SettingsLabels.unlockGraceSubtitle,
              child: SettingsChipRow<int>(
                palette: p,
                options: _graceOptions,
                selected: settings.biometricGraceSeconds,
                monospace: true,
                onSelected: (seconds) =>
                    update((c) => c.copyWith(biometricGraceSeconds: seconds)),
              ),
            ),

          SettingsSectionHeader(palette: p, title: SettingsLabels.captureSection),
          _OptionBlock(
            palette: p,
            header: SettingsLabels.anrThresholdTitle,
            subtitle: SettingsLabels.anrThresholdSubtitle,
            child: SettingsChipRow<int>(
              palette: p,
              options: _anrOptions,
              selected: settings.anrThresholdMinutes,
              monospace: true,
              onSelected: (minutes) =>
                  update((c) => c.copyWith(anrThresholdMinutes: minutes)),
            ),
          ),
          _OptionBlock(
            palette: p,
            header: SettingsLabels.logRetentionTitle,
            subtitle: SettingsLabels.logRetentionSubtitle,
            child: SettingsChipRow<int>(
              palette: p,
              options: _retentionOptions,
              selected: settings.logRetentionMinutes,
              monospace: true,
              onSelected: (minutes) =>
                  update((c) => c.copyWith(logRetentionMinutes: minutes)),
            ),
          ),
          SettingsSwitchRow(
            palette: p,
            title: SettingsLabels.redactHeadersTitle,
            subtitle: settings.redactSensitiveHeaders
                ? '${SettingsLabels.redactMaskingPrefix}$redactHeaders'
                : '${SettingsLabels.redactRawPrefix}$redactHeaders)',
            value: settings.redactSensitiveHeaders,
            onChanged: (v) =>
                update((c) => c.copyWith(redactSensitiveHeaders: v)),
          ),
          SettingsSwitchRow(
            palette: p,
            title: SettingsLabels.confirmClearTitle,
            subtitle: SettingsLabels.confirmClearSubtitle,
            value: !settings.confirmBeforeClear,
            onChanged: (v) => update((c) => c.copyWith(confirmBeforeClear: !v)),
          ),

          SettingsSectionHeader(palette: p, title: SettingsLabels.groupingSection),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SettingsGroupingCard(
              palette: p,
              settings: settings,
              onUpdate: update,
            ),
          ),

          SettingsSectionHeader(palette: p, title: SettingsLabels.networkSection),
          _OptionBlock(
            palette: p,
            subtitle: SettingsLabels.networkSubtitle,
            child: SettingsChipRow<NetworkSimulationMode>(
              palette: p,
              options: [
                for (final mode in NetworkSimulationMode.values)
                  SettingsChipOption(value: mode, label: mode.label),
              ],
              selected: settings.networkSimulationMode,
              perRow: 3,
              onSelected: (mode) =>
                  update((c) => c.copyWith(networkSimulationMode: mode)),
            ),
          ),

          SettingsSectionHeader(
            palette: p,
            title: SettingsLabels.deviceStudioSection,
          ),
          SettingsDeviceStudioRow(
            palette: p,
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
    required VoidCallback onDismiss,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: palette.surfaceContainerHigh,
      builder: (sheetContext) => SettingsPermissionSheet(
        palette: palette,
        title: title,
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

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:apptrace_flutter/src/core/common/l10n/apptrace_strings.dart';
import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/devtools/apptrace_feature_devtools.dart';
import 'package:apptrace_flutter/src/feature/lock/apptrace_feature_lock.dart';

import 'settings_bubble_notifier.dart';
import 'settings_chip_row.dart';
import 'settings_choice_block.dart';
import 'settings_device_studio_row.dart';
import 'settings_grouping_card.dart';
import 'settings_link.dart';
import 'settings_permission_sheet.dart';
import 'settings_row.dart';
import 'settings_section.dart';
import 'settings_segmented_control.dart';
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

  static bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static FloatingMode get _bubbleModeForPlatform =>
      _isAndroid ? FloatingMode.systemBubble : FloatingMode.inAppOverlay;

  static Future<PermissionStatus> _notificationStatus() async {
    if (kIsWeb) return PermissionStatus.granted;
    try {
      return await Permission.notification.status;
    } on MissingPluginException {
      return PermissionStatus.granted;
    } on PlatformException {
      return PermissionStatus.granted;
    }
  }

  static Future<bool> _overlayGranted() async {
    if (!_isAndroid) return true;
    try {
      final status = await Permission.systemAlertWindow.status;
      return status.isGranted;
    } on MissingPluginException {
      return true;
    } on PlatformException {
      return true;
    }
  }

  static bool _isNotificationAllowed(PermissionStatus status) {
    return status.isGranted || status.isLimited || status.isProvisional;
  }

  static Future<PermissionStatus> _requestNotificationPermission() async {
    if (kIsWeb) return PermissionStatus.granted;
    try {
      return await Permission.notification.request();
    } on MissingPluginException {
      return PermissionStatus.granted;
    } on PlatformException {
      return PermissionStatus.granted;
    }
  }

  static Future<bool> _requestOverlayPermission() async {
    if (!_isAndroid) return true;
    try {
      final status = await Permission.systemAlertWindow.request();
      return status.isGranted;
    } on MissingPluginException {
      return true;
    } on PlatformException {
      return true;
    }
  }

  static Future<void> _openSystemSettings() async {
    try {
      await openAppSettings();
    } on MissingPluginException {
      // no-op fallback when plugin is unavailable in current runtime instance
    } on PlatformException {
      // no-op fallback when settings open is unsupported
    }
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

    final bubblePermissionRequired = _isAndroid;
    final bubbleAllowed = !bubblePermissionRequired ||
        (bubble.notifGranted && bubble.overlayGranted);
    final bubbleStatus = !bubblePermissionRequired
        ? s.permissionAllowed
        : !bubble.notifGranted && !bubble.overlayGranted
        ? s.bubbleNeedsPermissions
        : !bubble.notifGranted
        ? s.bubbleNeedsNotification
        : !bubble.overlayGranted
        ? s.bubbleNeedsOverlay
        : s.permissionAllowed;
    final bubbleStatusColor = bubbleAllowed ? p.success : p.warning;
    final notifStatus = settings.persistentNotificationEnabled
        ? (bubble.notifGranted ? s.permissionAllowed : s.permissionOff)
        : s.permissionOff;

    final redactHeaders = _titleCaseHeaders(config.redactedHeaders.toList());

    return ColoredBox(
      color: p.surface,
      child: ListView(
        padding: padding ?? const EdgeInsets.only(bottom: 24),
        children: [
          SettingsSection(
            palette: p,
            title: s.appearanceSection,
            showTopDivider: false,
            children: [
              SettingsRow(
                palette: p,
                title: s.themeTitle,
                subtitle: s.themeSubtitle,
                trailing: SettingsSegmentedControl<ThemeMode>(
                  palette: p,
                  options: _themeOptions(shared),
                  selected: settings.themeMode,
                  onSelected: (mode) =>
                      update((c) => c.copyWith(themeMode: mode)),
                ),
              ),
              SettingsRow(
                palette: p,
                title: s.languageTitle,
                subtitle: s.languageSubtitle,
                trailing: SettingsSegmentedControl<AppTraceLanguage>(
                  palette: p,
                  options: [
                    for (final lang in AppTraceLanguage.values)
                      SettingsChipOption(value: lang, label: lang.label),
                  ],
                  selected: settings.language,
                  onSelected: (lang) =>
                      update((c) => c.copyWith(language: lang)),
                ),
              ),
              SettingsSwitchRow(
                palette: p,
                title: s.compactDensityTitle,
                subtitle: s.compactDensitySubtitle,
                value: settings.compactDensity,
                onChanged: (v) => update((c) => c.copyWith(compactDensity: v)),
              ),
            ],
          ),

          SettingsSection(
            palette: p,
            title: s.permissionsSection,
            children: [
              SettingsSwitchRow(
                palette: p,
                title: s.notificationsTitle,
                subtitle: s.notificationsSubtitle,
                value: settings.persistentNotificationEnabled,
                statusLabel: notifStatus,
                statusColor: settings.persistentNotificationEnabled
                    ? p.success
                    : p.warning,
                onChanged: (v) async {
                  if (!v) {
                    update(
                      (c) => c.copyWith(persistentNotificationEnabled: false),
                    );
                    return;
                  }
                  var notifStatus = await _notificationStatus();
                  if (!_isNotificationAllowed(notifStatus)) {
                    notifStatus = await _requestNotificationPermission();
                  }
                  final granted = _isNotificationAllowed(notifStatus);
                  bubbleController.syncPermissions(
                    notifGranted: granted,
                    overlayGranted: await _overlayGranted(),
                    bubbleModeOnEnable: _bubbleModeForPlatform,
                    updateSettings: update,
                  );
                  if (!granted) {
                    if (notifStatus.isPermanentlyDenied ||
                        notifStatus.isRestricted) {
                      await _openSystemSettings();
                    }
                    bubbleController.openNotificationPermissionSheet();
                    return;
                  }
                  update((c) => c.copyWith(persistentNotificationEnabled: true));
                },
              ),
              SettingsSwitchRow(
                palette: p,
                title: s.bubbleTitle,
                subtitle: s.bubbleSubtitle,
                value: settings.floatingBubbleEnabled,
                statusLabel: bubbleStatus,
                statusColor: bubbleStatusColor,
                onChanged: (v) async {
                  if (!v) {
                    bubbleController.toggleBubble(
                      enable: false,
                      hasNotifPermission: bubble.notifGranted,
                      hasOverlayPermission: bubble.overlayGranted,
                      bubbleModeOnEnable: _bubbleModeForPlatform,
                      updateSettings: update,
                    );
                    return;
                  }
                  PermissionStatus notifStatus = PermissionStatus.granted;
                  var notifGranted = true;
                  var overlayGranted = true;
                  if (_isAndroid) {
                    notifStatus = await _notificationStatus();
                    if (!_isNotificationAllowed(notifStatus)) {
                      notifStatus = await _requestNotificationPermission();
                    }
                    notifGranted = _isNotificationAllowed(notifStatus);
                    if (!notifGranted &&
                        (notifStatus.isPermanentlyDenied ||
                            notifStatus.isRestricted)) {
                      await _openSystemSettings();
                    }
                    overlayGranted = await _overlayGranted()
                        ? true
                        : await _requestOverlayPermission();
                  }
                  bubbleController.toggleBubble(
                    enable: true,
                    hasNotifPermission: notifGranted,
                    hasOverlayPermission: overlayGranted,
                    bubbleModeOnEnable: _bubbleModeForPlatform,
                    updateSettings: update,
                  );
                },
                footer: !_isAndroid || bubble.overlayGranted
                    ? null
                    : SettingsLink(
                        palette: p,
                        label: s.grantOverlayPermission,
                        onTap: () async {
                          if (_isAndroid) {
                            await _openSystemSettings();
                            return;
                          }
                          _showPermissionSheet(
                            context,
                            title: s.bubbleTitle,
                            dismissLabel: s.dismiss,
                            onDismiss:
                                bubbleController.dismissOverlayPermissionSheet,
                          );
                        },
                      ),
              ),
              if (settings.floatingBubbleEnabled) ...[
                SettingsChoiceBlock(
                  palette: p,
                  title: s.bubbleHeight,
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
                  onChanged: (v) => update(
                    (c) => c.copyWith(autoCloseBubbleOnTaskRemoved: v),
                  ),
                ),
              ],
              SettingsSwitchRow(
                palette: p,
                title: s.vibrationTitle,
                subtitle: s.vibrationSubtitle,
                value: settings.vibrateOnAlert,
                onChanged: (v) => update((c) => c.copyWith(vibrateOnAlert: v)),
              ),
            ],
          ),

          SettingsSection(
            palette: p,
            title: s.securitySection,
            children: [
              if (!kIsWeb)
                SettingsSwitchRow(
                  palette: p,
                  title: s.biometricTitle,
                  subtitle: s.biometricSubtitle,
                  value: settings.biometricLockEnabled,
                  onChanged: (v) =>
                      update((c) => c.copyWith(biometricLockEnabled: v)),
                  footer: SettingsLink(
                    palette: p,
                    label: s.viewLockScreen,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const BiometricLockScreen(),
                      ),
                    ),
                  ),
                ),
              if (!kIsWeb && settings.biometricLockEnabled)
                SettingsChoiceBlock(
                  palette: p,
                  title: s.unlockGracePeriod,
                  subtitle: s.unlockGraceSubtitle,
                  valueLabel: s.durationSeconds(settings.biometricGraceSeconds),
                  child: SettingsChipRow<int>(
                    palette: p,
                    options: _graceOptions(s),
                    selected: settings.biometricGraceSeconds,
                    monospace: true,
                    onSelected: (seconds) => update(
                      (c) => c.copyWith(biometricGraceSeconds: seconds),
                    ),
                  ),
                ),
              SettingsSwitchRow(
                palette: p,
                title: s.blockScreenshotsTitle,
                subtitle: s.blockScreenshotsSubtitle,
                value: settings.blockScreenshots,
                onChanged: (v) =>
                    update((c) => c.copyWith(blockScreenshots: v)),
              ),
            ],
          ),

          SettingsSection(
            palette: p,
            title: s.capturePrivacySection,
            children: [
              SettingsChoiceBlock(
                palette: p,
                title: s.anrThresholdTitle,
                subtitle: s.anrThresholdSubtitle,
                valueLabel: s.milliseconds(settings.anrThresholdMs),
                child: SettingsChipRow<int>(
                  palette: p,
                  options: _anrOptions(s),
                  selected: settings.anrThresholdMinutes,
                  monospace: true,
                  onSelected: (minutes) =>
                      update((c) => c.copyWith(anrThresholdMinutes: minutes)),
                ),
              ),
              SettingsChoiceBlock(
                palette: p,
                title: s.logRetentionTitle,
                subtitle: s.logRetentionSubtitle,
                valueLabel: s.durationMinutes(settings.logRetentionMinutes),
                child: SettingsChipRow<int>(
                  palette: p,
                  options: _retentionOptions(s),
                  selected: settings.logRetentionMinutes,
                  monospace: true,
                  onSelected: (minutes) =>
                      update((c) => c.copyWith(logRetentionMinutes: minutes)),
                ),
              ),
              SettingsRow(
                palette: p,
                title: s.redactHeadersTitle,
                subtitle: redactHeaders,
                monospaceSubtitle: true,
              ),
              SettingsSwitchRow(
                palette: p,
                title: s.confirmClearTitle,
                subtitle: s.confirmClearSubtitle,
                value: !settings.confirmBeforeClear,
                onChanged: (v) =>
                    update((c) => c.copyWith(confirmBeforeClear: !v)),
              ),
            ],
          ),

          SettingsSection(
            palette: p,
            title: s.groupingSection,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: SettingsGroupingCard(
                  palette: p,
                  settings: settings,
                  onUpdate: update,
                ),
              ),
            ],
          ),

          SettingsSection(
            palette: p,
            title: s.networkSection,
            children: [
              SettingsChoiceBlock(
                palette: p,
                subtitle: s.networkSubtitle,
                child: SettingsChipRow<NetworkSimulationMode>(
                  palette: p,
                  options: [
                    for (final mode in NetworkSimulationMode.values)
                      SettingsChipOption(
                        value: mode,
                        label: s.networkModeLabel(mode),
                      ),
                  ],
                  selected: settings.networkSimulationMode,
                  perRow: 3,
                  onSelected: (mode) =>
                      update((c) => c.copyWith(networkSimulationMode: mode)),
                ),
              ),
            ],
          ),

          SettingsSection(
            palette: p,
            title: s.deviceStudioSection,
            children: [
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

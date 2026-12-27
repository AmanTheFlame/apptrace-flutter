import 'package:apptrace_flutter/src/data/repositories/shared_prefs_settings_repository.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SharedPrefsSettingsRepository', () {
    test('empty preferences resolve to the Android defaults', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = SharedPrefsSettingsRepository.withPreferences(
        await SharedPreferences.getInstance(),
      );
      const defaults = AppTraceSettings();
      expect(repo.current.themeMode, defaults.themeMode);
      expect(repo.current.floatingMode, defaults.floatingMode);
      expect(repo.current.anrThresholdMinutes, defaults.anrThresholdMinutes);
      expect(repo.current.logRetentionMinutes, defaults.logRetentionMinutes);
      expect(repo.current.groupHttpItemsEnabled, defaults.groupHttpItemsEnabled);
    });

    test('updates persist and reload through the same preferences', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      SharedPrefsSettingsRepository.withPreferences(prefs).update(
        (current) => current.copyWith(
          themeMode: ThemeMode.dark,
          floatingMode: FloatingMode.systemBubble,
          anrThresholdMinutes: 7,
          groupHttpItemsEnabled: true,
        ),
      );

      final reloaded = SharedPrefsSettingsRepository.withPreferences(prefs);
      expect(reloaded.current.themeMode, ThemeMode.dark);
      expect(reloaded.current.floatingMode, FloatingMode.systemBubble);
      expect(reloaded.current.anrThresholdMinutes, 7);
      expect(reloaded.current.groupHttpItemsEnabled, isTrue);
    });

    test('ANR and retention minutes are clamped to at least one', () async {
      SharedPreferences.setMockInitialValues({
        'anr_threshold_minutes': 0,
        'log_retention_minutes': -5,
      });
      final repo = SharedPrefsSettingsRepository.withPreferences(
        await SharedPreferences.getInstance(),
      );
      expect(repo.current.anrThresholdMinutes, 1);
      expect(repo.current.logRetentionMinutes, 1);
    });
  });
}

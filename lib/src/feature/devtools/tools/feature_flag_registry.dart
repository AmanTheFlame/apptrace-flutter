import 'package:flutter/foundation.dart';

/// Single feature flag or Remote Config entry managed by [FeatureFlagRegistry].
class FeatureFlagEntry {
  final String key;
  final String defaultValue;
  final String? overrideValue;
  final bool isBoolean;

  const FeatureFlagEntry({
    required this.key,
    required this.defaultValue,
    this.overrideValue,
    this.isBoolean = false,
  });

  String get effectiveValue => overrideValue ?? defaultValue;
  bool get isOverridden => overrideValue != null;

  FeatureFlagEntry copyWith({
    String? defaultValue,
    Object? overrideValue = _sentinel,
    bool? isBoolean,
  }) {
    return FeatureFlagEntry(
      key: key,
      defaultValue: defaultValue ?? this.defaultValue,
      overrideValue: identical(overrideValue, _sentinel)
          ? this.overrideValue
          : overrideValue as String?,
      isBoolean: isBoolean ?? this.isBoolean,
    );
  }

  static const Object _sentinel = Object();
}

/// Lightweight in-memory feature flag / Remote Config override store
/// matching `FeatureFlagRegistry` on Android.
class FeatureFlagRegistry {
  FeatureFlagRegistry._();

  static final ValueNotifier<List<FeatureFlagEntry>> notifier =
      ValueNotifier<List<FeatureFlagEntry>>(const []);

  static List<FeatureFlagEntry> get flags => notifier.value;

  static void registerBoolean(String key, {required bool defaultValue}) {
    _upsert(
      FeatureFlagEntry(
        key: key,
        defaultValue: defaultValue.toString(),
        isBoolean: true,
      ),
    );
  }

  static void registerString(String key, {required String defaultValue}) {
    _upsert(
      FeatureFlagEntry(
        key: key,
        defaultValue: defaultValue,
        isBoolean: false,
      ),
    );
  }

  static void registerAll(Map<String, Object> flags) {
    flags.forEach((key, value) {
      if (value is bool) {
        registerBoolean(key, defaultValue: value);
      } else {
        registerString(key, defaultValue: value.toString());
      }
    });
  }

  static void setOverride(String key, String value) {
    final current = List<FeatureFlagEntry>.from(notifier.value);
    final idx = current.indexWhere((f) => f.key == key);
    if (idx >= 0) {
      current[idx] = current[idx].copyWith(overrideValue: value);
    } else {
      final lower = value.toLowerCase();
      current.add(
        FeatureFlagEntry(
          key: key,
          defaultValue: value,
          overrideValue: value,
          isBoolean: lower == 'true' || lower == 'false',
        ),
      );
    }
    notifier.value = List<FeatureFlagEntry>.unmodifiable(current);
  }

  static void clearOverride(String key) {
    notifier.value = List<FeatureFlagEntry>.unmodifiable(
      notifier.value.map(
        (f) => f.key == key ? f.copyWith(overrideValue: null) : f,
      ),
    );
  }

  static bool getBoolean(String key, {required bool fallback}) {
    for (final f in notifier.value) {
      if (f.key == key) {
        switch (f.effectiveValue) {
          case 'true':
            return true;
          case 'false':
            return false;
          default:
            return fallback;
        }
      }
    }
    return fallback;
  }


  static String getString(String key, {required String fallback}) {
    for (final f in notifier.value) {
      if (f.key == key) return f.effectiveValue;
    }
    return fallback;
  }

  static void clearAll() {
    notifier.value = const [];
  }

  static void _upsert(FeatureFlagEntry entry) {
    final current = List<FeatureFlagEntry>.from(notifier.value);
    final idx = current.indexWhere((f) => f.key == entry.key);
    if (idx >= 0) {
      current[idx] = entry.copyWith(overrideValue: current[idx].overrideValue);
    } else {
      current.add(entry);
    }
    notifier.value = List<FeatureFlagEntry>.unmodifiable(current);
  }
}

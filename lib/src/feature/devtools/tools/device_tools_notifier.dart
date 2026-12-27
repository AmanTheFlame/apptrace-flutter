import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../devtools_strings.dart';
import 'app_file_browser.dart';
import 'background_jobs_registry.dart';
import 'device_info_collector.dart';
import 'feature_flag_registry.dart';
import 'layout_inspector_helper.dart';

/// Opens a URI in an external application. Returns `false` when nothing handles it.
typedef UriLauncher = Future<bool> Function(Uri uri);

/// Resolves the app's cache or files directory for the Tools tab.
typedef AppDirectoryResolver = Future<Directory> Function({required bool cache});

final urlLauncherProvider = Provider<UriLauncher>(
  (ref) => (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

final appDirectoryResolverProvider = Provider<AppDirectoryResolver>(
  (ref) =>
      ({required bool cache}) =>
          cache ? getTemporaryDirectory() : getApplicationDocumentsDirectory(),
);

const int recentDeeplinkLimit = 5;

class DeviceToolsState {
  final List<String> recentDeeplinks;
  final String? deeplinkError;
  final bool browserUsesCache;
  final String? browserRootPath;
  final String? browserPath;
  final List<AppFileEntry> browserEntries;
  final String? layoutTree;

  const DeviceToolsState({
    this.recentDeeplinks = const [],
    this.deeplinkError,
    this.browserUsesCache = true,
    this.browserRootPath,
    this.browserPath,
    this.browserEntries = const [],
    this.layoutTree,
  });

  DeviceToolsState copyWith({
    List<String>? recentDeeplinks,
    String? deeplinkError,
    bool clearDeeplinkError = false,
    bool? browserUsesCache,
    String? browserRootPath,
    String? browserPath,
    List<AppFileEntry>? browserEntries,
    String? layoutTree,
  }) {
    return DeviceToolsState(
      recentDeeplinks: recentDeeplinks ?? this.recentDeeplinks,
      deeplinkError:
          clearDeeplinkError ? null : (deeplinkError ?? this.deeplinkError),
      browserUsesCache: browserUsesCache ?? this.browserUsesCache,
      browserRootPath: browserRootPath ?? this.browserRootPath,
      browserPath: browserPath ?? this.browserPath,
      browserEntries: browserEntries ?? this.browserEntries,
      layoutTree: layoutTree ?? this.layoutTree,
    );
  }
}

final deviceToolsProvider =
    NotifierProvider<DeviceToolsNotifier, DeviceToolsState>(
      DeviceToolsNotifier.new,
    );

/// Business logic for the Device Studio Tools tab. Widgets only render state
/// and forward user actions here.
class DeviceToolsNotifier extends Notifier<DeviceToolsState> {
  @override
  DeviceToolsState build() => const DeviceToolsState();

  /// Launches [raw] as a deeplink. Returns the error text on failure, or null on success.
  Future<String?> launchDeeplink(
    String raw, {
    required DevtoolsStrings strings,
  }) async {
    final normalized = DeviceInfoCollector.normalizeDeeplink(raw);
    if (normalized == null) return null;

    final recent = [
      normalized,
      ...state.recentDeeplinks.where((e) => e != normalized),
    ].take(recentDeeplinkLimit).toList(growable: false);

    String? error;
    try {
      final launched = await ref.read(urlLauncherProvider)(Uri.parse(normalized));
      if (!launched) error = strings.deeplinkNoActivity(normalized);
    } catch (_) {
      error = strings.deeplinkNoActivity(normalized);
    }

    state = state.copyWith(
      recentDeeplinks: recent,
      deeplinkError: error,
      clearDeeplinkError: error == null,
    );
    return error;
  }

  /// Deletes every child of the app cache directory. Returns the number of items removed.
  Future<int> clearCache() async {
    final dir = await ref.read(appDirectoryResolverProvider)(cache: true);
    if (!await dir.exists()) return 0;
    var deleted = 0;
    await for (final entity in dir.list()) {
      try {
        await entity.delete(recursive: true);
        deleted++;
      } catch (_) {}
    }
    return deleted;
  }

  Future<void> selectBrowserRoot({required bool cache}) async {
    final root = await ref.read(appDirectoryResolverProvider)(cache: cache);
    state = state.copyWith(
      browserUsesCache: cache,
      browserRootPath: root.path,
    );
    await openBrowserPath(root.path);
  }

  Future<void> openBrowserPath(String path) async {
    final dir = Directory(path);
    final entries = dir.existsSync()
        ? AppFileBrowser.listEntries(dir)
        : const <AppFileEntry>[];
    state = state.copyWith(browserPath: path, browserEntries: entries);
  }

  Future<void> browserUp() async {
    final current = state.browserPath;
    final root = state.browserRootPath;
    if (current == null || root == null || current == root) return;
    await openBrowserPath(Directory(current).parent.path);
  }

  /// Returns true when the entry was removed.
  bool deleteBrowserEntry(AppFileEntry entry) {
    final ok = AppFileBrowser.deleteEntry(entry.path);
    final current = state.browserPath;
    if (current != null) {
      openBrowserPath(current);
    }
    return ok;
  }

  void setLayoutNodes(
    List<LayoutNodeSnapshot> nodes, {
    required DevtoolsStrings strings,
  }) {
    state = state.copyWith(
      layoutTree: nodes.isEmpty
          ? strings.noActiveWindow
          : LayoutInspectorHelper.formatTree(nodes),
    );
  }

  void applyFlagOverride(String key, String value) {
    final trimmed = key.trim();
    if (trimmed.isEmpty) return;
    FeatureFlagRegistry.setOverride(
      trimmed,
      value.trim().isEmpty ? 'true' : value.trim(),
    );
  }

  void resetFlagOverride(String key) => FeatureFlagRegistry.clearOverride(key);

  void clearBackgroundJobs() => BackgroundJobsRegistry.clear();
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/feature/devtools/devtools_strings.dart';
import 'package:apptrace_flutter/src/feature/devtools/tools/device_tools_notifier.dart';

void main() {
  group('DeviceToolsNotifier deeplink', () {
    test('reports the Android no-activity error when launch fails', () async {
      final container = ProviderContainer(
        overrides: [
          urlLauncherProvider.overrideWithValue((uri) async => false),
        ],
      );
      addTearDown(container.dispose);

      final error = await container
          .read(deviceToolsProvider.notifier)
          .launchDeeplink('myapp://product/42', strings: DevtoolsStrings.english);

      expect(error, 'No activity found for URI: myapp://product/42');
      expect(
        container.read(deviceToolsProvider).deeplinkError,
        DevtoolsStrings.english.deeplinkNoActivity('myapp://product/42'),
      );
    });

    test('clears the error after a successful launch', () async {
      var launches = 0;
      final container = ProviderContainer(
        overrides: [
          urlLauncherProvider.overrideWithValue((uri) async {
            launches++;
            return launches > 1;
          }),
        ],
      );
      addTearDown(container.dispose);
      final notifier = container.read(deviceToolsProvider.notifier);

      await notifier.launchDeeplink('myapp://product/42', strings: DevtoolsStrings.english);
      expect(container.read(deviceToolsProvider).deeplinkError, isNotNull);

      final error = await notifier.launchDeeplink('myapp://product/42', strings: DevtoolsStrings.english);

      expect(error, isNull);
      expect(container.read(deviceToolsProvider).deeplinkError, isNull);
    });
  });

  group('DeviceToolsNotifier clearCache', () {
    late Directory cacheDir;

    setUp(() {
      cacheDir = Directory('.dart_tool/tools_clear_cache_test')
        ..createSync(recursive: true);
    });

    tearDown(() {
      if (cacheDir.existsSync()) cacheDir.deleteSync(recursive: true);
    });

    test('deletes every cache item and returns the count', () async {
      File('${cacheDir.path}/a.tmp').writeAsStringSync('a');
      Directory('${cacheDir.path}/nested').createSync();
      File('${cacheDir.path}/nested/b.tmp').writeAsStringSync('b');

      final container = ProviderContainer(
        overrides: [
          appDirectoryResolverProvider.overrideWithValue(
            ({required bool cache}) async => cacheDir,
          ),
        ],
      );
      addTearDown(container.dispose);

      final deleted =
          await container.read(deviceToolsProvider.notifier).clearCache();

      expect(deleted, 2);
      expect(cacheDir.listSync(), isEmpty);
    });
  });
}

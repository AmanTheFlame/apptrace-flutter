import 'logcat_entry.dart';

/// Port of Android `LogcatParser`: line parsing, level tabs and system-noise
/// filtering with the same semantics.
abstract final class LogcatParser {
  static const int maxLines = 500;
  static const List<String> levels = ['ALL', 'D', 'I', 'W', 'E'];

  static final RegExp _timeRegex = RegExp(
    r'^(\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}\.\d{3})\s+([VDIWEAF])/(.+?)\s*\(\s*(\d+)\):\s*(.*)$',
  );

  static const Set<String> _systemNoiseExactTags = {
    'Activity',
    'ActivityThread',
    'AppScoutStateMachine',
    'AssetManager',
    'AutofillManager',
    'BLASTBufferQueue',
    'Binder',
    'BpBinder',
    'BufferQueueConsumer',
    'BufferQueueProducer',
    'Choreographer',
    'CompatChangeReporter',
    'ComputilityLevel',
    'Configuration',
    'ContentCatcher',
    'ContentCatcherManager',
    'DecorView',
    'DecorViewImmersiveImpl',
    'DesktopModeFlags',
    'DisplayEventReceiver',
    'DisplayManager',
    'EGL_emulation',
    'ForceDark',
    'GraphicsEnvironment',
    'HWUI',
    'HandWritingStubImpl',
    'ImeTracker',
    'InputEventReceiver',
    'InputMethodManager',
    'InsetsAnimationCtrlImpl',
    'InsetsController',
    'InsetsSource',
    'InteractionJankMonitor',
    'Interceptor_Catcher',
    'LB',
    'MIUIInput',
    'MiInputConsumer',
    'MiuiMultiWindowUtils',
    'NativeTurboSchedManagerJni',
    'OpenGLRenderer',
    'PowerHalMgrImpl',
    'ProfileInstaller',
    'ResourceType',
    'Resources',
    'ScrollIdentify',
    'SettingTrigger',
    'Surface',
    'ViewContentFactory',
    'ViewRootImpl',
    'ViewRootImplStubImpl',
    'WindowOnBackDispatcher',
    'WmSystemUiDebug',
    'ashmem',
    'libc',
    'libEGL',
    'nativeloader',
  };

  static const List<String> _systemNoisePrefixes = [
    'VRI[',
    'ViewRootImpl',
    'BLASTBufferQueue',
    'BufferQueue',
    'Gralloc',
    'Adreno',
    'mali',
    'MIUI',
    'Miui',
    'PowerHal',
    'NativeTurboSched',
    'Insets',
    'DecorView',
    'ContentCatcher',
    'HandWriting',
    'WindowOnBack',
    'studio.',
  ];

  static const List<String> _artNoiseMessagePrefixes = [
    'hiddenapi:',
    'Redefining intrinsic method',
    'Suspending all threads',
    'Background concurrent',
    'Explicit concurrent',
    'AssetManager2(',
    'Compiler allocated',
    'Late-enabling -Xcheck:jni',
    'Using CollectorType',
  ];

  /// True for noisy OS / OEM framework tags emitted inside the host app's PID.
  static bool isSystemNoiseTag(String tag) {
    if (_systemNoiseExactTags.contains(tag)) return true;
    return _systemNoisePrefixes.any(tag.startsWith);
  }

  /// True for ART / VM / framework noise (tag or message) inside the host app's PID.
  static bool isSystemNoise(LogcatEntry entry) {
    if (isSystemNoiseTag(entry.tag)) return true;
    final msg = entry.message;
    if (_artNoiseMessagePrefixes.any(msg.startsWith)) return true;
    return msg.contains('failed lock verification');
  }

  /// Parses one `logcat -v time` line. Returns null for blank lines, banner
  /// lines, and lines that do not belong to [targetPid] when it is given.
  /// Unstructured lines fall back to a debug entry tagged `Logcat`, but only
  /// when [targetPid] is null.
  static LogcatEntry? parseLine({
    required int id,
    required String line,
    int? targetPid,
  }) {
    final trimmed = line.trimRight();
    if (trimmed.isEmpty || trimmed.startsWith('---------')) return null;
    final match = _timeRegex.firstMatch(trimmed);
    if (match == null) {
      if (targetPid != null) return null;
      return LogcatEntry(
        id: id,
        timestamp: '',
        level: 'D',
        tag: 'Logcat',
        message: trimmed,
        raw: trimmed,
      );
    }
    final parsedPid = int.tryParse(match.group(4)!);
    if (targetPid != null && parsedPid != targetPid) return null;
    final stamp = match.group(1)!;
    final spaceIndex = stamp.indexOf(' ');
    return LogcatEntry(
      id: id,
      timestamp: spaceIndex < 0 ? stamp : stamp.substring(spaceIndex + 1),
      level: match.group(2)!,
      tag: match.group(3)!.trim(),
      message: match.group(5)!,
      raw: trimmed,
      pid: parsedPid,
    );
  }
}

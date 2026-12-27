import 'dart:io';

import '../devtools_strings.dart';

/// Metadata for a single file or directory inside [AppFileBrowser].
class AppFileEntry {
  final String name;
  final String path;
  final bool isDirectory;
  final int sizeBytes;
  final DateTime modified;

  const AppFileEntry({
    required this.name,
    required this.path,
    required this.isDirectory,
    required this.sizeBytes,
    required this.modified,
  });
}

/// Safe `dart:io` helper for browsing, previewing, and deleting app files
/// (1:1 parity with Android's `AppFileBrowser`).
class AppFileBrowser {
  AppFileBrowser._();

  static List<AppFileEntry> listEntries(Directory dir) {
    if (!dir.existsSync()) return const [];
    final entities = dir.listSync(followLinks: false);
    final entries = <AppFileEntry>[];
    for (final entity in entities) {
      final stat = entity.statSync();
      final isDir = stat.type == FileSystemEntityType.directory;
      final name = entity.uri.pathSegments.lastWhere(
        (s) => s.isNotEmpty,
        orElse: () => entity.path,
      );
      entries.add(
        AppFileEntry(
          name: name,
          path: entity.path,
          isDirectory: isDir,
          sizeBytes: isDir ? 0 : stat.size,
          modified: stat.modified,
        ),
      );
    }
    entries.sort((a, b) {
      if (a.isDirectory != b.isDirectory) return a.isDirectory ? -1 : 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return entries;
  }

  static String readPreview(
    File file, {
    int maxChars = 4000,
    DevtoolsStrings strings = DevtoolsStrings.english,
  }) {
    if (!file.existsSync()) return '';
    try {
      final content = file.readAsStringSync();
      if (content.length > maxChars) {
        final total = file.lengthSync();
        return '${content.substring(0, maxChars)}\n${strings.truncatedPreview(total)}';
      }
      return content;
    } catch (e) {
      return strings.unableToPreview(e);
    }
  }

  static bool deleteEntry(String path) {
    try {
      final type = FileSystemEntity.typeSync(path);
      if (type == FileSystemEntityType.directory) {
        Directory(path).deleteSync(recursive: true);
        return true;
      } else if (type == FileSystemEntityType.file) {
        File(path).deleteSync();
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  static String formatSize(int bytes) {
    if (bytes >= 1048576) {
      return '${(bytes / 1048576.0).toStringAsFixed(1)} MB';
    }
    if (bytes >= 1024) {
      return '${(bytes / 1024.0).toStringAsFixed(1)} KB';
    }
    return '$bytes B';
  }
}

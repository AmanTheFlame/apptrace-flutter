import 'string_extensions.dart';

/// Export-safe file name resolution. Ports `ExportFileNameUtils.kt`.
const Set<String> _allowedExportExtensions = {'txt', 'har', 'json', 'log', 'csv'};

/// Builds a traversal-safe file name with an allowed extension.
///
/// The extension is taken from [fileName] when allowed, otherwise derived from
/// [mimeType]. The base name is slugged to at most 60 characters.
String sanitizeExportFileName(
  String fileName,
  String mimeType, {
  String fallbackBase = 'apptrace_export',
}) {
  final dot = fileName.lastIndexOf('.');
  final extFromName = dot < 0
      ? ''
      : fileName.substring(dot + 1).toLowerCase();
  final mime = mimeType.toLowerCase();
  final resolvedExtension = switch (true) {
    _ when _allowedExportExtensions.contains(extFromName) => extFromName,
    _ when mime.contains('har') => 'har',
    _ when mime.contains('json') => 'json',
    _ when mime.contains('text') => 'txt',
    _ => 'bin',
  };

  final baseRaw = dot < 0 ? fileName : fileName.substring(0, dot);
  final base = baseRaw.safeFileSlug(maxLength: 60, fallback: fallbackBase);
  return '$base.$resolvedExtension';
}

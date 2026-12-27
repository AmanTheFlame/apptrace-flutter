import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/theme/apptrace_theme.dart';

import 'app_file_browser.dart';
import '../devtools_strings.dart';

class FileBrowserRow extends StatelessWidget {
  final AppFileEntry entry;
  final AppTracePalette palette;
  final DevtoolsStrings strings;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  const FileBrowserRow({
    super.key,
    required this.entry,
    required this.palette,
    required this.strings,
    required this.onOpen,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final detail = entry.isDirectory
        ? strings.directory
        : AppFileBrowser.formatSize(entry.sizeBytes);
    return InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: palette.onSurface),
                  ),
                  Text(
                    detail,
                    style: TextStyle(fontSize: 11, color: palette.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: onDelete,
              child: Text(strings.core.actionDelete, style: TextStyle(color: palette.error)),
            ),
          ],
        ),
      ),
    );
  }
}

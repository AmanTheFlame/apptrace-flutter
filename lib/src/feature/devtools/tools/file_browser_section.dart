import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/ui/theme/apptrace_theme.dart';
import 'package:apptrace_flutter/src/core/ui/widgets/common_bottom_sheet.dart';
import 'package:apptrace_flutter/src/core/ui/widgets/common_status_bottom_sheet.dart';

import 'app_file_browser.dart';
import 'device_tools_notifier.dart';
import 'file_browser_row.dart';
import 'tools_section_card.dart';
import 'tools_snackbar.dart';
import '../devtools_strings.dart';

const int _maxBrowserEntries = 25;

class FileBrowserSection extends ConsumerStatefulWidget {
  final AppTracePalette palette;
  final DevtoolsStrings strings;

  const FileBrowserSection({
    super.key,
    required this.palette,
    required this.strings,
  });

  @override
  ConsumerState<FileBrowserSection> createState() => _FileBrowserSectionState();
}

class _FileBrowserSectionState extends ConsumerState<FileBrowserSection> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(deviceToolsProvider.notifier).selectBrowserRoot(cache: true),
    );
  }

  Future<void> _confirmDelete(AppFileEntry entry) async {
    final s = widget.strings;
    final confirmed = await showDeleteConfirmBottomSheet(
      context,
      title: s.deleteEntryTitle(entry.name),
      message: s.deleteEntryMessage(isDirectory: entry.isDirectory),
      palette: widget.palette,
      confirmLabel: s.core.actionDelete,
    );
    if (confirmed != true || !mounted) return;
    final removed = ref.read(deviceToolsProvider.notifier).deleteBrowserEntry(entry);
    if (removed) {
      showToolsMessage(context, s.deletedEntry(entry.name));
    }
  }

  void _preview(AppFileEntry entry) {
    final s = widget.strings;
    final text = AppFileBrowser.readPreview(File(entry.path), strings: s);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CommonBottomSheet(
        title: s.previewTitle(entry.name),
        palette: widget.palette,
        child: SelectableText(
          text,
          style: TextStyle(fontSize: 12, color: widget.palette.onSurface),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = widget.strings;
    final state = ref.watch(deviceToolsProvider);
    final notifier = ref.read(deviceToolsProvider.notifier);
    final atRoot = state.browserPath == null || state.browserPath == state.browserRootPath;
    final entries = state.browserEntries.take(_maxBrowserEntries).toList();

    return ToolsSectionCard(
      title: s.fileBrowserTitle,
      palette: p,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: () => notifier.selectBrowserRoot(cache: true),
                child: Text(
                  s.cacheDirLabel,
                  style: TextStyle(
                    fontWeight: state.browserUsesCache ? FontWeight.bold : null,
                  ),
                ),
              ),
              OutlinedButton(
                onPressed: () => notifier.selectBrowserRoot(cache: false),
                child: Text(
                  s.filesDirLabel,
                  style: TextStyle(
                    fontWeight: state.browserUsesCache ? null : FontWeight.bold,
                  ),
                ),
              ),
              if (!atRoot)
                OutlinedButton(
                  onPressed: () => notifier.browserUp(),
                  child: Text(s.up),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (entries.isEmpty)
            Text(
              s.emptyDirectory,
              style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
            )
          else
            for (final entry in entries)
              FileBrowserRow(
                entry: entry,
                palette: p,
                strings: s,
                onOpen: entry.isDirectory
                    ? () => notifier.openBrowserPath(entry.path)
                    : () => _preview(entry),
                onDelete: () => _confirmDelete(entry),
              ),
        ],
      ),
    );
  }
}

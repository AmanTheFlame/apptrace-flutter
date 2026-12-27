import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

import 'curl_tab_content.dart';

/// Dedicated **cURL** runner tab: paste any `curl ...` command, preview the
/// parsed method/URL/headers, and send it into the Activity feed.
class CurlTab extends StatelessWidget {
  final AppTracePalette palette;

  const CurlTab({super.key, required this.palette});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(child: CurlTabContent(palette: palette));
  }
}

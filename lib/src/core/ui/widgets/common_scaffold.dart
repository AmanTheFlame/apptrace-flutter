import 'package:flutter/material.dart';

import '../../common/l10n/apptrace_strings.dart';
import '../theme/apptrace_theme.dart';

/// Shared screen frame with an AppTrace header. Mirrors Android
/// `CommonScaffold`: the header uses primary in light mode and surface in dark
/// mode (with a hairline divider), a 14sp semibold title with a back button
/// when [onBack] is set, otherwise a 20sp bold title. Optional
/// [headerBottomContent], [actions], and [bottomBar] slots complete the frame.
class CommonScaffold extends StatelessWidget {
  final AppTracePalette palette;
  final String title;
  final Widget child;
  final String? subtitle;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final Widget? headerBottomContent;
  final Widget? bottomBar;
  final AppTraceStrings? strings;

  const CommonScaffold({
    super.key,
    required this.palette,
    required this.title,
    required this.child,
    this.subtitle,
    this.onBack,
    this.actions = const [],
    this.headerBottomContent,
    this.bottomBar,
    this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final s = strings ?? AppTraceStrings.english;
    final headerBg = p.isDark ? p.surface : p.primary;
    final fg = p.isDark ? p.onSurface : p.onPrimary;
    final subtitleFg = p.isDark
        ? p.onSurfaceVariant
        : p.onPrimary.withValues(alpha: 0.85);
    final hasBack = onBack != null;

    return Scaffold(
      backgroundColor: p.surface,
      body: Column(
        children: [
          ColoredBox(
            color: headerBg,
            child: SafeArea(
              bottom: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      hasBack ? 4 : 16,
                      8,
                      8,
                      8,
                    ),
                    child: Row(
                      children: [
                        if (hasBack)
                          IconButton(
                            tooltip: s.actionBack,
                            onPressed: onBack,
                            icon: Icon(Icons.arrow_back, color: fg),
                          ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: hasBack
                                    ? AppTraceTokens.titleMd(fg).copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      )
                                    : AppTraceTokens.titleLg(fg).copyWith(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                      ),
                              ),
                              if (subtitle != null)
                                Text(
                                  subtitle!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTraceTokens.bodySm(subtitleFg),
                                ),
                            ],
                          ),
                        ),
                        ...actions,
                      ],
                    ),
                  ),
                  ?headerBottomContent,
                  if (p.isDark)
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: p.outlineVariant,
                    ),
                ],
              ),
            ),
          ),
          Expanded(child: child),
        ],
      ),
      bottomNavigationBar: bottomBar,
    );
  }
}

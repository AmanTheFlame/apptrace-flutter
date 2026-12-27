import 'package:flutter/material.dart';

import '../theme/apptrace_theme.dart';
import 'common_card.dart';

/// Port of `apptrace-android`'s `CommonEmptyState`: a centered card with an
/// icon, a SemiBold title, and an optional subtitle.
class CommonEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final AppTracePalette palette;
  final String? subtitle;
  final EdgeInsetsGeometry padding;

  const CommonEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.palette,
    this.subtitle,
    this.padding = const EdgeInsets.all(12),
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final sub = subtitle;
    return Padding(
      padding: padding,
      child: Center(
        child: CommonCard(
          palette: p,
          contentPadding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(icon, size: 32, color: p.onSurfaceVariant),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: p.onSurface,
                  ),
                ),
              ),
              if (sub != null && sub.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    sub,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

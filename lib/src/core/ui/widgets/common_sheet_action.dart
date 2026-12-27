import 'package:flutter/material.dart';

/// One row in [CommonActionSheet]. Mirrors Android's `CommonSheetAction`.
class CommonSheetAction {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color? tint;
  final bool enabled;
  final VoidCallback onClick;

  const CommonSheetAction({
    required this.title,
    required this.icon,
    required this.onClick,
    this.subtitle,
    this.tint,
    this.enabled = true,
  });
}

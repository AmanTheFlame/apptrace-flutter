import 'package:flutter/material.dart';

import 'recomposition_tracker.dart';

/// Metadata for the Compose recomposition tab in Device Studio.
class ComposePlugin {
  const ComposePlugin();

  String get key => 'recomposition';

  String get label => 'Compose';

  IconData get icon => Icons.speed_rounded;

  bool get supportsSearch => true;

  bool get supportsClear => true;

  void onClose() => RecompositionTracker.clear();
}

import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/apptrace_theme.dart';

/// Pulsing loading wrapper shared by AppTrace skeletons. Renders nothing until
/// [delay] elapses so fast loads never flicker, then animates the bar color
/// between [minAlpha] and [maxAlpha] over 700ms (reversing).
class CommonShimmer extends StatefulWidget {
  final AppTracePalette palette;
  final Widget Function(BuildContext context, Color barColor) builder;
  final Duration delay;
  final double minAlpha;
  final double maxAlpha;

  const CommonShimmer({
    super.key,
    required this.palette,
    required this.builder,
    this.delay = const Duration(milliseconds: 150),
    this.minAlpha = 0.30,
    this.maxAlpha = 0.78,
  });

  @override
  State<CommonShimmer> createState() => _CommonShimmerState();
}

class _CommonShimmerState extends State<CommonShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _delayTimer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _delayTimer = Timer(widget.delay, () {
      if (!mounted) return;
      setState(() => _visible = true);
      _controller.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final alpha = widget.minAlpha +
            (widget.maxAlpha - widget.minAlpha) * _controller.value;
        return widget.builder(
          context,
          widget.palette.outlineVariant.withValues(alpha: alpha),
        );
      },
    );
  }
}

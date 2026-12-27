import 'package:flutter/material.dart';

/// Redraws the AppTrace app icon from the mockup's embedded SVG (512 viewBox).
class LockAppIcon extends StatelessWidget {
  final double size;

  const LockAppIcon({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: const CustomPaint(painter: _LockAppIconPainter()),
    );
  }
}

class _LockAppIconPainter extends CustomPainter {
  const _LockAppIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 512);

    final background = RRect.fromRectAndRadius(
      const Rect.fromLTWH(32, 32, 448, 448),
      const Radius.circular(108),
    );
    canvas.drawRRect(
      background,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A6EFF), Color(0xFF004CCD)],
        ).createShader(const Rect.fromLTRB(64, 48, 448, 464)),
    );

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0x47FFFFFF);
    canvas.drawCircle(
      const Offset(256, 256),
      144,
      ringPaint..strokeWidth = 6,
    );
    canvas.drawCircle(
      const Offset(256, 256),
      96,
      ringPaint
        ..color = const Color(0x38FFFFFF)
        ..strokeWidth = 5,
    );

    final sweep = Path()
      ..moveTo(256, 256)
      ..lineTo(256, 112)
      ..arcToPoint(
        const Offset(380.7, 184),
        radius: const Radius.circular(144),
        clockwise: true,
      )
      ..close();
    canvas.drawPath(
      sweep,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x47FFFFFF), Color(0x00FFFFFF)],
        ).createShader(const Rect.fromLTRB(256, 120, 368, 256)),
    );

    final pulse = Path()
      ..moveTo(84, 256)
      ..lineTo(178, 256)
      ..lineTo(220, 132)
      ..lineTo(266, 376)
      ..lineTo(312, 216)
      ..lineTo(338, 256)
      ..lineTo(428, 256);
    canvas.drawPath(
      pulse,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 24
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_LockAppIconPainter oldDelegate) => false;
}

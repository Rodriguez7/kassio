import 'package:flutter/material.dart';
import 'dart:math' as math;

class KassioLogoMark extends StatelessWidget {
  final double size;
  final bool showTagline;

  const KassioLogoMark({super.key, this.size = 64, this.showTagline = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size(size, size),
          painter: _DiamondPainter(),
        ),
        const SizedBox(height: 12),
        Text(
          'KASSIO',
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.45,
            fontWeight: FontWeight.w900,
            letterSpacing: size * 0.12,
          ),
        ),
        if (showTagline) ...[
          const SizedBox(height: 8),
          const Text(
            'Votre caisse, réinventée',
            style: TextStyle(
              color: Color(0xFFF5A623),
              fontSize: 13,
              fontStyle: FontStyle.italic,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ],
    );
  }
}

class _DiamondPainter extends CustomPainter {
  static const _gold = Color(0xFFF5A623);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _gold
      ..style = PaintingStyle.fill;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final r  = size.width * 0.42;

    // Rotate 45° diamond
    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(math.pi / 4);
    final rect = Rect.fromCenter(center: Offset.zero, width: r * 1.4, height: r * 1.4);
    final rr   = RRect.fromRectAndRadius(rect, const Radius.circular(6));
    canvas.drawRRect(rr, paint);
    canvas.restore();

    // Inner "K" cut-out using dark background color
    final kPaint = Paint()
      ..color = const Color(0xFF0D0D1A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.08
      ..strokeCap = StrokeCap.round;

    final path = Path()
      // Vertical bar of K
      ..moveTo(cx - r * 0.18, cy - r * 0.38)
      ..lineTo(cx - r * 0.18, cy + r * 0.38)
      // Top diagonal of K
      ..moveTo(cx - r * 0.18, cy)
      ..lineTo(cx + r * 0.28, cy - r * 0.38)
      // Bottom diagonal of K
      ..moveTo(cx - r * 0.18, cy)
      ..lineTo(cx + r * 0.28, cy + r * 0.38);

    canvas.drawPath(path, kPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

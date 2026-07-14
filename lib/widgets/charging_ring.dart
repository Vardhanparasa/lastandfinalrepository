import 'package:flutter/material.dart';
import '../theme.dart';

/// Mirrors the .ring SVG circle progress indicator (r=80, stroke=14).
class ChargingRing extends StatelessWidget {
  final double percent; // 0..100
  final bool charging;
  final String bigText;
  final String subText;
  final AppColors colors;

  const ChargingRing({
    super.key,
    required this.percent,
    required this.charging,
    required this.bigText,
    required this.subText,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 190,
      height: 190,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(190, 190),
            painter: _RingPainter(
              percent: percent,
              trackColor: colors.line,
              progColor: colors.accent,
              glow: charging,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                bigText,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subText,
                style: TextStyle(
                  fontSize: 11,
                  color: colors.muted,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double percent;
  final Color trackColor;
  final Color progColor;
  final bool glow;

  _RingPainter({
    required this.percent,
    required this.trackColor,
    required this.progColor,
    required this.glow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const radius = 80.0;
    const strokeWidth = 14.0;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    final progPaint = Paint()
      ..color = progColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    if (glow) {
      progPaint.maskFilter =
          const MaskFilter.blur(BlurStyle.normal, 4);
    }

    final sweep = 2 * 3.14159265 * (percent.clamp(0, 100) / 100);
    const startAngle = -3.14159265 / 2;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweep,
      false,
      progPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.percent != percent ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progColor != progColor ||
        oldDelegate.glow != glow;
  }
}

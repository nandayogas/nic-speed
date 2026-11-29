import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/nic_colors.dart';

/// Gauge RPM berbentuk busur dengan tick. [max] hanya skala tampilan, bukan batas mesin.
class RpmGauge extends StatelessWidget {
  final double? value;
  final double max;

  const RpmGauge({super.key, required this.value, required this.max});

  @override
  Widget build(BuildContext context) {
    final ratio = value == null ? 0.0 : value! / max;
    final fraction = ratio.clamp(0.0, 1.0).toDouble();
    return CustomPaint(
      painter: _GaugePainter(fraction),
      child: const SizedBox.expand(),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double fraction;

  const _GaugePainter(this.fraction);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.shortestSide * 0.06;
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - stroke * 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const start = math.pi * 0.75;
    const sweep = math.pi * 1.5;

    final track = Paint()
      ..color = NicColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, start, sweep, false, track);

    if (fraction > 0) {
      final active = Paint()
        ..color = NicColors.racingLime
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, start, sweep * fraction, false, active);
    }

    final tick = Paint()
      ..color = NicColors.mutedGrey
      ..strokeWidth = 2;
    const ticks = 14;
    for (var i = 0; i <= ticks; i++) {
      final angle = start + sweep * i / ticks;
      final outer = Offset(
        center.dx + math.cos(angle) * (radius + stroke * 0.9),
        center.dy + math.sin(angle) * (radius + stroke * 0.9),
      );
      final inner = Offset(
        center.dx + math.cos(angle) * (radius + stroke * 0.4),
        center.dy + math.sin(angle) * (radius + stroke * 0.4),
      );
      canvas.drawLine(inner, outer, tick);
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) => oldDelegate.fraction != fraction;
}

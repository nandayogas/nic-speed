import 'package:flutter/material.dart';
import '../theme/nic_colors.dart';

/// Grafik garis sederhana. Data kosong atau satu titik tidak digambar.
class LineChart extends StatelessWidget {
  final List<double> data;
  final Color color;

  const LineChart({super.key, required this.data, this.color = NicColors.racingLime});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _LinePainter(List.of(data), color),
      child: const SizedBox.expand(),
    );
  }
}

class _LinePainter extends CustomPainter {
  final List<double> data;
  final Color color;

  const _LinePainter(this.data, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = NicColors.border
      ..strokeWidth = 1;
    for (var i = 1; i < 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    if (data.length < 2) return;

    final rawLo = data.reduce((a, b) => a < b ? a : b);
    final rawHi = data.reduce((a, b) => a > b ? a : b);
    final pad = (rawHi - rawLo) * 0.15 + 0.5;
    final lo = rawLo - pad;
    final span = (rawHi + pad) - lo;

    final path = Path();
    for (var i = 0; i < data.length; i++) {
      final x = size.width * i / (data.length - 1);
      final y = size.height - (data[i] - lo) / span * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(covariant _LinePainter oldDelegate) => true;
}

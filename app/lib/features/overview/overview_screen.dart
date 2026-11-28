import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/theme/nic_colors.dart';
import '../../core/widgets/nic_widgets.dart';

String _num(Object? v, int digits) => v is num ? v.toStringAsFixed(digits) : '—';

String _clock(Object? iso) {
  final d = DateTime.tryParse(iso is String ? iso : '')?.toLocal();
  if (d == null) return '—';
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.hour)}:${two(d.minute)}:${two(d.second)}';
}

class OverviewScreen extends StatefulWidget {
  final ApiClient api;

  const OverviewScreen({super.key, required this.api});

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  static const _maxPoints = 60; // 60 titik x 2 detik = 2 menit
  final List<double> _history = [];
  Map<String, dynamic>? _last;
  String? _error;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _poll();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => _poll());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _poll() async {
    try {
      final t = await widget.api.telemetry();
      if (!mounted) return;
      setState(() {
        _last = t;
        _error = null;
        _history.add((t['rpm'] as num).toDouble());
        if (_history.length > _maxPoints) _history.removeAt(0);
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Gagal mengambil data simulasi. Mencoba lagi...');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = _last;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const SimulationLabel(),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Data acak untuk pengembangan. Bukan pembacaan dari controller.',
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_error != null) ...[
          Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: NicColors.danger)),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            Expanded(child: _Metric(label: 'RPM', value: t == null ? '—' : '${t['rpm']}', unit: 'rpm')),
            const SizedBox(width: 8),
            Expanded(child: _Metric(label: 'Tegangan', value: _num(t?['voltageV'], 2), unit: 'V')),
            const SizedBox(width: 8),
            Expanded(child: _Metric(label: 'Suhu', value: _num(t?['temperatureC'], 1), unit: '°C')),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('RPM 2 menit terakhir', style: theme.textTheme.labelSmall),
                const SizedBox(height: 12),
                SizedBox(
                  height: 160,
                  width: double.infinity,
                  child: CustomPaint(painter: _RpmChart(List.of(_history))),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Status', style: theme.textTheme.labelSmall),
                const SizedBox(height: 8),
                const _InfoRow(label: 'Perangkat', value: 'Tidak ada perangkat terhubung'),
                const _InfoRow(label: 'Sumber data', value: 'Simulasi dari backend'),
                _InfoRow(label: 'Terakhir diperbarui', value: _clock(t?['timestamp'])),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  final String unit;

  const _Metric({required this.label, required this.value, required this.unit});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.labelSmall),
            const SizedBox(height: 6),
            Text(value, style: theme.textTheme.headlineSmall?.copyWith(color: NicColors.racingLime)),
            Text(unit, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 140, child: Text(label, style: theme.textTheme.bodySmall)),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _RpmChart extends CustomPainter {
  final List<double> data;

  const _RpmChart(this.data);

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

    final lo = data.reduce((a, b) => a < b ? a : b) - 100;
    final hi = data.reduce((a, b) => a > b ? a : b) + 100;
    final span = hi - lo;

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
        ..color = NicColors.racingLime
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(covariant _RpmChart oldDelegate) => true;
}

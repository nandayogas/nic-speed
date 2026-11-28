import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/theme/nic_colors.dart';
import '../../core/widgets/line_chart.dart';
import '../../core/widgets/nic_widgets.dart';

String _fmt(Object? v, int digits) => v is num ? v.toStringAsFixed(digits) : '—';

class LiveMonitorScreen extends StatefulWidget {
  final ApiClient api;

  const LiveMonitorScreen({super.key, required this.api});

  @override
  State<LiveMonitorScreen> createState() => _LiveMonitorScreenState();
}

class _LiveMonitorScreenState extends State<LiveMonitorScreen> {
  static const _maxPoints = 120; // 120 titik x 1 detik = 2 menit
  final List<double> _rpm = [];
  final List<double> _volt = [];
  final List<double> _temp = [];
  Map<String, dynamic>? _last;
  String? _error;
  bool _paused = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _poll();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_paused) _poll();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _push(List<double> list, double value) {
    list.add(value);
    if (list.length > _maxPoints) list.removeAt(0);
  }

  Future<void> _poll() async {
    try {
      final t = await widget.api.telemetry();
      if (!mounted) return;
      setState(() {
        _last = t;
        _error = null;
        _push(_rpm, (t['rpm'] as num).toDouble());
        _push(_volt, (t['voltageV'] as num).toDouble());
        _push(_temp, (t['temperatureC'] as num).toDouble());
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Gagal mengambil data. Mencoba lagi...');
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
                _paused ? 'Dijeda' : 'Berjalan · 1 pembaruan per detik',
                style: theme.textTheme.bodySmall,
              ),
            ),
            IconButton(
              tooltip: _paused ? 'Lanjutkan' : 'Jeda',
              icon: Icon(_paused ? Icons.play_arrow : Icons.pause),
              onPressed: () => setState(() => _paused = !_paused),
            ),
          ],
        ),
        if (_error != null) ...[
          Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: NicColors.danger)),
          const SizedBox(height: 8),
        ],
        _Channel(
          label: 'RPM',
          unit: 'rpm',
          value: t == null ? '—' : '${t['rpm']}',
          data: List.of(_rpm),
          color: NicColors.racingLime,
        ),
        const SizedBox(height: 12),
        _Channel(
          label: 'Tegangan',
          unit: 'V',
          value: _fmt(t?['voltageV'], 2),
          data: List.of(_volt),
          color: NicColors.softWhite,
        ),
        const SizedBox(height: 12),
        _Channel(
          label: 'Suhu',
          unit: '°C',
          value: _fmt(t?['temperatureC'], 1),
          data: List.of(_temp),
          color: NicColors.mutedGrey,
        ),
      ],
    );
  }
}

class _Channel extends StatelessWidget {
  final String label;
  final String unit;
  final String value;
  final List<double> data;
  final Color color;

  const _Channel({
    required this.label,
    required this.unit,
    required this.value,
    required this.data,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(label, style: theme.textTheme.labelSmall),
                const Spacer(),
                Text('$value $unit', style: theme.textTheme.titleMedium?.copyWith(color: color)),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 90,
              width: double.infinity,
              child: LineChart(data: data, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

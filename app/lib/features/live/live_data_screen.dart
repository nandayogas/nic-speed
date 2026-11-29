import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/demo/telemetry_source.dart';
import '../../core/theme/nic_colors.dart';
import '../../core/widgets/line_chart.dart';
import '../../core/widgets/nic_ui.dart';
import '../../core/widgets/rpm_gauge.dart';

class LiveDataScreen extends StatefulWidget {
  final ApiClient api;

  const LiveDataScreen({super.key, required this.api});

  @override
  State<LiveDataScreen> createState() => _LiveDataScreenState();
}

class _LiveDataScreenState extends State<LiveDataScreen> {
  static const _maxPoints = 120;
  final List<double> _history = [];
  Map<String, dynamic>? _last;
  String? _error;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _poll();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _poll());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _poll() async {
    try {
      final t = await readTelemetry(widget.api);
      if (!mounted) return;
      setState(() {
        _last = t;
        _error = null;
        _history.add((t['rpm'] as num).toDouble());
        if (_history.length > _maxPoints) _history.removeAt(0);
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Gagal mengambil data simulasi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = _last;
    final rpm = (t?['rpm'] as num?)?.toDouble();
    final temp = (t?['temperatureC'] as num?)?.toDouble();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            NicSourceLabel(source: (t?['source'] as String?) ?? 'DEMO'),
            const SizedBox(width: 8),
            Expanded(child: Text('Data contoh lokal jika belum masuk ke server.', style: theme.textTheme.bodySmall)),
          ],
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: NicColors.danger)),
        ],
        const SizedBox(height: 8),
        SizedBox(
          height: 240,
          child: Stack(
            alignment: Alignment.center,
            children: [
              RpmGauge(value: rpm, max: 12000),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    rpm == null ? '—' : rpm.round().toString(),
                    style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  Text('RPM', style: theme.textTheme.labelSmall?.copyWith(color: NicColors.racingLime)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: NicColors.charcoal,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: NicColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Riwayat RPM', style: theme.textTheme.titleMedium),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: NicColors.racingLime.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('Live', style: theme.textTheme.labelSmall?.copyWith(color: NicColors.racingLime)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 140,
                width: double.infinity,
                child: LineChart(data: List.of(_history), color: NicColors.racingLime),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: NicStatCard(
                icon: Icons.thermostat,
                label: 'Suhu',
                value: temp == null ? '—' : '${temp.toStringAsFixed(0)} °C',
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: NicStatCard(
                icon: Icons.percent,
                label: 'TPS',
                value: 'Tidak tersedia',
                valueColor: NicColors.mutedGrey,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

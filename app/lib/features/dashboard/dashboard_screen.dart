import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/demo/telemetry_source.dart';
import '../../core/theme/nic_colors.dart';
import '../../core/transport/connection_hub.dart';
import '../../core/transport/link_helpers.dart';
import '../../core/widgets/nic_ui.dart';
import '../../core/widgets/rpm_gauge.dart';

class DashboardScreen extends StatefulWidget {
  final ApiClient api;
  final ConnectionHub hub;
  final ValueChanged<int> onOpen;

  const DashboardScreen({super.key, required this.api, required this.hub, required this.onOpen});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? _telemetry;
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
        _telemetry = t;
        _error = null;
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Gagal mengambil data simulasi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = _telemetry;
    final rpm = (t?['rpm'] as num?)?.toDouble();
    final voltage = (t?['voltageV'] as num?)?.toDouble();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            NicSourceLabel(source: (t?['source'] as String?) ?? 'DEMO'),
            const Spacer(),
            ListenableBuilder(
              listenable: widget.hub,
              builder: (context, _) {
                final connected = anyLinkConnected(widget.hub);
                return NicConnectionPill(
                  connected: connected,
                  label: connected ? 'Terhubung' : 'Tidak terhubung',
                );
              },
            ),
          ],
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: NicColors.danger)),
        ],
        const SizedBox(height: 12),
        SizedBox(
          height: 290,
          child: Stack(
            alignment: Alignment.center,
            children: [
              RpmGauge(value: rpm, max: 12000),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    rpm == null ? '—' : rpm.round().toString(),
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: NicColors.softWhite,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text('RPM', style: theme.textTheme.labelSmall?.copyWith(color: NicColors.racingLime)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Expanded(
              child: NicStatCard(
                icon: Icons.lock_outline,
                label: 'Timing',
                value: 'Terkunci',
                valueColor: NicColors.warning,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: NicStatCard(
                icon: Icons.battery_std_outlined,
                label: 'Tegangan',
                value: voltage == null ? '—' : '${voltage.toStringAsFixed(1)} V',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        NicTile(
          icon: Icons.tune,
          title: 'Profil aktif',
          subtitle: 'Belum ada profil aktif',
          onTap: () => widget.onOpen(1),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: NicActionButton(
                icon: Icons.build_outlined,
                label: 'Tuning',
                onPressed: () => widget.onOpen(1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: NicActionButton(
                icon: Icons.show_chart,
                label: 'Live Data',
                onPressed: () => widget.onOpen(2),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

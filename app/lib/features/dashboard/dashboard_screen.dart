import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/theme/nic_colors.dart';
import '../../core/transport/connection_hub.dart';
import '../../core/transport/link_helpers.dart';
import '../../core/widgets/nic_widgets.dart';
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
      final t = await widget.api.telemetry();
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
            const SimulationLabel(),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Nilai di layar ini berasal dari simulasi backend.',
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: NicColors.danger)),
        ],
        const SizedBox(height: 16),
        Center(
          child: SizedBox(
            width: 260,
            height: 260,
            child: Stack(
              alignment: Alignment.center,
              children: [
                RpmGauge(value: rpm, max: 12000),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      rpm == null ? '—' : rpm.round().toString(),
                      style: theme.textTheme.headlineLarge?.copyWith(
                        color: NicColors.racingLime,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text('RPM', style: theme.textTheme.labelSmall),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _MetricTile(
                icon: Icons.lock_outline,
                label: 'Timing',
                value: 'Terkunci',
                valueColor: NicColors.warning,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _MetricTile(
                icon: Icons.battery_std_outlined,
                label: 'Tegangan',
                value: voltage == null ? '—' : '${voltage.toStringAsFixed(1)} V',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.tune, color: NicColors.racingLime),
            title: const Text('Profil aktif'),
            subtitle: const Text('Belum ada profil aktif'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => widget.onOpen(1),
          ),
        ),
        const SizedBox(height: 12),
        ListenableBuilder(
          listenable: widget.hub,
          builder: (context, _) {
            final connected = anyLinkConnected(widget.hub);
            final identity = activeIdentity(widget.hub);
            final subtitle = !connected
                ? 'Pilih controller di tab Koneksi'
                : identity == null
                    ? 'Terhubung, belum diidentifikasi'
                    : 'Firmware ${identity.firmwareVersion ?? '-'} · NCP v${identity.protocolVersion ?? '-'}';
            return Card(
              child: ListTile(
                leading: Icon(
                  Icons.link,
                  color: connected ? NicColors.racingLime : NicColors.mutedGrey,
                ),
                title: Text(connected ? 'Terhubung' : 'Belum terhubung'),
                subtitle: Text(subtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => widget.onOpen(3),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => widget.onOpen(1),
                style: FilledButton.styleFrom(
                  backgroundColor: NicColors.racingLime,
                  foregroundColor: NicColors.graphiteBlack,
                ),
                icon: const Icon(Icons.build_outlined),
                label: const Text('Tuning'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => widget.onOpen(2),
                style: FilledButton.styleFrom(
                  backgroundColor: NicColors.racingLime,
                  foregroundColor: NicColors.graphiteBlack,
                ),
                icon: const Icon(Icons.show_chart),
                label: const Text('Live Data'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _MetricTile({required this.icon, required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: NicColors.mutedGrey),
                const SizedBox(width: 6),
                Text(label, style: theme.textTheme.labelSmall),
              ],
            ),
            const SizedBox(height: 8),
            Text(value, style: theme.textTheme.titleLarge?.copyWith(color: valueColor)),
          ],
        ),
      ),
    );
  }
}

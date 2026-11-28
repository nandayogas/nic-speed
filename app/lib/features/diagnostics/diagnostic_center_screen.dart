import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/theme/nic_colors.dart';
import '../../core/widgets/nic_widgets.dart';

class DiagnosticCenterScreen extends StatefulWidget {
  final ApiClient api;

  const DiagnosticCenterScreen({super.key, required this.api});

  @override
  State<DiagnosticCenterScreen> createState() => _DiagnosticCenterScreenState();
}

class _DiagnosticCenterScreenState extends State<DiagnosticCenterScreen> {
  List<Map<String, dynamic>>? _events;
  List<Map<String, dynamic>> _devices = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final events = await widget.api.diagnostics();
      final devices = await widget.api.devices();
      if (mounted) {
        setState(() {
          _events = events;
          _devices = devices;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Gagal memuat diagnostik. Tarik ke bawah untuk mencoba lagi.');
      }
    }
  }

  Future<void> _recordSelfTest() async {
    if (_devices.isEmpty) {
      _snack('Tambahkan perangkat dulu di Pengelola Perangkat.');
      return;
    }
    try {
      await widget.api.addDiagnostic(
        deviceId: _devices.first['id'] as String,
        severity: 'INFO',
        code: 'SIM_SELF_TEST',
        message: 'Tes diri simulasi selesai. Tidak ada galat.',
      );
      await _load();
    } on ApiException catch (e) {
      _snack(e.code == 'forbidden'
          ? 'Akun ini tidak punya izin mencatat diagnostik.'
          : 'Gagal mencatat diagnostik (${e.code}).');
    } catch (_) {
      _snack('Tidak bisa terhubung ke server.');
    }
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  int _count(String severity) => (_events ?? []).where((e) => e['severity'] == severity).length;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final events = _events;

    final Widget body;
    if (events == null && _error == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (events == null) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_error!, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
        ),
      );
    } else {
      body = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(child: _CountTile(label: 'Info', value: _count('INFO'), color: NicColors.mutedGrey)),
              const SizedBox(width: 8),
              Expanded(child: _CountTile(label: 'Peringatan', value: _count('WARNING'), color: NicColors.warning)),
              const SizedBox(width: 8),
              Expanded(child: _CountTile(label: 'Galat', value: _count('ERROR'), color: NicColors.danger)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Sensor dan status hardware belum tersedia. Perangkat nyata belum terhubung.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          if (events.isEmpty)
            Text('Belum ada catatan diagnostik.', style: theme.textTheme.bodySmall)
          else
            for (final e in events) Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _EventCard(e: e),
            ),
        ],
      );
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: NicColors.racingLime,
        foregroundColor: NicColors.graphiteBlack,
        onPressed: _recordSelfTest,
        icon: const Icon(Icons.play_arrow),
        label: const Text('Tes diri simulasi'),
      ),
      body: RefreshIndicator(
        color: NicColors.racingLime,
        onRefresh: _load,
        child: body,
      ),
    );
  }
}

class _CountTile extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _CountTile({required this.label, required this.value, required this.color});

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
            const SizedBox(height: 4),
            Text('$value', style: theme.textTheme.headlineSmall?.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final Map<String, dynamic> e;

  const _EventCard({required this.e});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (label, color) = switch (e['severity']) {
      'WARNING' => ('Peringatan', NicColors.warning),
      'ERROR' => ('Galat', NicColors.danger),
      _ => ('Info', NicColors.mutedGrey),
    };
    final created = e['createdAt'];
    final when = created is String && created.length >= 16 ? created.substring(0, 16).replaceFirst('T', ' ') : '-';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusBadge(label: label, color: color),
                const SizedBox(width: 8),
                Expanded(child: Text(e['code'] as String? ?? '-', style: theme.textTheme.labelSmall)),
              ],
            ),
            const SizedBox(height: 8),
            Text(e['message'] as String? ?? '-', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 6),
            Text('${e['deviceNickname'] ?? '-'} · $when', style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

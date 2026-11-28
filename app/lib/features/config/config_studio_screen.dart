import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/theme/nic_colors.dart';
import '../../core/widgets/nic_widgets.dart';

class ConfigStudioScreen extends StatefulWidget {
  final ApiClient api;

  const ConfigStudioScreen({super.key, required this.api});

  @override
  State<ConfigStudioScreen> createState() => _ConfigStudioScreenState();
}

class _ConfigStudioScreenState extends State<ConfigStudioScreen> {
  List<Map<String, dynamic>> _devices = [];
  String? _deviceId;
  List<Map<String, dynamic>>? _profiles;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDevices();
  }

  Future<void> _loadDevices() async {
    try {
      final devices = await widget.api.devices();
      if (!mounted) return;
      setState(() {
        _devices = devices;
        _deviceId = devices.isEmpty ? null : devices.first['id'] as String?;
      });
      await _loadProfiles();
    } catch (_) {
      if (mounted) setState(() => _error = 'Gagal memuat daftar perangkat.');
    }
  }

  Future<void> _loadProfiles() async {
    final id = _deviceId;
    if (id == null) {
      setState(() => _profiles = []);
      return;
    }
    setState(() {
      _profiles = null;
      _error = null;
    });
    try {
      final profiles = await widget.api.configs(deviceId: id);
      if (mounted) setState(() => _profiles = profiles);
    } catch (_) {
      if (mounted) setState(() => _error = 'Gagal memuat profil konfigurasi.');
    }
  }

  Future<void> _add() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _NameDialog(),
    );
    final deviceId = _deviceId;
    if (name == null || name.isEmpty || deviceId == null) return;
    try {
      await widget.api.createConfig(name: name, deviceId: deviceId);
      await _loadProfiles();
    } on ApiException catch (e) {
      _snack(switch (e.code) {
        'forbidden' => 'Akun ini tidak punya izin membuat profil.',
        'ignition_locked' => 'Parameter ignition terkunci dan tidak bisa disimpan.',
        _ => 'Gagal membuat profil (${e.code}).',
      });
    } catch (_) {
      _snack('Tidak bisa terhubung ke server.');
    }
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  String _date(Object? iso) => (iso is String && iso.length >= 10) ? iso.substring(0, 10) : '-';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      floatingActionButton: _deviceId == null
          ? null
          : FloatingActionButton(
              backgroundColor: NicColors.racingLime,
              foregroundColor: NicColors.graphiteBlack,
              tooltip: 'Tambah profil',
              onPressed: _add,
              child: const Icon(Icons.add),
            ),
      body: RefreshIndicator(
        color: NicColors.racingLime,
        onRefresh: _loadDevices,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Profil konfigurasi tersimpan per perangkat. Parameter ignition terkunci dan tidak bisa disimpan.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            if (_devices.isEmpty)
              Text(
                'Belum ada perangkat. Tambahkan dulu di Pengelola Perangkat.',
                style: theme.textTheme.bodyMedium,
              )
            else
              DropdownButton<String>(
                value: _deviceId,
                isExpanded: true,
                items: [
                  for (final d in _devices)
                    DropdownMenuItem(
                      value: d['id'] as String,
                      child: Text(d['nickname'] as String? ?? '-'),
                    ),
                ],
                onChanged: (v) {
                  setState(() => _deviceId = v);
                  _loadProfiles();
                },
              ),
            const SizedBox(height: 12),
            if (_error != null) ...[
              Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: NicColors.danger)),
              const SizedBox(height: 8),
            ],
            ..._profileWidgets(theme),
          ],
        ),
      ),
    );
  }

  List<Widget> _profileWidgets(ThemeData theme) {
    final profiles = _profiles;
    if (profiles == null) {
      return const [
        Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (profiles.isEmpty) {
      return [Text('Belum ada profil untuk perangkat ini.', style: theme.textTheme.bodySmall)];
    }
    return [
      for (final p in profiles)
        Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p['name'] as String? ?? '-', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text('Dibuat ${_date(p['createdAt'])}', style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const StatusBadge(label: 'Terkunci', color: NicColors.warning),
              ],
            ),
          ),
        ),
    ];
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog();

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah profil konfigurasi'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Nama profil'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

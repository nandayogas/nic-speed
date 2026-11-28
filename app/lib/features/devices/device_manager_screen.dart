import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/theme/nic_colors.dart';
import '../../core/widgets/nic_widgets.dart';

class DeviceManagerScreen extends StatefulWidget {
  final ApiClient api;

  const DeviceManagerScreen({super.key, required this.api});

  @override
  State<DeviceManagerScreen> createState() => _DeviceManagerScreenState();
}

class _DeviceManagerScreenState extends State<DeviceManagerScreen> {
  List<Map<String, dynamic>>? _items;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final items = await widget.api.devices();
      if (mounted) setState(() => _items = items);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Gagal memuat daftar perangkat. Tarik ke bawah untuk mencoba lagi.');
      }
    }
  }

  Future<void> _add() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _NameDialog(),
    );
    if (name == null || name.isEmpty) return;
    try {
      await widget.api.createSimulatedDevice(name);
      await _load();
    } on ApiException catch (e) {
      _snack(e.code == 'forbidden'
          ? 'Akun ini tidak punya izin menambah perangkat.'
          : 'Gagal menambah perangkat (${e.code}).');
    } catch (_) {
      _snack('Tidak bisa terhubung ke server.');
    }
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _centered(BuildContext context, Widget child) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.6,
          child: Center(child: child),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = _items;

    Widget body;
    if (items == null && _error == null) {
      body = _centered(context, const CircularProgressIndicator());
    } else if (items == null) {
      body = _centered(
        context,
        Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_error!, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
        ),
      );
    } else if (items.isEmpty) {
      body = _centered(
        context,
        Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Belum ada perangkat. Tekan + untuk menambah perangkat simulasi.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ),
      );
    } else {
      body = ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: items.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Perangkat di bawah ini adalah simulasi. Belum ada koneksi fisik ke controller.',
                style: theme.textTheme.bodySmall,
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _DeviceCard(d: items[index - 1]),
          );
        },
      );
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: NicColors.racingLime,
        foregroundColor: NicColors.graphiteBlack,
        tooltip: 'Tambah perangkat simulasi',
        onPressed: _add,
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        color: NicColors.racingLime,
        onRefresh: _load,
        child: body,
      ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  final Map<String, dynamic> d;

  const _DeviceCard({required this.d});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final simulated = d['isSimulated'] == true;
    final authorized = d['authorized'] == true;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(d['nickname'] as String? ?? '-', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text('Koneksi: ${d['connectionType'] ?? '-'}', style: theme.textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(authorized ? 'Diizinkan' : 'Belum diizinkan', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            if (simulated) ...[
              const SizedBox(width: 12),
              const SimulationLabel(),
            ],
          ],
        ),
      ),
    );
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
      title: const Text('Tambah perangkat simulasi'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Nama perangkat'),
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

import 'package:flutter/material.dart';
import '../../core/theme/nic_colors.dart';
import '../../core/transport/wifi_manager.dart';

class WifiScreen extends StatefulWidget {
  final WifiManager wifi;

  const WifiScreen({super.key, required this.wifi});

  @override
  State<WifiScreen> createState() => _WifiScreenState();
}

class _WifiScreenState extends State<WifiScreen> {
  final _host = TextEditingController();
  final _port = TextEditingController();

  @override
  void dispose() {
    _host.dispose();
    _port.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final host = _host.text.trim();
    final port = int.tryParse(_port.text.trim());
    if (host.isEmpty || port == null || port < 1 || port > 65535) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi alamat dan port yang valid.')),
      );
      return;
    }
    await widget.wifi.check(host, port);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: widget.wifi,
      builder: (context, _) {
        final w = widget.wifi;
        final msg = w.message;
        final ok = w.reachable == true;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Cek jangkauan controller di jaringan lokal. Pencarian otomatis belum tersedia, '
              'jadi alamat dimasukkan manual.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _host,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(labelText: 'Alamat IP atau host'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _port,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Port'),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: w.checking ? null : _check,
              style: FilledButton.styleFrom(
                backgroundColor: NicColors.racingLime,
                foregroundColor: NicColors.graphiteBlack,
              ),
              child: Text(w.checking ? 'Memeriksa...' : 'Periksa jangkauan'),
            ),
            if (msg != null) ...[
              const SizedBox(height: 12),
              Text(
                msg,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: ok ? NicColors.racingLime : NicColors.danger,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

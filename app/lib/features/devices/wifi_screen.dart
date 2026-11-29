import 'package:flutter/material.dart';
import '../../core/theme/nic_colors.dart';
import '../../core/transport/wifi_manager.dart';
import 'ncp_identity_card.dart';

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

  /// Mengembalikan (host, port) jika valid, atau null dan menampilkan pesan.
  (String, int)? _target() {
    final host = _host.text.trim();
    final port = int.tryParse(_port.text.trim());
    if (host.isEmpty || port == null || port < 1 || port > 65535) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi alamat dan port yang valid.')),
      );
      return null;
    }
    return (host, port);
  }

  Future<void> _check() async {
    final target = _target();
    if (target == null) return;
    await widget.wifi.check(target.$1, target.$2);
  }

  Future<void> _identify() async {
    final target = _target();
    if (target == null) return;
    await widget.wifi.identifyNcp(target.$1, target.$2);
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
        final identity = w.identity;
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
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: w.checking ? null : _check,
                  child: Text(w.checking ? 'Memeriksa...' : 'Periksa jangkauan'),
                ),
                FilledButton(
                  onPressed: w.checking ? null : _identify,
                  style: FilledButton.styleFrom(
                    backgroundColor: NicColors.racingLime,
                    foregroundColor: NicColors.graphiteBlack,
                  ),
                  child: const Text('Identifikasi NCP'),
                ),
              ],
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
            if (identity != null) ...[
              const SizedBox(height: 12),
              NcpIdentityCard(identity: identity),
            ],
          ],
        );
      },
    );
  }
}

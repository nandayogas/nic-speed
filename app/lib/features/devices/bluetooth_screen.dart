import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../core/theme/nic_colors.dart';
import '../../core/transport/ble_manager.dart';
import 'ncp_identity_card.dart';

class BluetoothScreen extends StatelessWidget {
  final BleManager ble;

  const BluetoothScreen({super.key, required this.ble});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ble,
      builder: (context, _) {
        final theme = Theme.of(context);
        final device = ble.connected;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Nama dan sinyal yang tampil berasal dari iklan Bluetooth. Itu bukan identitas controller.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: ble.scanning ? null : ble.startScan,
                    style: FilledButton.styleFrom(
                      backgroundColor: NicColors.racingLime,
                      foregroundColor: NicColors.graphiteBlack,
                    ),
                    child: Text(ble.scanning ? 'Memindai...' : 'Pindai 10 detik'),
                  ),
                ),
                if (ble.scanning) ...[
                  const SizedBox(width: 8),
                  OutlinedButton(onPressed: ble.stopScan, child: const Text('Hentikan')),
                ],
              ],
            ),
            if (ble.error != null) ...[
              const SizedBox(height: 8),
              Text(ble.error!, style: theme.textTheme.bodySmall?.copyWith(color: NicColors.danger)),
            ],
            if (device != null) ...[
              const SizedBox(height: 12),
              _ConnectedCard(ble: ble, device: device),
            ],
            const SizedBox(height: 16),
            Text('Perangkat ditemukan', style: theme.textTheme.labelSmall),
            const SizedBox(height: 8),
            if (ble.results.isEmpty)
              Text(
                ble.scanning ? 'Mencari perangkat...' : 'Belum ada hasil. Tekan Pindai.',
                style: theme.textTheme.bodySmall,
              )
            else
              ...[
                for (final r in ble.results)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _ScanTile(result: r, ble: ble),
                  ),
              ],
          ],
        );
      },
    );
  }
}

class _ConnectedCard extends StatelessWidget {
  final BleManager ble;
  final BluetoothDevice device;

  const _ConnectedCard({required this.ble, required this.device});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final identity = ble.identity;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Terhubung ke ${device.remoteId.str}', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: ble.busy ? null : ble.discoverServices,
                      child: const Text('Cari layanan'),
                    ),
                    FilledButton(
                      onPressed: ble.busy ? null : ble.identify,
                      style: FilledButton.styleFrom(
                        backgroundColor: NicColors.racingLime,
                        foregroundColor: NicColors.graphiteBlack,
                      ),
                      child: const Text('Identifikasi NCP'),
                    ),
                    OutlinedButton(
                      onPressed: ble.busy ? null : ble.disconnect,
                      child: const Text('Putuskan'),
                    ),
                  ],
                ),
                ...ble.services.map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(s.serviceUuid.str, style: theme.textTheme.labelSmall),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (identity != null) ...[
          const SizedBox(height: 8),
          NcpIdentityCard(identity: identity),
        ],
      ],
    );
  }
}

class _ScanTile extends StatelessWidget {
  final ScanResult result;
  final BleManager ble;

  const _ScanTile({required this.result, required this.ble});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final adv = result.advertisementData.advName;
    final platform = result.device.platformName;
    final name = adv.isNotEmpty ? adv : (platform.isNotEmpty ? platform : 'Tanpa nama');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(result.device.remoteId.str, style: theme.textTheme.bodySmall),
                  Text('Sinyal ${result.rssi} dBm', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton(
              onPressed: (ble.busy || ble.isConnected) ? null : () => ble.connect(result.device),
              child: const Text('Hubungkan'),
            ),
          ],
        ),
      ),
    );
  }
}

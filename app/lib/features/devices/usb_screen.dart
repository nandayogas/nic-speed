import 'package:flutter/material.dart';
import '../../core/theme/nic_colors.dart';
import '../../core/transport/usb_manager.dart';
import 'ncp_identity_card.dart';

class UsbScreen extends StatelessWidget {
  final UsbManager usb;

  const UsbScreen({super.key, required this.usb});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: usb,
      builder: (context, _) {
        final theme = Theme.of(context);
        final connected = usb.device;
        final identity = usb.identity;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Koneksi USB serial lewat kabel OTG. Aplikasi akan meminta izin akses USB dari sistem.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: usb.busy ? null : usb.refresh,
              style: FilledButton.styleFrom(
                backgroundColor: NicColors.racingLime,
                foregroundColor: NicColors.graphiteBlack,
              ),
              child: Text(usb.busy ? 'Memproses...' : 'Cari perangkat USB'),
            ),
            if (usb.error != null) ...[
              const SizedBox(height: 8),
              Text(usb.error!, style: theme.textTheme.bodySmall?.copyWith(color: NicColors.danger)),
            ],
            if (connected != null) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Terhubung: ${connected.productName ?? connected.deviceName}',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton(
                            onPressed: usb.busy ? null : usb.identify,
                            style: FilledButton.styleFrom(
                              backgroundColor: NicColors.racingLime,
                              foregroundColor: NicColors.graphiteBlack,
                            ),
                            child: const Text('Identifikasi NCP'),
                          ),
                          OutlinedButton(
                            onPressed: usb.busy ? null : usb.disconnect,
                            child: const Text('Putuskan'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (identity != null) ...[
              const SizedBox(height: 8),
              NcpIdentityCard(identity: identity),
            ],
            const SizedBox(height: 16),
            Text('Perangkat USB terdeteksi', style: theme.textTheme.labelSmall),
            const SizedBox(height: 8),
            if (usb.devices.isEmpty)
              Text('Belum ada hasil. Tekan Cari perangkat USB.', style: theme.textTheme.bodySmall)
            else
              ...usb.devices.map(
                (d) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(d.productName ?? d.deviceName, style: theme.textTheme.titleMedium),
                                const SizedBox(height: 4),
                                Text(
                                  'VID ${d.vid ?? '-'} · PID ${d.pid ?? '-'}',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton(
                            onPressed: (usb.busy || usb.isConnected) ? null : () => usb.connect(d),
                            child: const Text('Hubungkan'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

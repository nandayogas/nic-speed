import 'package:flutter/material.dart';
import '../../core/theme/nic_colors.dart';
import '../../core/transport/connection_hub.dart';
import '../../core/transport/link_helpers.dart';

class SettingsScreen extends StatelessWidget {
  final ConnectionHub hub;
  final VoidCallback onLogout;

  const SettingsScreen({super.key, required this.hub, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: hub,
      builder: (context, _) {
        final theme = Theme.of(context);
        final connected = anyLinkConnected(hub);
        final identity = activeIdentity(hub);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Aplikasi', style: theme.textTheme.labelSmall),
            const SizedBox(height: 8),
            const Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.dark_mode_outlined, color: NicColors.racingLime),
                    title: Text('Tema'),
                    trailing: Text('Gelap'),
                  ),
                  ListTile(
                    leading: Icon(Icons.language, color: NicColors.racingLime),
                    title: Text('Bahasa'),
                    trailing: Text('Bahasa Indonesia'),
                  ),
                  ListTile(
                    leading: Icon(Icons.info_outline, color: NicColors.racingLime),
                    title: Text('Tentang NIC SPEED'),
                    subtitle: Text('Versi 0.1.0 · Tahap pengembangan'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('Controller', style: theme.textTheme.labelSmall),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(
                      Icons.link,
                      color: connected ? NicColors.racingLime : NicColors.mutedGrey,
                    ),
                    title: const Text('Status'),
                    trailing: Text(connected ? 'Terhubung' : 'Tidak ada controller'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.memory, color: NicColors.racingLime),
                    title: const Text('Identitas'),
                    trailing: Text(
                      identity == null ? 'Belum diidentifikasi' : (identity.firmwareVersion ?? 'Firmware tidak dilaporkan'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('Akun', style: theme.textTheme.labelSmall),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.logout, color: NicColors.danger),
                title: const Text('Keluar'),
                onTap: onLogout,
              ),
            ),
          ],
        );
      },
    );
  }
}

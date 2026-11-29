import 'package:flutter/material.dart';
import '../../core/theme/nic_colors.dart';
import '../../core/transport/connection_hub.dart';
import '../../core/transport/link_helpers.dart';
import '../../core/widgets/nic_ui.dart';

class SettingsScreen extends StatelessWidget {
  final ConnectionHub hub;
  final VoidCallback onLogout;

  const SettingsScreen({super.key, required this.hub, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: hub,
      builder: (context, _) {
        final identity = activeIdentity(hub);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Aplikasi', style: theme.textTheme.labelSmall),
            const SizedBox(height: 8),
            const NicTile(icon: Icons.dark_mode_outlined, title: 'Tema', subtitle: 'Gelap', trailing: Text('Gelap')),
            const SizedBox(height: 8),
            const NicTile(icon: Icons.language, title: 'Bahasa', subtitle: 'Bahasa Indonesia', trailing: Text('ID')),
            const SizedBox(height: 8),
            const NicTile(icon: Icons.info_outline, title: 'Tentang NIC SPEED', subtitle: 'Versi 0.1.0 · Tahap pengembangan'),
            const SizedBox(height: 20),
            Text('Controller', style: theme.textTheme.labelSmall),
            const SizedBox(height: 8),
            NicTile(
              icon: Icons.memory,
              title: 'Identitas',
              subtitle: identity == null ? 'Belum diidentifikasi' : (identity.firmwareVersion ?? 'Firmware tidak dilaporkan'),
              locked: identity == null,
            ),
            const SizedBox(height: 20),
            Text('Akun', style: theme.textTheme.labelSmall),
            const SizedBox(height: 8),
            NicTile(icon: Icons.logout, title: 'Keluar', onTap: onLogout),
          ],
        );
      },
    );
  }
}

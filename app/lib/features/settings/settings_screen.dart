import 'package:flutter/material.dart';
import '../../core/transport/connection_hub.dart';
import '../../core/transport/link_helpers.dart';
import '../../core/widgets/nic_ui.dart';

class SettingsScreen extends StatelessWidget {
  final ConnectionHub hub;
  final bool loggedIn;
  final VoidCallback onSignIn;
  final VoidCallback onLogout;

  const SettingsScreen({
    super.key,
    required this.hub,
    required this.loggedIn,
    required this.onSignIn,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: hub,
      builder: (context, _) {
        final identity = activeIdentity(hub);
        final linked = anyLinkConnected(hub);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Mode', style: theme.textTheme.labelSmall),
            const SizedBox(height: 8),
            NicTile(
              icon: Icons.science_outlined,
              title: linked ? 'Terhubung ke controller' : 'Demo Mode',
              subtitle: linked
                  ? 'Data dari controller ditampilkan.'
                  : 'Tanpa controller. Semua halaman bisa dijelajahi, data contoh diberi label DEMO.',
            ),
            const SizedBox(height: 20),
            Text('Aplikasi', style: theme.textTheme.labelSmall),
            const SizedBox(height: 8),
            const NicTile(icon: Icons.dark_mode_outlined, title: 'Tema', subtitle: 'Gelap'),
            const SizedBox(height: 8),
            const NicTile(icon: Icons.language, title: 'Bahasa', subtitle: 'Bahasa Indonesia'),
            const SizedBox(height: 8),
            const NicTile(icon: Icons.info_outline, title: 'Tentang NIC SPEED', subtitle: 'Versi 0.1.0 · Tahap pengembangan'),
            const SizedBox(height: 20),
            Text('Controller', style: theme.textTheme.labelSmall),
            const SizedBox(height: 8),
            NicTile(
              icon: Icons.memory,
              title: 'Identitas',
              subtitle: identity == null
                  ? 'Belum diidentifikasi'
                  : (identity.firmwareVersion ?? 'Firmware tidak dilaporkan'),
              locked: identity == null,
            ),
            const SizedBox(height: 20),
            Text('Akun server (opsional)', style: theme.textTheme.labelSmall),
            const SizedBox(height: 8),
            NicTile(
              icon: loggedIn ? Icons.logout : Icons.login,
              title: loggedIn ? 'Keluar' : 'Masuk ke server',
              subtitle: loggedIn
                  ? 'Terhubung ke server NIC SPEED'
                  : 'Diperlukan hanya untuk library dan profil tersimpan.',
              onTap: loggedIn ? onLogout : onSignIn,
            ),
          ],
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/theme/nic_colors.dart';
import '../../core/widgets/nic_widgets.dart';
import '../config/config_studio_screen.dart';
import '../ignition/ignition_map_screen.dart';
import 'locked_module_screen.dart';

const _commonRequirements = [
  'Controller sudah terverifikasi di pustaka controller',
  'Firmware melaporkan kemampuan modul ini lewat NCP',
  'Kompatibilitas mesin dari sumber resmi, misalnya buku servis',
  'Uji keselamatan di bangku sebelum dipasang di motor',
];

class TuningHubScreen extends StatelessWidget {
  final ApiClient api;

  const TuningHubScreen({super.key, required this.api});

  void _push(BuildContext context, String title, Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: page,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Semua modul pengapian masih terkunci sampai controller, firmware, dan validasi keselamatan terverifikasi.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        _ModuleTile(
          icon: Icons.grid_on_outlined,
          title: 'Ignition Map',
          subtitle: 'Peta pengapian. Nilai tidak ditampilkan sebelum tervalidasi.',
          status: const StatusBadge(label: 'Terkunci', color: NicColors.warning),
          onTap: () => _push(context, 'Ignition Map', const IgnitionMapScreen()),
        ),
        _ModuleTile(
          icon: Icons.timer_outlined,
          title: 'Timing',
          subtitle: 'Pengaturan timing pengapian.',
          status: const StatusBadge(label: 'Terkunci', color: NicColors.warning),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const LockedModuleScreen(
                title: 'Timing',
                status: 'Timing terkunci',
                statusColor: NicColors.warning,
                requirements: _commonRequirements,
              ),
            ),
          ),
        ),
        _ModuleTile(
          icon: Icons.graphic_eq,
          title: 'Rumble Idle',
          subtitle: 'Pengaturan idle khusus.',
          status: const StatusBadge(label: 'Terkunci', color: NicColors.warning),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const LockedModuleScreen(
                title: 'Rumble Idle',
                status: 'Rumble Idle terkunci',
                statusColor: NicColors.warning,
                requirements: _commonRequirements,
              ),
            ),
          ),
        ),
        _ModuleTile(
          icon: Icons.equalizer,
          title: 'Rumble Pattern',
          subtitle: 'Pola pengapian lanjutan, hanya jika didukung controller.',
          status: const StatusBadge(label: 'Tidak didukung', color: NicColors.danger),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const LockedModuleScreen(
                title: 'Rumble Pattern',
                status: 'Belum didukung controller mana pun',
                statusColor: NicColors.danger,
                requirements: [
                  ..._commonRequirements,
                  'Firmware menyatakan dukungan pola (capability)',
                ],
              ),
            ),
          ),
        ),
        _ModuleTile(
          icon: Icons.folder_copy_outlined,
          title: 'Multiple Profiles',
          subtitle: 'Simpan profil konfigurasi per perangkat.',
          onTap: () => _push(context, 'Profil', ConfigStudioScreen(api: api)),
        ),
      ],
    );
  }
}

class _ModuleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? status;
  final VoidCallback onTap;

  const _ModuleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: NicColors.racingLime),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: status ?? const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/theme/nic_colors.dart';
import '../../core/widgets/nic_ui.dart';
import '../config/config_studio_screen.dart';
import '../ignition/ignition_map_screen.dart';
import '../firmware/firmware_studio_screen.dart';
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

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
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
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.0,
          children: [
            NicModuleCard(
              icon: Icons.grid_on_outlined,
              title: 'Ignition Map',
              subtitle: 'Peta pengapian',
              locked: true,
              onTap: () => _push(
                context,
                Scaffold(appBar: AppBar(title: const Text('Ignition Map')), body: const IgnitionMapScreen()),
              ),
            ),
            NicModuleCard(
              icon: Icons.timer_outlined,
              title: 'Timing Control',
              subtitle: 'Kelola timing mesin',
              locked: true,
              onTap: () => _push(
                context,
                const LockedModuleScreen(
                  title: 'Timing Control',
                  status: 'Timing terkunci',
                  statusColor: NicColors.warning,
                  requirements: _commonRequirements,
                ),
              ),
            ),
            NicModuleCard(
              icon: Icons.graphic_eq,
              title: 'Rumble Idle',
              subtitle: 'Pengaturan idle khusus',
              locked: true,
              onTap: () => _push(
                context,
                const LockedModuleScreen(
                  title: 'Rumble Idle',
                  status: 'Rumble Idle terkunci',
                  statusColor: NicColors.warning,
                  requirements: _commonRequirements,
                  showModes: true,
                ),
              ),
            ),
            NicModuleCard(
              icon: Icons.equalizer,
              title: 'Rumble Pattern',
              subtitle: 'Tidak didukung controller mana pun',
              locked: true,
              onTap: () => _push(
                context,
                const LockedModuleScreen(
                  title: 'Rumble Pattern',
                  status: 'Belum didukung',
                  statusColor: NicColors.danger,
                  requirements: [
                    ..._commonRequirements,
                    'Firmware menyatakan dukungan pola (capability)',
                  ],
                  showModes: true,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        NicTile(
          icon: Icons.developer_board_outlined,
          title: 'Firmware Studio',
          subtitle: 'Tulis, periksa, dan compile firmware ESP8266',
          onTap: () => _push(context, const FirmwareStudioScreen()),
        ),
        const SizedBox(height: 12),
        NicTile(
          icon: Icons.folder_copy_outlined,
          title: 'Multiple Profiles',
          subtitle: 'Simpan profil konfigurasi per perangkat',
          onTap: () => _push(
            context,
            Scaffold(appBar: AppBar(title: const Text('Profil')), body: ConfigStudioScreen(api: api)),
          ),
        ),
      ],
    );
  }
}

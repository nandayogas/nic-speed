import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/nic_colors.dart';
import '../../core/widgets/line_chart.dart';
import '../../core/widgets/nic_ui.dart';

/// Layar modul pengapian dalam keadaan terkunci. Tidak ada nilai, mode, atau tombol simpan yang aktif.
/// Kurva yang tampil hanya contoh bentuk, bukan data motor.
class LockedModuleScreen extends StatelessWidget {
  final String title;
  final String status;
  final Color statusColor;
  final List<String> requirements;
  final bool showModes;

  const LockedModuleScreen({
    super.key,
    required this.title,
    required this.status,
    required this.statusColor,
    required this.requirements,
    this.showModes = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sample = List.generate(
      40,
      (i) => 40 + 25 * math.sin(i / 6) + 10 * math.sin(i / 2.3),
    );
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          NicTile(
            icon: Icons.lock_outline,
            locked: true,
            title: status,
            subtitle: 'Tidak ada nilai yang bisa diubah.',
          ),
          const SizedBox(height: 16),
          Container(
            height: 180,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: NicColors.charcoal,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: NicColors.border),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: LineChart(data: sample, color: NicColors.mutedGrey),
                ),
                Positioned(
                  left: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    color: NicColors.graphiteBlack.withValues(alpha: 0.8),
                    child: Text(
                      'CONTOH · bukan data motor',
                      style: theme.textTheme.labelSmall?.copyWith(color: NicColors.warning),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (showModes) ...[
            const SizedBox(height: 16),
            const Row(
              children: [
                NicModeChip(icon: Icons.speed, label: 'Sport'),
                SizedBox(width: 8),
                NicModeChip(icon: Icons.route, label: 'Racing'),
                SizedBox(width: 8),
                NicModeChip(icon: Icons.waves, label: 'Smooth'),
                SizedBox(width: 8),
                NicModeChip(icon: Icons.tune, label: 'Custom'),
              ],
            ),
          ],
          const SizedBox(height: 20),
          Text('Syarat sebelum terbuka', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final r in requirements)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.radio_button_unchecked, size: 18, color: NicColors.mutedGrey),
                  const SizedBox(width: 10),
                  Expanded(child: Text(r, style: theme.textTheme.bodyMedium)),
                ],
              ),
            ),
          const SizedBox(height: 16),
          const NicActionButton(icon: Icons.save_outlined, label: 'Terkunci'),
        ],
      ),
    );
  }
}

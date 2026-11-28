import 'package:flutter/material.dart';
import '../../core/theme/nic_colors.dart';

/// Peta pengapian dalam mode terkunci. Tidak ada nilai timing, batas RPM,
/// atau data mesin yang ditampilkan atau bisa diedit.
class IgnitionMapScreen extends StatelessWidget {
  const IgnitionMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lock_outline, color: NicColors.warning),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Peta pengapian terkunci. Nilai tidak bisa diedit sampai controller, firmware, '
                    'kompatibilitas mesin, dan validasi keselamatan terverifikasi oleh teknisi yang berkualifikasi.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Grid 2D (RPM × beban)', style: theme.textTheme.labelSmall),
                const SizedBox(height: 4),
                Text(
                  'Sumbu dan nilai belum ditentukan. Tidak ada data dari controller.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                const _LockedGrid(),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const [
            OutlinedButton(onPressed: null, child: Text('Terapkan')),
            OutlinedButton(onPressed: null, child: Text('Bandingkan')),
            OutlinedButton(onPressed: null, child: Text('Riwayat revisi')),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Tampilan 3D belum tersedia. Akan ditambahkan bersama data dari controller nyata.',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _LockedGrid extends StatelessWidget {
  const _LockedGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 10,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 2,
      crossAxisSpacing: 2,
      children: List.generate(
        80,
        (_) => Container(
          decoration: BoxDecoration(
            color: NicColors.charcoalRaised,
            border: Border.all(color: NicColors.border),
          ),
        ),
      ),
    );
  }
}

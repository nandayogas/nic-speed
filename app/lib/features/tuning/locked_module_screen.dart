import 'package:flutter/material.dart';
import '../../core/theme/nic_colors.dart';

/// Layar modul pengapian yang belum boleh diubah. Tidak ada input, dan tombol terapkan nonaktif.
class LockedModuleScreen extends StatelessWidget {
  final String title;
  final String status;
  final Color statusColor;
  final List<String> requirements;

  const LockedModuleScreen({
    super.key,
    required this.title,
    required this.status,
    required this.statusColor,
    required this.requirements,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.lock_outline, color: statusColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(status, style: theme.textTheme.titleMedium?.copyWith(color: statusColor)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Modul ini belum bisa mengubah nilai. Parameter baru bisa dibuka setelah semua syarat berikut terpenuhi.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Text('Syarat sebelum modul terbuka', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          for (final r in requirements)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.radio_button_unchecked, size: 18, color: NicColors.mutedGrey),
              title: Text(r, style: theme.textTheme.bodyMedium),
            ),
          const SizedBox(height: 16),
          const OutlinedButton(onPressed: null, child: Text('Terapkan')),
        ],
      ),
    );
  }
}

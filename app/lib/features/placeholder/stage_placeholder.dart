import 'package:flutter/material.dart';
import '../../core/navigation/nav_items.dart';
import '../../core/theme/nic_colors.dart';

/// Empty state untuk modul yang belum difungsikan. Tidak menampilkan data palsu.
class StagePlaceholder extends StatelessWidget {
  final NavItem item;

  const StagePlaceholder({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(item.icon, size: 40, color: NicColors.mutedGrey),
            const SizedBox(height: 16),
            Text(item.label, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Modul ini difungsikan pada Tahap ${item.stage}.',
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

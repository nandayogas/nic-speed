import 'package:flutter/material.dart';
import '../theme/nic_colors.dart';

/// Label wajib untuk semua data yang berasal dari simulasi.
class SimulationLabel extends StatelessWidget {
  const SimulationLabel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: NicColors.warning.withValues(alpha: 0.15),
        border: Border.all(color: NicColors.warning.withValues(alpha: 0.6)),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        'SIMULATION',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: NicColors.warning),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const StatusBadge({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color.withValues(alpha: 0.6)),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color, letterSpacing: 0.4),
      ),
    );
  }
}

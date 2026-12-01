import 'package:flutter/material.dart';

/// Palet Firmware Studio: graphite gelap dengan aksen biru-cyan, sesuai referensi.
abstract final class StudioColors {
  static const bg = Color(0xFF0A0E13);
  static const panel = Color(0xFF111820);
  static const panelRaised = Color(0xFF17212B);
  static const border = Color(0xFF1F2D3A);
  static const cyan = Color(0xFF2EC4FF);
  static const cyanSoft = Color(0x332EC4FF);
  static const text = Color(0xFFE6EDF3);
  static const muted = Color(0xFF8793A0);
  static const ok = Color(0xFF3DDC97);
  static const warn = Color(0xFFFFB84D);
  static const error = Color(0xFFFF5C6C);
}

/// Panel dengan judul kecil di atas, dipakai untuk Build Output, Preview, dan Serial.
class StudioPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const StudioPanel({super.key, required this.child, this.padding = const EdgeInsets.all(12)});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: StudioColors.panel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: StudioColors.border),
      ),
      child: child,
    );
  }
}

/// Chip status kecil: Valid, Perlu perbaikan, Belum dicompile.
class StudioChip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const StudioChip({super.key, required this.label, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: color), const SizedBox(width: 4)],
          Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Logo studio: NIC SPEED dengan subjudul Firmware Development Studio.
class StudioLogo extends StatelessWidget {
  const StudioLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('NIC', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: StudioColors.text)),
            const SizedBox(width: 6),
            Transform(
              transform: Matrix4.skewX(-0.35),
              child: const Text('SPEED', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: StudioColors.cyan)),
            ),
          ],
        ),
        const Text('Firmware Development Studio', style: TextStyle(fontSize: 11, color: StudioColors.muted)),
      ],
    );
  }
}

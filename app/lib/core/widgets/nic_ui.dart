import 'package:flutter/material.dart';
import '../theme/nic_colors.dart';

/// Logo NIC SPEED dengan huruf SPEED miring, sesuai referensi.
class NicWordmark extends StatelessWidget {
  final double size;

  const NicWordmark({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(fontSize: size, fontWeight: FontWeight.w800, letterSpacing: 1);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('NIC', style: base.copyWith(color: NicColors.softWhite)),
        const SizedBox(width: 6),
        Transform(
          transform: Matrix4.skewX(-0.35),
          child: Text('SPEED', style: base.copyWith(color: NicColors.racingLime)),
        ),
      ],
    );
  }
}

/// Tile berbentuk kapsul dengan ikon di kiri, sesuai referensi.
class NicTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool locked;
  final VoidCallback? onTap;

  const NicTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.locked = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: NicColors.charcoal,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: NicColors.border),
          ),
          child: Row(
            children: [
              NicIconBox(icon: icon, locked: locked),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!, style: theme.textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
              trailing ??
                  Icon(
                    locked ? Icons.lock_outline : Icons.chevron_right,
                    color: NicColors.mutedGrey,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kotak ikon kecil dengan aksen lime. Warnanya redup kalau terkunci.
class NicIconBox extends StatelessWidget {
  final IconData icon;
  final bool locked;

  const NicIconBox({super.key, required this.icon, this.locked = false});

  @override
  Widget build(BuildContext context) {
    final color = locked ? NicColors.mutedGrey : NicColors.racingLime;
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Icon(icon, color: color),
    );
  }
}

/// Kartu besar berisi ikon, judul, dan subjudul untuk grid modul tuning.
class NicModuleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool locked;
  final VoidCallback onTap;

  const NicModuleCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.locked = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: NicColors.charcoal,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: NicColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  NicIconBox(icon: icon, locked: locked),
                  const Spacer(),
                  Icon(
                    locked ? Icons.lock_outline : Icons.chevron_right,
                    color: NicColors.mutedGrey,
                    size: 18,
                  ),
                ],
              ),
              const Spacer(),
              Text(title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(subtitle, style: theme.textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tombol aksi besar warna lime, sesuai referensi. Jika [onPressed] null, tombol tampil nonaktif.
class NicActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  const NicActionButton({super.key, required this.icon, required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: FilledButton.icon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: NicColors.racingLime,
          foregroundColor: NicColors.graphiteBlack,
          disabledBackgroundColor: NicColors.charcoalRaised,
          disabledForegroundColor: NicColors.mutedGrey,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        icon: Icon(icon),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}

/// Statistik kecil: ikon, label, dan nilai.
class NicStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const NicStatCard({super.key, required this.icon, required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: NicColors.charcoal,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: NicColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: NicColors.mutedGrey),
              const SizedBox(width: 6),
              Text(label, style: theme.textTheme.labelSmall),
            ],
          ),
          const SizedBox(height: 10),
          Text(value, style: theme.textTheme.titleLarge?.copyWith(color: valueColor)),
        ],
      ),
    );
  }
}

/// Pil status koneksi di pojok, sesuai referensi.
class NicConnectionPill extends StatelessWidget {
  final bool connected;
  final String label;

  const NicConnectionPill({super.key, required this.connected, required this.label});

  @override
  Widget build(BuildContext context) {
    final color = connected ? NicColors.racingLime : NicColors.mutedGrey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color)),
        ],
      ),
    );
  }
}

/// Pemilih segmen (misalnya WiFi / Bluetooth / USB).
class NicSegment extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  const NicSegment({super.key, required this.labels, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: NicColors.charcoal,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: NicColors.border),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: i == selected ? NicColors.racingLime : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      labels[i],
                      style: TextStyle(
                        color: i == selected ? NicColors.graphiteBlack : NicColors.mutedGrey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Pilihan mode (Sport, Racing, Smooth, Custom). Dipakai dalam keadaan terkunci: tidak bisa dipilih.
class NicModeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;

  const NicModeChip({super.key, required this.icon, required this.label, this.selected = false});

  @override
  Widget build(BuildContext context) {
    final color = selected ? NicColors.racingLime : NicColors.mutedGrey;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? NicColors.racingLime.withValues(alpha: 0.12) : NicColors.charcoal,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? NicColors.racingLime : NicColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 6),
            Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}

/// Label sumber data: DEMO untuk data contoh lokal, SIMULATION untuk data dari server.
class NicSourceLabel extends StatelessWidget {
  final String source;

  const NicSourceLabel({super.key, required this.source});

  @override
  Widget build(BuildContext context) {
    final text = source == 'SIMULATION' ? 'SIMULATION' : 'DEMO';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: NicColors.warning.withValues(alpha: 0.15),
        border: Border.all(color: NicColors.warning.withValues(alpha: 0.6)),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(text, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: NicColors.warning)),
    );
  }
}

import 'package:flutter/material.dart';

class NavItem {
  final String label;
  final IconData icon;
  /// Tahap pengerjaan tempat fitur ini menjadi fungsional.
  final int stage;

  const NavItem(this.label, this.icon, this.stage);
}

/// 13 menu utama sesuai spesifikasi.
const List<NavItem> navItems = [
  NavItem('Ikhtisar', Icons.dashboard_outlined, 2),
  NavItem('Pengelola Perangkat', Icons.bluetooth_searching, 3),
  NavItem('Pustaka Controller', Icons.memory_outlined, 2),
  NavItem('Pemantauan Live', Icons.show_chart, 2),
  NavItem('Studio Konfigurasi', Icons.tune, 2),
  NavItem('Studio Peta Pengapian', Icons.grid_on_outlined, 2),
  NavItem('Pusat Diagnostik', Icons.health_and_safety_outlined, 5),
  NavItem('Studio Firmware', Icons.system_update_alt, 6),
  NavItem('Kabel & Hardware', Icons.cable_outlined, 6),
  NavItem('Perekam Data', Icons.fiber_manual_record_outlined, 2),
  NavItem('Pusat Pengembang', Icons.code, 4),
  NavItem('Pusat Keamanan', Icons.shield_outlined, 2),
  NavItem('Pengaturan', Icons.settings_outlined, 2),
];

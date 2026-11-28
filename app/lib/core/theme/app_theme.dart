import 'package:flutter/material.dart';
import 'nic_colors.dart';

abstract final class AppTheme {
  static ThemeData dark() {
    final scheme = ColorScheme.dark(
      primary: NicColors.racingLime,
      onPrimary: NicColors.graphiteBlack,
      secondary: NicColors.mutedGrey,
      surface: NicColors.charcoal,
      onSurface: NicColors.softWhite,
      error: NicColors.danger,
      outline: NicColors.border,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: NicColors.graphiteBlack,
      dividerColor: NicColors.border,
      appBarTheme: const AppBarTheme(
        backgroundColor: NicColors.graphiteBlack,
        foregroundColor: NicColors.softWhite,
        elevation: 0,
        centerTitle: false,
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: NicColors.charcoal,
        indicatorColor: Color(0x33B6F24A),
        selectedIconTheme: IconThemeData(color: NicColors.racingLime),
        unselectedIconTheme: IconThemeData(color: NicColors.mutedGrey),
        selectedLabelTextStyle: TextStyle(color: NicColors.softWhite, fontSize: 12),
        unselectedLabelTextStyle: TextStyle(color: NicColors.mutedGrey, fontSize: 12),
      ),
      cardTheme: const CardThemeData(
        color: NicColors.charcoal,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: NicColors.border),
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(color: NicColors.softWhite, fontWeight: FontWeight.w600, letterSpacing: 0.2),
        titleMedium: TextStyle(color: NicColors.softWhite, fontWeight: FontWeight.w500),
        bodyMedium: TextStyle(color: NicColors.softWhite),
        bodySmall: TextStyle(color: NicColors.mutedGrey),
        labelSmall: TextStyle(color: NicColors.mutedGrey, letterSpacing: 0.8),
      ),
    );
  }
}

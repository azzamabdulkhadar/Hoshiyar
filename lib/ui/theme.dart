import 'package:flutter/material.dart';

import '../engine/models.dart';

/// A selectable color theme with a light and a dark variant.
/// Verdict colors (safe / careful / scam) are NOT part of a palette so they
/// keep the same meaning in every theme.
class AppPalette {
  final String id;
  final String nameKey;
  final Color primary; // main brand color (light mode)
  final Color primaryDark; // lighter brand color used on dark surfaces
  final Color deep; // darkest brand tone
  final Color accent; // secondary highlight
  final List<Color> gradient; // 3 stops, deep -> primary -> accent
  final Color lightBg;
  final Color lightSurface;
  final Color lightHigh;
  final Color darkBg;
  final Color darkSurface;
  final Color darkSurfaceHigh;

  const AppPalette({
    required this.id,
    required this.nameKey,
    required this.primary,
    required this.primaryDark,
    required this.deep,
    required this.accent,
    required this.gradient,
    required this.lightBg,
    required this.lightSurface,
    required this.lightHigh,
    required this.darkBg,
    required this.darkSurface,
    required this.darkSurfaceHigh,
  });

  /// Original Hoshiyar look.
  static const hoshiyar = AppPalette(
    id: 'hoshiyar',
    nameKey: 'pal_hoshiyar',
    primary: Color(0xFF6C47FF),
    primaryDark: Color(0xFF9E87FF),
    deep: Color(0xFF3D2BD9),
    accent: Color(0xFF00B4D8),
    gradient: [Color(0xFF3D2BD9), Color(0xFF6C47FF), Color(0xFF00B4D8)],
    lightBg: Color(0xFFF4F5FB),
    lightSurface: Colors.white,
    lightHigh: Color(0xFFEDEEF6),
    darkBg: Color(0xFF0B0D17),
    darkSurface: Color(0xFF151826),
    darkSurfaceHigh: Color(0xFF1E2235),
  );

  /// Pearlescent teal, seafoam and blush pink from an abalone shell.
  static const abalone = AppPalette(
    id: 'abalone',
    nameKey: 'pal_abalone',
    primary: Color(0xFF0E8F94),
    primaryDark: Color(0xFF5ED3C8),
    deep: Color(0xFF0B5F6B),
    accent: Color(0xFFE9A9BC),
    gradient: [Color(0xFF0B5F6B), Color(0xFF14A3A0), Color(0xFFE9B4C6)],
    lightBg: Color(0xFFF1F5F6),
    lightSurface: Color(0xFFFCFDFD),
    lightHigh: Color(0xFFE5ECEE),
    darkBg: Color(0xFF0A1517),
    darkSurface: Color(0xFF122124),
    darkSurfaceHigh: Color(0xFF1B3035),
  );

  /// Deep emerald crystal, black matrix rock and cream beryl veins.
  static const emerald = AppPalette(
    id: 'emerald',
    nameKey: 'pal_emerald',
    primary: Color(0xFF0B7A4B),
    primaryDark: Color(0xFF4CC38F),
    deep: Color(0xFF064E3B),
    accent: Color(0xFF8FD9B6),
    gradient: [Color(0xFF064E3B), Color(0xFF0B7A4B), Color(0xFF6FCFA3)],
    lightBg: Color(0xFFF6F4EC),
    lightSurface: Color(0xFFFFFEFA),
    lightHigh: Color(0xFFEBE8DB),
    darkBg: Color(0xFF090E0B),
    darkSurface: Color(0xFF131B16),
    darkSurfaceHigh: Color(0xFF1D2922),
  );

  /// Leaf sheep sea slug: leaf green, shallow reef aqua and soft cream.
  static const leafSlug = AppPalette(
    id: 'leaf_slug',
    nameKey: 'pal_slug',
    primary: Color(0xFF3E9E4F),
    primaryDark: Color(0xFF8BD36B),
    deep: Color(0xFF2B7A3B),
    accent: Color(0xFF7FD6CC),
    gradient: [Color(0xFF2B7A3B), Color(0xFF4DB35E), Color(0xFF8FDCD0)],
    lightBg: Color(0xFFFAF7EA),
    lightSurface: Color(0xFFFFFFFF),
    lightHigh: Color(0xFFEFEBD8),
    darkBg: Color(0xFF0C1710),
    darkSurface: Color(0xFF14241A),
    darkSurfaceHigh: Color(0xFF1E3326),
  );

  /// Spirulina: blue-green teal filaments and alkaline pond water.
  static const spirulina = AppPalette(
    id: 'spirulina',
    nameKey: 'pal_spirulina',
    primary: Color(0xFF0E7C86),
    primaryDark: Color(0xFF4FD1C5),
    deep: Color(0xFF0A5C4E),
    accent: Color(0xFF5FD3E0),
    gradient: [Color(0xFF0A5C4E), Color(0xFF0E8F94), Color(0xFF5FD3E0)],
    lightBg: Color(0xFFECF7F7),
    lightSurface: Color(0xFFFFFFFF),
    lightHigh: Color(0xFFDDEEEE),
    darkBg: Color(0xFF061717),
    darkSurface: Color(0xFF0D2525),
    darkSurfaceHigh: Color(0xFF153434),
  );

  static const all = [hoshiyar, abalone, emerald, leafSlug, spirulina];

  static AppPalette byId(String? id) =>
      all.firstWhere((p) => p.id == id, orElse: () => hoshiyar);

  /// Active palette. Set by AppState before listeners are notified.
  static AppPalette current = hoshiyar;
}

class AppColors {
  // Brand colors follow the active palette.
  static Color get violet => AppPalette.current.primary;
  static Color get indigo => AppPalette.current.deep;
  static Color get cyan => AppPalette.current.accent;

  // Verdict colors are fixed in every theme.
  static const safe = Color(0xFF12B76A);
  static const warn = Color(0xFFF79009);
  static const danger = Color(0xFFF04438);

  static Color get lightBg => AppPalette.current.lightBg;
  static Color get lightSurface => AppPalette.current.lightSurface;
  static Color get lightHigh => AppPalette.current.lightHigh;
  static Color get darkBg => AppPalette.current.darkBg;
  static Color get darkSurface => AppPalette.current.darkSurface;
  static Color get darkSurfaceHigh => AppPalette.current.darkSurfaceHigh;

  static LinearGradient get brandGradient => LinearGradient(
    colors: AppPalette.current.gradient,
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: const [0, 0.55, 1],
  );

  static Color verdict(Verdict v) => switch (v) {
    Verdict.safe => safe,
    Verdict.suspicious => warn,
    Verdict.scam => danger,
  };

  static LinearGradient verdictGradient(Verdict v) => switch (v) {
    Verdict.safe => const LinearGradient(
      colors: [Color(0xFF0BA360), Color(0xFF3CBA92)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    Verdict.suspicious => const LinearGradient(
      colors: [Color(0xFFF7971E), Color(0xFFFFB648)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    Verdict.scam => const LinearGradient(
      colors: [Color(0xFFE53935), Color(0xFFFF6B6B)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  };

  static IconData verdictIcon(Verdict v) => switch (v) {
    Verdict.safe => Icons.verified_user_rounded,
    Verdict.suspicious => Icons.report_problem_rounded,
    Verdict.scam => Icons.gpp_bad_rounded,
  };
}

IconData categoryIcon(String category) => switch (category) {
  'secret' => Icons.password_rounded,
  'bait' => Icons.card_giftcard_rounded,
  'pressure' => Icons.timer_rounded,
  'money' => Icons.payments_rounded,
  'authority' => Icons.account_balance_rounded,
  'emotion' => Icons.family_restroom_rounded,
  'pretext' => Icons.local_shipping_rounded,
  'link' => Icons.link_rounded,
  'brand' => Icons.business_rounded,
  'email' => Icons.alternate_email_rounded,
  'call' => Icons.phone_in_talk_rounded,
  'combo' => Icons.layers_rounded,
  'safe' => Icons.check_circle_rounded,
  _ => Icons.flag_rounded,
};

IconData checkTypeIcon(CheckType t) => switch (t) {
  CheckType.message => Icons.sms_rounded,
  CheckType.link => Icons.link_rounded,
  CheckType.email => Icons.mail_rounded,
  CheckType.call => Icons.call_rounded,
};

List<Color> checkTypeColors(CheckType t) => switch (t) {
  CheckType.message => const [Color(0xFF6C47FF), Color(0xFF9F7BFF)],
  CheckType.link => const [Color(0xFF0091EA), Color(0xFF00C6FF)],
  CheckType.email => const [Color(0xFFFF6D00), Color(0xFFFFA040)],
  CheckType.call => const [Color(0xFF00A86B), Color(0xFF34D399)],
};

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final pal = AppPalette.current;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: pal.primary,
        brightness: brightness,
      ).copyWith(
        primary: dark ? pal.primaryDark : pal.primary,
        surface: dark ? pal.darkSurface : pal.lightSurface,
        surfaceContainerHighest: dark ? pal.darkSurfaceHigh : pal.lightHigh,
      );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
  );
  return base.copyWith(
    scaffoldBackgroundColor: dark ? pal.darkBg : pal.lightBg,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
        color: scheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      color: scheme.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? pal.darkSurfaceHigh : pal.lightSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? pal.darkSurface : pal.lightSurface,
      indicatorColor: scheme.primary.withValues(alpha: 0.14),
      elevation: 0,
      height: 70,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontSize: 12,
          fontWeight: s.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant.withValues(alpha: 0.4),
    ),
  );
}

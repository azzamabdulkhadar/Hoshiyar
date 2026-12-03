import 'package:flutter/material.dart';

import '../engine/models.dart';

class AppColors {
  static const violet = Color(0xFF6C47FF);
  static const indigo = Color(0xFF3D2BD9);
  static const cyan = Color(0xFF00B4D8);
  static const safe = Color(0xFF12B76A);
  static const warn = Color(0xFFF79009);
  static const danger = Color(0xFFF04438);

  static const lightBg = Color(0xFFF4F5FB);
  static const darkBg = Color(0xFF0B0D17);
  static const darkSurface = Color(0xFF151826);
  static const darkSurfaceHigh = Color(0xFF1E2235);

  static const brandGradient = LinearGradient(
    colors: [indigo, violet, cyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0, 0.55, 1],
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
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.violet,
        brightness: brightness,
      ).copyWith(
        primary: dark ? const Color(0xFF9E87FF) : AppColors.violet,
        surface: dark ? AppColors.darkSurface : Colors.white,
        surfaceContainerHighest: dark
            ? AppColors.darkSurfaceHigh
            : const Color(0xFFEDEEF6),
      );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
  );
  return base.copyWith(
    scaffoldBackgroundColor: dark ? AppColors.darkBg : AppColors.lightBg,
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
      fillColor: dark ? AppColors.darkSurfaceHigh : Colors.white,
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
      backgroundColor: dark ? AppColors.darkSurface : Colors.white,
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

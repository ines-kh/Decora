import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palette « Decora » : orange chaleureux, crème et brun chocolat.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFFFF6B00); // orange Decora
  static const Color primaryDark = Color(0xFFD95600);
  static const Color orange = Color(0xFFFF9A2E);
  static const Color secondary = Color(0xFFB5651D); // caramel
  static const Color accent = Color(0xFFFFB020); // miel
  static const Color violet = Color(0xFF8A4B2A); // noisette
  static const Color brown = Color(0xFF3A1A08); // fonds sombres et ombres

  /// Thème sombre actif. Les couleurs ci-dessous changent avec lui.
  static bool dark = false;
  static Color _pick(int light, int night) => Color(dark ? night : light);

  static Color get night => _pick(0xFF3A1A08, 0xFFFBEADB); // textes
  static Color get textDark => night;
  static Color get background => _pick(0xFFFFF7F0, 0xFF1A120E);
  static Color get surface => _pick(0xFFFFFFFF, 0xFF2A1E17); // cartes
  static Color get peach => _pick(0xFFFFEADA, 0xFF3D2B20); // cartes et champs doux
  static Color get soft => _pick(0xFFFFEFE0, 0xFF2F2119); // fonds des vues 3D
  static Color get field => _pick(0xFFFFF0E4, 0xFF31221A);
  static Color get muted => _pick(0xFF757575, 0xFFBDA797); // textes secondaires
  static Color get hairline => _pick(0x1F000000, 0x2EFFFFFF);
  static Color get frame => _pick(0xFFF7DCC3, 0xFF0E0907); // autour du téléphone (web)
  static Color get waveLight => _pick(0xFFFFD0A0, 0xFF5A3418);
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF14935A);
}

/// Dégradés réutilisés dans toute l'application.
class AppGradients {
  AppGradients._();

  /// Bandeaux, boutons et éléments mis en avant.
  static const LinearGradient hero = LinearGradient(
    colors: [AppColors.orange, AppColors.primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Orange profond (texte blanc lisible) : menu latéral, profil, résultats.
  static const LinearGradient deep = LinearGradient(
    colors: [Color(0xFF8F3A06), Color(0xFFD95600), AppColors.primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient teal = LinearGradient(
    colors: [AppColors.secondary, Color(0xFFE39A54)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTheme {
  AppTheme._();

  /// Thème clair ou sombre selon [AppColors.dark].
  static ThemeData get current {
    final scheme = ColorScheme.fromSeed(
      brightness: AppColors.dark ? Brightness.dark : Brightness.light,
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      tertiary: AppColors.accent,
      surface: AppColors.surface,
      error: AppColors.error,
    );

    final textTheme = GoogleFonts.poppinsTextTheme(ThemeData(brightness: scheme.brightness).textTheme)
        .apply(bodyColor: AppColors.textDark, displayColor: AppColors.textDark);

    final radius = BorderRadius.circular(30);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: textTheme,
      // Toutes les pages s'ouvrent avec le même glissement + fondu (axe partagé).
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: SharedAxisPageTransitionsBuilder(transitionType: SharedAxisTransitionType.horizontal),
          TargetPlatform.iOS: SharedAxisPageTransitionsBuilder(transitionType: SharedAxisTransitionType.horizontal),
          TargetPlatform.windows: SharedAxisPageTransitionsBuilder(transitionType: SharedAxisTransitionType.horizontal),
          TargetPlatform.macOS: SharedAxisPageTransitionsBuilder(transitionType: SharedAxisTransitionType.horizontal),
          TargetPlatform.linux: SharedAxisPageTransitionsBuilder(transitionType: SharedAxisTransitionType.horizontal),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: AppColors.night),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.field,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: AppColors.primary.withValues(alpha: 0.10)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: AppColors.error),
        ),
        prefixIconColor: AppColors.primary,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: AppColors.primary.withValues(alpha: 0.45),
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          backgroundColor: AppColors.surface,
          side: BorderSide(color: AppColors.primary.withValues(alpha: 0.30)),
          shape: RoundedRectangleBorder(borderRadius: radius),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shadowColor: AppColors.primary.withValues(alpha: 0.16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.peach,
        selectedColor: AppColors.primary,
        secondarySelectedColor: AppColors.primary,
        checkmarkColor: Colors.white,
        side: BorderSide.none,
        labelStyle: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
        secondaryLabelStyle: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        elevation: 12,
        shadowColor: AppColors.brown.withValues(alpha: 0.25),
        surfaceTintColor: Colors.transparent,
        height: 68,
        indicatorColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? AppColors.primary : AppColors.night.withValues(alpha: 0.55),
            size: 26,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: states.contains(WidgetState.selected) ? AppColors.primary : AppColors.night.withValues(alpha: 0.6),
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 6,
        shape: StadiumBorder(),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: AppColors.background),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.primary),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.brown,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

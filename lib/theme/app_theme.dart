import 'package:flutter/material.dart';


// LUMIÈRE Fashion Store — Soft Minimalist Theme
// Palette: White + Blush + Espresso + Coral


class AppColors {
  AppColors._();

  // Core palette
  static const Color white        = Color(0xFFFFFFFF);
  static const Color blushBg      = Color(0xFFFDF6F2); // warm off-white surface
  static const Color blush        = Color(0xFFF2C4B0); // primary blush pink
  static const Color coral        = Color(0xFFE8957A); // accent / CTA
  static const Color espresso     = Color(0xFF3D2B26); // dark text / primary button
  static const Color mocha        = Color(0xFF9B7E74); // muted text
  static const Color border       = Color(0xFFE8DDD6); // subtle border
  static const Color sage         = Color(0xFF5BA88C); // success
  static const Color roseError    = Color(0xFFD96060); // error / delete

  // Text
  static const Color textPrimary   = Color(0xFF3D2B26);
  static const Color textSecondary = Color(0xFF9B7E74);
}

class AppTextStyles {
  AppTextStyles._();

  // Brand serif heading (Playfair Display via google_fonts or fallback)
  static const TextStyle brand = TextStyle(
    fontFamily: 'Georgia',       // fallback — swap with GoogleFonts.playfairDisplay
    fontSize: 28,
    fontWeight: FontWeight.w600,
    color: AppColors.espresso,
    letterSpacing: 1.5,
  );

  static const TextStyle h1 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: -0.2,
  );

  static const TextStyle h2 = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    letterSpacing: 0.1,
  );

  static const TextStyle h3 = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.6,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  static const TextStyle price = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.coral,
  );

  static const TextStyle strikethrough = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: AppColors.mocha,
    decoration: TextDecoration.lineThrough,
  );

  static const TextStyle button = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.4,
  );

  static const TextStyle label = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    letterSpacing: 0.5,
  );
}

class AppTheme {
  AppTheme._();

  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.white,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.blush,
      primary: AppColors.espresso,
      secondary: AppColors.coral,
      surface: AppColors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.white,
      foregroundColor: AppColors.espresso,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      shadowColor: AppColors.border,
      titleTextStyle: AppTextStyles.h2,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.espresso,
        foregroundColor: AppColors.blushBg,
        shape: const StadiumBorder(),
        minimumSize: const Size(double.infinity, 48),
        elevation: 0,
        textStyle: AppTextStyles.button,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.espresso,
        side: const BorderSide(color: AppColors.border, width: 1),
        shape: const StadiumBorder(),
        minimumSize: const Size(double.infinity, 48),
        textStyle: AppTextStyles.button,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.blushBg,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border, width: 0.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border, width: 0.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.coral, width: 1.2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      hintStyle: const TextStyle(color: AppColors.mocha, fontSize: 13),
      labelStyle: const TextStyle(color: AppColors.mocha, fontSize: 13),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.white,
      selectedItemColor: AppColors.espresso,
      unselectedItemColor: AppColors.mocha,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
      selectedLabelStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
      unselectedLabelStyle: TextStyle(fontSize: 10),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected) ? AppColors.coral : Colors.transparent),
      side: const BorderSide(color: AppColors.mocha),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 0.5, space: 1),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.espresso,
      contentTextStyle: const TextStyle(color: AppColors.blushBg, fontSize: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

class Sp {
  Sp._();
  static const double xs  =  4.0;
  static const double sm  =  8.0;
  static const double md  = 12.0;
  static const double lg  = 16.0;
  static const double xl  = 20.0;
  static const double xxl = 24.0;
  static const double page = 16.0;
}

class Rd {
  Rd._();
  static const double tag    =  4.0;
  static const double input  = 12.0;
  static const double card   = 20.0;
  static const double pill   = 40.0;
}

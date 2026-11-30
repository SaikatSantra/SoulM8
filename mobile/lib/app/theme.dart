import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Soulm8Theme {
  // Reference Pearlescent Iridescent Glass Palette
  static const Color primaryRose = Color(0xFFD645B5); // Vibrant Orchid-Magenta
  static const Color orchidDeep = Color(0xFFAB35C4);
  static const Color sensualCrimson = Color(0xFFE04896);
  static const Color softPeach = Color(0xFFDA52A8);
  static const Color warmBlush = Color(0xFFFBCFE8);
  static const Color lavenderWhisper = Color(0xFFA855F7);
  static const Color aquaGlass = Color(0xFF47C8F5);

  // Light Frosted Canvas & Surface Tokens
  static const Color canvasLight = Color(0xFFFAF6FC);
  static const Color deepPlum = Color(0xFFFAF6FC); // Light pearlescent base
  static const Color velvetBackground = Color(0xFFF6EFFB);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color cardSurfaceLight = Color(0xFFF3EDF9);
  static const Color backgroundDark = Color(0xFFF4EFFA);
  static const Color darkBackground = Color(0xFFFAF6FC);

  // Ink Typography Colors (Crisp dark contrast on frosted white glass)
  static const Color inkPrimary = Color(0xFF171422);
  static const Color inkSecondary = Color(0xFF6B667A);
  static const Color textLight = Color(0xFF171422);
  static const Color textMuted = Color(0xFF6B667A);

  static const Color successGreen = Color(0xFF10B981);
  static const Color accentGold = Color(0xFFF59E0B);

  // Glassmorphism Surface & Border Tokens
  static const Color glassFill = Color(0xB8FFFFFF);
  static const Color glassFillRose = Color(0x28D645B5);
  static const Color glassBorder = Color(0xE6FFFFFF);
  static const Color glassBorderRose = Color(0x55D645B5);
  static const Color hairlineBorder = Color(0xFFE6DFF0);

  // Dynamic Companion Accent Colors
  static const Color romanticColor = Color(0xFFD645B5);
  static const Color supportiveColor = Color(0xFF10B981);
  static const Color mindfulColor = Color(0xFF38BDF8);

  // Signature Orchid-Magenta Pill Gradients
  static const LinearGradient roseGradient = LinearGradient(
    colors: [Color(0xFFDF4EB5), Color(0xFFBC41C6)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFD845B5), Color(0xFFB33BC7), Color(0xFFEC5DA8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient sexyUserGradient = LinearGradient(
    colors: [Color(0xFFD946B5), Color(0xFFBF42C5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient prismBorderGradient = LinearGradient(
    colors: [
      Color(0xFFF7B8E0),
      Color(0xFFFEE5B4),
      Color(0xFFA8EBFA),
      Color(0xFFDDC2FD),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient velvetCardGradient = LinearGradient(
    colors: [Color(0xE8FFFFFF), Color(0xCCFDF7FB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkCardGradient = velvetCardGradient;

  static const LinearGradient romanticAuraGradient = LinearGradient(
    colors: [Color(0xFFFAF6FC), Color(0xFFF9ECF5)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient sensualPillGradient = LinearGradient(
    colors: [Color(0x24D645B5), Color(0x18A855F7)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static ThemeData get glassTheme {
    final baseText = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.light().textTheme,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: canvasLight,
      colorScheme: const ColorScheme.light(
        primary: primaryRose,
        secondary: lavenderWhisper,
        tertiary: aquaGlass,
        surface: cardSurface,
        onSurface: inkPrimary,
        onPrimary: Colors.white,
      ),
      textTheme: baseText.copyWith(
        headlineMedium: GoogleFonts.plusJakartaSans(
          color: inkPrimary,
          fontWeight: FontWeight.w800,
          fontSize: 26,
          letterSpacing: -0.4,
        ),
        titleLarge: GoogleFonts.plusJakartaSans(
          color: inkPrimary,
          fontWeight: FontWeight.w700,
          fontSize: 18,
        ),
        bodyLarge: GoogleFonts.plusJakartaSans(
          color: inkPrimary,
          fontSize: 15,
        ),
        bodyMedium: GoogleFonts.plusJakartaSans(
          color: inkSecondary,
          fontSize: 13,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white.withValues(alpha: 0.65),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          color: inkPrimary,
          fontWeight: FontWeight.w700,
          fontSize: 18,
        ),
        iconTheme: const IconThemeData(color: inkPrimary),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: inkPrimary,
        contentTextStyle: GoogleFonts.plusJakartaSans(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 13.5,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primaryRose,
        inactiveTrackColor: const Color(0xFFE9E2F2),
        thumbColor: primaryRose,
        overlayColor: primaryRose.withValues(alpha: 0.16),
        trackHeight: 4.5,
      ),
      cardTheme: CardThemeData(
        color: Colors.white.withValues(alpha: 0.78),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Colors.white, width: 1.2),
        ),
      ),
    );
  }

  static ThemeData get darkTheme => glassTheme;
}

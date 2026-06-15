import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Sastra design system — a warm, playful, Duolingo-inspired look with a
/// spiritual saffron palette. Bold rounded shapes, chunky 3D buttons.
class AppColors {
  static const saffron = Color(0xFFFF6B35); // primary brand
  static const saffronDark = Color(0xFFD8501F); // button "shadow"
  static const marigold = Color(0xFFFFB300);
  static const leaf = Color(0xFF58CC02); // success / correct (Duolingo green)
  static const leafDark = Color(0xFF48A800);
  static const sky = Color(0xFF1CB0F6); // info / links
  static const skyDark = Color(0xFF1899D6);
  static const lotus = Color(0xFF9C27B0);
  static const coral = Color(0xFFFF4B4B); // error / wrong
  static const coralDark = Color(0xFFD63A3A);

  static const ink = Color(0xFF3C3C3C); // primary text
  static const inkSoft = Color(0xFF777777);
  static const cloud = Color(0xFFF7F7F7); // page bg
  static const card = Color(0xFFFFFFFF);
  static const hairline = Color(0xFFE5E5E5);
  static const locked = Color(0xFFE0E0E0);

  static const streak = Color(0xFFFF9600); // flame
  static const xp = Color(0xFFFFC800); // gem/xp
}

class AppRadius {
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const pill = 999.0;
}

class AppTheme {
  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.cloud,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.saffron,
        primary: AppColors.saffron,
      ),
    );
    return base.copyWith(
      textTheme: GoogleFonts.baloo2TextTheme(base.textTheme).apply(
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.ink,
      ),
    );
  }
}

/// Text style helpers.
class AppText {
  static TextStyle h1 =
      GoogleFonts.baloo2(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.ink);
  static TextStyle h2 =
      GoogleFonts.baloo2(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.ink);
  static TextStyle title =
      GoogleFonts.baloo2(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink);
  static TextStyle body =
      GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.ink);
  static TextStyle bodySoft =
      GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.inkSoft);
  static TextStyle button =
      GoogleFonts.baloo2(fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: 0.5);
}

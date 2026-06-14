import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Uygulama görsel teması — neşeli, oyun havasında bir palet.
class AppTheme {
  static const Color primary = Color(0xFF4CAF50); // yeşil (bitki)
  static const Color secondary = Color(0xFFFF9800); // turuncu (hayvan)
  static const Color tertiary = Color(0xFF2196F3); // mavi (şehir)
  static const Color background = Color(0xFF0E1B2A);
  static const Color surface = Color(0xFF16263A);
  static const Color surfaceLight = Color(0xFF1F3550);

  // Kategori renkleri
  static const Color hayvanColor = secondary; // turuncu
  static const Color bitkiColor = primary; // yeşil
  static const Color sehirColor = tertiary; // mavi
  static const Color isimColor = Color(0xFF9C27B0); // mor
  static const Color esyaColor = Color(0xFF00BCD4); // camgöbeği
  static const Color ulkeColor = Color(0xFFFFC107); // amber

  /// Kategori anahtarına göre renk döndürür.
  static Color categoryColor(String key) {
    switch (key) {
      case 'hayvan':
        return hayvanColor;
      case 'bitki':
        return bitkiColor;
      case 'sehir':
        return sehirColor;
      case 'isim':
        return isimColor;
      case 'esya':
        return esyaColor;
      case 'ulke':
        return ulkeColor;
      default:
        return primary;
    }
  }

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        tertiary: tertiary,
        surface: surface,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

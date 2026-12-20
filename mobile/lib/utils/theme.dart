// =========================================================
//  Tema & warna aplikasi (Clean & Modern UI)
// =========================================================
import 'package:flutter/material.dart';

class AppTheme {
  // Palet warna utama (Slate & Royal Blue)
  static const Color primary = Color(0xFF2563EB); // Royal Blue modern
  static const Color secondary =
      Color(0xFF0F172A); // Slate gelap untuk teks/aksen
  static const Color background = Color(0xFFF8FAFC); // Abu sangat muda (bersih)
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE2E8F0); // Garis tepi tipis halus
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          primary: primary,
          secondary: secondary,
          surface: surface,
        ),
        scaffoldBackgroundColor: background,

        // AppBar bersih tanpa blok warna biru tebal
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          foregroundColor: textPrimary,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
          iconTheme: IconThemeData(color: textPrimary),
        ),

        // Gaya Card rata dengan garis tepi tipis (clean, bukan shadow tebal)
        cardTheme: CardThemeData(
          color: surface,
          elevation: 0,
          margin: const EdgeInsets.symmetric(vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: border, width: 1),
          ),
        ),

        // Form input dengan border tipis yang berubah biru saat diklik
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surface,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          hintStyle: const TextStyle(color: textSecondary, fontSize: 14),
          labelStyle: const TextStyle(color: textSecondary, fontSize: 14),
          floatingLabelStyle: const TextStyle(
            color: primary,
            fontWeight: FontWeight.w600,
          ),
          prefixIconColor: textSecondary,
          suffixIconColor: textSecondary,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: border, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: border, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primary, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
          ),
        ),

        // Tombol utama flat modern tanpa shadow berlebihan
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            elevation: 0,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ),

        // Tombol outline sekunder yang seragam
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: textPrimary,
            minimumSize: const Size.fromHeight(52),
            side: const BorderSide(color: border, width: 1.2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // Divider halus
        dividerTheme: const DividerThemeData(
          color: border,
          thickness: 1,
          space: 1,
        ),
      );

  // Warna badge sesuai status laporan (lebih modern & tidak mencolok)
  static Color statusColor(String status) {
    switch (status) {
      case 'Menunggu':
        return const Color(0xFFD97706); // Amber
      case 'Diproses':
        return const Color(0xFF2563EB); // Royal Blue
      case 'Selesai':
        return const Color(0xFF16A34A); // Emerald Green
      case 'Ditolak':
        return const Color(0xFFDC2626); // Red
      default:
        return const Color(0xFF64748B); // Slate Grey
    }
  }

  static IconData statusIcon(String status) {
    switch (status) {
      case 'Menunggu':
        return Icons.hourglass_top_rounded;
      case 'Diproses':
        return Icons.autorenew_rounded;
      case 'Selesai':
        return Icons.check_circle_rounded;
      case 'Ditolak':
        return Icons.cancel_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }
}

import 'package:flutter/material.dart';

/// Token warna dari Kedai-Fahmyzzx.html (tema terang). Lihat
/// docs/DESAIN-DARI-KEDAI.md untuk sumber tiap nilai.
class AppColors {
  static const primary = Color(0xFF2563EB); // --biru
  static const primaryDark = Color(0xFF1D4ED8); // --biru-tekan / --biru-teks
  static const biruTeks = Color(0xFF1D4ED8);
  static const income = Color(0xFF0B6B3A); // --hijau
  static const incomeSoft = Color(0xFFDCF5E5); // --hijau-muda
  static const expense = Color(0xFFC4190F); // --merah
  static const expenseSoft = Color(0xFFFFE5E3); // --merah-muda
  static const warning = Color(0xFF7D4A00); // --kuning
  static const warningSoft = Color(0xFFFFEFCF); // --kuning-muda
  static const bg = Color(0xFFF2F2F7); // --latar
  static const surface = Color(0xFFFFFFFF); // --sel
  static const cardBlue = Color(0xFFE4ECFF); // --biru-muda
  static const biruMuda = Color(0xFFE4ECFF);
  static const textDark = Color(0xFF000000); // --tinta
  static const textGrey = Color(0xFF5C5D66); // --redup
  static const pudar = Color(0xFF70717A);
  static const samar = Color(0xFFB9BAC2);
  static const abu = Color(0xFF55565F);
  static const abuMuda = Color(0xFFE6E6EC);
  static const tekan = Color(0xFFE4E4EA);
  static const divider = Color(0x293C3C43); // --garis (#3c3c4329)
  static const isiAbu = Color(0x1F767680); // --isi-abu
  static const kaca = Color(0xD4FFFFFF); // --kaca
  static const kacaTepi = Color(0xD9FFFFFF); // --kaca-tepi
  static const kacaBayang = [
    BoxShadow(color: Color(0x1F000000), blurRadius: 32, offset: Offset(0, 8)),
    BoxShadow(color: Color(0x14000000), blurRadius: 3, offset: Offset(0, 1)),
  ];
}

/// Token tema gelap dari `[data-tema="gelap"]` Kedai-Fahmyzzx.html.
/// Belum diaktifkan sebagai tema aplikasi — aktivasi butuh audit warna
/// hardcoded di halaman (lihat docs/DESAIN-DARI-KEDAI.md seksi 8).
class AppColorsDark {
  static const primary = Color(0xFF2563EB);
  static const biruTeks = Color(0xFF8DB4FF);
  static const biruMuda = Color(0xFF1A2A4D);
  static const income = Color(0xFF6EE7A0);
  static const incomeSoft = Color(0xFF0E3320);
  static const expense = Color(0xFFFF9D96);
  static const expenseSoft = Color(0xFF43130F);
  static const warning = Color(0xFFFFD07A);
  static const warningSoft = Color(0xFF3D2B06);
  static const bg = Color(0xFF000000);
  static const surface = Color(0xFF1C1C1E);
  static const textDark = Color(0xFFFFFFFF);
  static const textGrey = Color(0xFFA5A6B0);
  static const pudar = Color(0xFF9596A0);
  static const samar = Color(0xFF5B5C66);
  static const abu = Color(0xFFB9BAC4);
  static const abuMuda = Color(0xFF2C2C30);
  static const tekan = Color(0xFF333337);
  static const divider = Color(0x99545458);
  static const isiAbu = Color(0x3D767680);
  static const kaca = Color(0xD42A2A2E);
  static const kacaTepi = Color(0x24FFFFFF);
}

/// Radius dari Kedai: --s1 16, --s2 26, pill 99, sheet 36, ubin 9.
class AppRadii {
  static const s1 = 16.0;
  static const s2 = 26.0;
  static const pill = 99.0;
  static const sheetTop = 36.0;
  static const dialog = 36.0;
  static const tile = 9.0;
  static const field = 21.0;
}

/// Kurva gerak persis dari CSS: --pegas & --lenting.
class AppMotion {
  static const pegas = Cubic(0.32, 0.72, 0, 1);
  static const lenting = Cubic(0.3, 1.45, 0.5, 1);
}

class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      surface: AppColors.surface,
      onSurface: AppColors.textDark,
      error: AppColors.expense,
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.bg,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bg,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
          fontFamily: 'Inter',
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.field),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.field),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.field),
          borderSide: const BorderSide(color: AppColors.biruTeks, width: 2),
        ),
        labelStyle: const TextStyle(color: AppColors.textGrey),
        hintStyle: const TextStyle(color: AppColors.samar),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.pill)),
          textStyle:
              const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.pill)),
          textStyle:
              const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.biruTeks,
          side: const BorderSide(color: AppColors.divider),
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.pill)),
          textStyle:
              const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.s2)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.bg,
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(AppRadii.sheetTop)),
        ),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.dialog)),
      ),
    );
  }

  /// Tema gelap Kedai (token di AppColorsDark). Belum dipakai sebagai
  /// themeMode aplikasi — lihat catatan di AppColorsDark.
  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColorsDark.bg,
      colorScheme: const ColorScheme.dark(
        primary: AppColorsDark.primary,
        onPrimary: Colors.white,
        surface: AppColorsDark.surface,
        onSurface: AppColorsDark.textDark,
        error: AppColorsDark.expense,
      ),
    );
  }
}

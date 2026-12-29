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
class AppColorsDark {
  static const primary = Color(0xFF2563EB);
  static const primaryDark = Color(0xFF8DB4FF);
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
  static const cardBlue = Color(0xFF1A2A4D);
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
  static const kacaBayang = [
    BoxShadow(color: Color(0x90000000), blurRadius: 32, offset: Offset(0, 8)),
  ];
}

/// Token warna aktif sesuai tema (akses via `context.t`).
class AppTokens extends ThemeExtension<AppTokens> {
  final Color primary;
  final Color primaryDark;
  final Color biruTeks;
  final Color biruMuda;
  final Color income;
  final Color incomeSoft;
  final Color expense;
  final Color expenseSoft;
  final Color warning;
  final Color warningSoft;
  final Color bg;
  final Color surface;
  final Color cardBlue;
  final Color textDark;
  final Color textGrey;
  final Color pudar;
  final Color samar;
  final Color abu;
  final Color abuMuda;
  final Color tekan;
  final Color divider;
  final Color isiAbu;
  final Color kaca;
  final Color kacaTepi;
  final List<BoxShadow> kacaBayang;

  const AppTokens({
    required this.primary,
    required this.primaryDark,
    required this.biruTeks,
    required this.biruMuda,
    required this.income,
    required this.incomeSoft,
    required this.expense,
    required this.expenseSoft,
    required this.warning,
    required this.warningSoft,
    required this.bg,
    required this.surface,
    required this.cardBlue,
    required this.textDark,
    required this.textGrey,
    required this.pudar,
    required this.samar,
    required this.abu,
    required this.abuMuda,
    required this.tekan,
    required this.divider,
    required this.isiAbu,
    required this.kaca,
    required this.kacaTepi,
    required this.kacaBayang,
  });

  static const light = AppTokens(
    primary: AppColors.primary,
    primaryDark: AppColors.primaryDark,
    biruTeks: AppColors.biruTeks,
    biruMuda: AppColors.biruMuda,
    income: AppColors.income,
    incomeSoft: AppColors.incomeSoft,
    expense: AppColors.expense,
    expenseSoft: AppColors.expenseSoft,
    warning: AppColors.warning,
    warningSoft: AppColors.warningSoft,
    bg: AppColors.bg,
    surface: AppColors.surface,
    cardBlue: AppColors.cardBlue,
    textDark: AppColors.textDark,
    textGrey: AppColors.textGrey,
    pudar: AppColors.pudar,
    samar: AppColors.samar,
    abu: AppColors.abu,
    abuMuda: AppColors.abuMuda,
    tekan: AppColors.tekan,
    divider: AppColors.divider,
    isiAbu: AppColors.isiAbu,
    kaca: AppColors.kaca,
    kacaTepi: AppColors.kacaTepi,
    kacaBayang: AppColors.kacaBayang,
  );

  static const dark = AppTokens(
    primary: AppColorsDark.primary,
    primaryDark: AppColorsDark.primaryDark,
    biruTeks: AppColorsDark.biruTeks,
    biruMuda: AppColorsDark.biruMuda,
    income: AppColorsDark.income,
    incomeSoft: AppColorsDark.incomeSoft,
    expense: AppColorsDark.expense,
    expenseSoft: AppColorsDark.expenseSoft,
    warning: AppColorsDark.warning,
    warningSoft: AppColorsDark.warningSoft,
    bg: AppColorsDark.bg,
    surface: AppColorsDark.surface,
    cardBlue: AppColorsDark.cardBlue,
    textDark: AppColorsDark.textDark,
    textGrey: AppColorsDark.textGrey,
    pudar: AppColorsDark.pudar,
    samar: AppColorsDark.samar,
    abu: AppColorsDark.abu,
    abuMuda: AppColorsDark.abuMuda,
    tekan: AppColorsDark.tekan,
    divider: AppColorsDark.divider,
    isiAbu: AppColorsDark.isiAbu,
    kaca: AppColorsDark.kaca,
    kacaTepi: AppColorsDark.kacaTepi,
    kacaBayang: AppColorsDark.kacaBayang,
  );

  @override
  AppTokens copyWith() => this;

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) =>
      t < 0.5 ? this : (other is AppTokens ? other : this);
}

extension AppContext on BuildContext {
  AppTokens get t => Theme.of(this).extension<AppTokens>() ?? AppTokens.light;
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
  static ThemeData _build(Brightness brightness, AppTokens t) {
    final scheme = ColorScheme.fromSeed(
      seedColor: t.primary,
      brightness: brightness,
    ).copyWith(
      primary: t.primary,
      onPrimary: Colors.white,
      surface: t.surface,
      onSurface: t.textDark,
      error: t.expense,
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      colorScheme: scheme,
      scaffoldBackgroundColor: t.bg,
      appBarTheme: AppBarTheme(
        backgroundColor: t.bg,
        foregroundColor: t.textDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: t.textDark,
          fontFamily: 'Inter',
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.field),
          borderSide: BorderSide(color: t.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.field),
          borderSide: BorderSide(color: t.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.field),
          borderSide: BorderSide(color: t.biruTeks, width: 2),
        ),
        labelStyle: TextStyle(color: t.textGrey),
        hintStyle: TextStyle(color: t.samar),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: t.primary,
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
          backgroundColor: t.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.pill)),
          textStyle:
              const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: t.biruTeks,
          side: BorderSide(color: t.divider),
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.pill)),
          textStyle:
              const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      cardTheme: CardThemeData(
        color: t.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.s2)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: t.bg,
        shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(AppRadii.sheetTop)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: t.surface,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.dialog)),
      ),
      extensions: [t],
    );
  }

  static ThemeData get light => _build(Brightness.light, AppTokens.light);

  /// Tema gelap Kedai — kini menjadi tema default aplikasi.
  static ThemeData get dark => _build(Brightness.dark, AppTokens.dark);
}

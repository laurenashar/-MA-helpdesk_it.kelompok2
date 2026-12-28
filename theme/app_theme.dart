import 'package:flutter/material.dart';

/// Design system aplikasi Helpdesk IT (v3).
///
/// Color psychology:
///  - Karyawan : biru  (tenang, dapat dipercaya)
///  - Teknisi  : ungu  (ahli, berwenang)
///  - Sebelum login : abu gelap netral (role belum diketahui)
/// Warna status sengaja berbeda dari warna role agar tidak tertukar:
///  Dibuka oranye (perlu perhatian), Ditangani cyan (sedang diproses),
///  Selesai hijau (berhasil).
///
/// Grid system: semua jarak memakai kelipatan 4/8 (lihat [Gap]).
/// Dark mode: setiap warna punya pasangan terang dan gelap.
class AppTheme {
  AppTheme._();

  // ---- Warna role (mode terang / mode gelap)
  static const Color karyawan = Color(0xFF1565C0);
  static const Color karyawanDark = Color(0xFF64B5F6);
  static const Color teknisi = Color(0xFF6A1B9A);
  static const Color teknisiDark = Color(0xFFCE93D8);
  static const Color netral = Color(0xFF263238);
  static const Color netralDark = Color(0xFF90A4AE);

  // ---- Latar & permukaan
  static const Color bgLight = Color(0xFFF4F6FA);
  static const Color surfaceLight = Colors.white;
  static const Color bgDark = Color(0xFF0F1216);
  static const Color surfaceDark = Color(0xFF1A1F26);

  static Color roleColor(String? role, {bool dark = false}) {
    switch (role) {
      case 'teknisi':
        return dark ? teknisiDark : teknisi;
      case 'karyawan':
        return dark ? karyawanDark : karyawan;
    }
    return dark ? netralDark : netral;
  }

  /// Warna header bergradasi selalu memakai warna role versi pekat agar teks
  /// putih di atasnya tetap kontras, baik di mode terang maupun gelap.
  static List<Color> headerGradient(String? role) {
    final c = roleColor(role);
    return [Color.lerp(c, Colors.white, 0.08)!, Color.lerp(c, Colors.black, 0.30)!];
  }

  static ThemeData build(String? role, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final primary = roleColor(role, dark: dark);
    final scheme = ColorScheme.fromSeed(
      seedColor: roleColor(role),
      brightness: brightness,
    ).copyWith(
      primary: primary,
      onPrimary: dark ? const Color(0xFF0F1216) : Colors.white,
      surface: dark ? surfaceDark : surfaceLight,
    );
    final r14 = BorderRadius.circular(14);
    final fill = dark ? const Color(0xFF232933) : const Color(0xFFEEF1F6);

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter', // font dibundel di assets/fonts (mudah dibaca)
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontSize: TipeTeks.display, fontWeight: FontWeight.w800),
        headlineSmall: TextStyle(fontSize: TipeTeks.headline, fontWeight: FontWeight.w800),
        titleLarge: TextStyle(fontSize: TipeTeks.judul, fontWeight: FontWeight.w800),
        titleMedium: TextStyle(fontSize: TipeTeks.judulKartu, fontWeight: FontWeight.w700),
        titleSmall: TextStyle(fontSize: TipeTeks.isi, fontWeight: FontWeight.w700),
        bodyLarge: TextStyle(fontSize: TipeTeks.judulKartu, height: 1.4),
        bodyMedium: TextStyle(fontSize: TipeTeks.isi, height: 1.4),
        bodySmall: TextStyle(fontSize: TipeTeks.isiKecil, height: 1.35),
        labelLarge: TextStyle(fontSize: TipeTeks.isi, fontWeight: FontWeight.w700),
        labelMedium: TextStyle(fontSize: TipeTeks.keterangan, fontWeight: FontWeight.w600),
        labelSmall: TextStyle(fontSize: TipeTeks.keterangan, fontWeight: FontWeight.w600),
      ),
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? bgDark : bgLight,
      appBarTheme: AppBarTheme(
        backgroundColor: dark ? bgDark : bgLight,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
            fontSize: TipeTeks.judul, fontWeight: FontWeight.w800, color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
              color: dark ? const Color(0xFF2A313B) : const Color(0xFFE6EAF0)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fill,
        border: OutlineInputBorder(borderRadius: r14, borderSide: BorderSide.none),
        enabledBorder:
            OutlineInputBorder(borderRadius: r14, borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: r14, borderSide: BorderSide(color: primary, width: 2)),
        errorBorder: OutlineInputBorder(
            borderRadius: r14,
            borderSide: BorderSide(color: scheme.error, width: 1.5)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: r14, borderSide: BorderSide(color: scheme.error, width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52), // tinggi 52 > target sentuh 48
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: TipeTeks.judulKartu, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          minimumSize: const Size(64, 52),
          side: BorderSide(color: primary.withValues(alpha: 0.5), width: 1.5),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: TipeTeks.judulKartu, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: scheme.onPrimary,
        shape: const StadiumBorder(),
        extendedTextStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide.none,
        backgroundColor: fill,
        selectedColor: primary,
        labelStyle: TextStyle(fontWeight: FontWeight.w600, color: scheme.onSurface),
        secondaryLabelStyle:
            TextStyle(fontWeight: FontWeight.w700, color: scheme.onPrimary),
        checkmarkColor: scheme.onPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: primary.withValues(alpha: dark ? 0.25 : 0.14),
        height: 70,
        labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
              fontSize: TipeTeks.keterangan,
              fontWeight:
                  s.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w500,
              color: s.contains(WidgetState.selected)
                  ? primary
                  : scheme.onSurfaceVariant,
            )),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? primary
                : scheme.onSurfaceVariant)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerTheme: DividerThemeData(
          color: dark ? const Color(0xFF2A313B) : const Color(0xFFE6EAF0)),
    );
  }
}

/// Skala tipografi (mengacu ke type scale Material Design 3).
/// Semua ukuran huruf di aplikasi memakai konstanta ini agar konsisten:
/// hanya 8 tingkat, teks terkecil 12 pt, teks isi 14-16 pt.
class TipeTeks {
  TipeTeks._();
  static const double display = 28; // nama aplikasi di Login, huruf avatar
  static const double headline = 24; // judul header tab utama, angka data
  static const double judul = 20; // judul AppBar, judul halaman dan form
  static const double subjudul = 18; // judul lembar bawah, angka statistik
  static const double judulKartu = 16; // judul kartu, judul bagian, isi kolom
  static const double isi = 14; // teks isi
  static const double isiKecil = 13; // keterangan di bawah judul
  static const double keterangan = 12; // label kecil dan tanggal (terkecil)
  static const double angkaBesar = 48; // total tiket di Ringkasan
}

/// Grid 8 pt: jarak standar yang dipakai di semua layar.
class Gap {
  Gap._();
  static const double xs = 4;
  static const double s = 8;
  static const double m = 16;
  static const double l = 24;
  static const double xl = 32;
}

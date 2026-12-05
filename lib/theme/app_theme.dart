import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// =====================================================================
//  TEMA KILAP
//  Semua warna dan gaya huruf aplikasi ada di sini.
//  Mau ganti warna? Cukup ubah kode warnanya di kelas Warna.
// =====================================================================

/// Tema terang / gelap. Pilihan disimpan di HP.
class Tema extends ChangeNotifier {
  Tema._();
  static final Tema instance = Tema._();

  bool gelap = false;

  Future<void> muat() async {
    try {
      final p = await SharedPreferences.getInstance();
      gelap = p.getBool('temaGelap') ?? false;
    } catch (_) {}
  }

  Future<void> ganti() async {
    gelap = !gelap;
    notifyListeners();
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool('temaGelap', gelap);
    } catch (_) {}
  }
}

/// Semua warna aplikasi. Otomatis berganti saat mode gelap aktif.
class Warna {
  static bool get _g => Tema.instance.gelap;
  static Color _p(int terang, int gelap) => Color(_g ? gelap : terang);

  // Nama "hijau" dipertahankan supaya kode lama tetap jalan,
  // tapi warnanya kini biru toska (warna utama KILAP).
  static Color get hijau => _p(0xFF0E8C9B, 0xFF3CC6D3);
  static Color get hijauTerang => _p(0xFF19B3C2, 0xFF62D6E0);
  static Color get hijauTua => _p(0xFF0A6874, 0xFF0A3238);
  static Color get hijauMuda => _p(0xFFDDF3F5, 0xFF133A40);
  static Color get hijauPilih => _p(0xFFE9F7F9, 0xFF10313A);
  static Color get hijauLembut => _p(0xFFE3F5F7, 0xFF12333A);
  static Color get krem => _p(0xFFF3F9FA, 0xFF0A1316);
  static Color get kartu => _p(0xFFFFFFFF, 0xFF121F23);
  static Color get garis => _p(0xFFDDEBEE, 0xFF213539);
  static Color get teks => _p(0xFF14303B, 0xFFE6F2F4);
  static Color get judul => _p(0xFF0D2B38, 0xFFF0F8F9);
  static Color get abu => _p(0xFF5A7480, 0xFF96AFB7);
  static Color get samar => _p(0xFFA4B9C0, 0xFF5E7880);
  static Color get abuMuda => _p(0xFFEAF1F3, 0xFF1B2A2E);
  static Color get oranye => _p(0xFFF0843F, 0xFFF6A26F);
  static Color get oranyeMuda => _p(0xFFFDEDE2, 0xFF3A2A1E);
  static Color get emas => _p(0xFFE9A92E, 0xFFF2C25A);
  static Color get kuningMuda => _p(0xFFFFF5DD, 0xFF332B18);
  static Color get beige => _p(0xFFE6F6F8, 0xFF16292E);
  static Color get merah => _p(0xFFD2453B, 0xFFFF8A80);
  static Color get merahMuda => _p(0xFFFDEAE8, 0xFF3A2120);
  static Color get biru => _p(0xFF2C6CD0, 0xFF8DB8F5);
  static Color get biruMuda => _p(0xFFE5EEFC, 0xFF1A2A3D);
  static Color get ungu => _p(0xFF7B5BC4, 0xFFB79CF0);
  static Color get unguMuda => _p(0xFFF0EBFA, 0xFF2A2338);
  static Color get bannerA => _p(0xFFE2F6F8, 0xFF12333A);
  static Color get bannerB => _p(0xFFC3EBF0, 0xFF0E2A30);

  /// Warna khas tiap status order (untuk garis & titik di papan).
  static Color status(String s) => switch (s) {
        'jemput' => oranye,
        'diterima' => biru,
        'dicuci' => ungu,
        'siap' => hijau,
        'diantar' => emas,
        'batal' => merah,
        _ => abu,
      };

  static Color statusMuda(String s) => switch (s) {
        'jemput' => oranyeMuda,
        'diterima' => biruMuda,
        'dicuci' => unguMuda,
        'siap' => hijauMuda,
        'diantar' => kuningMuda,
        'batal' => merahMuda,
        _ => abuMuda,
      };
}

class Huruf {
  /// Huruf judul (serif), seperti "Halo, Ibu Sari!".
  static TextStyle judul(double ukuran, {Color? warna}) => TextStyle(
        fontFamily: 'Jakarta',
        fontWeight: FontWeight.w700,
        fontSize: ukuran * 0.9,
        letterSpacing: -0.4,
        color: warna ?? Warna.judul,
        height: 1.15,
      );

  /// Huruf serif elegan (dipakai untuk logo & layar pembuka).
  static TextStyle serif(double ukuran, {Color? warna}) => TextStyle(
        fontFamily: 'DMSerif',
        fontSize: ukuran,
        color: warna ?? Warna.hijau,
        height: 1.1,
      );

  /// Huruf isi (sans-serif) untuk teks biasa, tombol, dan label.
  static TextStyle isi(
    double ukuran, {
    FontWeight tebal = FontWeight.w400,
    Color? warna,
    double? tinggi,
  }) =>
      TextStyle(
        fontFamily: 'Jakarta',
        fontSize: ukuran,
        fontWeight: tebal,
        color: warna ?? Warna.teks,
        height: tinggi,
      );
}

ThemeData temaKilap() {
  final gelap = Tema.instance.gelap;
  const transisi = PageTransitionsTheme(builders: {
    TargetPlatform.android: ZoomPageTransitionsBuilder(),
    TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
    TargetPlatform.windows: ZoomPageTransitionsBuilder(),
    TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
    TargetPlatform.linux: ZoomPageTransitionsBuilder(),
  });
  return ThemeData(
    useMaterial3: true,
    brightness: gelap ? Brightness.dark : Brightness.light,
    fontFamily: 'Jakarta',
    scaffoldBackgroundColor: Warna.krem,
    canvasColor: Warna.krem,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Warna.hijau,
      brightness: gelap ? Brightness.dark : Brightness.light,
      primary: Warna.hijau,
      surface: Warna.kartu,
      onSurface: Warna.teks,
    ),
    pageTransitionsTheme: transisi,
    splashFactory: InkRipple.splashFactory,
    dividerColor: Warna.garis,
    iconTheme: IconThemeData(color: Warna.teks),
    appBarTheme: AppBarTheme(
      backgroundColor: Warna.krem,
      surfaceTintColor: Warna.krem,
      foregroundColor: Warna.teks,
      elevation: 0,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: gelap ? Warna.hijau : Warna.teks,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: Warna.kartu,
      surfaceTintColor: Warna.kartu,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      labelStyle: TextStyle(color: Warna.abu),
      hintStyle: TextStyle(color: Warna.samar),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Warna.kartu,
      side: BorderSide(color: Warna.garis),
      labelStyle: TextStyle(color: Warna.teks, fontFamily: 'Jakarta'),
    ),
  );
}

/// 42000 -> "Rp42.000"
String rupiah(int angka) {
  final s = angka.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return 'Rp$b';
}

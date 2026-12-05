import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'kurir/kurir_page.dart';
import 'pages/app_shell.dart';
import 'pages/login_page.dart';
import 'pages/perkenalan_page.dart';
import 'pages/splash_page.dart';
import 'pelanggan/pelanggan_shell.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';
import 'widgets/bingkai_hp.dart';
import 'widgets/ui_dasar.dart' show kunciPesan;

// =====================================================================
//  KILAP LAUNDRY
//  Satu aplikasi untuk semua: tampilan menyesuaikan peran akun.
//
//    Belum masuk        -> Halaman Masuk / Daftar
//    Pelanggan          -> pelanggan/  (pesan antar-jemput, lacak cucian)
//    Kurir              -> kurir/      (tugas jemput & antar)
//    Kasir / pemilik    -> pages/      (papan order, order baru, rekap)
//    Nonaktif           -> halaman pemberitahuan
//
//  Data di Firebase (Auth + Firestore).
// =====================================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Tema.instance.muat();
  await StatusPerkenalan.instance.muat();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  AuthService.instance.mulai();
  runApp(const KilapLaundryApp());
}

class KilapLaundryApp extends StatelessWidget {
  const KilapLaundryApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Saat tema diganti, seluruh tampilan dibangun ulang dengan warna baru.
    return ListenableBuilder(
      listenable: Tema.instance,
      builder: (context, _) => MaterialApp(
        title: 'KILAP Laundry',
        debugShowCheckedModeBanner: false,
        theme: temaKilap(),
        scaffoldMessengerKey: kunciPesan,
        builder: (context, child) => BingkaiHp(child: child ?? const SizedBox()),
        home: KeyedSubtree(key: ValueKey(Tema.instance.gelap), child: const Gerbang()),
      ),
    );
  }
}

/// Memilih halaman sesuai status login & peran akun.
/// Saat aplikasi dibuka, layar pembuka tampil minimal 2,6 detik.
class Gerbang extends StatefulWidget {
  const Gerbang({super.key});

  @override
  State<Gerbang> createState() => _GerbangState();
}

/// Layar pembuka hanya tampil sekali per aplikasi dibuka
/// (tidak muncul lagi saat ganti tema).
bool _pembukaSelesai = false;

class _GerbangState extends State<Gerbang> {
  @override
  void initState() {
    super.initState();
    if (!_pembukaSelesai) {
      Future.delayed(const Duration(milliseconds: 2600), () {
        _pembukaSelesai = true;
        if (mounted) setState(() {});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([AuthService.instance, StatusPerkenalan.instance]),
      builder: (context, _) {
        final a = AuthService.instance;
        final Widget halaman;
        if (!_pembukaSelesai || a.memuat) {
          halaman = const SplashPage(key: ValueKey('pembuka'));
        } else if (a.user == null && !StatusPerkenalan.instance.sudah) {
          halaman = const PerkenalanPage(key: ValueKey('perkenalan'));
        } else if (a.user == null) {
          halaman = const LoginPage(key: ValueKey('masuk'));
        } else if (a.akun == null) {
          halaman = const LengkapiAkunPage(key: ValueKey('lengkapi'));
        } else if (a.akun!.nonaktif) {
          halaman = const MenungguPage(key: ValueKey('nonaktif'));
        } else if (a.akun!.kasir) {
          halaman = const AppShell(key: ValueKey('admin'));
        } else if (a.akun!.kurir) {
          halaman = const KurirPage(key: ValueKey('kurir'));
        } else {
          halaman = const PelangganShell(key: ValueKey('pelanggan'));
        }
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 600),
          switchInCurve: Curves.easeOutCubic,
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: ScaleTransition(
              scale: Tween(begin: 1.04, end: 1.0).animate(anim),
              child: child,
            ),
          ),
          child: halaman,
        );
      },
    );
  }
}

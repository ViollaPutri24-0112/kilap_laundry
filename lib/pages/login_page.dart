import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/animasi.dart';
import '../widgets/hiasan.dart';
import '../widgets/ilustrasi.dart';
import '../widgets/logo_kilap.dart';
import '../widgets/ui_dasar.dart';

// =====================================================================
//  MASUK & DAFTAR
//  Laptop : foto + panel hijau di kiri, form di kanan.
//  HP     : foto + panel hijau di atas, kartu form di bawah.
//  Animasi: isi muncul bertahap, gelembung sabun, drum berputar,
//           logo mengambang, tombol membal, error bergoyang.
// =====================================================================

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _sandi = TextEditingController();
  bool _daftar = false;
  bool _sembunyi = true;
  bool _proses = false;
  String? _error;

  late final AnimationController _muncul =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..forward();
  late final AnimationController _ambang =
      AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();

  @override
  void dispose() {
    _muncul.dispose();
    _ambang.dispose();
    _nama.dispose();
    _email.dispose();
    _sandi.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    var err = AuthService.cekIsian(_email.text, _sandi.text, nama: _daftar ? _nama.text : null);
    if (err == null) {
      setState(() {
        _proses = true;
        _error = null;
      });
      err = _daftar
          ? await AuthService.instance.daftar(_nama.text, _email.text, _sandi.text)
          : await AuthService.instance.masuk(_email.text, _sandi.text);
    }
    if (mounted) {
      setState(() {
        _proses = false;
        _error = err;
      });
    }
  }

  /// Lembar "Lupa kata sandi": kirim email untuk membuat sandi baru.
  Future<void> _lupaSandi() async {
    final email = TextEditingController(text: _email.text.trim());
    var proses = false;
    String? error;
    var terkirim = false;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLokal) => Padding(
          padding: EdgeInsets.fromLTRB(24, 4, 24, 24 + MediaQuery.of(ctx).viewInsets.bottom),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: terkirim
                ? Column(
                    key: const ValueKey('terkirim'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(color: Warna.hijauMuda, shape: BoxShape.circle),
                        child: Icon(Icons.mark_email_read_rounded, size: 42, color: Warna.hijau),
                      ),
                      const SizedBox(height: 14),
                      Text('Cek email kamu', style: Huruf.judul(24)),
                      const SizedBox(height: 6),
                      Text(
                        'Kalau ${email.text.trim()} terdaftar, link untuk membuat kata sandi baru '
                        'sudah dikirim. Cek juga folder Spam.',
                        textAlign: TextAlign.center,
                        style: Huruf.isi(14, warna: Warna.abu, tinggi: 1.5),
                      ),
                      const SizedBox(height: 18),
                      TombolUtama(teks: 'Oke', panah: false, onPressed: () => Navigator.pop(ctx)),
                    ],
                  )
                : Column(
                    key: const ValueKey('isi'),
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Lupa kata sandi?', style: Huruf.judul(24)),
                      const SizedBox(height: 4),
                      Text('Masukkan email akunmu, kami kirim link untuk membuat sandi baru.',
                          style: Huruf.isi(14, warna: Warna.abu, tinggi: 1.45)),
                      const SizedBox(height: 16),
                      KotakInput(
                        ikon: Icons.mail_outline,
                        label: 'Email',
                        petunjuk: 'nama@email.com',
                        controller: email,
                        jenisKeyboard: TextInputType.emailAddress,
                      ),
                      if (error != null) ...[
                        const SizedBox(height: 10),
                        Text(error!, style: Huruf.isi(13.5, warna: Warna.merah)),
                      ],
                      const SizedBox(height: 16),
                      TombolUtama(
                        teks: proses ? 'Mengirim...' : 'Kirim link',
                        panah: false,
                        onPressed: proses
                            ? null
                            : () async {
                                setLokal(() {
                                  proses = true;
                                  error = null;
                                });
                                final e = await AuthService.instance.lupaSandi(email.text);
                                setLokal(() {
                                  proses = false;
                                  error = e;
                                  terkirim = e == null;
                                });
                              },
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _google() async {
    setState(() {
      _proses = true;
      _error = null;
    });
    final err = await AuthService.instance.masukGoogle();
    if (mounted) {
      setState(() {
        _proses = false;
        _error = err;
      });
    }
  }

  /// Membungkus widget supaya muncul pelan dari bawah (urutan = giliran).
  Widget _naik(int urutan, Widget child, {double geser = 28}) {
    final mulai = math.min(urutan * 0.08, 0.6);
    final anim = CurvedAnimation(
      parent: _muncul,
      curve: Interval(mulai, math.min(mulai + 0.4, 1.0), curve: Curves.easeOutCubic),
    );
    return AnimatedBuilder(
      animation: anim,
      child: child,
      builder: (context, c) => Opacity(
        opacity: anim.value,
        child: Transform.translate(offset: Offset(0, geser * (1 - anim.value)), child: c),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!layarLebar(context)) return _tataHp();
    return Scaffold(
      body: Row(
        children: [
          Expanded(flex: 11, child: _panelFoto(besar: true)),
          Expanded(
            flex: 9,
            child: Stack(
              children: [
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(48),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: _form(),
                    ),
                  ),
                ),
                const Positioned(top: 16, right: 16, child: TombolTema()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tataHp() {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                ClipPath(
                  clipper: const OmbakClipper(tinggi: 56),
                  child: SizedBox(height: 350, width: double.infinity, child: _panelFoto(besar: false)),
                ),
                const Positioned(
                  top: 0,
                  right: 4,
                  child: SafeArea(child: TombolTema(warna: Colors.white)),
                ),
              ],
            ),
            Transform.translate(
              offset: const Offset(0, -26),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 14),
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                decoration: BoxDecoration(
                  color: Warna.kartu,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: Warna.garis),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(Tema.instance.gelap ? 60 : 18),
                      blurRadius: 30,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: _form(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------
  //  Panel foto: foto handuk + lapisan hijau + gelembung + logo
  // ---------------------------------------------------------------

  Widget _panelFoto({required bool besar}) {
    final fitur = [
      (Icons.delivery_dining_rounded, 'Antar-jemput ke rumah'),
      (Icons.timelapse_rounded, 'Lacak cucian kapan saja'),
      (Icons.verified_rounded, 'Bersih, wangi, rapi'),
    ];
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/images/hero.jpg', fit: BoxFit.cover),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xF219B3C2),
                const Color(0xE60E8C9B),
                const Color(0xF207454D).withAlpha(besar ? 245 : 235),
              ],
            ),
          ),
        ),
        LatarGelembung(jumlah: besar ? 22 : 14, ukuranDrum: besar ? 440 : 280),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(besar ? 64 : 28, 24, besar ? 64 : 28, besar ? 24 : 46),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: besar ? CrossAxisAlignment.start : CrossAxisAlignment.center,
              children: [
                _naik(
                  0,
                  AnimatedBuilder(
                    animation: _ambang,
                    builder: (context, child) {
                      final t = _ambang.value * 2 * math.pi;
                      return Transform.translate(
                        offset: Offset(0, math.sin(t) * 6),
                        child: Transform.rotate(angle: math.sin(t / 2) * 0.05, child: child),
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.all(besar ? 18 : 14),
                      decoration: BoxDecoration(
                        color: const Color(0x1FFFFFFF),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0x40FFFFFF), width: 1.5),
                      ),
                      child: DaunKilap(ukuran: besar ? 54 : 42, warna: Colors.white),
                    ),
                  ),
                ),
                SizedBox(height: besar ? 26 : 14),
                _naik(
                  1,
                  Text('KILAP Laundry',
                      style: Huruf.serif(besar ? 56 : 40, warna: Colors.white)),
                ),
                const SizedBox(height: 10),
                _naik(
                  2,
                  Container(
                    width: 90,
                    height: 2,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      gradient: LinearGradient(
                        colors: besar
                            ? const [Color(0xFFFFD66B), Color(0x00FFD66B)]
                            : const [Color(0x00FFD66B), Color(0xFFFFD66B), Color(0x00FFD66B)],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _naik(
                  3,
                  Text(
                    'Bersih, wangi, sampai ke rumah.',
                    textAlign: besar ? TextAlign.start : TextAlign.center,
                    style: Huruf.isi(besar ? 18 : 15, warna: const Color(0xFFE6F7F9), tinggi: 1.5),
                  ),
                ),
                if (besar) ...[
                  const SizedBox(height: 40),
                  for (var i = 0; i < fitur.length; i++)
                    _naik(
                      4 + i,
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0x1AFFFFFF),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0x26FFFFFF)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(fitur[i].$1, color: const Color(0xFFFFD66B), size: 22),
                              const SizedBox(width: 12),
                              Text(fitur[i].$2,
                                  style: Huruf.isi(15, tebal: FontWeight.w600, warna: Colors.white)),
                            ],
                          ),
                        ),
                      ),
                      geser: 0,
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------
  //  Form masuk / daftar
  // ---------------------------------------------------------------

  Widget _form() {
    const durasi = Duration(milliseconds: 350);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _naik(
          3,
          AnimatedSwitcher(
            duration: durasi,
            transitionBuilder: (c, a) => FadeTransition(
              opacity: a,
              child: SlideTransition(
                position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(a),
                child: c,
              ),
            ),
            child: Text(_daftar ? 'Buat akun' : 'Selamat datang',
                key: ValueKey(_daftar), style: Huruf.judul(34)),
          ),
        ),
        const SizedBox(height: 6),
        _naik(
          4,
          AnimatedSwitcher(
            duration: durasi,
            child: Text(
              _daftar ? 'Daftar untuk mulai memesan.' : 'Masuk untuk melanjutkan.',
              key: ValueKey(_daftar),
              style: Huruf.isi(15, warna: Warna.abu),
            ),
          ),
        ),
        const SizedBox(height: 24),
        AnimatedSize(
          duration: durasi,
          curve: Curves.easeOutCubic,
          child: AnimatedSwitcher(
            duration: durasi,
            child: _daftar
                ? Padding(
                    key: const ValueKey('nama'),
                    padding: const EdgeInsets.only(bottom: 14),
                    child: KotakInput(
                      ikon: Icons.person_outline,
                      label: 'Nama',
                      petunjuk: 'Nama lengkap',
                      controller: _nama,
                    ),
                  )
                : const SizedBox(key: ValueKey('kosong'), width: double.infinity),
          ),
        ),
        _naik(
          5,
          KotakInput(
            ikon: Icons.mail_outline,
            label: 'Email',
            petunjuk: 'nama@email.com',
            controller: _email,
            jenisKeyboard: TextInputType.emailAddress,
          ),
        ),
        const SizedBox(height: 14),
        _naik(
          6,
          KotakInput(
            ikon: Icons.lock_outline,
            label: 'Kata sandi',
            petunjuk: _daftar ? 'Minimal 6 karakter' : 'Kata sandi',
            controller: _sandi,
            sembunyikan: _sembunyi,
            onSubmitted: (_) => _kirim(),
            ujung: IconButton(
              onPressed: () => setState(() => _sembunyi = !_sembunyi),
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                child: Icon(
                  _sembunyi ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  key: ValueKey(_sembunyi),
                  color: Warna.abu,
                ),
              ),
            ),
          ),
        ),
        if (!_daftar)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _proses ? null : _lupaSandi,
              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6)),
              child: Text('Lupa kata sandi?',
                  style: Huruf.isi(13.5, tebal: FontWeight.w700, warna: Warna.hijau)),
            ),
          ),
        AnimatedSize(
          duration: durasi,
          child: _error == null
              ? SizedBox(height: _daftar ? 22 : 8, width: double.infinity)
              : _Goyang(
                  key: ValueKey(_error),
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 12, bottom: 14),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: Warna.merahMuda,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(children: [
                      Icon(Icons.error_outline, color: Warna.merah, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_error!, style: Huruf.isi(13, warna: Warna.merah))),
                    ]),
                  ),
                ),
        ),
        _naik(
          7,
          _Membal(
            child: TombolUtama(
              teks: _proses ? 'Mohon tunggu...' : (_daftar ? 'Daftar' : 'Masuk'),
              onPressed: _proses ? null : _kirim,
            ),
          ),
        ),
        const SizedBox(height: 14),
        _naik(
          8,
          Row(children: [
            Expanded(child: Divider(color: Warna.garis)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('atau', style: Huruf.isi(13, warna: Warna.abu)),
            ),
            Expanded(child: Divider(color: Warna.garis)),
          ]),
        ),
        const SizedBox(height: 14),
        _naik(
          8,
          SizedBox(
            width: double.infinity,
            height: 54,
            child: OutlinedButton(
              onPressed: _proses ? null : _google,
              style: OutlinedButton.styleFrom(
                backgroundColor: Warna.kartu,
                side: BorderSide(color: Warna.garis, width: 1.4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Warna.garis),
                      color: Colors.white,
                    ),
                    child: Text('G',
                        style: Huruf.isi(15, tebal: FontWeight.w700, warna: const Color(0xFF4285F4))),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text('Lanjut dengan Google',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Huruf.isi(15, tebal: FontWeight.w700, warna: Warna.teks)),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        _naik(
          9,
          Center(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(_daftar ? 'Sudah punya akun? ' : 'Belum punya akun? ',
                    style: Huruf.isi(14, warna: Warna.abu)),
                GestureDetector(
                  onTap: () => setState(() {
                    _daftar = !_daftar;
                    _error = null;
                  }),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Text(_daftar ? 'Masuk' : 'Daftar',
                        style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.hijau)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// =====================================================================
//  Efek-efek kecil
// =====================================================================

/// Tombol membesar sedikit saat disorot, mengecil saat ditekan.
class _Membal extends StatefulWidget {
  final Widget child;
  const _Membal({required this.child});

  @override
  State<_Membal> createState() => _MembalState();
}

class _MembalState extends State<_Membal> {
  bool _tekan = false;
  bool _arah = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) => setState(() => _arah = true),
        onExit: (_) => setState(() => _arah = false),
        child: Listener(
          onPointerDown: (_) => setState(() => _tekan = true),
          onPointerUp: (_) => setState(() => _tekan = false),
          onPointerCancel: (_) => setState(() => _tekan = false),
          child: AnimatedScale(
            scale: _tekan ? 0.96 : (_arah ? 1.02 : 1),
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            child: widget.child,
          ),
        ),
      );
}

/// Menggoyang isinya ke kiri-kanan sekali (untuk pesan error).
class _Goyang extends StatelessWidget {
  final Widget child;
  const _Goyang({super.key, required this.child});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 450),
        builder: (context, t, c) => Transform.translate(
          offset: Offset(math.sin(t * math.pi * 6) * 8 * (1 - t), 0),
          child: Opacity(opacity: math.min(1.0, math.max(0.0, t)), child: c),
        ),
        child: child,
      );
}

/// Akun yang dinonaktifkan pemilik.
class MenungguPage extends StatelessWidget {
  const MenungguPage({super.key});

  @override
  Widget build(BuildContext context) {
    final akun = AuthService.instance.akun;
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.block, size: 56, color: Warna.merah),
                const SizedBox(height: 16),
                Text('Akun dinonaktifkan', textAlign: TextAlign.center, style: Huruf.judul(30)),
                const SizedBox(height: 10),
                Text('Hubungi pemilik laundry kalau ini keliru.',
                    textAlign: TextAlign.center,
                    style: Huruf.isi(14.5, warna: Warna.abu, tinggi: 1.5)),
                const SizedBox(height: 8),
                Text(akun?.email ?? '', style: Huruf.isi(13.5, tebal: FontWeight.w600)),
                const SizedBox(height: 24),
                OutlinedButton(
                  onPressed: AuthService.instance.keluar,
                  child: const Text('Keluar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Akun ada di Firebase Auth tapi datanya belum ada di Firestore.
class LengkapiAkunPage extends StatefulWidget {
  const LengkapiAkunPage({super.key});

  @override
  State<LengkapiAkunPage> createState() => _LengkapiAkunPageState();
}

class _LengkapiAkunPageState extends State<LengkapiAkunPage> {
  final _nama = TextEditingController();

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Lengkapi akun', style: Huruf.judul(30)),
                  const SizedBox(height: 16),
                  KotakInput(
                    ikon: Icons.person_outline,
                    label: 'Nama',
                    petunjuk: 'Contoh: Bagas',
                    controller: _nama,
                  ),
                  const SizedBox(height: 16),
                  TombolUtama(
                    teks: 'Simpan',
                    onPressed: () {
                      if (_nama.text.trim().length < 2) {
                        tampilkanPesan(context, 'Nama wajib diisi');
                        return;
                      }
                      AuthService.instance.buatData(_nama.text);
                    },
                  ),
                  TextButton(onPressed: AuthService.instance.keluar, child: const Text('Keluar')),
                ],
              ),
            ),
          ),
        ),
      );
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// =====================================================================
//  ILUSTRASI BERANIMASI
//  - MesinCuci  : mesin cuci dengan drum berputar, air bergelombang,
//                 baju ikut berputar, dan gelembung naik.
//  - FotoBulat  : foto dalam lingkaran dengan gelembung mengorbit.
//  - OmbakClipper: potongan bergelombang untuk header & latar.
// =====================================================================

class MesinCuci extends StatefulWidget {
  final double ukuran;

  /// false = diam (misal cucian belum masuk mesin).
  final bool berputar;
  const MesinCuci({super.key, this.ukuran = 180, this.berputar = true});

  @override
  State<MesinCuci> createState() => _MesinCuciState();
}

class _MesinCuciState extends State<MesinCuci> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 4));

  @override
  void initState() {
    super.initState();
    if (widget.berputar) _c.repeat();
  }

  @override
  void didUpdateWidget(covariant MesinCuci old) {
    super.didUpdateWidget(old);
    if (widget.berputar && !_c.isAnimating) _c.repeat();
    if (!widget.berputar && _c.isAnimating) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          // sedikit bergetar seperti mesin cuci sungguhan
          final getar = widget.berputar ? math.sin(_c.value * math.pi * 40) * 1.2 : 0.0;
          return Transform.translate(
            offset: Offset(getar, 0),
            child: CustomPaint(
              size: Size(widget.ukuran, widget.ukuran * 1.12),
              painter: _MesinCuciPainter(
                _c.value,
                gelap: Tema.instance.gelap,
                utama: Warna.hijau,
              ),
            ),
          );
        },
      ));
}

class _MesinCuciPainter extends CustomPainter {
  final double t;
  final bool gelap;
  final Color utama;
  _MesinCuciPainter(this.t, {required this.gelap, required this.utama});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final badan = RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), Radius.circular(w * 0.12));

    // Bayangan & badan mesin
    canvas.drawRRect(
      badan.shift(Offset(0, w * 0.03)),
      Paint()..color = Colors.black.withAlpha(gelap ? 60 : 22),
    );
    canvas.drawRRect(
      badan,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: gelap
              ? const [Color(0xFF233A40), Color(0xFF182A2F)]
              : const [Color(0xFFFFFFFF), Color(0xFFE6F3F5)],
        ).createShader(Offset.zero & size),
    );

    // Panel atas: layar kecil & tombol
    final panelH = h * 0.18;
    canvas.drawLine(Offset(w * 0.06, panelH), Offset(w * 0.94, panelH),
        Paint()
          ..color = utama.withAlpha(50)
          ..strokeWidth = 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.1, panelH * 0.32, w * 0.3, panelH * 0.38), Radius.circular(w * 0.03)),
      Paint()..color = utama.withAlpha(gelap ? 140 : 60),
    );
    for (var i = 0; i < 2; i++) {
      final c = Offset(w * (0.68 + i * 0.14), panelH * 0.52);
      canvas.drawCircle(c, w * 0.045, Paint()..color = utama.withAlpha(120));
      canvas.drawCircle(c, w * 0.02, Paint()..color = Colors.white.withAlpha(200));
    }
    // Lampu berkedip
    final kedip = (math.sin(t * math.pi * 8) + 1) / 2;
    canvas.drawCircle(Offset(w * 0.5, panelH * 0.52), w * 0.018,
        Paint()..color = Color.lerp(const Color(0xFF7CF2B0), const Color(0xFF20C46E), kedip)!);

    // Pintu bulat
    final pusat = Offset(w / 2, panelH + (h - panelH) * 0.5);
    final r = w * 0.36;
    canvas.drawCircle(pusat, r * 1.12, Paint()..color = gelap ? const Color(0xFF2E474D) : const Color(0xFFD5E8EC));
    canvas.drawCircle(pusat, r * 1.12, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.025
      ..color = utama.withAlpha(110));

    // Isi kaca (dipotong lingkaran)
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: pusat, radius: r)));
    canvas.drawCircle(
      pusat,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: gelap
              ? const [Color(0xFF16424A), Color(0xFF0C2A30)]
              : const [Color(0xFFE9FAFC), Color(0xFFBFE9EF)],
        ).createShader(Rect.fromCircle(center: pusat, radius: r)),
    );

    // Baju berputar bersama drum
    final sudut = t * 2 * math.pi * 2;
    const warnaBaju = [Color(0xFFF0843F), Color(0xFF2C6CD0), Color(0xFFE9A92E), Color(0xFFD95C8A)];
    for (var i = 0; i < 4; i++) {
      final a = sudut + i * math.pi / 2;
      final p = pusat + Offset(math.cos(a), math.sin(a)) * r * 0.45;
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(a * 1.3);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: r * 0.55, height: r * 0.32), Radius.circular(r * 0.12)),
        Paint()..color = warnaBaju[i].withAlpha(220),
      );
      canvas.restore();
    }

    // Air bergelombang
    final tinggiAir = pusat.dy + r * 0.05;
    final air = Path()..moveTo(pusat.dx - r, pusat.dy + r);
    for (var x = -r; x <= r; x += 2) {
      final y = tinggiAir + math.sin((x / r) * math.pi * 2 + t * math.pi * 8) * r * 0.06;
      air.lineTo(pusat.dx + x, y);
    }
    air
      ..lineTo(pusat.dx + r, pusat.dy + r)
      ..close();
    canvas.drawPath(air, Paint()..color = utama.withAlpha(gelap ? 150 : 110));

    // Gelembung di dalam
    for (var i = 0; i < 9; i++) {
      final acak = math.Random(i * 31);
      final mulaiX = (acak.nextDouble() - 0.5) * r * 1.4;
      final p = (t * 2 + acak.nextDouble()) % 1.0;
      final y = pusat.dy + r - p * r * 1.9;
      final x = pusat.dx + mulaiX + math.sin(p * math.pi * 4 + i) * r * 0.08;
      final rr = r * (0.04 + acak.nextDouble() * 0.06);
      canvas.drawCircle(Offset(x, y), rr, Paint()..color = Colors.white.withAlpha(150));
      canvas.drawCircle(Offset(x, y), rr,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = utama.withAlpha(140));
    }
    canvas.restore();

    // Kilau kaca
    canvas.drawArc(
      Rect.fromCircle(center: pusat, radius: r * 0.82),
      math.pi * 1.1,
      math.pi * 0.35,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = r * 0.08
        ..color = Colors.white.withAlpha(150),
    );

    // Kaki
    for (final x in [w * 0.18, w * 0.82]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, h + 2), width: w * 0.12, height: 6),
            const Radius.circular(3)),
        Paint()..color = utama.withAlpha(90),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MesinCuciPainter old) =>
      old.t != t || old.gelap != gelap || old.utama != utama;
}

/// Foto dalam lingkaran dengan gelembung kecil mengorbit.
class FotoBulat extends StatefulWidget {
  final String gambar;
  final double ukuran;
  final IconData? lencana;
  const FotoBulat(this.gambar, {super.key, this.ukuran = 220, this.lencana});

  @override
  State<FotoBulat> createState() => _FotoBulatState();
}

class _FotoBulatState extends State<FotoBulat> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.ukuran;
    return SizedBox(
      width: u * 1.3,
      height: u * 1.3,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) => Stack(
          alignment: Alignment.center,
          children: [
            // lingkaran lembut di belakang
            Container(
              width: u * 1.18,
              height: u * 1.18,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Warna.hijauMuda),
            ),
            child!,
            // gelembung mengorbit
            for (var i = 0; i < 5; i++)
              Builder(builder: (context) {
                final a = _c.value * 2 * math.pi * (i.isEven ? 1 : -1) + i * 1.3;
                final jari = u * (0.6 + (i % 2) * 0.06);
                final b = u * (0.05 + i * 0.012);
                return Transform.translate(
                  offset: Offset(math.cos(a) * jari, math.sin(a) * jari),
                  child: Container(
                    width: b,
                    height: b,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withAlpha(200),
                      border: Border.all(color: Warna.hijau.withAlpha(120)),
                    ),
                  ),
                );
              }),
            if (widget.lencana != null)
              Positioned(
                right: u * 0.12,
                bottom: u * 0.14,
                child: Transform.scale(
                  scale: 1 + math.sin(_c.value * 2 * math.pi * 3) * 0.06,
                  child: Container(
                    padding: EdgeInsets.all(u * 0.06),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Warna.oranye,
                      boxShadow: [BoxShadow(color: Warna.oranye.withAlpha(90), blurRadius: 16)],
                    ),
                    child: Icon(widget.lencana, color: Colors.white, size: u * 0.13),
                  ),
                ),
              ),
          ],
        ),
        child: Container(
          width: u,
          height: u,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Warna.kartu, width: 6),
            boxShadow: [BoxShadow(color: Warna.hijau.withAlpha(60), blurRadius: 30, offset: const Offset(0, 12))],
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(widget.gambar, fit: BoxFit.cover),
        ),
      ),
    );
  }
}

/// Potongan bawah bergelombang (untuk header foto & latar lengkung).
class OmbakClipper extends CustomClipper<Path> {
  /// Tinggi gelombang dalam piksel.
  final double tinggi;
  final bool terbalik;
  const OmbakClipper({this.tinggi = 40, this.terbalik = false});

  @override
  Path getClip(Size size) {
    final w = size.width, h = size.height;
    if (terbalik) {
      // gelombang di sisi ATAS
      return Path()
        ..moveTo(0, tinggi)
        ..quadraticBezierTo(w * 0.25, 0, w * 0.5, tinggi * 0.6)
        ..quadraticBezierTo(w * 0.78, tinggi * 1.3, w, tinggi * 0.3)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
    }
    return Path()
      ..lineTo(0, h - tinggi * 0.4)
      ..quadraticBezierTo(w * 0.22, h, w * 0.5, h - tinggi * 0.5)
      ..quadraticBezierTo(w * 0.8, h - tinggi * 1.2, w, h - tinggi * 0.6)
      ..lineTo(w, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant OmbakClipper old) => old.tinggi != tinggi || old.terbalik != terbalik;
}

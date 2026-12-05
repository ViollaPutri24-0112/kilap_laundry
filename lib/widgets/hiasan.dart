import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/layanan.dart';
import '../theme/app_theme.dart';

// =====================================================================
//  HIASAN: gelembung sabun, drum mesin cuci, gambar layanan
// =====================================================================

/// Latar gelembung sabun yang naik terus + drum mesin cuci berputar.
/// Taruh di dalam Stack (Positioned.fill) di atas warna/foto latar.
class LatarGelembung extends StatefulWidget {
  final int jumlah;
  final bool drum;
  final double ukuranDrum;
  const LatarGelembung({super.key, this.jumlah = 18, this.drum = true, this.ukuranDrum = 360});

  @override
  State<LatarGelembung> createState() => _LatarGelembungState();
}

class _LatarGelembungState extends State<LatarGelembung> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 16))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            if (widget.drum)
              Positioned(
                right: -widget.ukuranDrum * 0.35,
                bottom: -widget.ukuranDrum * 0.35,
                child: CustomPaint(
                  size: Size.square(widget.ukuranDrum),
                  painter: DrumPainter(_c.value * 2 * math.pi),
                ),
              ),
            Positioned.fill(
              child: CustomPaint(painter: GelembungPainter(_c.value, widget.jumlah)),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

/// Gelembung sabun yang naik dari bawah ke atas sambil meliuk.
class GelembungPainter extends CustomPainter {
  final double t;
  final int jumlah;
  GelembungPainter(this.t, this.jumlah);

  static final List<List<double>> _acak = List.generate(30, (i) {
    final r = math.Random(i * 13 + 5);
    return [r.nextDouble(), 6 + r.nextDouble() * 30, 0.5 + r.nextDouble(), r.nextDouble(), r.nextDouble()];
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final d in _acak.take(jumlah)) {
      final ukuran = d[1];
      final p = (t * 3 * d[2] + d[3]) % 1.0;
      final y = size.height + ukuran - p * (size.height + ukuran * 2);
      final x = d[0] * size.width + math.sin(p * math.pi * 4 + d[4] * 6) * 16;
      final c = Offset(x, y);
      final alfa = 0.05 + d[4] * 0.1;
      canvas.drawCircle(c, ukuran, Paint()..color = Colors.white.withAlpha((alfa * 255).round()));
      canvas.drawCircle(
        c,
        ukuran,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = Colors.white.withAlpha(math.min(255, (alfa * 2.2 * 255).round())),
      );
      canvas.drawCircle(c + Offset(-ukuran * 0.35, -ukuran * 0.35), ukuran * 0.18,
          Paint()..color = Colors.white.withAlpha(90));
    }
  }

  @override
  bool shouldRepaint(covariant GelembungPainter old) => old.t != t;
}

/// Drum mesin cuci (cincin + lubang-lubang) yang berputar.
class DrumPainter extends CustomPainter {
  final double sudut;
  DrumPainter(this.sudut);

  @override
  void paint(Canvas canvas, Size size) {
    final pusat = size.center(Offset.zero);
    final r = size.width / 2;
    final garis = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0x14FFFFFF);
    canvas.drawCircle(pusat, r - 14, garis..strokeWidth = 28);
    canvas.drawCircle(pusat, r * 0.62, garis..strokeWidth = 3);
    final lubang = Paint()..color = const Color(0x1AFFFFFF);
    for (var cincin = 0; cincin < 2; cincin++) {
      final jari = r * (cincin == 0 ? 0.48 : 0.3);
      final n = cincin == 0 ? 10 : 6;
      for (var i = 0; i < n; i++) {
        final a = sudut * (cincin == 0 ? 1 : -1.5) + i * 2 * math.pi / n;
        canvas.drawCircle(pusat + Offset(math.cos(a), math.sin(a)) * jari, r * 0.045, lubang);
      }
    }
  }

  @override
  bool shouldRepaint(covariant DrumPainter old) => old.sudut != sudut;
}

/// Gambar bulat untuk tiap layanan, dipilih dari nama layanannya.
String gambarLayanan(String nama) {
  final n = nama.toLowerCase();
  if (n.contains('sepatu')) return 'assets/images/svc-sepatu.png';
  if (n.contains('kilat') || n.contains('express')) return 'assets/images/svc-kilat.png';
  if (n.contains('setrika') && !n.contains('cuci')) return 'assets/images/svc-setrika.png';
  return 'assets/images/svc-komplit.png';
}

class GambarLayanan extends StatelessWidget {
  final Layanan layanan;
  final double ukuran;
  const GambarLayanan(this.layanan, {super.key, this.ukuran = 48});

  @override
  Widget build(BuildContext context) => Container(
        width: ukuran,
        height: ukuran,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Warna.beige,
          border: Border.all(color: Warna.garis),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          gambarLayanan(layanan.nama),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Icon(Icons.local_laundry_service, color: Warna.hijau),
        ),
      );
}

/// Kotak berlatar gradasi hijau (untuk kartu ringkasan & banner).
BoxDecoration gradasiHijau({double radius = 22}) => BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: Tema.instance.gelap
            ? const [Color(0xFF138E9C), Color(0xFF0A4C55)]
            : const [Color(0xFF22C1CF), Color(0xFF0E8C9B), Color(0xFF0A6874)],
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF0E8C9B).withAlpha(Tema.instance.gelap ? 0 : 60),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ],
    );

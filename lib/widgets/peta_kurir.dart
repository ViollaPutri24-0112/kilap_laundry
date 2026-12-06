import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// =====================================================================
//  PETA KURIR (SIMULASI)
//  Peta kota bergambar + motor kurir yang bergerak dari laundry ke
//  rumah pelanggan. Bukan GPS sungguhan, hanya simulasi tampilan.
// =====================================================================

class PetaKurir extends StatefulWidget {
  /// Nama kurir yang tampil di kartu bawah.
  final String namaKurir;

  /// true = mengantar cucian bersih, false = menuju rumah untuk menjemput.
  final bool mengantar;

  const PetaKurir({super.key, required this.namaKurir, this.mengantar = false});

  @override
  State<PetaKurir> createState() => _PetaKurirState();
}

class _PetaKurirState extends State<PetaKurir> with SingleTickerProviderStateMixin {
  // Satu putaran simulasi ±40 detik, lalu mengulang dari laundry.
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 40))..repeat();

  /// Rute (0..1) dari laundry (awal) ke rumah (akhir), mengikuti jalan.
  static const _rute = [
    Offset(0.14, 0.64),
    Offset(0.14, 0.50),
    Offset(0.42, 0.50),
    Offset(0.42, 0.36),
    Offset(0.70, 0.36),
    Offset(0.70, 0.20),
    Offset(0.86, 0.20),
  ];

  /// Lama perjalanan simulasi (menit) untuk tulisan "± x menit lagi".
  static const _menitPerjalanan = 12;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Titik di sepanjang rute untuk kemajuan t (0..1) + arah geraknya.
  static (Offset, Offset) _titik(Size s, double t) {
    final p = [for (final o in _rute) Offset(o.dx * s.width, o.dy * s.height)];
    var total = 0.0;
    for (var i = 1; i < p.length; i++) {
      total += (p[i] - p[i - 1]).distance;
    }
    var sisa = total * t;
    for (var i = 1; i < p.length; i++) {
      final ruas = (p[i] - p[i - 1]).distance;
      if (sisa <= ruas) {
        final arah = (p[i] - p[i - 1]) / ruas;
        return (p[i - 1] + arah * sisa, arah);
      }
      sisa -= ruas;
    }
    return (p.last, const Offset(1, 0));
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 300,
        child: LayoutBuilder(builder: (context, k) {
          final ukuran = Size(k.maxWidth, 300);
          return AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              // Bergerak, berhenti sebentar di tujuan, lalu mengulang.
              final t = Curves.easeInOut.transform((_c.value / 0.9).clamp(0.0, 1.0));
              final (pos, arah) = _titik(ukuran, t);
              final menit = ((1 - t) * _menitPerjalanan).ceil();
              final sampai = t >= 0.999;
              return Stack(
                children: [
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(painter: _PetaPainter(gelap: Tema.instance.gelap)),
                    ),
                  ),
                  Positioned.fill(
                    child: CustomPaint(painter: _RutePainter(_rute, t, Warna.hijau)),
                  ),

                  // Penanda laundry & rumah
                  _pin(ukuran, _rute.first, Icons.local_laundry_service_rounded, Warna.hijau, 'Laundry'),
                  _pin(ukuran, _rute.last, Icons.home_rounded, Warna.oranye, 'Rumahmu'),

                  // Motor kurir
                  Positioned(
                    left: pos.dx - 22,
                    top: pos.dy - 22,
                    child: _Motor(hadapKiri: arah.dx < -0.1),
                  ),

                  // Label simulasi
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(140),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const _TitikHidup(),
                        const SizedBox(width: 6),
                        Text('Simulasi lokasi',
                            style: Huruf.isi(11.5, tebal: FontWeight.w700, warna: Colors.white)),
                      ]),
                    ),
                  ),

                  // Kartu info kurir
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
                      decoration: BoxDecoration(
                        color: Warna.kartu,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [BoxShadow(color: Colors.black.withAlpha(35), blurRadius: 14, offset: const Offset(0, 4))],
                      ),
                      child: Row(children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: Warna.oranyeMuda,
                          child: Icon(Icons.delivery_dining_rounded, color: Warna.oranye),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(widget.namaKurir,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Huruf.isi(14.5, tebal: FontWeight.w700)),
                            Text(
                              sampai
                                  ? 'Sudah sampai di depan rumahmu'
                                  : widget.mengantar
                                      ? 'Mengantar cucian bersihmu'
                                      : 'Menuju rumahmu untuk menjemput',
                              style: Huruf.isi(12, warna: Warna.abu),
                            ),
                          ]),
                        ),
                        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text(sampai ? 'Tiba' : '± $menit mnt',
                              style: Huruf.isi(16, tebal: FontWeight.w700, warna: Warna.hijau)),
                          Text(sampai ? '' : 'lagi', style: Huruf.isi(11, warna: Warna.abu)),
                        ]),
                      ]),
                    ),
                  ),
                ],
              );
            },
          );
        }),
      ),
    );
  }

  Widget _pin(Size s, Offset o, IconData ikon, Color warna, String label) => Positioned(
        left: o.dx * s.width - 40,
        top: o.dy * s.height - 46,
        width: 80,
        child: Column(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(color: warna, borderRadius: BorderRadius.circular(8)),
            child: Text(label, style: Huruf.isi(10, tebal: FontWeight.w700, warna: Colors.white)),
          ),
          const SizedBox(height: 2),
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: warna, width: 3),
            ),
            child: Icon(ikon, size: 16, color: warna),
          ),
        ]),
      );
}

/// Motor kurir dengan denyut lingkaran di bawahnya.
class _Motor extends StatelessWidget {
  final bool hadapKiri;
  const _Motor({required this.hadapKiri});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 44,
        height: 44,
        child: Stack(alignment: Alignment.center, children: [
          const _Denyut(),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Warna.oranye,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [BoxShadow(color: Colors.black.withAlpha(50), blurRadius: 8, offset: const Offset(0, 3))],
            ),
            child: Transform.flip(
              flipX: hadapKiri,
              child: const Icon(Icons.two_wheeler_rounded, color: Colors.white, size: 19),
            ),
          ),
        ]),
      );
}

class _Denyut extends StatefulWidget {
  const _Denyut();

  @override
  State<_Denyut> createState() => _DenyutState();
}

class _DenyutState extends State<_Denyut> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Container(
          width: 36 + 20 * _c.value,
          height: 36 + 20 * _c.value,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Warna.oranye.withAlpha((90 * (1 - _c.value)).round()),
          ),
        ),
      );
}

class _TitikHidup extends StatefulWidget {
  const _TitikHidup();

  @override
  State<_TitikHidup> createState() => _TitikHidupState();
}

class _TitikHidupState extends State<_TitikHidup> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: Tween(begin: 0.3, end: 1.0).animate(_c),
        child: Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(color: Color(0xFF4ADE80), shape: BoxShape.circle),
        ),
      );
}

/// Gambar kota: blok bangunan, jalan, taman, dan sungai.
class _PetaPainter extends CustomPainter {
  final bool gelap;
  _PetaPainter({required this.gelap});

  @override
  void paint(Canvas canvas, Size s) {
    final dasar = gelap ? const Color(0xFF1B2A30) : const Color(0xFFEAF2EF);
    final blok = gelap ? const Color(0xFF243840) : const Color(0xFFDCE7E3);
    final jalan = gelap ? const Color(0xFF34484F) : Colors.white;
    final taman = gelap ? const Color(0xFF1F4034) : const Color(0xFFCDE8D3);
    final air = gelap ? const Color(0xFF16424D) : const Color(0xFFBFE3EE);

    canvas.drawRect(Offset.zero & s, Paint()..color = dasar);

    // Sungai melengkung di kanan bawah
    final sungai = Path()
      ..moveTo(s.width * 0.55, s.height)
      ..cubicTo(s.width * 0.62, s.height * 0.78, s.width * 0.88, s.height * 0.86, s.width, s.height * 0.62)
      ..lineTo(s.width, s.height)
      ..close();
    canvas.drawPath(sungai, Paint()..color = air);

    // Blok bangunan acak tapi tetap (seed tetap)
    final acak = math.Random(7);
    final cat = Paint()..color = blok;
    for (var x = 0.0; x < s.width; x += 46) {
      for (var y = 0.0; y < s.height; y += 40) {
        if (acak.nextDouble() < 0.18) continue;
        final w = 26 + acak.nextDouble() * 12;
        final h = 20 + acak.nextDouble() * 12;
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x + 6, y + 6, w, h), const Radius.circular(5)),
          cat,
        );
      }
    }

    // Taman
    final rTaman = Rect.fromLTWH(s.width * 0.47, s.height * 0.535, s.width * 0.19, s.height * 0.075);
    canvas.drawRRect(RRect.fromRectAndRadius(rTaman, const Radius.circular(10)), Paint()..color = taman);
    final pohon = Paint()..color = gelap ? const Color(0xFF2E5E48) : const Color(0xFF9ED2AC);
    for (var i = 0; i < 4; i++) {
      canvas.drawCircle(rTaman.topLeft + Offset(10 + i * rTaman.width / 4.2, rTaman.height / 2), 4, pohon);
    }

    // Jalan utama (garis lebar) mengikuti kisi
    final pJalan = Paint()
      ..color = jalan
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    for (final y in [0.20, 0.36, 0.50, 0.64, 0.86]) {
      canvas.drawLine(Offset(0, s.height * y), Offset(s.width, s.height * y), pJalan);
    }
    for (final x in [0.14, 0.42, 0.70, 0.86]) {
      canvas.drawLine(Offset(s.width * x, 0), Offset(s.width * x, s.height), pJalan);
    }

    // Garis putus-putus di tengah jalan
    final putus = Paint()
      ..color = gelap ? const Color(0xFF4C6168) : const Color(0xFFE2E8E6)
      ..strokeWidth = 1.2;
    for (final y in [0.20, 0.36, 0.50, 0.64, 0.86]) {
      for (var x = 0.0; x < s.width; x += 14) {
        canvas.drawLine(Offset(x, s.height * y), Offset(x + 6, s.height * y), putus);
      }
    }
  }

  @override
  bool shouldRepaint(_PetaPainter old) => old.gelap != gelap;
}

/// Garis rute: bagian yang sudah dilewati tebal, sisanya putus-putus.
class _RutePainter extends CustomPainter {
  final List<Offset> rute;
  final double t;
  final Color warna;
  _RutePainter(this.rute, this.t, this.warna);

  @override
  void paint(Canvas canvas, Size s) {
    final path = Path();
    for (var i = 0; i < rute.length; i++) {
      final p = Offset(rute[i].dx * s.width, rute[i].dy * s.height);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    final metrik = path.computeMetrics().first;
    final lewat = metrik.extractPath(0, metrik.length * t);
    final belum = metrik.extractPath(metrik.length * t, metrik.length);

    // Sisa rute: putus-putus tipis
    final pBelum = Paint()
      ..color = warna.withAlpha(150)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (final m in belum.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 12) {
        canvas.drawPath(m.extractPath(d, math.min(d + 6, m.length)), pBelum);
      }
    }

    // Rute yang sudah dilewati: tebal
    canvas.drawPath(
      lewat,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(rute.first.dx * s.width, rute.first.dy * s.height),
          Offset(rute.last.dx * s.width, rute.last.dy * s.height),
          [warna.withAlpha(200), warna],
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_RutePainter old) => old.t != t || old.warna != warna;
}

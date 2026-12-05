import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../widgets/hiasan.dart';
import '../widgets/ilustrasi.dart';
import '../widgets/logo_kilap.dart';

// =====================================================================
//  LAYAR PEMBUKA
//  Mesin cuci muncul membal & drumnya berputar, tulisan KILAP terbentuk
//  huruf demi huruf, garis memanjang, gelembung sabun naik.
// =====================================================================

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Animation<double> _sela(double a, double b, [Curve kurva = Curves.easeOutCubic]) =>
      CurvedAnimation(parent: _c, curve: Interval(a, b, curve: kurva));

  @override
  Widget build(BuildContext context) {
    final logo = _sela(0.0, 0.45, Curves.elasticOut);
    final sub = _sela(0.55, 0.85);
    final garis = _sela(0.6, 1.0, Curves.easeInOut);
    const huruf = 'KILAP';
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF19B3C2), Color(0xFF0E8C9B), Color(0xFF07454D)],
          ),
        ),
        child: Stack(
          children: [
            const Positioned.fill(child: LatarGelembung(jumlah: 22, ukuranDrum: 420)),
            Center(
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Mesin cuci membal masuk
                    Transform.scale(
                      scale: logo.value,
                      child: Transform.rotate(
                        angle: (1 - _sela(0, 0.4).value) * -0.4,
                        child: const MesinCuci(ukuran: 150),
                      ),
                    ),
                    const SizedBox(height: 28),
                    // Daun + huruf K-I-L-A-P muncul satu per satu
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Opacity(
                          opacity: _sela(0.2, 0.5).value,
                          child: const Padding(
                            padding: EdgeInsets.only(right: 10),
                            child: DaunKilap(ukuran: 44, warna: Colors.white),
                          ),
                        ),
                        for (var i = 0; i < huruf.length; i++)
                          Builder(builder: (context) {
                            final a = _sela(0.25 + i * 0.07, 0.55 + i * 0.07).value;
                            return Opacity(
                              opacity: a,
                              child: Transform.translate(
                                offset: Offset(0, 18 * (1 - a)),
                                child: Text(
                                  huruf[i],
                                  style: const TextStyle(
                                    fontFamily: 'DMSerif',
                                    fontSize: 58,
                                    color: Colors.white,
                                    letterSpacing: 6,
                                  ),
                                ),
                              ),
                            );
                          }),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Garis emas memanjang
                    Container(
                      width: 160 * garis.value,
                      height: 2,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        gradient: const LinearGradient(
                          colors: [Color(0x00FFD66B), Color(0xFFFFD66B), Color(0x00FFD66B)],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Opacity(
                      opacity: sub.value,
                      child: const Text(
                        'LAUNDRY  ·  ANTAR JEMPUT',
                        style: TextStyle(
                          fontFamily: 'Jakarta',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 4,
                          color: Color(0xFFD9F3F6),
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),
                    Opacity(opacity: sub.value, child: const _TitikMemuat()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tiga titik yang naik-turun bergantian.
class _TitikMemuat extends StatefulWidget {
  const _TitikMemuat();

  @override
  State<_TitikMemuat> createState() => _TitikMemuatState();
}

class _TitikMemuatState extends State<_TitikMemuat> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++)
              Transform.translate(
                offset: Offset(0, -6 * math.max(0, math.sin((_c.value - i * 0.18) * 2 * math.pi))),
                child: Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: const BoxDecoration(color: Color(0xCCFFFFFF), shape: BoxShape.circle),
                ),
              ),
          ],
        ),
      );
}

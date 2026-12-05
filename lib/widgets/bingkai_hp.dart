import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// =====================================================================
//  BINGKAI HP
//  Kalau dibuka di laptop / layar lebar, aplikasi tampil di dalam
//  bingkai HP di tengah layar (seperti simulasi HP).
//  Tombol di pojok kanan bawah untuk ganti ke tampilan laptop penuh.
//  Di HP sungguhan bingkai ini tidak muncul.
// =====================================================================

/// true = pakai bingkai HP saat layar lebar.
final ValueNotifier<bool> modeHp = ValueNotifier(true);

class BingkaiHp extends StatelessWidget {
  final Widget child;
  const BingkaiHp({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final layar = mq.size;
    final lebarCukup = layar.width >= 700 && layar.height >= 560;

    return ValueListenableBuilder<bool>(
      valueListenable: modeHp,
      builder: (context, hp, _) {
        if (!lebarCukup) return child;
        if (!hp) {
          return Stack(children: [
            child,
            const Positioned(right: 20, bottom: 20, child: _TombolMode()),
          ]);
        }

        // Ukuran HP mengikuti tinggi layar laptop.
        final tinggi = (layar.height - 48).clamp(520.0, 860.0);
        final lebar = tinggi * 0.47;
        const tepi = 11.0;
        final ukuranIsi = Size(lebar - tepi * 2, tinggi - tepi * 2);

        return Material(
          child: Stack(
            children: [
              // ---------- Latar toska ----------
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: Tema.instance.gelap
                          ? const [Color(0xFF0A3E46), Color(0xFF061F24)]
                          : const [Color(0xFFDDF4F6), Color(0xFFB4E6EB)],
                    ),
                  ),
                ),
              ),

              // ---------- HP ----------
              Center(
                child: Container(
                  width: lebar,
                  height: tinggi,
                  padding: const EdgeInsets.all(tepi),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111418),
                    borderRadius: BorderRadius.circular(48),
                    border: Border.all(color: const Color(0xFF3A4048), width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(70),
                        blurRadius: 40,
                        offset: const Offset(0, 20),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(38),
                    child: MediaQuery(
                      data: mq.copyWith(
                        size: ukuranIsi,
                        padding: const EdgeInsets.only(top: 34),
                        viewPadding: const EdgeInsets.only(top: 34),
                        viewInsets: EdgeInsets.zero,
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(child: child),
                          const Positioned(top: 0, left: 0, right: 0, child: _BilahStatus()),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const Positioned(right: 20, bottom: 20, child: _TombolMode()),
            ],
          ),
        );
      },
    );
  }
}

/// Bilah status palsu: jam, kamera bolong, sinyal & baterai.
class _BilahStatus extends StatefulWidget {
  const _BilahStatus();

  @override
  State<_BilahStatus> createState() => _BilahStatusState();
}

class _BilahStatusState extends State<_BilahStatus> {
  late final Timer _t = Timer.periodic(const Duration(seconds: 20), (_) => setState(() {}));

  @override
  void dispose() {
    _t.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final k = DateTime.now();
    final jam = '${k.hour.toString().padLeft(2, '0')}.${k.minute.toString().padLeft(2, '0')}';
    final warna = Tema.instance.gelap ? Colors.white : const Color(0xFF14303B);
    return IgnorePointer(
      child: SizedBox(
        height: 34,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(color: Color(0xFF111418), shape: BoxShape.circle),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Text(jam,
                      style: TextStyle(
                          fontFamily: 'Jakarta', fontSize: 13, fontWeight: FontWeight.w700, color: warna)),
                  const Spacer(),
                  Icon(Icons.signal_cellular_alt_rounded, size: 15, color: warna),
                  const SizedBox(width: 4),
                  Icon(Icons.wifi_rounded, size: 15, color: warna),
                  const SizedBox(width: 4),
                  Icon(Icons.battery_full_rounded, size: 16, color: warna),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TombolMode extends StatelessWidget {
  const _TombolMode();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: modeHp,
        builder: (context, hp, _) => FloatingActionButton.extended(
          heroTag: 'modeHp',
          onPressed: () => modeHp.value = !hp,
          backgroundColor: Warna.hijau,
          foregroundColor: Colors.white,
          icon: Icon(hp ? Icons.laptop_rounded : Icons.phone_android_rounded),
          label: Text(hp ? 'Tampilan laptop' : 'Tampilan HP',
              style: const TextStyle(fontFamily: 'Jakarta', fontWeight: FontWeight.w700)),
        ),
      );
}

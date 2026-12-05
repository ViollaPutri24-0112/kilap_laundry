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

        // Ukuran layar HP dibuat seperti HP sungguhan (lebar ±390),
        // tingginya menyesuaikan tinggi layar laptop.
        const tepi = 11.0;
        const tinggiBilah = 30.0;
        final tinggiLayar = (layar.height - 40 - tepi * 2).clamp(500.0, 844.0);
        final lebarLayar = (tinggiLayar * 0.48).clamp(340.0, 400.0);
        final lebar = lebarLayar + tepi * 2;
        final tinggi = tinggiLayar + tepi * 2;
        final ukuranIsi = Size(lebarLayar, tinggiLayar - tinggiBilah);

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
                    child: Column(
                      children: [
                        // Bilah status di atas (tidak menutupi isi aplikasi)
                        const _BilahStatus(),
                        Expanded(
                          child: MediaQuery(
                            data: mq.copyWith(
                              size: ukuranIsi,
                              padding: EdgeInsets.zero,
                              viewPadding: EdgeInsets.zero,
                              viewInsets: EdgeInsets.zero,
                            ),
                            child: child,
                          ),
                        ),
                      ],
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
    const warna = Colors.white;
    return IgnorePointer(
      child: Container(
        height: 30,
        color: const Color(0xFF111418),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 11,
              height: 11,
              decoration: const BoxDecoration(color: Color(0xFF2A3038), shape: BoxShape.circle),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Text(jam,
                      style: const TextStyle(
                          fontFamily: 'Jakarta', fontSize: 12.5, fontWeight: FontWeight.w700, color: warna)),
                  const Spacer(),
                  const Icon(Icons.signal_cellular_alt_rounded, size: 14, color: warna),
                  const SizedBox(width: 4),
                  const Icon(Icons.wifi_rounded, size: 14, color: warna),
                  const SizedBox(width: 4),
                  const Icon(Icons.battery_full_rounded, size: 15, color: warna),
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

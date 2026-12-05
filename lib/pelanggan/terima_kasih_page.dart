import 'package:flutter/material.dart';

import '../models/order.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/hiasan.dart';
import '../widgets/ilustrasi.dart';
import 'lacak_page.dart';
import 'pelanggan_shell.dart';

// =====================================================================
//  TERIMA KASIH: tampil setelah pelanggan memesan antar-jemput
// =====================================================================

class TerimaKasihPage extends StatefulWidget {
  final OrderLaundry order;
  const TerimaKasihPage({super.key, required this.order});

  @override
  State<TerimaKasihPage> createState() => _TerimaKasihPageState();
}

class _TerimaKasihPageState extends State<TerimaKasihPage> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    final tinggi = MediaQuery.sizeOf(context).height;
    final centang = CurvedAnimation(parent: _c, curve: const Interval(0, 0.6, curve: Curves.elasticOut));
    final teks = CurvedAnimation(parent: _c, curve: const Interval(0.35, 1, curve: Curves.easeOut));

    return Scaffold(
      body: Column(
        children: [
          // ---------- Bagian atas toska bergelombang ----------
          ClipPath(
            clipper: const OmbakClipper(tinggi: 50),
            child: Container(
              height: tinggi * 0.46,
              width: double.infinity,
              decoration: gradasiHijau(radius: 0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Positioned.fill(child: LatarGelembung(jumlah: 14, drum: false)),
                  ScaleTransition(
                    scale: centang,
                    child: const FotoBulat('assets/images/basket.jpg',
                        ukuran: 190, lencana: Icons.check_rounded),
                  ),
                ],
              ),
            ),
          ),

          // ---------- Teks & tombol ----------
          Expanded(
            child: Batas(
              lebarMaks: 480,
              child: FadeTransition(
                opacity: teks,
                child: SlideTransition(
                  position: Tween(begin: const Offset(0, 0.15), end: Offset.zero).animate(teks),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
                    child: Column(
                      children: [
                        Text('Terima kasih!', style: Huruf.serif(34)),
                        const SizedBox(height: 8),
                        Text('Pesanan ${o.kode} sudah kami terima.',
                            textAlign: TextAlign.center,
                            style: Huruf.isi(15, warna: Warna.abu, tinggi: 1.5)),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: Warna.hijauMuda,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.schedule_rounded, color: Warna.hijau, size: 20),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text('Dijemput ${o.jadwalJemput}',
                                  style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.hijauTua)),
                            ),
                          ]),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: FilledButton(
                            onPressed: () {
                              bukaTabPelanggan(TabPelanggan.pesanan);
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(builder: (_) => LacakPage(id: o.id)),
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: Warna.hijau,
                              shape: const StadiumBorder(),
                              textStyle: Huruf.isi(16, tebal: FontWeight.w700),
                            ),
                            child: const Text('Lacak pesanan'),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () {
                            bukaTabPelanggan(TabPelanggan.beranda);
                            Navigator.of(context).pop();
                          },
                          child: Text('Ke beranda',
                              style: Huruf.isi(15, tebal: FontWeight.w700, warna: Warna.hijau)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../models/pengaturan.dart';
import '../theme/app_theme.dart';

// =====================================================================
//  VOUCHER (gaya tiket belanja online)
//  Kiri: potongan besar.  Kanan: kode, syarat, dan tombol Pakai.
// =====================================================================

/// Voucher yang dipilih dari Beranda, lalu dipakai otomatis di halaman Pesan.
final ValueNotifier<String?> voucherDipilih = ValueNotifier(null);

class KartuVoucher extends StatelessWidget {
  final Promo promo;

  /// Harga layanan saat ini (untuk cek syarat minimal). null = tidak dicek.
  final int? hargaLayanan;
  final bool dipakai;
  final VoidCallback? onPakai;
  final double lebar;

  const KartuVoucher({
    super.key,
    required this.promo,
    this.hargaLayanan,
    this.dipakai = false,
    this.onPakai,
    this.lebar = 290,
  });

  @override
  Widget build(BuildContext context) {
    final memenuhi = hargaLayanan == null || promo.bisaDipakai(hargaLayanan!);
    final warna = memenuhi ? const Color(0xFFF0843F) : const Color(0xFFB0BEC5);
    final kurang = hargaLayanan == null ? 0 : promo.minimal - hargaLayanan!;

    return SizedBox(
      width: lebar,
      height: 104,
      child: ClipPath(
        clipper: _TiketClipper(),
        child: Container(
          decoration: BoxDecoration(
            color: Warna.kartu,
            border: Border.all(color: dipakai ? Warna.hijau : Warna.garis, width: dipakai ? 2 : 1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              // ---------- Sisi kiri: potongan ----------
              Container(
                width: 92,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [warna, Color.lerp(warna, Colors.black, 0.15)!],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.local_offer_rounded, color: Colors.white, size: 18),
                    Text('${promo.persen}%',
                        style: Huruf.judul(28, warna: Colors.white)),
                    Text('DISKON',
                        style: Huruf.isi(10.5, tebal: FontWeight.w700, warna: Colors.white)),
                  ],
                ),
              ),
              // ---------- Garis putus-putus ----------
              CustomPaint(size: const Size(1, 104), painter: _GarisPutus(Warna.garis)),
              // ---------- Sisi kanan: detail ----------
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Diskon ${promo.persen}% cuci',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Huruf.isi(14, tebal: FontWeight.w700)),
                      Text(
                        promo.minimal > 0 ? 'Min. ${rupiah(promo.minimal)}' : 'Tanpa minimal',
                        style: Huruf.isi(12, warna: Warna.abu),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Warna.oranyeMuda,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(promo.kode,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Huruf.isi(11, tebal: FontWeight.w700, warna: Warna.oranye)),
                            ),
                          ),
                          const SizedBox(width: 6),
                          if (onPakai != null)
                            SizedBox(
                              height: 30,
                              child: dipakai
                                  ? OutlinedButton(
                                      onPressed: onPakai,
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 10),
                                        side: BorderSide(color: Warna.hijau),
                                        shape: const StadiumBorder(),
                                      ),
                                      child: Text('Dipakai ✓',
                                          style: Huruf.isi(12, tebal: FontWeight.w700, warna: Warna.hijau)),
                                    )
                                  : FilledButton(
                                      onPressed: memenuhi ? onPakai : null,
                                      style: FilledButton.styleFrom(
                                        backgroundColor: const Color(0xFFF0843F),
                                        padding: const EdgeInsets.symmetric(horizontal: 14),
                                        shape: const StadiumBorder(),
                                      ),
                                      child: Text(memenuhi ? 'Pakai' : 'Kurang',
                                          style: Huruf.isi(12, tebal: FontWeight.w700, warna: Colors.white)),
                                    ),
                            ),
                        ],
                      ),
                      if (!memenuhi && kurang > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text('Tambah ${rupiah(kurang)} lagi',
                              style: Huruf.isi(10.5, warna: Warna.merah)),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lekukan setengah lingkaran di atas & bawah, seperti tiket sobek.
class _TiketClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size s) {
    const x = 92.0;
    const r = 8.0;
    final p = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(14)));
    final lubang = Path()
      ..addOval(Rect.fromCircle(center: const Offset(x, 0), radius: r))
      ..addOval(Rect.fromCircle(center: Offset(x, s.height), radius: r));
    return Path.combine(PathOperation.difference, p, lubang);
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> old) => false;
}

class _GarisPutus extends CustomPainter {
  final Color warna;
  _GarisPutus(this.warna);

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = warna
      ..strokeWidth = 1.2;
    for (var y = 12.0; y < s.height - 12; y += 8) {
      canvas.drawLine(Offset(0, y), Offset(0, y + 4), p);
    }
  }

  @override
  bool shouldRepaint(_GarisPutus old) => old.warna != warna;
}

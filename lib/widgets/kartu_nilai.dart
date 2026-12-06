import 'package:flutter/material.dart';

import '../models/order.dart';
import '../services/data_laundry.dart';
import '../theme/app_theme.dart';
import 'ui_dasar.dart';

// =====================================================================
//  PENILAIAN ⭐ : pelanggan memberi bintang setelah cucian selesai
// =====================================================================

/// Deretan bintang (bisa diketuk kalau [onPilih] diisi).
class Bintang extends StatelessWidget {
  final int nilai;
  final double ukuran;
  final ValueChanged<int>? onPilih;
  const Bintang(this.nilai, {super.key, this.ukuran = 20, this.onPilih});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            GestureDetector(
              onTap: onPilih == null ? null : () => onPilih!(i),
              child: AnimatedScale(
                scale: onPilih != null && i == nilai ? 1.2 : 1,
                duration: const Duration(milliseconds: 200),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: onPilih == null ? 1 : 4),
                  child: Icon(
                    i <= nilai ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: ukuran,
                    color: i <= nilai ? const Color(0xFFFFB300) : Warna.garis,
                  ),
                ),
              ),
            ),
        ],
      );
}

class KartuNilai extends StatefulWidget {
  final OrderLaundry order;
  const KartuNilai(this.order, {super.key});

  @override
  State<KartuNilai> createState() => _KartuNilaiState();
}

class _KartuNilaiState extends State<KartuNilai> {
  int _bintang = 0;
  final _ulasan = TextEditingController();
  bool _kirim = false;

  static const _kata = ['', 'Kurang', 'Lumayan', 'Bagus', 'Bagus sekali', 'Sempurna!'];

  @override
  void dispose() {
    _ulasan.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    setState(() => _kirim = true);
    try {
      await DataLaundry.instance.beriNilai(widget.order, _bintang, _ulasan.text);
      if (mounted) tampilkanPesan(context, 'Terima kasih atas penilaianmu ⭐');
    } catch (e) {
      if (mounted) {
        setState(() => _kirim = false);
        tampilkanPesan(context, 'Gagal mengirim: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;

    // Sudah dinilai: tampilkan hasilnya.
    if (o.sudahDinilai) {
      return Kartu(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.all(18),
        warna: Warna.kuningMuda,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Penilaianmu', style: Huruf.judul(18)),
            const SizedBox(height: 6),
            Bintang(o.rating, ukuran: 26),
            if (o.ulasan.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('"${o.ulasan}"', style: Huruf.isi(14, tinggi: 1.4)),
            ],
          ],
        ),
      );
    }

    return Kartu(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Text('Bagaimana cucianmu?', style: Huruf.judul(20)),
          const SizedBox(height: 4),
          Text('Beri bintang untuk layanan kami', style: Huruf.isi(13.5, warna: Warna.abu)),
          const SizedBox(height: 12),
          Bintang(_bintang, ukuran: 38, onPilih: (n) => setState(() => _bintang = n)),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              _kata[_bintang],
              key: ValueKey(_bintang),
              style: Huruf.isi(14, tebal: FontWeight.w700, warna: const Color(0xFFE09B00)),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            child: _bintang == 0
                ? const SizedBox(width: double.infinity)
                : Column(
                    children: [
                      const SizedBox(height: 12),
                      TextField(
                        controller: _ulasan,
                        maxLines: 3,
                        minLines: 2,
                        maxLength: 200,
                        style: Huruf.isi(14.5),
                        decoration: const InputDecoration(hintText: 'Ceritakan pengalamanmu (boleh kosong)'),
                      ),
                      const SizedBox(height: 6),
                      TombolUtama(
                        teks: _kirim ? 'Mengirim...' : 'Kirim penilaian',
                        panah: false,
                        onPressed: _kirim ? null : _simpan,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

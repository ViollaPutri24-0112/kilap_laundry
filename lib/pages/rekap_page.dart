import 'package:flutter/material.dart';

import '../data/format.dart';
import '../models/order.dart';
import '../services/data_laundry.dart';
import '../services/laporan_pdf.dart';
import '../services/whatsapp.dart';
import '../theme/app_theme.dart';
import '../widgets/animasi.dart';
import '../widgets/hiasan.dart';
import '../widgets/kartu_nilai.dart' show Bintang;
import '../widgets/ui_dasar.dart';
import 'order_detail_page.dart';
import 'papan_order_page.dart' show KepalaKilap;

// =====================================================================
//  REKAP: uang masuk harian / bulanan
//  Dihitung dari pembayaran yang dicatat, jadi bisa dicocokkan
//  dengan uang di laci.
// =====================================================================

class RekapPage extends StatefulWidget {
  const RekapPage({super.key});

  @override
  State<RekapPage> createState() => _RekapPageState();
}

class _RekapPageState extends State<RekapPage> {
  bool _bulanan = false;
  DateTime _tanggal = awalHari(DateTime.now());

  (DateTime, DateTime) get _rentang => _bulanan
      ? (DateTime(_tanggal.year, _tanggal.month), DateTime(_tanggal.year, _tanggal.month + 1))
      : (_tanggal, _tanggal.add(const Duration(days: 1)));

  bool _mengunduh = false;

  Future<void> _unduh(DateTime mulai, DateTime akhir) async {
    setState(() => _mengunduh = true);
    try {
      await unduhLaporan(mulai: mulai, akhir: akhir, bulanan: _bulanan);
    } catch (e) {
      if (mounted) tampilkanPesan(context, 'Gagal membuat laporan: $e');
    } finally {
      if (mounted) setState(() => _mengunduh = false);
    }
  }

  void _geser(int arah) => setState(() {
        _tanggal = _bulanan
            ? DateTime(_tanggal.year, _tanggal.month + arah)
            : DateTime(_tanggal.year, _tanggal.month, _tanggal.day + arah);
      });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DataLaundry.instance,
      builder: (context, _) {
        final d = DataLaundry.instance;
        final (mulai, akhir) = _rentang;
        final bayar = d.pembayaranAntara(mulai, akhir);
        final masuk = d.orderAntara(mulai, akhir);
        int per(String m) => bayar.where((b) => b.$2.metode == m).fold(0, (a, b) => a + b.$2.jumlah);
        final total = bayar.fold(0, (a, b) => a + b.$2.jumlah);
        final kg = masuk.fold(0.0, (a, o) => a + o.totalKg);
        final belum = d.belumLunas;
        final judulTanggal = _bulanan
            ? bulanTahun(_tanggal)
            : (samaHari(_tanggal, DateTime.now()) ? 'Hari ini · ' : '') + tglPanjang(_tanggal);

        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const KepalaKilap(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Text('Rekap', style: Huruf.judul(32)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
              child: Text(
                  'Uang masuk dan pembayaran.',
                  style: Huruf.isi(13.5, warna: Warna.abu, tinggi: 1.4)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Harian')),
                  ButtonSegment(value: true, label: Text('Bulanan')),
                ],
                selected: {_bulanan},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() => _bulanan = s.first),
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: Warna.hijau,
                  selectedForegroundColor: Colors.white,
                  backgroundColor: Warna.kartu,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Row(
                children: [
                  IconButton(onPressed: () => _geser(-1), icon: const Icon(Icons.chevron_left)),
                  Expanded(
                    child: Text(judulTanggal,
                        textAlign: TextAlign.center,
                        style: Huruf.isi(14.5, tebal: FontWeight.w700)),
                  ),
                  IconButton(onPressed: () => _geser(1), icon: const Icon(Icons.chevron_right)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _mengunduh ? null : () => _unduh(mulai, akhir),
                  icon: _mengunduh
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Warna.hijau),
                        )
                      : Icon(Icons.download_rounded, color: Warna.hijau),
                  label: Text(
                    _bulanan ? 'Download laporan bulan ini (PDF)' : 'Download laporan hari ini (PDF)',
                    style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.hijau),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: BorderSide(color: Warna.hijau, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ),

            // ---------- Uang masuk ----------
            Muncul(
              child: Container(
                margin: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                decoration: gradasiHijau(),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    const Positioned.fill(child: LatarGelembung(jumlah: 8, ukuranDrum: 200)),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Uang masuk', style: Huruf.isi(13.5, warna: const Color(0xFFD3F1F4))),
                          const SizedBox(height: 2),
                          AngkaNaik(total, style: Huruf.judul(40, warna: Colors.white)),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              for (final m in MetodeBayar.semua)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: const Color(0x26FFFFFF),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text('$m ${rupiah(per(m))}',
                                      style: Huruf.isi(12.5, tebal: FontWeight.w600, warna: Colors.white)),
                                ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          _Grafik(_dataGrafik(d)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  Expanded(child: _Angka('Order masuk', '${masuk.length}', Icons.receipt_long_rounded, Warna.biru, Warna.biruMuda)),
                  const SizedBox(width: 12),
                  Expanded(child: _Angka('Kiloan', '${angka(kg)} kg', Icons.scale_rounded, Warna.ungu, Warna.unguMuda)),
                ],
              ),
            ),

            // ---------- Penilaian pelanggan ----------
            _Penilaian(d.order.where((o) => o.sudahDinilai).toList()),

            // ---------- Pembayaran ----------
            _Judul(_bulanan ? 'Pembayaran bulan ini' : 'Pembayaran'),
            if (bayar.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text('Belum ada pembayaran tercatat.',
                    style: Huruf.isi(13.5, warna: Warna.abu)),
              ),
            for (final (o, b) in bayar)
              _BarisKartu(
                judul: '${o.kode} · ${o.nama}',
                sub: '${tglRelatif(b.waktu)} · ${b.metode}${b.kasir.isEmpty ? '' : ' · ${b.kasir}'}',
                kanan: rupiah(b.jumlah),
                onTap: () => _buka(context, o),
              ),

            // ---------- Belum lunas ----------
            Container(
              margin: const EdgeInsets.fromLTRB(20, 22, 20, 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Warna.hijauMuda,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Text('Belum lunas', style: Huruf.isi(15, tebal: FontWeight.w700, warna: Warna.hijau)),
                  const Spacer(),
                  Text('${belum.length} order · ${rupiah(d.totalBelumDibayar)}',
                      style: Huruf.isi(13.5, tebal: FontWeight.w700, warna: Warna.oranye)),
                ],
              ),
            ),
            if (belum.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text('Semua sudah lunas 🎉', style: Huruf.isi(13.5, warna: Warna.abu)),
              ),
            for (final o in belum)
              _BarisKartu(
                judul: '${o.kode} · ${o.nama}',
                sub: '${tglRelatif(o.dibuat)} · '
                    '${o.status == StatusOrder.diambil ? 'sudah diambil' : 'belum diambil'}',
                kanan: rupiah(o.sisa),
                onTap: () => _buka(context, o),
                tombol: o.wa.isEmpty
                    ? null
                    : OutlinedButton(
                        onPressed: () => kirimWa(o.wa, teksTagih(o, d.pengaturan)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Warna.hijau,
                          side: BorderSide(color: Warna.hijau),
                          shape: const StadiumBorder(),
                          visualDensity: VisualDensity.compact,
                        ),
                        child: const Text('Tagih'),
                      ),
              ),
          ],
        );
      },
    );
  }

  /// Batang grafik: 7 hari terakhir (harian) atau tiap hari dalam bulan (bulanan).
  List<(String, int, bool)> _dataGrafik(DataLaundry d) {
    final hasil = <(String, int, bool)>[];
    if (_bulanan) {
      final hariTerakhir = DateTime(_tanggal.year, _tanggal.month + 1, 0).day;
      for (var h = 1; h <= hariTerakhir; h++) {
        final mulai = DateTime(_tanggal.year, _tanggal.month, h);
        final n = d
            .pembayaranAntara(mulai, mulai.add(const Duration(days: 1)))
            .fold(0, (a, b) => a + b.$2.jumlah);
        hasil.add((h % 5 == 1 ? '$h' : '', n, samaHari(mulai, DateTime.now())));
      }
    } else {
      const singkat = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
      for (var i = 6; i >= 0; i--) {
        final mulai = DateTime(_tanggal.year, _tanggal.month, _tanggal.day - i);
        final n = d
            .pembayaranAntara(mulai, mulai.add(const Duration(days: 1)))
            .fold(0, (a, b) => a + b.$2.jumlah);
        hasil.add((singkat[mulai.weekday - 1], n, i == 0));
      }
    }
    return hasil;
  }

  void _buka(BuildContext context, OrderLaundry o) => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => OrderDetailPage(nomor: o.nomor)));
}

class _Angka extends StatelessWidget {
  final String label;
  final String nilai;
  final IconData ikon;
  final Color warna;
  final Color latar;
  const _Angka(this.label, this.nilai, this.ikon, this.warna, this.latar);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Warna.kartu,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Warna.garis),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: latar, borderRadius: BorderRadius.circular(12)),
              child: Icon(ikon, color: warna, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(nilai, style: Huruf.isi(20, tebal: FontWeight.w700)),
                  Text(label, style: Huruf.isi(12.5, warna: Warna.abu)),
                ],
              ),
            ),
          ],
        ),
      );
}

class _Judul extends StatelessWidget {
  final String teks;
  const _Judul(this.teks);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
        child: Text(teks, style: Huruf.isi(16, tebal: FontWeight.w700)),
      );
}

class _BarisKartu extends StatelessWidget {
  final String judul;
  final String sub;
  final String kanan;
  final VoidCallback onTap;
  final Widget? tombol;

  const _BarisKartu({
    required this.judul,
    required this.sub,
    required this.kanan,
    required this.onTap,
    this.tombol,
  });

  @override
  Widget build(BuildContext context) => Kartu(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 8),
        onTap: onTap,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(judul, style: Huruf.isi(14.5, tebal: FontWeight.w700)),
                  Text(sub, style: Huruf.isi(12.5, warna: Warna.abu)),
                ],
              ),
            ),
            Text(kanan, style: Huruf.isi(15, tebal: FontWeight.w700)),
            if (tombol != null) ...[const SizedBox(width: 8), tombol!],
          ],
        ),
      );
}

/// Grafik batang sederhana yang tumbuh dari bawah.
class _Grafik extends StatelessWidget {
  final List<(String, int, bool)> data;
  const _Grafik(this.data);

  @override
  Widget build(BuildContext context) {
    final maks = data.fold(0, (a, b) => b.$2 > a ? b.$2 : a);
    return SizedBox(
      height: 110,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (label, nilai, sorot) in data)
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: data.length > 10 ? 1 : 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: maks == 0 ? 0 : nilai / maks),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOutBack,
                      builder: (context, v, _) => Tooltip(
                        message: rupiah(nilai),
                        child: Container(
                          height: 4 + 76 * (v < 0 ? 0 : v),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            color: sorot ? const Color(0xFFFFD66B) : const Color(0x55FFFFFF),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 16,
                      child: Text(label,
                          maxLines: 1,
                          overflow: TextOverflow.visible,
                          softWrap: false,
                          style: Huruf.isi(10.5,
                              tebal: sorot ? FontWeight.w700 : FontWeight.w400,
                              warna: const Color(0xFFD3F1F4))),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}


/// Rata-rata bintang dari pelanggan + 3 ulasan terbaru.
class _Penilaian extends StatelessWidget {
  final List<OrderLaundry> dinilai;
  const _Penilaian(this.dinilai);

  @override
  Widget build(BuildContext context) {
    if (dinilai.isEmpty) return const SizedBox();
    final rata = dinilai.fold(0, (a, o) => a + o.rating) / dinilai.length;
    final terbaru = [...dinilai]..sort((a, b) =>
        (b.diambilPada ?? b.dibuat).compareTo(a.diambilPada ?? a.dibuat));
    return Muncul(
      urutan: 2,
      child: Kartu(
        margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        padding: const EdgeInsets.all(18),
        warna: Warna.kuningMuda,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(rata.toStringAsFixed(1).replaceAll('.', ','), style: Huruf.judul(40)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Bintang(rata.round(), ukuran: 22),
                      Text('dari ${dinilai.length} penilaian pelanggan',
                          style: Huruf.isi(12.5, warna: Warna.abu)),
                    ],
                  ),
                ),
              ],
            ),
            for (final o in terbaru.where((o) => o.ulasan.isNotEmpty).take(3)) ...[
              Divider(height: 20, color: Warna.garis),
              Row(children: [
                Expanded(child: Text(o.nama, style: Huruf.isi(13.5, tebal: FontWeight.w700))),
                Bintang(o.rating, ukuran: 15),
              ]),
              const SizedBox(height: 2),
              Text('"${o.ulasan}"', style: Huruf.isi(13, warna: Warna.abu, tinggi: 1.4)),
            ],
          ],
        ),
      ),
    );
  }
}

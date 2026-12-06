import 'package:flutter/material.dart';

import '../data/format.dart';
import '../models/order.dart';
import '../pages/chat_page.dart';
import '../services/data_laundry.dart';
import '../services/nota_pdf.dart';
import 'bayar_page.dart';
import '../services/whatsapp.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/animasi.dart';
import '../widgets/ilustrasi.dart';
import '../widgets/kartu_nilai.dart';
import '../widgets/peta_kurir.dart';
import '../widgets/ui_dasar.dart';

// =====================================================================
//  LACAK CUCIAN: penanda tahapan + mesin cuci besar + rincian
// =====================================================================

class LacakPage extends StatelessWidget {
  final String id;
  const LacakPage({super.key, required this.id});

  static const _tahap = [
    (StatusOrder.jemput, Icons.delivery_dining_rounded, 'Dijemput'),
    (StatusOrder.diterima, Icons.inventory_2_rounded, 'Diterima'),
    (StatusOrder.dicuci, Icons.local_laundry_service_rounded, 'Dicuci'),
    (StatusOrder.siap, Icons.dry_cleaning_rounded, 'Siap'),
    (StatusOrder.diantar, Icons.home_rounded, 'Diantar'),
  ];

  static int _posisi(String s) => switch (s) {
        StatusOrder.jemput => 0,
        StatusOrder.diterima => 1,
        StatusOrder.dicuci => 2,
        StatusOrder.siap => 3,
        StatusOrder.diantar => 4,
        StatusOrder.diambil => 5,
        _ => -1,
      };

  static String _teksBesar(OrderLaundry o) => switch (o.status) {
        StatusOrder.jemput => o.kurirNama == null ? 'Menunggu kurir' : 'Kurir menuju rumahmu',
        StatusOrder.diterima => 'Cucian sudah sampai',
        StatusOrder.dicuci => 'Sedang dicuci',
        StatusOrder.siap => o.antarJemput ? 'Siap diantar' : 'Siap diambil',
        StatusOrder.diantar => 'Dalam perjalanan',
        StatusOrder.diambil => 'Selesai, terima kasih!',
        _ => 'Dibatalkan',
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lacak cucian'), actions: const [TombolTema()]),
      body: ListenableBuilder(
        listenable: DataLaundry.instance,
        builder: (context, _) {
          final d = DataLaundry.instance;
          final cari = d.order.where((e) => e.id == id);
          if (cari.isEmpty) return const PesanKosong('Pesanan tidak ditemukan.');
          final o = cari.first;
          final p = d.pengaturan;
          final pos = _posisi(o.status);
          final tahap = o.antarJemput ? _tahap : _tahap.sublist(1, 4);
          final posTampil = o.antarJemput ? pos : pos - 1;

          Widget baris(String kiri, String kanan, {bool tebal = false}) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(kiri, style: Huruf.isi(14, warna: Warna.abu))),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(kanan,
                          textAlign: TextAlign.right,
                          style: Huruf.isi(tebal ? 17 : 14,
                              tebal: tebal ? FontWeight.w700 : FontWeight.w600,
                              warna: tebal ? Warna.hijau : Warna.teks)),
                    ),
                  ],
                ),
              );

          return Batas(
            lebarMaks: 620,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                // ---------- Kode + penanda tahapan ----------
                Muncul(
                  child: Row(children: [
                    Expanded(child: Text(o.kode, style: Huruf.judul(24))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Warna.statusMuda(o.status),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(o.labelStatus,
                          style: Huruf.isi(12.5, tebal: FontWeight.w700, warna: Warna.status(o.status))),
                    ),
                  ]),
                ),
                const SizedBox(height: 16),
                if (o.status != StatusOrder.batal)
                  Muncul(urutan: 1, child: _Penanda(tahap: tahap, posisi: posTampil)),

                // ---------- Posisi kurir (simulasi) ----------
                if (o.kurirNama != null &&
                    (o.status == StatusOrder.jemput || o.status == StatusOrder.diantar)) ...[
                  const SizedBox(height: 22),
                  Muncul(
                    urutan: 2,
                    child: PetaKurir(
                      namaKurir: o.kurirNama!,
                      mengantar: o.status == StatusOrder.diantar,
                    ),
                  ),
                ],

                // ---------- Mesin cuci besar ----------
                const SizedBox(height: 22),
                Muncul(
                  urutan: 2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Warna.hijauMuda, Warna.kartu],
                      ),
                      border: Border.all(color: Warna.garis),
                    ),
                    child: Column(children: [
                      if (o.status == StatusOrder.batal)
                        Icon(Icons.cancel_rounded, size: 110, color: Warna.merah)
                      else
                        MesinCuci(
                          ukuran: 190,
                          berputar: o.status == StatusOrder.dicuci || o.status == StatusOrder.diterima,
                        ),
                      const SizedBox(height: 14),
                      Text(_teksBesar(o), style: Huruf.judul(22)),
                      const SizedBox(height: 4),
                      Text(
                        o.status == StatusOrder.jemput
                            ? 'Jadwal jemput: ${o.jadwalJemput}'
                            : 'Estimasi selesai: ${tglPendek(o.estimasi)}',
                        style: Huruf.isi(13.5, warna: Warna.abu),
                      ),
                      if (o.kurirNama != null &&
                          (o.status == StatusOrder.jemput || o.status == StatusOrder.diantar)) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: Warna.kartu,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: Warna.garis),
                          ),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.two_wheeler_rounded, color: Warna.hijau, size: 18),
                            const SizedBox(width: 6),
                            Text('Kurir: ${o.kurirNama}',
                                style: Huruf.isi(13.5, tebal: FontWeight.w700)),
                          ]),
                        ),
                      ],
                    ]),
                  ),
                ),

                // ---------- Rincian ----------
                const SizedBox(height: 18),
                Muncul(
                  urutan: 3,
                  child: Kartu(
                    margin: EdgeInsets.zero,
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Rincian', style: Huruf.judul(18)),
                        const SizedBox(height: 8),
                        for (final i in o.items)
                          baris('${i.nama} · ${angka(i.jumlah)} ${i.satuan}', rupiah(i.subtotal)),
                        if (o.diskon > 0) baris('Promo ${o.promoKode} (−${o.diskonPersen}%)', '−${rupiah(o.diskon)}'),
                        if (o.ongkir > 0) baris('Antar-jemput', rupiah(o.ongkir)),
                        Divider(height: 20, color: Warna.garis),
                        baris('Total', rupiah(o.total), tebal: true),
                        if (o.dibayar > 0) baris('Sudah dibayar', rupiah(o.dibayar)),
                        if (!o.lunas && o.status != StatusOrder.batal) baris('Sisa', rupiah(o.sisa)),
                        if (o.antarJemput) ...[
                          Divider(height: 20, color: Warna.garis),
                          baris('Alamat', o.alamat),
                          baris('Pembayaran', o.metodeRencana.isEmpty ? '-' : o.metodeRencana),
                        ],
                      ],
                    ),
                  ),
                ),

                // ---------- Bayar online (simulasi) ----------
                if (!o.lunas &&
                    o.sisa > 0 &&
                    [StatusOrder.diterima, StatusOrder.dicuci, StatusOrder.siap, StatusOrder.diantar]
                        .contains(o.status)) ...[
                  const SizedBox(height: 12),
                  Muncul(
                    urutan: 3,
                    child: o.menungguKonfirmasi
                        ? Kartu(
                            margin: EdgeInsets.zero,
                            padding: const EdgeInsets.all(16),
                            warna: Warna.kuningMuda,
                            child: Row(children: [
                              Icon(Icons.hourglass_top_rounded, color: Warna.oranye),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text('Menunggu konfirmasi', style: Huruf.isi(15, tebal: FontWeight.w700)),
                                  Text('${rupiah(o.klaimJumlah)} lewat ${o.klaimMetode}',
                                      style: Huruf.isi(12.5, warna: Warna.abu)),
                                ]),
                              ),
                            ]),
                          )
                        : SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: FilledButton.icon(
                              onPressed: () => Navigator.of(context)
                                  .push(MaterialPageRoute(builder: (_) => BayarPage(order: o))),
                              icon: const Icon(Icons.qr_code_2_rounded),
                              label: Text('Bayar sekarang · ${rupiah(o.sisa)}',
                                  style: Huruf.isi(15.5, tebal: FontWeight.w700, warna: Colors.white)),
                              style: FilledButton.styleFrom(
                                backgroundColor: Warna.oranye,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                            ),
                          ),
                  ),
                ],
                if (!o.lunas && o.status == StatusOrder.jemput && MetodeBayar.kategori(o.metodeRencana) != MetodeBayar.tunai)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text('Kamu bisa bayar online setelah cucian ditimbang.',
                        textAlign: TextAlign.center, style: Huruf.isi(12.5, warna: Warna.abu)),
                  ),

                // ---------- Nota PDF ----------
                const SizedBox(height: 12),
                Muncul(urutan: 3, child: _TombolNota(o)),

                // ---------- Penilaian (setelah selesai) ----------
                if (o.status == StatusOrder.diambil) ...[
                  const SizedBox(height: 16),
                  Muncul(urutan: 4, child: KartuNilai(o)),
                ],

                // ---------- Chat ----------
                const SizedBox(height: 16),
                if (o.status != StatusOrder.batal)
                  Muncul(
                    urutan: 4,
                    child: Kartu(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      warna: Warna.hijauMuda,
                      onTap: () => Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => ChatPage(order: o))),
                      child: Row(children: [
                        CircleAvatar(
                          backgroundColor: Warna.hijau,
                          child: const Icon(Icons.forum_rounded, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Chat dengan laundry', style: Huruf.isi(15, tebal: FontWeight.w700)),
                            Text('Tanya langsung di aplikasi', style: Huruf.isi(12.5, warna: Warna.abu)),
                          ]),
                        ),
                        Icon(Icons.chevron_right_rounded, color: Warna.abu),
                      ]),
                    ),
                  ),

                // ---------- Bantuan ----------
                if (p.waUsaha.isNotEmpty)
                  Muncul(
                    urutan: 4,
                    child: Kartu(
                      margin: EdgeInsets.zero,
                      padding: const EdgeInsets.all(16),
                      onTap: () => kirimWa(
                          p.waUsaha, 'Halo ${p.namaLaundry}, saya mau tanya pesanan ${o.kode}.'),
                      child: Row(children: [
                        CircleAvatar(
                          backgroundColor: Warna.hijauMuda,
                          child: Icon(Icons.support_agent_rounded, color: Warna.hijau),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Butuh bantuan?', style: Huruf.isi(15, tebal: FontWeight.w700)),
                            Text('Chat kami lewat WhatsApp', style: Huruf.isi(12.5, warna: Warna.abu)),
                          ]),
                        ),
                        Icon(Icons.chevron_right_rounded, color: Warna.abu),
                      ]),
                    ),
                  ),
                if (o.status == StatusOrder.jemput) ...[
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () async {
                      if (!await konfirmasi(context, 'Batalkan pesanan?',
                          'Pesanan ${o.kode} akan dibatalkan.',
                          ya: 'Batalkan')) {
                        return;
                      }
                      try {
                        await d.batalkanPesanan(o);
                      } catch (e) {
                        if (context.mounted) tampilkanPesan(context, 'Gagal: $e');
                      }
                    },
                    icon: Icon(Icons.close_rounded, color: Warna.merah),
                    label: Text('Batalkan pesanan',
                        style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.merah)),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TombolNota extends StatefulWidget {
  final OrderLaundry o;
  const _TombolNota(this.o);

  @override
  State<_TombolNota> createState() => _TombolNotaState();
}

class _TombolNotaState extends State<_TombolNota> {
  bool _proses = false;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: _proses
              ? null
              : () async {
                  setState(() => _proses = true);
                  try {
                    await unduhNota(widget.o);
                  } catch (e) {
                    if (context.mounted) tampilkanPesan(context, 'Gagal membuat nota: $e');
                  } finally {
                    if (mounted) setState(() => _proses = false);
                  }
                },
          icon: _proses
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Warna.hijau),
                )
              : Icon(Icons.receipt_long_rounded, color: Warna.hijau),
          label: Text('Download nota (PDF)',
              style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.hijau)),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            side: BorderSide(color: Warna.hijau, width: 1.5),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
      );
}

/// Penanda tahapan mendatar: lingkaran ikon + garis penghubung.
class _Penanda extends StatelessWidget {
  final List<(String, IconData, String)> tahap;
  final int posisi;
  const _Penanda({required this.tahap, required this.posisi});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < tahap.length; i++)
          Expanded(
            child: Column(children: [
              Row(children: [
                Expanded(
                  child: Container(
                    height: 3,
                    color: i == 0 ? Colors.transparent : (i <= posisi ? Warna.hijau : Warna.garis),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < posisi
                        ? Warna.hijau
                        : i == posisi
                            ? Warna.oranye
                            : Warna.abuMuda,
                    boxShadow: i == posisi
                        ? [BoxShadow(color: Warna.oranye.withAlpha(100), blurRadius: 12)]
                        : const [],
                  ),
                  child: Icon(i < posisi ? Icons.check_rounded : tahap[i].$2,
                      size: 19, color: i <= posisi ? Colors.white : Warna.abu),
                ),
                Expanded(
                  child: Container(
                    height: 3,
                    color: i == tahap.length - 1
                        ? Colors.transparent
                        : (i < posisi ? Warna.hijau : Warna.garis),
                  ),
                ),
              ]),
              const SizedBox(height: 6),
              Text(tahap[i].$3,
                  textAlign: TextAlign.center,
                  style: Huruf.isi(11.5,
                      tebal: i == posisi ? FontWeight.w700 : FontWeight.w500,
                      warna: i <= posisi ? Warna.teks : Warna.abu)),
            ]),
          ),
      ],
    );
  }
}

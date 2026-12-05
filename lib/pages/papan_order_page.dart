import 'package:flutter/material.dart';

import '../data/format.dart';
import '../models/order.dart';
import '../services/auth_service.dart';
import '../services/data_laundry.dart';
import '../services/whatsapp.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/animasi.dart';
import '../widgets/hiasan.dart';
import '../widgets/kartu_order.dart';
import '../widgets/logo_kilap.dart';
import '../widgets/ui_dasar.dart';
import 'app_shell.dart';

// =====================================================================
//  PAPAN ORDER (beranda kasir & pemilik)
//  HP: kolom bertumpuk ke bawah. Laptop: kolom berdampingan.
// =====================================================================

class PapanOrderPage extends StatelessWidget {
  const PapanOrderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DataLaundry.instance,
      builder: (context, _) {
        final d = DataLaundry.instance;
        final jemput = d.denganStatus(StatusOrder.jemput);
        final diterima = d.denganStatus(StatusOrder.diterima);
        final dicuci = d.denganStatus(StatusOrder.dicuci);
        final siap = d.denganStatus(StatusOrder.siap);
        final diantar = d.denganStatus(StatusOrder.diantar);
        final lama = d.lamaBelumDiambil;
        final lebar = layarLebar(context);
        final nama = AuthService.instance.akun?.nama.split(' ').first ?? '';

        return ListView(
          padding: const EdgeInsets.only(bottom: 28),
          children: [
            const KepalaKilap(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: Muncul(child: Text('Halo, $nama', style: Huruf.judul(32))),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 16),
              child: Text(tglPanjang(DateTime.now()), style: Huruf.isi(14, warna: Warna.abu)),
            ),

            // ---------- Ringkasan ----------
            Muncul(
              urutan: 1,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: gradasiHijau(),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    const Positioned.fill(child: LatarGelembung(jumlah: 8, ukuranDrum: 220)),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: _Angka('Order aktif', '${d.aktif.length}')),
                              Expanded(child: _Angka('Siap', '${siap.length}')),
                              Expanded(child: _Angka('Dijemput', '${jemput.length}')),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text('Belum dibayar',
                              style: Huruf.isi(13, warna: const Color(0xFFD3F1F4))),
                          AngkaNaik(d.totalBelumDibayar,
                              style: Huruf.judul(30, warna: Colors.white)),
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            onPressed: () => bukaTab(MenuTab.baru),
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Order baru'),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF0E8C9B),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                              textStyle: Huruf.isi(15, tebal: FontWeight.w700),
                              shape: const StadiumBorder(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (lama.isNotEmpty) Muncul(urutan: 2, child: _KartuPengingat(lama)),

            if (!d.siap)
              Padding(
                padding: const EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator(color: Warna.hijau)),
              )
            else if (d.order.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 20),
                child: PesanKosong('Belum ada order.', ikon: Icons.local_laundry_service_outlined),
              )
            else if (lebar)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (jemput.isNotEmpty)
                      Expanded(child: _Kolom(StatusOrder.jemput, 'Dijemput', jemput, rapat: true)),
                    Expanded(child: _Kolom(StatusOrder.diterima, 'Diterima', diterima, rapat: true)),
                    Expanded(child: _Kolom(StatusOrder.dicuci, 'Dicuci', dicuci, rapat: true)),
                    Expanded(child: _Kolom(StatusOrder.siap, 'Siap', siap, rapat: true)),
                    if (diantar.isNotEmpty)
                      Expanded(child: _Kolom(StatusOrder.diantar, 'Diantar', diantar, rapat: true)),
                  ],
                ),
              )
            else ...[
              if (jemput.isNotEmpty) _Kolom(StatusOrder.jemput, 'Menunggu dijemput', jemput),
              _Kolom(StatusOrder.diterima, 'Diterima', diterima),
              _Kolom(StatusOrder.dicuci, 'Dicuci', dicuci),
              _Kolom(StatusOrder.siap, 'Siap ambil / antar', siap),
              if (diantar.isNotEmpty) _Kolom(StatusOrder.diantar, 'Sedang diantar', diantar),
            ],
            if (d.order.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Center(
                  child: TextButton.icon(
                    onPressed: () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => const RiwayatOrderPage())),
                    icon: Icon(Icons.history_rounded, color: Warna.hijau),
                    label: Text('Riwayat order',
                        style: Huruf.isi(14, tebal: FontWeight.w600, warna: Warna.hijau)),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Logo di atas setiap halaman + tombol tema.
class KepalaKilap extends StatelessWidget {
  const KepalaKilap({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.fromLTRB(20, 10, 8, 0),
        child: Row(
          children: [
            LogoKilap(ukuranDaun: 28, ukuranTeks: 22),
            Spacer(),
            TombolTema(),
          ],
        ),
      );
}

class _Angka extends StatelessWidget {
  final String label;
  final String nilai;
  const _Angka(this.label, this.nilai);

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(nilai, style: Huruf.judul(30, warna: Colors.white)),
          Text(label, style: Huruf.isi(12.5, warna: const Color(0xFFD3F1F4))),
        ],
      );
}

class _Kolom extends StatelessWidget {
  final String status;
  final String judul;
  final List<OrderLaundry> list;
  final bool rapat;
  const _Kolom(this.status, this.judul, this.list, {this.rapat = false});

  @override
  Widget build(BuildContext context) {
    final warna = Warna.status(status);
    final samping = rapat ? 6.0 : 20.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(samping, 24, samping, 10),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Flexible(child: Text(judul, style: Huruf.isi(16, tebal: FontWeight.w700))),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                decoration: BoxDecoration(
                    color: Warna.statusMuda(status), borderRadius: BorderRadius.circular(99)),
                child: Text('${list.length}',
                    style: Huruf.isi(12.5, tebal: FontWeight.w700, warna: warna)),
              ),
            ],
          ),
        ),
        if (list.isEmpty)
          Padding(
            padding: EdgeInsets.fromLTRB(samping, 0, samping, 4),
            child: Text('Kosong', style: Huruf.isi(13, warna: Warna.samar)),
          ),
        for (var i = 0; i < list.length; i++)
          Muncul(urutan: i, child: KartuOrder(list[i], rapat: rapat)),
      ],
    );
  }
}

class _KartuPengingat extends StatelessWidget {
  final List<OrderLaundry> lama;
  const _KartuPengingat(this.lama);

  @override
  Widget build(BuildContext context) {
    final p = DataLaundry.instance.pengaturan;
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Warna.kuningMuda,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Warna.emas.withAlpha(120)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Berdenyut(child: Icon(Icons.notifications_active_rounded, color: Warna.oranye, size: 22)),
            const SizedBox(width: 8),
            Expanded(
              child: Text('${lama.length} cucian belum diambil',
                  style: Huruf.isi(15, tebal: FontWeight.w700, warna: Warna.oranye)),
            ),
          ]),
          for (final o in lama)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${o.kode} · ${o.nama}', style: Huruf.isi(14.5, tebal: FontWeight.w700)),
                        Text(
                            'Siap ${tglRelatif(o.siapPada ?? o.estimasi, denganJam: false)}'
                            '${o.rak.isEmpty ? '' : ' · Rak ${o.rak}'}',
                            style: Huruf.isi(12.5, warna: Warna.abu)),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: o.wa.isEmpty ? null : () => kirimWa(o.wa, teksIngatkan(o, p)),
                    icon: const Icon(Icons.chat_rounded, size: 18),
                    label: const Text('Ingatkan'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Warna.hijau,
                      shape: const StadiumBorder(),
                      textStyle: Huruf.isi(13.5, tebal: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Order yang sudah selesai atau dibatalkan.
class RiwayatOrderPage extends StatelessWidget {
  const RiwayatOrderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Riwayat order', style: Huruf.judul(24))),
      body: ListenableBuilder(
        listenable: DataLaundry.instance,
        builder: (context, _) {
          final list = DataLaundry.instance.order.where((o) => !o.aktif).toList()
            ..sort((a, b) => b.dibuat.compareTo(a.dibuat));
          if (list.isEmpty) return const PesanKosong('Belum ada riwayat.');
          return ListView(
            padding: const EdgeInsets.only(top: 10, bottom: 24),
            children: [
              for (var i = 0; i < list.length; i++) Muncul(urutan: i, child: KartuOrder(list[i])),
            ],
          );
        },
      ),
    );
  }
}

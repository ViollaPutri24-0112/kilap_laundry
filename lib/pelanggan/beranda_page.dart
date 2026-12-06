import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/layanan.dart';
import '../services/auth_service.dart';
import '../services/data_laundry.dart';
import '../services/whatsapp.dart';
import '../theme/app_theme.dart';
import '../widgets/animasi.dart';
import '../widgets/hiasan.dart';
import '../widgets/ui_dasar.dart';
import '../widgets/voucher.dart';
import 'kabar_sheet.dart';
import 'pelanggan_shell.dart';
import 'pesanan_saya_page.dart' show KartuPesananku;

// =====================================================================
//  BERANDA PELANGGAN
//  Sapaan + lokasi + cari  ->  banner  ->  Layanan kami  ->  Cara kerja
//  ->  Pesanan aktif
// =====================================================================

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  String _cari = '';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([DataLaundry.instance, AuthService.instance]),
      builder: (context, _) {
        final d = DataLaundry.instance;
        final a = AuthService.instance.akun;
        if (a == null) return const SizedBox();
        final aktif = d.order.where((o) => o.aktif).toList();
        final belumLengkap = a.wa.isEmpty || a.alamat.isEmpty || a.zonaNama.isEmpty;
        final layanan = d.layanan.where((l) => l.nama.toLowerCase().contains(_cari)).toList();

        return ListView(
          padding: const EdgeInsets.only(bottom: 28),
          children: [
            // ---------- Kepala toska ----------
            Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: Tema.instance.gelap
                      ? const [Color(0xFF138E9C), Color(0xFF0A4C55)]
                      : const [Color(0xFF22C1CF), Color(0xFF0E8C9B)],
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  const Positioned.fill(child: LatarGelembung(jumlah: 10, drum: false)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 10, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Muncul(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Selamat datang kembali,',
                                        style: Huruf.isi(13.5, warna: const Color(0xFFD9F3F6))),
                                    Text('Hai, ${a.nama.split(' ').first} 👋',
                                        style: Huruf.judul(28, warna: Colors.white)),
                                  ],
                                ),
                              ),
                            ),
                            if (d.pengaturan.waUsaha.isNotEmpty)
                              IconButton(
                                tooltip: 'Chat WhatsApp laundry',
                                onPressed: () => kirimWa(d.pengaturan.waUsaha,
                                    'Halo ${d.pengaturan.namaLaundry}, saya mau bertanya.'),
                                icon: const Icon(Icons.chat_rounded, color: Colors.white),
                              ),
                            const TombolTema(warna: Colors.white),
                            IconButton(
                              tooltip: 'Pemberitahuan',
                              onPressed: () => bukaKabar(context),
                              icon: Badge(
                                isLabelVisible: d.belumDibaca > 0,
                                label: Text('${d.belumDibaca}'),
                                backgroundColor: Warna.oranye,
                                child: const Icon(Icons.notifications_none_rounded, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: () => bukaTabPelanggan(TabPelanggan.akun),
                          child: Row(
                            children: [
                              const Icon(Icons.location_on_rounded, color: Color(0xFFFFD66B), size: 18),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  a.alamat.isEmpty ? 'Atur alamat penjemputan' : a.alamat,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Huruf.isi(13, tebal: FontWeight.w600, warna: Colors.white),
                                ),
                              ),
                              const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 18),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: TextField(
                            onChanged: (v) => setState(() => _cari = v.toLowerCase()),
                            style: Huruf.isi(15, warna: const Color(0xFF14303B)),
                            decoration: InputDecoration(
                              hintText: 'Cari layanan laundry...',
                              hintStyle: Huruf.isi(14.5, warna: const Color(0xFF8AA3AC)),
                              prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF0E8C9B)),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(vertical: 14),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ---------- Banner ----------
            const Muncul(urutan: 1, child: _Banner()),

            // ---------- Voucher ----------
            if (d.pengaturan.daftarPromo.isNotEmpty) ...[
              const _Judul('Voucher untukmu 🎟️'),
              SizedBox(
                height: 108,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    for (final (i, v) in d.pengaturan.daftarPromo.indexed)
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Muncul(
                          urutan: i + 1,
                          child: KartuVoucher(
                            promo: v,
                            onPakai: () {
                              voucherDipilih.value = v.kode;
                              bukaTabPelanggan(TabPelanggan.pesan);
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],

            if (belumLengkap)
              Muncul(
                urutan: 2,
                child: Kartu(
                  margin: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  warna: Warna.kuningMuda,
                  onTap: () => bukaTabPelanggan(TabPelanggan.akun),
                  child: Row(children: [
                    Icon(Icons.info_outline_rounded, color: Warna.oranye),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text('Lengkapi WhatsApp & alamat untuk antar-jemput.',
                          style: Huruf.isi(13.5, tinggi: 1.4)),
                    ),
                    Icon(Icons.chevron_right_rounded, color: Warna.abu),
                  ]),
                ),
              ),

            // ---------- Layanan kami ----------
            _Judul('Layanan kami', aksi: 'Pesan', onAksi: () => bukaTabPelanggan(TabPelanggan.pesan)),
            if (layanan.isEmpty)
              const PesanKosong('Layanan tidak ditemukan.')
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: LayoutBuilder(builder: (context, k) {
                  final kolom = k.maxWidth >= 640 ? 4 : 2;
                  final lebar = (k.maxWidth - 12 * (kolom - 1)) / kolom;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final (i, l) in layanan.indexed)
                        SizedBox(width: lebar, child: Muncul(urutan: i + 2, child: _KartuLayanan(l))),
                    ],
                  );
                }),
              ),

            // ---------- Cara kerja ----------
            const _Judul('Cara kerja'),
            const Muncul(urutan: 3, child: _CaraKerja()),

            // ---------- Pesanan aktif ----------
            if (aktif.isNotEmpty) ...[
              _Judul('Pesanan aktif',
                  aksi: 'Semua', onAksi: () => bukaTabPelanggan(TabPelanggan.pesanan)),
              for (final (i, o) in aktif.take(3).indexed) Muncul(urutan: i, child: KartuPesananku(o)),
            ],
          ],
        );
      },
    );
  }
}

class _Judul extends StatelessWidget {
  final String teks;
  final String? aksi;
  final VoidCallback? onAksi;
  const _Judul(this.teks, {this.aksi, this.onAksi});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 26, 12, 12),
        child: Row(
          children: [
            Expanded(child: Text(teks, style: Huruf.judul(21))),
            if (aksi != null)
              TextButton(
                onPressed: onAksi,
                child: Text('$aksi →', style: Huruf.isi(13.5, tebal: FontWeight.w700, warna: Warna.hijau)),
              ),
          ],
        ),
      );
}

class _KartuLayanan extends StatelessWidget {
  final Layanan l;
  const _KartuLayanan(this.l);

  @override
  Widget build(BuildContext context) => Kartu(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.all(14),
        onTap: () => bukaTabPelanggan(TabPelanggan.pesan, layanan: l.id),
        child: Row(
          children: [
            GambarLayanan(l, ukuran: 46),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.nama,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Huruf.isi(14, tebal: FontWeight.w700, tinggi: 1.2)),
                  const SizedBox(height: 2),
                  Text('${rupiah(l.harga)}/${l.satuan}',
                      style: Huruf.isi(12.5, tebal: FontWeight.w600, warna: Warna.hijau)),
                ],
              ),
            ),
          ],
        ),
      );
}

/// Banner "Bersih & Wangi" dengan foto keranjang mengambang & gelembung.
class _Banner extends StatefulWidget {
  const _Banner();

  @override
  State<_Banner> createState() => _BannerState();
}

class _BannerState extends State<_Banner> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(colors: [Warna.bannerA, Warna.bannerB]),
        border: Border.all(color: Warna.garis),
      ),
      child: LayoutBuilder(
        builder: (context, k) {
          // Tinggi tetap & foto dibatasi, supaya di laptop tidak membesar.
          final lebar = k.maxWidth >= 700;
          final lebarFoto = math.min(k.maxWidth * 0.42, 300.0);
          return SizedBox(
            height: lebar ? 200 : 190,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(lebar ? 32 : 20, 16, 8, 16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bersih & Wangi', style: Huruf.judul(lebar ? 26 : 21)),
                        Text('Diantar ke Rumahmu',
                            style: Huruf.judul(lebar ? 26 : 21, warna: Warna.hijau)),
                        const SizedBox(height: 6),
                        Text('Pilih jadwal, kurir kami datang.',
                            maxLines: 2,
                            style: Huruf.isi(13, warna: Warna.abu, tinggi: 1.4)),
                        const SizedBox(height: 14),
                        Berdenyut(
                          child: FilledButton(
                            onPressed: () => bukaTabPelanggan(TabPelanggan.pesan),
                            style: FilledButton.styleFrom(
                              backgroundColor: Warna.hijau,
                              shape: const StadiumBorder(),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                              textStyle: Huruf.isi(14, tebal: FontWeight.w700),
                            ),
                            child: const Text('Pesan Sekarang'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: lebarFoto,
                  child: AnimatedBuilder(
                    animation: _c,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(0, math.sin(_c.value * 2 * math.pi) * 4),
                      child: child,
                    ),
                    child: Transform.scale(
                      scale: 1.08,
                      child: Image.asset('assets/images/basket.jpg', fit: BoxFit.cover),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// 4 langkah cara kerja, langkah aktif menyala bergantian.
class _CaraKerja extends StatefulWidget {
  const _CaraKerja();

  @override
  State<_CaraKerja> createState() => _CaraKerjaState();
}

class _CaraKerjaState extends State<_CaraKerja> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();

  static const _langkah = [
    (Icons.event_available_rounded, 'Jadwalkan', 'Pilih waktu'),
    (Icons.delivery_dining_rounded, 'Kami jemput', 'Di depan pintu'),
    (Icons.local_laundry_service_rounded, 'Dicuci', 'Bersih & wangi'),
    (Icons.home_rounded, 'Kami antar', 'Rapi ke rumah'),
  ];

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final nyala = (_c.value * _langkah.length).floor() % _langkah.length;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
          decoration: BoxDecoration(
            color: Warna.kartu,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Warna.garis),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < _langkah.length; i++)
                Expanded(
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == nyala ? Warna.hijau : Warna.hijauMuda,
                          boxShadow: i == nyala
                              ? [BoxShadow(color: Warna.hijau.withAlpha(90), blurRadius: 16)]
                              : const [],
                        ),
                        child: Icon(_langkah[i].$1,
                            color: i == nyala ? Colors.white : Warna.hijau, size: 26),
                      ),
                      const SizedBox(height: 8),
                      Text('${i + 1}. ${_langkah[i].$2}',
                          textAlign: TextAlign.center,
                          style: Huruf.isi(12.5, tebal: FontWeight.w700)),
                      Text(_langkah[i].$3,
                          textAlign: TextAlign.center,
                          style: Huruf.isi(11, warna: Warna.abu)),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

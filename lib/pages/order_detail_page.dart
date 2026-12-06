import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/format.dart';
import '../models/layanan.dart';
import '../models/order.dart';
import '../services/auth_service.dart';
import '../services/data_laundry.dart';
import '../services/whatsapp.dart';
import '../theme/app_theme.dart';
import '../widgets/kartu_nilai.dart' show Bintang;
import 'chat_page.dart';
import '../widgets/kartu_order.dart' show LabelBayar;
import '../widgets/ui_dasar.dart';
import 'order_baru_page.dart' show PilihMetode, Penghitung;

// =====================================================================
//  DETAIL ORDER: ubah status, catat pembayaran, kirim WhatsApp
// =====================================================================

class OrderDetailPage extends StatelessWidget {
  final int nomor;
  const OrderDetailPage({super.key, required this.nomor});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DataLaundry.instance,
      builder: (context, _) {
        final d = DataLaundry.instance;
        final o = d.cari(nomor);
        if (o == null) {
          return Scaffold(
            appBar: AppBar(backgroundColor: Warna.krem),
            body: const PesanKosong('Order tidak ditemukan.'),
          );
        }
        final p = d.pengaturan;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Warna.krem,
            title: Text('Order ${o.kode}', style: Huruf.judul(24)),
            actions: [
              if (o.uidPelanggan.isNotEmpty)
                IconButton(
                  tooltip: 'Chat pelanggan',
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => ChatPage(order: o))),
                  icon: Icon(Icons.forum_outlined, color: Warna.hijau),
                ),
              PopupMenuButton<String>(
                onSelected: (v) => _menu(context, o, v),
                itemBuilder: (_) => [
                  if (o.aktif) const PopupMenuItem(value: 'batal', child: Text('Batalkan order')),
                  if (o.pembayaran.isNotEmpty)
                    const PopupMenuItem(value: 'hapusBayar', child: Text('Hapus pembayaran terakhir')),
                  if (AuthService.instance.akun?.pemilik ?? false)
                    const PopupMenuItem(value: 'hapus', child: Text('Hapus order')),
                ],
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
            children: [
              // ---------- Klaim bayar online dari pelanggan ----------
              if (o.menungguKonfirmasi) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Warna.kuningMuda,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Warna.oranye.withAlpha(120)),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Icon(Icons.payments_rounded, color: Warna.oranye),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('Pelanggan sudah bayar', style: Huruf.isi(15.5, tebal: FontWeight.w700)),
                      ),
                    ]),
                    const SizedBox(height: 4),
                    Text('${rupiah(o.klaimJumlah)} lewat ${o.klaimMetode} (simulasi). Cek lalu konfirmasi.',
                        style: Huruf.isi(13.5, warna: Warna.abu, tinggi: 1.4)),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            await DataLaundry.instance.tolakKlaim(o);
                            if (context.mounted) tampilkanPesan(context, 'Pembayaran ditolak');
                          },
                          style: OutlinedButton.styleFrom(side: BorderSide(color: Warna.merah)),
                          child: Text('Tolak', style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.merah)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          onPressed: () async {
                            await DataLaundry.instance.terimaKlaim(o);
                            if (context.mounted) tampilkanPesan(context, 'Pembayaran dikonfirmasi ✓');
                          },
                          style: FilledButton.styleFrom(backgroundColor: Warna.hijau),
                          child: Text('Konfirmasi', style: Huruf.isi(14, tebal: FontWeight.w700, warna: Colors.white)),
                        ),
                      ),
                    ]),
                  ]),
                ),
                const SizedBox(height: 16),
              ],

              // ---------- Status ----------
              TahapanOrder(o),
              const SizedBox(height: 16),

              // ---------- Pelanggan ----------
              _Kotak(children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Warna.hijau,
                      child: Text(o.nama.isEmpty ? '?' : o.nama[0].toUpperCase(),
                          style: Huruf.isi(16, tebal: FontWeight.w700, warna: Colors.white)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(o.nama, style: Huruf.isi(17, tebal: FontWeight.w700)),
                          Text(o.wa.isEmpty ? 'Tanpa nomor WA' : o.wa,
                              style: Huruf.isi(13.5, warna: Warna.abu)),
                        ],
                      ),
                    ),
                    if (o.wa.isNotEmpty)
                      IconButton.filledTonal(
                        onPressed: () => kirimWa(o.wa, 'Halo ${o.nama} 👋'),
                        icon: Icon(Icons.chat_outlined, color: Warna.hijau),
                      ),
                  ],
                ),
                Divider(height: 24, color: Warna.garis),
                _Baris('Masuk', tglPendek(o.dibuat)),
                if (o.antarJemput) ...[
                  _Baris('Antar-jemput', o.alamat.isEmpty ? '-' : o.alamat),
                  _Baris('Zona', o.zonaNama),
                  _Baris('Jadwal jemput', o.jadwalJemput),
                  if (o.metodeRencana.isNotEmpty) _Baris('Rencana bayar', o.metodeRencana),
                  _Baris('Kurir', o.kurirNama ?? 'Belum ada'),
                ],
                _Baris('Estimasi selesai', tglPendek(o.estimasi)),
                if (o.siapPada != null) _Baris('Siap', tglPendek(o.siapPada!)),
                if (o.rak.isNotEmpty) _Baris('Rak', o.rak),
                if (o.diambilPada != null) _Baris('Diambil', tglPendek(o.diambilPada!)),
                if (o.sudahDinilai) ...[
                  Divider(height: 24, color: Warna.garis),
                  Row(children: [
                    Text('Penilaian', style: Huruf.isi(14, warna: Warna.abu)),
                    const Spacer(),
                    Bintang(o.rating, ukuran: 20),
                  ]),
                  if (o.ulasan.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text('"${o.ulasan}"', style: Huruf.isi(13.5, tinggi: 1.4)),
                    ),
                ],
              ]),
              const SizedBox(height: 12),

              // ---------- Rincian ----------
              _Kotak(children: [
                Text('Rincian', style: Huruf.isi(15, tebal: FontWeight.w700)),
                const SizedBox(height: 8),
                for (final i in o.items)
                  _Baris('${i.nama} ${angka(i.jumlah)} ${i.satuan} × ${rupiah(i.harga)}',
                      rupiah(i.subtotal)),
                if (o.diskon > 0) _Baris('Promo ${o.promoKode} (−${o.diskonPersen}%)', '−${rupiah(o.diskon)}'),
                if (o.ongkir > 0) _Baris('Ongkir antar-jemput', rupiah(o.ongkir)),
                if (o.aktif && o.status != StatusOrder.siap && o.status != StatusOrder.diantar)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => ubahRincianSheet(context, o),
                      icon: Icon(Icons.scale_outlined, size: 18, color: Warna.hijau),
                      label: Text(
                          o.status == StatusOrder.jemput || o.status == StatusOrder.diterima
                              ? 'Timbang ulang / ubah rincian'
                              : 'Ubah rincian',
                          style: Huruf.isi(13.5, tebal: FontWeight.w600, warna: Warna.hijau)),
                    ),
                  ),
                if (o.ringkasanIsi.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text('Isi: ${o.ringkasanIsi}', style: Huruf.isi(13.5, warna: Warna.abu)),
                ],
                if (o.catatan.isNotEmpty)
                  Text('Catatan: ${o.catatan}', style: Huruf.isi(13.5, warna: Warna.abu)),
                Divider(height: 22, color: Warna.garis),
                Row(
                  children: [
                    Text('Total', style: Huruf.isi(15, tebal: FontWeight.w700)),
                    const SizedBox(width: 8),
                    LabelBayar(o),
                    const Spacer(),
                    Text(rupiah(o.total),
                        style: Huruf.isi(20, tebal: FontWeight.w700, warna: Warna.hijau)),
                  ],
                ),
              ]),
              const SizedBox(height: 12),

              // ---------- Pembayaran ----------
              _Kotak(children: [
                Text('Pembayaran', style: Huruf.isi(15, tebal: FontWeight.w700)),
                const SizedBox(height: 8),
                if (o.pembayaran.isEmpty)
                  Text('Belum ada pembayaran.', style: Huruf.isi(13.5, warna: Warna.abu)),
                for (final b in o.pembayaran)
                  _Baris('${tglRelatif(b.waktu)} · ${b.metode}${b.kasir.isEmpty ? '' : ' · ${b.kasir}'}',
                      rupiah(b.jumlah)),
                if (!o.lunas) ...[
                  Divider(height: 20, color: Warna.garis),
                  _Baris('Sisa tagihan', rupiah(o.sisa), tebal: true),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TombolKecil(
                          ikon: Icons.payments_outlined,
                          teks: 'Catat bayar',
                          penuh: true,
                          onPressed: () => catatBayarSheet(context, o),
                        ),
                      ),
                      if (o.wa.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: TombolKecil(
                            ikon: Icons.chat_outlined,
                            teks: 'Tagih',
                            onPressed: () => kirimWa(o.wa, teksTagih(o, p)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ]),
              const SizedBox(height: 18),

              // ---------- Aksi ----------
              ..._aksi(context, o),
              if (o.wa.isNotEmpty) ...[
                const SizedBox(height: 8),
                TombolKecil(
                  ikon: Icons.receipt_outlined,
                  teks: 'Kirim ulang nota',
                  onPressed: () => kirimWa(o.wa, teksNota(o, p)),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  List<Widget> _aksi(BuildContext context, OrderLaundry o) {
    final d = DataLaundry.instance;
    final p = d.pengaturan;
    switch (o.status) {
      case StatusOrder.jemput:
        return [
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: Warna.kuningMuda,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              o.kurirNama == null
                  ? 'Menunggu kurir mengambil tugas jemput.'
                  : 'Sedang dijemput oleh ${o.kurirNama}.',
              style: Huruf.isi(13.5),
            ),
          ),
          TombolUtama(
            teks: 'Cucian sudah diterima di laundry',
            ikonDepan: Icons.move_to_inbox_outlined,
            panah: false,
            onPressed: () => d.ubahStatus(o, StatusOrder.diterima),
          ),
        ];
      case StatusOrder.diantar:
        return [
          TombolUtama(
            teks: 'Sudah sampai ke pelanggan',
            ikonDepan: Icons.task_alt,
            panah: false,
            onPressed: () async {
              if (!o.lunas) {
                final lunasi = await konfirmasi(context, 'Belum lunas',
                    'Masih ada sisa ${rupiah(o.sisa)}. Catat pelunasan dulu?',
                    ya: 'Catat pelunasan');
                if (!context.mounted) return;
                if (lunasi) {
                  final ok = await catatBayarSheet(context, o);
                  if (ok != true) return;
                }
              }
              await d.ubahStatus(o, StatusOrder.diambil);
              if (context.mounted) tampilkanPesan(context, 'Order ${o.kode} selesai ✓');
            },
          ),
        ];
      case StatusOrder.diterima:
        return [
          TombolUtama(
            teks: 'Mulai dicuci',
            ikonDepan: Icons.local_laundry_service,
            panah: false,
            onPressed: () => d.ubahStatus(o, StatusOrder.dicuci),
          ),
        ];
      case StatusOrder.dicuci:
        return [
          TombolUtama(
            teks: o.antarJemput ? 'Tandai siap diantar' : 'Tandai siap diambil',
            ikonDepan: Icons.inventory_2_outlined,
            panah: false,
            onPressed: () async {
              final rak = await _tanyaRak(context);
              if (rak == null) return;
              await d.ubahStatus(o, StatusOrder.siap, rak: rak);
              if (!context.mounted || o.wa.isEmpty) return;
              if (await konfirmasi(context, 'Kabari pelanggan?',
                  o.antarJemput
                      ? 'Kirim pesan WhatsApp ke ${o.nama} bahwa cuciannya akan segera diantar.'
                      : 'Kirim pesan WhatsApp ke ${o.nama} bahwa cuciannya siap diambil.',
                  ya: 'Kirim')) {
                kirimWa(o.wa, teksSiap(o, p));
              }
            },
          ),
        ];
      case StatusOrder.siap:
        return [
          if (o.antarJemput)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Warna.kuningMuda,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                o.kurirNama == null
                    ? 'Menunggu kurir mengambil tugas antar.'
                    : 'Akan diantar oleh ${o.kurirNama}.',
                style: Huruf.isi(13.5),
              ),
            ),
          TombolUtama(
            teks: 'Sudah diambil pelanggan',
            ikonDepan: Icons.task_alt,
            panah: false,
            onPressed: () async {
              if (!o.lunas) {
                final lunasi = await konfirmasi(
                  context,
                  'Belum lunas',
                  'Masih ada sisa ${rupiah(o.sisa)}. Catat pelunasan dulu?',
                  ya: 'Catat pelunasan',
                );
                if (!context.mounted) return;
                if (lunasi) {
                  final ok = await catatBayarSheet(context, o);
                  if (ok != true) return;
                }
              }
              await d.ubahStatus(o, StatusOrder.diambil);
              if (context.mounted) tampilkanPesan(context, 'Order ${o.kode} selesai ✓');
            },
          ),
          if (o.wa.isNotEmpty) ...[
            const SizedBox(height: 8),
            TombolKecil(
              ikon: Icons.notifications_active_outlined,
              teks: 'Kabari / ingatkan untuk diambil',
              onPressed: () => kirimWa(o.wa, teksSiap(o, p)),
            ),
          ],
        ];
    }
    return [];
  }

  Future<String?> _tanyaRak(BuildContext context) {
    final c = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Warna.kartu,
        title: Text('Simpan di rak mana?', style: Huruf.judul(22)),
        content: TextField(
          controller: c,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(hintText: 'Contoh: A1 (boleh dikosongkan)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Warna.hijau),
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: const Text('Siap diambil'),
          ),
        ],
      ),
    );
  }

  Future<void> _menu(BuildContext context, OrderLaundry o, String v) async {
    final d = DataLaundry.instance;
    switch (v) {
      case 'batal':
        final batal = await konfirmasi(
            context, 'Batalkan order?', '${o.kode} akan dipindah ke riwayat.',
            ya: 'Batalkan');
        if (batal) await d.ubahStatus(o, StatusOrder.batal);
      case 'hapusBayar':
        final hapusBayar = await konfirmasi(context, 'Hapus pembayaran?',
            'Pembayaran terakhir ${rupiah(o.pembayaran.last.jumlah)} akan dihapus.',
            ya: 'Hapus');
        if (hapusBayar) await d.hapusBayarTerakhir(o);
      case 'hapus':
        final hapus = await konfirmasi(context, 'Hapus order?',
            '${o.kode} dan pembayarannya akan hilang dari rekap. Tidak bisa dikembalikan.',
            ya: 'Hapus');
        if (!hapus) return;
        await d.hapusOrder(o);
        if (context.mounted) Navigator.pop(context);
    }
  }
}

/// Lembar catat pembayaran. Mengembalikan true kalau tersimpan.
Future<bool?> catatBayarSheet(BuildContext context, OrderLaundry o) {
  final jumlah = TextEditingController(text: '${o.sisa}');
  var metode = MetodeBayar.tunai;
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLokal) => Padding(
        padding: EdgeInsets.fromLTRB(20, 24, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Catat pembayaran', style: Huruf.judul(24)),
            Text('${o.kode} · ${o.nama} · sisa ${rupiah(o.sisa)}',
                style: Huruf.isi(13.5, warna: Warna.abu)),
            const SizedBox(height: 14),
            TextField(
              controller: jumlah,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: Huruf.isi(20, tebal: FontWeight.w700),
              decoration: InputDecoration(
                prefixText: 'Rp ',
                filled: true,
                fillColor: Warna.krem,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            PilihMetode(nilai: metode, onPilih: (m) => setLokal(() => metode = m)),
            const SizedBox(height: 18),
            TombolUtama(
              teks: 'Simpan pembayaran',
              panah: false,
              onPressed: () async {
                final n = int.tryParse(jumlah.text) ?? 0;
                if (n <= 0) {
                  tampilkanPesan(context, 'Isi nominal pembayaran');
                  return;
                }
                await DataLaundry.instance.catatBayar(o, n, metode);
                if (ctx.mounted) Navigator.pop(ctx, true);
              },
            ),
          ],
        ),
      ),
    ),
  );
}

/// Garis tahapan status order (dipakai juga di aplikasi pelanggan).
class TahapanOrder extends StatelessWidget {
  final OrderLaundry order;
  const TahapanOrder(this.order, {super.key});

  @override
  Widget build(BuildContext context) {
    final status = order.status;
    if (status == StatusOrder.batal) {
      return Row(children: [
        Icon(Icons.cancel, color: Warna.merah),
        const SizedBox(width: 8),
        Text('Order dibatalkan', style: Huruf.isi(15, tebal: FontWeight.w600, warna: Warna.merah)),
      ]);
    }
    final (urutan, label) = order.antarJemput
        ? (
            [StatusOrder.jemput, StatusOrder.diterima, StatusOrder.dicuci, StatusOrder.siap,
              StatusOrder.diantar, StatusOrder.diambil],
            ['Jemput', 'Diterima', 'Dicuci', 'Siap', 'Diantar', 'Selesai'],
          )
        : (
            [StatusOrder.diterima, StatusOrder.dicuci, StatusOrder.siap, StatusOrder.diambil],
            ['Diterima', 'Dicuci', 'Siap', 'Diambil'],
          );
    final posisi = urutan.indexOf(status);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < urutan.length; i++) ...[
          if (i > 0)
            Expanded(
              child: Container(
                height: 3,
                margin: const EdgeInsets.only(top: 13),
                color: i <= posisi ? Warna.hijau : Warna.garis,
              ),
            ),
          Column(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: i <= posisi ? Warna.hijau : Warna.garis,
                child: Icon(i < posisi ? Icons.check : Icons.circle,
                    size: i < posisi ? 16 : 8, color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(label[i],
                  style: Huruf.isi(11,
                      tebal: i == posisi ? FontWeight.w700 : FontWeight.w400,
                      warna: i <= posisi ? Warna.hijau : Warna.abu)),
            ],
          ),
        ],
      ],
    );
  }
}

/// Timbang ulang: ubah berat / jumlah layanan di order.
Future<void> ubahRincianSheet(BuildContext context, OrderLaundry o) {
  final d = DataLaundry.instance;
  final jumlah = <String, double>{for (final i in o.items) i.layananId: i.jumlah};
  final kolom = <String, TextEditingController>{
    for (final l in d.layanan)
      if (l.kiloan)
        l.id: TextEditingController(text: jumlah[l.id] == null ? '' : angka(jumlah[l.id]!)),
  };
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLokal) {
        int total = 0;
        for (final l in d.layanan) {
          total += (l.harga * (jumlah[l.id] ?? 0)).round();
        }
        Widget baris(Layanan l) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.nama, style: Huruf.isi(14.5, tebal: FontWeight.w700)),
                        Text('${rupiah(l.harga)}/${l.satuan}',
                            style: Huruf.isi(12.5, warna: Warna.abu)),
                      ],
                    ),
                  ),
                  if (l.kiloan)
                    SizedBox(
                      width: 96,
                      child: TextField(
                        controller: kolom[l.id],
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                        textAlign: TextAlign.right,
                        onChanged: (v) => setLokal(
                            () => jumlah[l.id] = double.tryParse(v.replaceAll(',', '.')) ?? 0),
                        decoration: const InputDecoration(
                            isDense: true, suffixText: 'kg', border: OutlineInputBorder()),
                      ),
                    )
                  else
                    Penghitung(
                      nilai: (jumlah[l.id] ?? 0).toInt(),
                      satuan: l.satuan,
                      onUbah: (v) => setLokal(() => jumlah[l.id] = v.toDouble()),
                    ),
                ],
              ),
            );
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 24, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Timbang & rincian', style: Huruf.judul(24)),
                Text('${o.kode} · ${o.nama}', style: Huruf.isi(13.5, warna: Warna.abu)),
                const SizedBox(height: 14),
                for (final l in d.layanan) baris(l),
                Divider(height: 20, color: Warna.garis),
                Row(children: [
                  Text('Total layanan', style: Huruf.isi(15, tebal: FontWeight.w600)),
                  const Spacer(),
                  Text(rupiah(total),
                      style: Huruf.isi(19, tebal: FontWeight.w700, warna: Warna.hijau)),
                ]),
                if (o.ongkir > 0)
                  Text('+ ongkir ${rupiah(o.ongkir)}', style: Huruf.isi(13, warna: Warna.abu)),
                const SizedBox(height: 14),
                TombolUtama(
                  teks: 'Simpan rincian',
                  panah: false,
                  onPressed: () {
                    final items = [
                      for (final l in d.layanan)
                        if ((jumlah[l.id] ?? 0) > 0)
                          ItemOrder(
                            layananId: l.id,
                            nama: l.nama,
                            harga: l.harga,
                            satuan: l.satuan,
                            jumlah: jumlah[l.id]!,
                          ),
                    ];
                    if (items.isEmpty) {
                      tampilkanPesan(context, 'Isi minimal satu layanan');
                      return;
                    }
                    d.ubahRincian(o, items);
                    Navigator.pop(ctx);
                    tampilkanPesan(context, 'Rincian ${o.kode} diperbarui');
                  },
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _Kotak extends StatelessWidget {
  final List<Widget> children;
  const _Kotak({required this.children});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Warna.kartu,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Warna.garis),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );
}

class _Baris extends StatelessWidget {
  final String kiri;
  final String kanan;
  final bool tebal;
  const _Baris(this.kiri, this.kanan, {this.tebal = false});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
                child: Text(kiri,
                    style: Huruf.isi(14,
                        warna: tebal ? Warna.teks : Warna.abu,
                        tebal: tebal ? FontWeight.w700 : FontWeight.w400))),
            const SizedBox(width: 10),
            Text(kanan,
                style: Huruf.isi(14,
                    tebal: tebal ? FontWeight.w700 : FontWeight.w600,
                    warna: tebal ? Warna.merah : Warna.teks)),
          ],
        ),
      );
}

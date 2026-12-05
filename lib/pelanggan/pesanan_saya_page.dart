import 'package:flutter/material.dart';

import '../data/format.dart';
import '../models/order.dart';
import '../services/data_laundry.dart';
import '../theme/app_theme.dart';
import '../widgets/kartu_order.dart' show LabelBayar;
import '../widgets/animasi.dart';
import '../widgets/logo_kilap.dart';
import '../widgets/ui_dasar.dart';
import 'lacak_page.dart';

// =====================================================================
//  PESANAN SAYA (pelanggan): daftar order & lacak cucian
// =====================================================================

class PesananSayaPage extends StatelessWidget {
  const PesananSayaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DataLaundry.instance,
      builder: (context, _) {
        final semua = DataLaundry.instance.order;
        final aktif = semua.where((o) => o.aktif).toList();
        final riwayat = semua.where((o) => !o.aktif).toList();
        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(children: [LogoKilap(ukuranDaun: 28, ukuranTeks: 22), Spacer(), TombolTema()]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
              child: Text('Pesanan saya', style: Huruf.judul(32)),
            ),
            if (!DataLaundry.instance.siap)
              Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator(color: Warna.hijau)),
              )
            else if (semua.isEmpty)
              const PesanKosong('Belum ada pesanan.',
                  ikon: Icons.local_laundry_service_outlined)
            else ...[
              _Judul('Sedang berjalan (${aktif.length})'),
              if (aktif.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text('Tidak ada.', style: Huruf.isi(13.5, warna: Warna.abu)),
                ),
              for (final (i, o) in aktif.indexed) Muncul(urutan: i, child: KartuPesananku(o)),
              if (riwayat.isNotEmpty) ...[
                _Judul('Riwayat (${riwayat.length})'),
                for (final (i, o) in riwayat.indexed) Muncul(urutan: i, child: KartuPesananku(o)),
              ],
            ],
          ],
        );
      },
    );
  }
}

class _Judul extends StatelessWidget {
  final String teks;
  const _Judul(this.teks);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
        child: Text(teks, style: Huruf.isi(16, tebal: FontWeight.w700)),
      );
}

/// Kartu pesanan milik pelanggan.
class KartuPesananku extends StatelessWidget {
  final OrderLaundry order;
  const KartuPesananku(this.order, {super.key});

  @override
  Widget build(BuildContext context) {
    final o = order;
    return Kartu(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      padding: const EdgeInsets.all(14),
      onTap: () => lacakSheet(context, o.id),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset('assets/images/order.jpg', width: 56, height: 56, fit: BoxFit.cover),
              ),
              Positioned(
                right: -4,
                bottom: -4,
                child: CircleAvatar(
                  radius: 12,
                  backgroundColor: Warna.status(o.status),
                  child: Icon(
                    o.status == StatusOrder.jemput || o.status == StatusOrder.diantar
                        ? Icons.delivery_dining_rounded
                        : o.aktif
                            ? Icons.local_laundry_service_rounded
                            : (o.status == StatusOrder.batal ? Icons.close_rounded : Icons.check_rounded),
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${o.kode} · ${o.ringkasanLayanan}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Huruf.isi(14.5, tebal: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(o.labelStatus,
                    style: Huruf.isi(13,
                        tebal: FontWeight.w600,
                        warna: o.status == StatusOrder.batal ? Warna.merah : Warna.hijau)),
                Text(tglRelatif(o.dibuat), style: Huruf.isi(12, warna: Warna.abu)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(rupiah(o.total), style: Huruf.isi(15, tebal: FontWeight.w700)),
              const SizedBox(height: 4),
              LabelBayar(o),
            ],
          ),
        ],
      ),
    );
  }
}

/// Buka halaman lacak cucian (selalu mengikuti data terbaru).
void lacakSheet(BuildContext context, String id) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => LacakPage(id: id)));
}

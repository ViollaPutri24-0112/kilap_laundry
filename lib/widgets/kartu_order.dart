import 'package:flutter/material.dart';

import '../data/format.dart';
import '../models/order.dart';
import '../pages/order_detail_page.dart';
import '../theme/app_theme.dart';
import 'ui_dasar.dart';

/// Label status pembayaran: Lunas / DP / Belum bayar.
class LabelBayar extends StatelessWidget {
  final OrderLaundry order;
  const LabelBayar(this.order, {super.key});

  @override
  Widget build(BuildContext context) {
    if (order.menungguKonfirmasi && !order.lunas) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: Warna.oranye, borderRadius: BorderRadius.circular(6)),
        child: Text('💳 Cek bayar', style: Huruf.isi(11.5, tebal: FontWeight.w700, warna: Colors.white)),
      );
    }
    final (bg, fg) = order.lunas
        ? (Warna.hijauMuda, Warna.hijau)
        : order.dp
            ? (Warna.oranyeMuda, Warna.oranye)
            : (Warna.abuMuda, Warna.abu);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(order.labelBayar, style: Huruf.isi(11.5, tebal: FontWeight.w600, warna: fg)),
    );
  }
}

/// Kartu order di papan.
class KartuOrder extends StatelessWidget {
  final OrderLaundry order;

  /// true = jarak samping kecil (dipakai di papan 3 kolom laptop).
  final bool rapat;
  const KartuOrder(this.order, {super.key, this.rapat = false});

  @override
  Widget build(BuildContext context) {
    final o = order;
    final keterangan = switch (o.status) {
      StatusOrder.jemput => 'Jemput ${o.jadwalJemput}${o.kurirNama == null ? '' : ' · ${o.kurirNama}'}',
      StatusOrder.siap => 'Siap ${tglRelatif(o.siapPada ?? o.estimasi, denganJam: false)}'
          '${o.rak.isEmpty ? '' : ' · Rak ${o.rak}'}'
          '${o.antarJemput ? ' · antar ke rumah' : ''}',
      StatusOrder.diantar => 'Diantar ${o.kurirNama ?? 'kurir'}',
      StatusOrder.diambil => 'Selesai ${tglRelatif(o.diambilPada ?? o.dibuat)}',
      StatusOrder.batal => 'Dibatalkan',
      _ => 'Selesai ${tglPendek(o.estimasi)}',
    };
    final telat = (o.status == StatusOrder.diterima || o.status == StatusOrder.dicuci) &&
        o.estimasi.isBefore(DateTime.now());
    final warnaStatus = Warna.status(o.status);
    return Kartu(
      margin: EdgeInsets.fromLTRB(rapat ? 6 : 20, 0, rapat ? 6 : 20, 10),
      padding: EdgeInsets.zero,
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => OrderDetailPage(nomor: o.nomor))),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Garis warna status di kiri kartu
            Container(width: 5, color: warnaStatus),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 17,
                          backgroundColor: Warna.statusMuda(o.status),
                          child: Text(o.nama.isEmpty ? '?' : o.nama[0].toUpperCase(),
                              style: Huruf.isi(14, tebal: FontWeight.w700, warna: warnaStatus)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(o.nama,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Huruf.isi(15, tebal: FontWeight.w700)),
                              Text(o.kode, style: Huruf.isi(12, warna: Warna.abu)),
                            ],
                          ),
                        ),
                        if (o.antarJemput)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: Tooltip(
                              message: 'Antar-jemput',
                              child: Icon(Icons.delivery_dining_rounded, size: 20, color: Warna.oranye),
                            ),
                          ),
                        Text(rupiah(o.total), style: Huruf.isi(15, tebal: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(o.ringkasanLayanan,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Huruf.isi(13.5, warna: Warna.teks)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        LabelBayar(o),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(telat ? 'Lewat estimasi' : keterangan,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Huruf.isi(12, warna: telat ? Warna.merah : Warna.abu)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

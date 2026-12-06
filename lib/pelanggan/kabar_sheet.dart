import 'package:flutter/material.dart';

import '../data/format.dart';
import '../services/data_laundry.dart';
import '../theme/app_theme.dart';
import 'pesanan_saya_page.dart' show lacakSheet;

// =====================================================================
//  PEMBERITAHUAN 🔔 : kabar terbaru tentang cucian pelanggan
// =====================================================================

void bukaKabar(BuildContext context) {
  final d = DataLaundry.instance;
  d.tandaiDibaca();
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      builder: (ctx, gulir) => ListenableBuilder(
        listenable: d,
        builder: (ctx, _) => ListView(
          controller: gulir,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            Text('Pemberitahuan', style: Huruf.judul(24)),
            const SizedBox(height: 12),
            if (d.kabar.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Column(children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(color: Warna.hijauMuda, shape: BoxShape.circle),
                    child: Icon(Icons.notifications_none_rounded, size: 44, color: Warna.hijau),
                  ),
                  const SizedBox(height: 12),
                  Text('Belum ada kabar baru', style: Huruf.judul(17)),
                  const SizedBox(height: 4),
                  Text('Kabar tentang cucianmu akan muncul di sini.',
                      textAlign: TextAlign.center, style: Huruf.isi(13.5, warna: Warna.abu)),
                ]),
              ),
            for (final k in d.kabar)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Warna.kartu,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Warna.garis),
                ),
                child: ListTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  onTap: () {
                    Navigator.pop(ctx);
                    lacakSheet(context, k.orderId);
                  },
                  title: Text(k.teks, style: Huruf.isi(14, tebal: FontWeight.w600, tinggi: 1.35)),
                  subtitle: Text(tglRelatif(k.waktu), style: Huruf.isi(12, warna: Warna.abu)),
                  trailing: Icon(Icons.chevron_right_rounded, color: Warna.abu),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

import 'package:flutter/material.dart';

import '../widgets/kerangka.dart';
import 'akun_pelanggan_page.dart';
import 'beranda_page.dart';
import 'pesan_page.dart';
import 'pesanan_saya_page.dart';

// =====================================================================
//  MENU PELANGGAN: Beranda · Pesan · Pesanan · Akun
// =====================================================================

class TabPelanggan {
  static const beranda = 0;
  static const pesan = 1;
  static const pesanan = 2;
  static const akun = 3;
}

final ValueNotifier<int> tabPelanggan = ValueNotifier(TabPelanggan.beranda);

/// Layanan yang dipilih dari Beranda (dipakai halaman Pesan).
final ValueNotifier<String?> layananDipilih = ValueNotifier(null);

void bukaTabPelanggan(int t, {String? layanan}) {
  if (layanan != null) {
    layananDipilih.value = null;
    layananDipilih.value = layanan;
  }
  tabPelanggan.value = t;
}

class PelangganShell extends StatelessWidget {
  const PelangganShell({super.key});

  @override
  Widget build(BuildContext context) => Kerangka(
        tab: tabPelanggan,
        menu: const [
          ItemMenu(Icons.home_outlined, Icons.home, 'Beranda', BerandaPage()),
          ItemMenu(Icons.add_circle_outline, Icons.add_circle, 'Pesan', PesanPage()),
          ItemMenu(Icons.receipt_long_outlined, Icons.receipt_long, 'Pesanan', PesananSayaPage()),
          ItemMenu(Icons.person_outline, Icons.person, 'Akun', AkunPelangganPage()),
        ],
      );
}

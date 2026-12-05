import 'package:flutter/material.dart';

import '../widgets/kerangka.dart';
import 'lainnya_page.dart';
import 'layanan_page.dart';
import 'order_baru_page.dart';
import 'papan_order_page.dart';
import 'rekap_page.dart';

// =====================================================================
//  MENU KASIR & PEMILIK: Order · Baru · Rekap · Layanan · Lainnya
//  (HP: menu bawah, laptop: sidebar + papan order berkolom)
// =====================================================================

class MenuTab {
  static const order = 0;
  static const baru = 1;
  static const rekap = 2;
  static const layanan = 3;
  static const lainnya = 4;
}

final ValueNotifier<int> tabAktif = ValueNotifier(MenuTab.order);
void bukaTab(int t) => tabAktif.value = t;

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Kerangka(
      tab: tabAktif,
      menu: const [
        ItemMenu(Icons.dashboard_outlined, Icons.dashboard, 'Order', PapanOrderPage(),
            lebarMaks: 1500),
        ItemMenu(Icons.add_circle_outline, Icons.add_circle, 'Baru', OrderBaruPage()),
        ItemMenu(Icons.bar_chart_outlined, Icons.bar_chart, 'Rekap', RekapPage()),
        ItemMenu(Icons.receipt_long_outlined, Icons.receipt_long, 'Layanan', LayananPage()),
        ItemMenu(Icons.menu, Icons.menu_open, 'Lainnya', LainnyaPage()),
      ],
    );
  }
}

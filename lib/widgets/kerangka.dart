import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/responsive.dart';

// =====================================================================
//  KERANGKA MENU (dipakai kasir/pemilik dan pelanggan)
//  Menu selalu di bawah (laptop: melayang di tengah)
// =====================================================================

class ItemMenu {
  final IconData ikon;
  final IconData ikonAktif;
  final String label;
  final Widget halaman;
  final double lebarMaks;
  const ItemMenu(this.ikon, this.ikonAktif, this.label, this.halaman, {this.lebarMaks = 820});
}

class Kerangka extends StatelessWidget {
  final List<ItemMenu> menu;
  final ValueNotifier<int> tab;
  const Kerangka({super.key, required this.menu, required this.tab});

  @override
  Widget build(BuildContext context) {
    final lebar = layarLebar(context);
    return ValueListenableBuilder<int>(
      valueListenable: tab,
      builder: (context, i, _) {
        final isi = IndexedStack(
          index: i,
          children: [
            for (var j = 0; j < menu.length; j++)
              TickerMode(
                enabled: i == j, // tab yang tersembunyi tidak ikut beranimasi (lebih ringan)
                child: _TabMemudar(aktif: i == j, child: Batas(lebarMaks: menu[j].lebarMaks, child: menu[j].halaman)),
              ),
          ],
        );
        return PopScope(
          canPop: i == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) tab.value = 0;
          },
          child: _tampilan(i, isi, lebar),
        );
      },
    );
  }

  /// Menu selalu di bawah. Di laptop menu dibuat melayang & membulat di tengah.
  Widget _tampilan(int i, Widget isi, bool lebar) {
    final bar = NavigationBar(
      selectedIndex: i,
      onDestinationSelected: (v) => tab.value = v,
      backgroundColor: Warna.kartu,
      indicatorColor: Warna.hijauMuda,
      height: 68,
      labelTextStyle: WidgetStatePropertyAll(Huruf.isi(12, tebal: FontWeight.w600)),
      destinations: [
        for (final m in menu)
          NavigationDestination(
            icon: Icon(m.ikon),
            selectedIcon: Icon(m.ikonAktif, color: Warna.hijau),
            label: m.label,
          ),
      ],
    );
    return Scaffold(
      body: SafeArea(bottom: false, child: isi),
      bottomNavigationBar: !lebar
          ? bar
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Center(
                  heightFactor: 1,
                  child: Container(
                    width: 120.0 * menu.length,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: Warna.garis),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withAlpha(30), blurRadius: 24, offset: const Offset(0, 10)),
                      ],
                    ),
                    child: ClipRRect(borderRadius: BorderRadius.circular(26), child: bar),
                  ),
                ),
              ),
            ),
    );
  }
}

/// Halaman tab memudar & bergeser sedikit saat dibuka (isinya tetap tersimpan).
class _TabMemudar extends StatelessWidget {
  final bool aktif;
  final Widget child;
  const _TabMemudar({required this.aktif, required this.child});

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
        opacity: aktif ? 1 : 0,
        duration: Duration(milliseconds: aktif ? 320 : 0),
        curve: Curves.easeOut,
        child: AnimatedSlide(
          offset: aktif ? Offset.zero : const Offset(0, 0.02),
          duration: Duration(milliseconds: aktif ? 320 : 0),
          curve: Curves.easeOutCubic,
          child: child,
        ),
      );
}

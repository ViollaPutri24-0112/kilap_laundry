import 'package:flutter/material.dart';

// =====================================================================
//  UKURAN LAYAR
//  HP: menu bawah. Laptop/tablet lebar: sidebar di kiri.
// =====================================================================

const double batasLebar = 900;

bool layarLebar(BuildContext context) => MediaQuery.sizeOf(context).width >= batasLebar;

/// Membatasi lebar isi supaya tidak terlalu melebar di laptop.
class Batas extends StatelessWidget {
  final double lebarMaks;
  final Widget child;
  const Batas({super.key, this.lebarMaks = 820, required this.child});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, k) => Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: k.maxWidth < lebarMaks ? k.maxWidth : lebarMaks,
            height: k.maxHeight,
            child: child,
          ),
        ),
      );
}

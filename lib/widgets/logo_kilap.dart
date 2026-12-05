import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Logo daun KILAP + tulisan "KILAP".
class LogoKilap extends StatelessWidget {
  final double ukuranDaun;
  final double ukuranTeks;
  final bool denganSubjudul;

  const LogoKilap({
    super.key,
    this.ukuranDaun = 32,
    this.ukuranTeks = 24,
    this.denganSubjudul = false,
  });

  @override
  Widget build(BuildContext context) {
    final logo = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DaunKilap(ukuran: ukuranDaun),
        const SizedBox(width: 8),
        Text(
          'KILAP',
          style: Huruf.serif(ukuranTeks).copyWith(letterSpacing: 1.5),
        ),
      ],
    );
    if (!denganSubjudul) return logo;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        logo,
        const SizedBox(height: 4),
        Text(
          'LAUNDRY & DRY CLEANING',
          style: Huruf.isi(11, tebal: FontWeight.w600, warna: Warna.hijau)
              .copyWith(letterSpacing: 3),
        ),
      ],
    );
  }
}

/// Ikon daun yang digambar dengan kode (tidak perlu file gambar).
class DaunKilap extends StatelessWidget {
  final double ukuran;
  final Color? warna;
  const DaunKilap({super.key, this.ukuran = 32, this.warna});

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.square(ukuran),
        painter: _DaunPainter(warna ?? Warna.hijau),
      );
}

class _DaunPainter extends CustomPainter {
  final Color warna;
  _DaunPainter(this.warna);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48, size.height / 48);
    final daun = Path()
      ..moveTo(24, 44)
      ..cubicTo(14, 38, 8, 30, 8, 20)
      ..cubicTo(8, 12, 14, 6, 22, 4)
      ..cubicTo(18, 10, 18, 18, 24, 26)
      ..cubicTo(30, 18, 30, 10, 26, 4)
      ..cubicTo(34, 6, 40, 12, 40, 20)
      ..cubicTo(40, 30, 34, 38, 24, 44)
      ..close();
    canvas.drawPath(daun, Paint()..color = warna);

    final urat = Paint()
      ..color = Warna.krem
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(24, 42), const Offset(24, 20), urat);
    canvas.drawLine(const Offset(24, 30), const Offset(17, 24), urat);
    canvas.drawLine(const Offset(24, 26), const Offset(31, 20), urat);
  }

  @override
  bool shouldRepaint(covariant _DaunPainter old) => old.warna != warna;
}

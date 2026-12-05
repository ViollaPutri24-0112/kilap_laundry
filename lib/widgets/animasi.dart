import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// =====================================================================
//  ANIMASI SIAP PAKAI
// =====================================================================

/// Muncul pelan dari bawah. [urutan] membuat daftar muncul bergantian.
class Muncul extends StatefulWidget {
  final int urutan;
  final Widget child;
  final double geser;
  const Muncul({super.key, this.urutan = 0, this.geser = 22, required this.child});

  @override
  State<Muncul> createState() => _MunculState();
}

class _MunculState extends State<Muncul> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  late final Animation<double> _a = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);

  @override
  void initState() {
    super.initState();
    final jeda = Duration(milliseconds: (widget.urutan > 10 ? 10 : widget.urutan) * 70);
    Future.delayed(jeda, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _a,
        child: widget.child,
        builder: (context, child) => Opacity(
          opacity: _a.value,
          child: Transform.translate(offset: Offset(0, widget.geser * (1 - _a.value)), child: child),
        ),
      );
}

/// Angka yang "naik" dengan halus setiap nilainya berubah (misal total uang).
class AngkaNaik extends StatefulWidget {
  final int nilai;
  final TextStyle? style;
  final String Function(int) format;
  const AngkaNaik(this.nilai, {super.key, this.style, this.format = rupiah});

  @override
  State<AngkaNaik> createState() => _AngkaNaikState();
}

class _AngkaNaikState extends State<AngkaNaik> {
  int _awal = 0;

  @override
  void didUpdateWidget(covariant AngkaNaik old) {
    super.didUpdateWidget(old);
    if (old.nilai != widget.nilai) _awal = old.nilai;
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        key: ValueKey(widget.nilai),
        tween: Tween(begin: _awal.toDouble(), end: widget.nilai.toDouble()),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => Text(widget.format(v.round()), style: widget.style),
      );
}

/// Membesar-mengecil pelan terus-menerus (untuk menarik perhatian).
class Berdenyut extends StatefulWidget {
  final Widget child;
  const Berdenyut({super.key, required this.child});

  @override
  State<Berdenyut> createState() => _BerdenyutState();
}

class _BerdenyutState extends State<Berdenyut> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
        ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(child: ScaleTransition(
        scale: Tween(begin: 1.0, end: 1.06).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
        child: widget.child,
      ));
}

/// Tombol ganti tema terang/gelap dengan ikon berputar.
class TombolTema extends StatelessWidget {
  final Color? warna;
  const TombolTema({super.key, this.warna});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Tema.instance,
        builder: (context, _) => IconButton(
          tooltip: Tema.instance.gelap ? 'Mode terang' : 'Mode gelap',
          onPressed: Tema.instance.ganti,
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (c, a) => RotationTransition(
              turns: Tween(begin: 0.6, end: 1.0).animate(a),
              child: FadeTransition(opacity: a, child: c),
            ),
            child: Icon(
              Tema.instance.gelap ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              key: ValueKey(Tema.instance.gelap),
              color: warna ?? Warna.hijau,
            ),
          ),
        ),
      );
}

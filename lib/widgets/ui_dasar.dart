import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// =====================================================================
//  KOMPONEN DASAR
//  Potongan tampilan yang dipakai berulang di banyak halaman.
// =====================================================================

/// Kotak kartu dengan garis tipis dan sudut membulat.
/// Kalau bisa diketuk, kartu sedikit mengecil saat ditekan (efek membal).
class Kartu extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color? warna;
  final VoidCallback? onTap;

  const Kartu({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.margin = const EdgeInsets.symmetric(horizontal: 20),
    this.warna,
    this.onTap,
  });

  @override
  State<Kartu> createState() => _KartuState();
}

class _KartuState extends State<Kartu> {
  bool _tekan = false;

  @override
  Widget build(BuildContext context) {
    final bisaTekan = widget.onTap != null;
    return Padding(
      padding: widget.margin,
      child: AnimatedScale(
        scale: _tekan ? 0.975 : 1,
        duration: const Duration(milliseconds: 120),
        child: Material(
          color: widget.warna ?? Warna.kartu,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: Warna.garis),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: bisaTekan ? (v) => setState(() => _tekan = v) : null,
            child: Padding(padding: widget.padding, child: widget.child),
          ),
        ),
      ),
    );
  }
}

/// Kolom isian dengan ikon dan label, seperti di halaman Masuk.
class KotakInput extends StatelessWidget {
  final IconData ikon;
  final String label;
  final String petunjuk;
  final TextEditingController controller;
  final TextInputType? jenisKeyboard;
  final bool sembunyikan;
  final Widget? ujung;
  final ValueChanged<String>? onSubmitted;

  const KotakInput({
    super.key,
    required this.ikon,
    required this.label,
    required this.petunjuk,
    required this.controller,
    this.jenisKeyboard,
    this.sembunyikan = false,
    this.ujung,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 6),
      decoration: BoxDecoration(
        color: Warna.kartu,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Warna.garis),
      ),
      child: Row(
        children: [
          Icon(ikon, color: Warna.hijau, size: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Huruf.isi(14, tebal: FontWeight.w500)),
                TextField(
                  controller: controller,
                  keyboardType: jenisKeyboard,
                  obscureText: sembunyikan,
                  onSubmitted: onSubmitted,
                  style: Huruf.isi(15),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 6),
                    hintText: petunjuk,
                    hintStyle: Huruf.isi(15, warna: Warna.abu),
                  ),
                ),
              ],
            ),
          ),
          if (ujung != null) ujung!,
        ],
      ),
    );
  }
}

/// Tombol hijau besar selebar layar.
class TombolUtama extends StatelessWidget {
  final String teks;
  final IconData? ikonDepan;
  final bool panah;
  final VoidCallback? onPressed;

  const TombolUtama({
    super.key,
    required this.teks,
    this.ikonDepan,
    this.panah = true,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: Warna.hijau,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (ikonDepan != null) ...[
              Icon(ikonDepan, color: Colors.white, size: 22),
              const SizedBox(width: 8),
            ],
            Text(
              teks,
              style: Huruf.isi(17, tebal: FontWeight.w600, warna: Colors.white),
            ),
            if (panah) ...[
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward, color: Colors.white, size: 20),
            ],
          ],
        ),
      ),
    );
  }
}

/// Judul bagian + tombol "Lihat Semua →".
class JudulBagian extends StatelessWidget {
  final String judul;
  final VoidCallback? lihatSemua;
  const JudulBagian(this.judul, {super.key, this.lihatSemua});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 12, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              judul,
              style: Huruf.isi(18, tebal: FontWeight.w600, warna: Warna.hijau),
            ),
          ),
          if (lihatSemua != null)
            TextButton(
              onPressed: lihatSemua,
              child: Text(
                'Lihat Semua →',
                style: Huruf.isi(13, tebal: FontWeight.w500, warna: Warna.hijau),
              ),
            ),
        ],
      ),
    );
  }
}

/// Label status kecil, misalnya "Sedang dicuci".
class ChipStatus extends StatelessWidget {
  final String teks;
  final bool selesai;
  const ChipStatus(this.teks, {super.key, this.selesai = false});

  @override
  Widget build(BuildContext context) {
    final warna = selesai ? Warna.biru : Warna.hijau;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: selesai ? Warna.biruMuda : Warna.hijauMuda,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(selesai ? Icons.check : Icons.sync, size: 13, color: warna),
          const SizedBox(width: 4),
          Text(teks, style: Huruf.isi(12, tebal: FontWeight.w500, warna: warna)),
        ],
      ),
    );
  }
}

/// Judul halaman besar (untuk tab Pesanan, Notifikasi, Akun).
class JudulHalaman extends StatelessWidget {
  final String teks;
  const JudulHalaman(this.teks, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 14),
        child: Text(teks, style: Huruf.judul(30)),
      );
}

/// Pesan singkat di bawah layar.
void tampilkanPesan(BuildContext context, String teks) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(teks, style: Huruf.isi(14, warna: Colors.white)),
      duration: const Duration(seconds: 2),
    ));
}

/// Teks abu-abu di tengah untuk keadaan kosong.
class PesanKosong extends StatelessWidget {
  final String teks;
  final IconData? ikon;
  const PesanKosong(this.teks, {super.key, this.ikon});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          children: [
            if (ikon != null) ...[
              Icon(ikon, size: 40, color: Warna.garis),
              const SizedBox(height: 8),
            ],
            Text(teks,
                textAlign: TextAlign.center,
                style: Huruf.isi(14, warna: Warna.abu, tinggi: 1.4)),
          ],
        ),
      );
}

/// Mendengarkan data Firestore (Stream) dan menampilkan hasilnya.
/// Stream hanya dibuat ulang kalau [kunci] berubah, jadi tidak berkedip.
class Aliran<T> extends StatefulWidget {
  final Stream<T> Function() buat;
  final Object? kunci;
  final Widget Function(BuildContext context, T data) builder;

  const Aliran({
    super.key,
    required this.buat,
    required this.builder,
    this.kunci,
  });

  @override
  State<Aliran<T>> createState() => _AliranState<T>();
}

class _AliranState<T> extends State<Aliran<T>> {
  late Stream<T> _stream;

  @override
  void initState() {
    super.initState();
    _stream = widget.buat();
  }

  @override
  void didUpdateWidget(covariant Aliran<T> old) {
    super.didUpdateWidget(old);
    if (old.kunci != widget.kunci) _stream = widget.buat();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<T>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return PesanKosong('Gagal memuat data.\n${snap.error}',
              ikon: Icons.cloud_off);
        }
        // Tunggu data pertama. (Data boleh null, misalnya "belum punya toko".)
        if (snap.connectionState == ConnectionState.waiting) {
          return Padding(
            padding: EdgeInsets.all(28),
            child: Center(child: CircularProgressIndicator(color: Warna.hijau)),
          );
        }
        return widget.builder(context, snap.data as T);
      },
    );
  }
}

/// Tombol kecil bergaris (Maps, WhatsApp, dll).
class TombolKecil extends StatelessWidget {
  final IconData ikon;
  final String teks;
  final VoidCallback? onPressed;
  final bool penuh;

  const TombolKecil({
    super.key,
    required this.ikon,
    required this.teks,
    this.onPressed,
    this.penuh = false,
  });

  @override
  Widget build(BuildContext context) {
    final bentuk = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
    final gaya = Huruf.isi(13.5, tebal: FontWeight.w600);
    if (penuh) {
      return FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(ikon, size: 19),
        label: Text(teks),
        style: FilledButton.styleFrom(
          backgroundColor: Warna.hijau,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          textStyle: gaya,
          shape: bentuk,
        ),
      );
    }
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(ikon, size: 19),
      label: Text(teks),
      style: OutlinedButton.styleFrom(
        foregroundColor: Warna.hijau,
        side: BorderSide(color: Warna.hijau, width: 1.3),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        textStyle: gaya,
        shape: bentuk,
      ),
    );
  }
}

/// Tanya ya/tidak sebelum aksi penting.
Future<bool> konfirmasi(BuildContext context, String judul, String isi,
    {String ya = 'Ya'}) async {
  final hasil = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Warna.kartu,
      title: Text(judul, style: Huruf.judul(24)),
      content: Text(isi, style: Huruf.isi(14, tinggi: 1.4)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text('Batal', style: Huruf.isi(14, warna: Warna.abu)),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: FilledButton.styleFrom(backgroundColor: Warna.hijau),
          child: Text(ya),
        ),
      ],
    ),
  );
  return hasil ?? false;
}

/// Format tanggal singkat: 25 Nov, 14.05
String tanggalSingkat(DateTime? t) {
  if (t == null) return 'Baru saja';
  const bln = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  String dua(int n) => n.toString().padLeft(2, '0');
  return '${t.day} ${bln[t.month - 1]}, ${dua(t.hour)}.${dua(t.minute)}';
}

/// Kunci untuk menampilkan pesan dari mana saja (dipasang di MaterialApp).
final GlobalKey<ScaffoldMessengerState> kunciPesan = GlobalKey<ScaffoldMessengerState>();

/// Pesan singkat tanpa perlu BuildContext (dipakai oleh services).
void pesanGlobal(String teks) {
  kunciPesan.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(teks, style: Huruf.isi(14, warna: Colors.white)),
      duration: const Duration(seconds: 3),
    ));
}

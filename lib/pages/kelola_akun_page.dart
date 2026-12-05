import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/akun.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_dasar.dart';

// =====================================================================
//  KELOLA AKUN (khusus pemilik)
//  Semua yang mendaftar otomatis jadi pelanggan. Pemilik mengubah
//  perannya menjadi kasir / kurir / pemilik di sini.
// =====================================================================

class KelolaAkunPage extends StatefulWidget {
  const KelolaAkunPage({super.key});

  @override
  State<KelolaAkunPage> createState() => _KelolaAkunPageState();
}

class _KelolaAkunPageState extends State<KelolaAkunPage> {
  String _cari = '';
  String? _filter;

  @override
  Widget build(BuildContext context) {
    final saya = AuthService.instance.user?.uid;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Warna.krem,
        title: Text('Kelola akun', style: Huruf.judul(24)),
        actions: [
          TextButton.icon(
            onPressed: () => _buatAkunContoh(context),
            icon: Icon(Icons.auto_awesome, color: Warna.hijau),
            label: Text('Buat akun contoh',
                style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.hijau)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Warna.hijau,
        foregroundColor: Colors.white,
        onPressed: () => _tambahAkun(context),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Tambah akun'),
      ),
      body: Aliran<List<Akun>>(
        buat: AuthService.instance.semuaAkun,
        builder: (context, semua) {
          final list = semua
              .where((a) => _filter == null || Peran.label(a.peran) == Peran.label(_filter!))
              .where((a) =>
                  a.nama.toLowerCase().contains(_cari) || a.email.toLowerCase().contains(_cari))
              .toList()
            ..sort((a, b) => _urut(a.peran).compareTo(_urut(b.peran)));
          return ListView(
            padding: const EdgeInsets.fromLTRB(0, 8, 0, 90),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: Text(
                    'Atur peran admin, kurir, dan pelanggan.',
                    style: Huruf.isi(13.5, warna: Warna.abu)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  onChanged: (v) => setState(() => _cari = v.toLowerCase()),
                  decoration: InputDecoration(
                    hintText: 'Cari nama atau email',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Warna.kartu,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              SizedBox(
                height: 50,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  children: [
                    for (final f in <String?>[null, Peran.pemilik, Peran.kurir, Peran.pelanggan, Peran.nonaktif])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(_labelFilter(f, semua)),
                          selected: _filter == f,
                          showCheckmark: false,
                          selectedColor: Warna.hijauMuda,
                          onSelected: (_) => setState(() => _filter = f),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              for (final a in list)
                Kartu(
                  margin: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  onTap: a.uid == saya ? null : () => _ubahPeran(context, a),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: a.nonaktif ? Warna.garis : Warna.hijau,
                        child: Text(a.inisial,
                            style: Huruf.isi(15, tebal: FontWeight.w700, warna: Colors.white)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(a.uid == saya ? '${a.nama} (kamu)' : a.nama,
                                style: Huruf.isi(15, tebal: FontWeight.w700)),
                            Text(a.email, style: Huruf.isi(12.5, warna: Warna.abu)),
                          ],
                        ),
                      ),
                      _LabelPeran(a.peran),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  /// Sekali tekan: buat akun kasir, kurir, dan pelanggan untuk mencoba.
  /// Kata sandi dibuat acak lalu ditampilkan sekali (tidak disimpan di kode).
  Future<void> _buatAkunContoh(BuildContext context) async {
    if (!await konfirmasi(
        context,
        'Buat 2 akun contoh?',
        'Akan dibuat akun Kurir dan Pelanggan. Email & kata sandinya '
            'ditampilkan setelah selesai, jadi siapkan untuk dicatat.',
        ya: 'Buat')) {
      return;
    }
    if (!context.mounted) return;
    final acak = math.Random.secure();
    const huruf = 'abcdefghjkmnpqrstuvwxyz23456789';
    String sandi() => List.generate(8, (_) => huruf[acak.nextInt(huruf.length)]).join();
    final contoh = [
      ('Kurir KILAP', 'kurir@kilap.com', Peran.kurir),
      ('Pelanggan Contoh', 'pelanggan@kilap.com', Peran.pelanggan),
    ];
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(child: CircularProgressIndicator(color: Warna.hijau)),
    );
    final hasil = <(String, String, String, String?)>[]; // peran, email, sandi, error
    for (final c in contoh) {
      final s = sandi();
      final e = await AuthService.instance
          .buatAkunLain(nama: c.$1, email: c.$2, sandi: s, peran: c.$3);
      hasil.add((Peran.label(c.$3), c.$2, s, e));
    }
    if (!context.mounted) return;
    Navigator.pop(context); // tutup loading
    final teksSalin = hasil
        .where((h) => h.$4 == null)
        .map((h) => '${h.$1}: ${h.$2} / ${h.$3}')
        .join('\n');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Warna.kartu,
        title: Text('Akun contoh', style: Huruf.judul(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Catat sekarang. Kata sandi tidak bisa dilihat lagi nanti.',
                style: Huruf.isi(13, warna: Warna.merah)),
            const SizedBox(height: 12),
            for (final h in hasil)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(h.$1, style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.hijau)),
                    if (h.$4 == null) ...[
                      SelectableText('Email : ${h.$2}', style: Huruf.isi(14)),
                      SelectableText('Sandi : ${h.$3}', style: Huruf.isi(14, tebal: FontWeight.w700)),
                    ] else
                      Text('${h.$2}: ${h.$4}', style: Huruf.isi(13, warna: Warna.merah)),
                  ],
                ),
              ),
          ],
        ),
        actions: [
          if (teksSalin.isNotEmpty)
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: teksSalin));
                tampilkanPesan(context, 'Disalin. Tempel di Notepad untuk disimpan.');
              },
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('Salin semua'),
            ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Warna.hijau),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Sudah dicatat'),
          ),
        ],
      ),
    );
  }

  void _tambahAkun(BuildContext context) {
    final nama = TextEditingController();
    final email = TextEditingController();
    final sandi = TextEditingController();
    var peran = Peran.kurir;
    var proses = false;
    String? error;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLokal) => Padding(
          padding: EdgeInsets.fromLTRB(20, 24, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tambah akun', style: Huruf.judul(26)),
                Text('Email & sandi ini dipakai untuk masuk.',
                    style: Huruf.isi(13, warna: Warna.abu)),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final r in [Peran.kurir, Peran.pelanggan, Peran.pemilik])
                      ChoiceChip(
                        label: Text(Peran.label(r)),
                        selected: peran == r,
                        showCheckmark: false,
                        selectedColor: Warna.hijau,
                        labelStyle: Huruf.isi(13.5,
                            tebal: FontWeight.w600, warna: peran == r ? Colors.white : Warna.teks),
                        onSelected: (_) => setLokal(() => peran = r),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                KotakInput(ikon: Icons.person_outline, label: 'Nama', petunjuk: 'Contoh: Bagas', controller: nama),
                const SizedBox(height: 10),
                KotakInput(
                  ikon: Icons.mail_outline,
                  label: 'Email',
                  petunjuk: 'kurir@kilap.com',
                  controller: email,
                  jenisKeyboard: TextInputType.emailAddress,
                ),
                const SizedBox(height: 10),
                KotakInput(
                  ikon: Icons.lock_outline,
                  label: 'Kata sandi',
                  petunjuk: 'Minimal 6 karakter',
                  controller: sandi,
                ),
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(error!, style: Huruf.isi(13, warna: Warna.merah)),
                  ),
                const SizedBox(height: 16),
                TombolUtama(
                  teks: proses ? 'Membuat akun...' : 'Buat akun ${Peran.label(peran)}',
                  panah: false,
                  onPressed: proses
                      ? null
                      : () async {
                          setLokal(() {
                            proses = true;
                            error = null;
                          });
                          final e = await AuthService.instance.buatAkunLain(
                            nama: nama.text,
                            email: email.text,
                            sandi: sandi.text,
                            peran: peran,
                          );
                          if (e != null) {
                            setLokal(() {
                              proses = false;
                              error = e;
                            });
                            return;
                          }
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (context.mounted) {
                            tampilkanPesan(context, 'Akun ${nama.text} (${Peran.label(peran)}) dibuat');
                          }
                        },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _labelFilter(String? f, List<Akun> semua) {
    if (f == null) return 'Semua (${semua.length})';
    final label = Peran.label(f);
    final n = semua.where((a) => Peran.label(a.peran) == label).length;
    return '$label ($n)';
  }

  int _urut(String p) => switch (p) {
        Peran.pemilik => 0,
        Peran.kurir => 2,
        Peran.nonaktif => 4,
        _ => 3,
      };

  void _ubahPeran(BuildContext context, Akun a) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(a.nama, style: Huruf.judul(24)),
              Text(a.email, style: Huruf.isi(13.5, warna: Warna.abu)),
              const SizedBox(height: 10),
              for (final r in Peran.bisaDipilih)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Peran.label(a.peran) == Peran.label(r)
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: Warna.hijau,
                  ),
                  title: Text(Peran.label(r), style: Huruf.isi(15, tebal: FontWeight.w600)),
                  subtitle: Text(_keterangan(r), style: Huruf.isi(12.5, warna: Warna.abu)),
                  onTap: () async {
                    Navigator.pop(ctx);
                    if (r == Peran.pemilik &&
                        !await konfirmasi(context, 'Jadikan admin?',
                            '${a.nama} akan bisa mengubah harga, akun, dan menghapus data.',
                            ya: 'Jadikan admin')) {
                      return;
                    }
                    await AuthService.instance.ubahPeran(a, r);
                    if (context.mounted) {
                      tampilkanPesan(context, '${a.nama} sekarang ${Peran.label(r)}');
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _keterangan(String r) => switch (r) {
        Peran.pelanggan => 'Pesan antar-jemput & lacak cucian sendiri',
        Peran.kasir => 'Catat order, pembayaran, ubah status',
        Peran.kurir => 'Tugas jemput & antar cucian',
        Peran.pemilik => 'Semua fitur, termasuk harga & akun',
        Peran.nonaktif => 'Tidak bisa memakai aplikasi',
        _ => '',
      };
}

class _LabelPeran extends StatelessWidget {
  final String peran;
  const _LabelPeran(this.peran);

  @override
  Widget build(BuildContext context) {
    final warna = switch (peran) {
      Peran.pemilik => Warna.merah,
      Peran.kurir => Warna.biru,
      Peran.nonaktif => Warna.abu,
      _ => Warna.oranye,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: warna.withAlpha(28),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(Peran.label(peran), style: Huruf.isi(12, tebal: FontWeight.w700, warna: warna)),
    );
  }
}

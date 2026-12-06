import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/format.dart';

import '../models/order.dart';
import '../pages/order_baru_page.dart' show PilihMetode;
import '../pages/chat_page.dart';
import '../services/auth_service.dart';
import '../services/data_laundry.dart';
import '../services/peta.dart';
import '../services/whatsapp.dart';
import '../theme/app_theme.dart';
import '../widgets/animasi.dart';
import '../widgets/hiasan.dart';
import '../widgets/ilustrasi.dart';
import '../widgets/logo_kilap.dart';
import '../widgets/ui_dasar.dart';

// =====================================================================
//  TAMPILAN KURIR
//  Tugas Baru : jemput cucian pelanggan & antar cucian yang sudah siap
//  Tugas Saya : tugas yang sudah diambil -> ubah status, Maps, WhatsApp
// =====================================================================

class KurirPage extends StatefulWidget {
  const KurirPage({super.key});

  @override
  State<KurirPage> createState() => _KurirPageState();
}

class _KurirPageState extends State<KurirPage> {
  int _tab = 0;

  static bool _perluKurir(OrderLaundry o) =>
      o.status == StatusOrder.jemput || o.status == StatusOrder.siap || o.status == StatusOrder.diantar;

  @override
  Widget build(BuildContext context) {
    final akun = AuthService.instance.akun!;
    return Scaffold(
      body: ListenableBuilder(
        listenable: DataLaundry.instance,
        builder: (context, _) {
          final d = DataLaundry.instance;
          final tugas = d.order.where((o) => o.antarJemput && _perluKurir(o)).toList()
            ..sort((a, b) => a.dibuat.compareTo(b.dibuat));
          final baru = tugas.where((o) => o.kurirUid == null && o.status != StatusOrder.diantar).toList();
          final milik = tugas.where((o) => o.kurirUid == akun.uid).toList();
          final kini = DateTime.now();
          final selesai = d.order
              .where((o) =>
                  o.antarJemput &&
                  o.status == StatusOrder.diambil &&
                  o.diambilPada != null &&
                  samaHari(o.diambilPada!, kini))
              .length;

          return Column(
            children: [
              _Kepala(
                nama: akun.nama,
                inisial: akun.inisial,
                baru: baru.length,
                milik: milik.length,
                selesai: selesai,
                onAkun: () => _akun(context),
              ),
              Transform.translate(
                offset: const Offset(0, -26),
                child: _PilihTab(
                  aktif: _tab,
                  jumlah: [baru.length, milik.length],
                  onPilih: (i) => setState(() => _tab = i),
                ),
              ),
              Expanded(
                child: !d.siap
                    ? Center(child: CircularProgressIndicator(color: Warna.hijau))
                    : AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: _tab == 0
                            ? _Daftar(baru, key: const ValueKey(0), kosong: 'Belum ada tugas baru.')
                            : _Daftar(milik, key: const ValueKey(1), kosong: 'Belum ada tugas.'),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _akun(BuildContext context) {
    final a = AuthService.instance.akun!;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: Warna.hijau,
                child: Text(a.inisial,
                    style: Huruf.judul(28, warna: Colors.white)),
              ),
              const SizedBox(height: 10),
              Text(a.nama, style: Huruf.judul(24)),
              Text(a.email, style: Huruf.isi(14, warna: Warna.abu)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Warna.hijauMuda,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('Kurir', style: Huruf.isi(12.5, tebal: FontWeight.w700, warna: Warna.hijau)),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    AuthService.instance.keluar();
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Keluar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kepala toska: sapaan, motor bergerak, dan 3 angka ringkas.
class _Kepala extends StatelessWidget {
  final String nama, inisial;
  final int baru, milik, selesai;
  final VoidCallback onAkun;
  const _Kepala({
    required this.nama,
    required this.inisial,
    required this.baru,
    required this.milik,
    required this.selesai,
    required this.onAkun,
  });

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: const OmbakClipper(tinggi: 30),
      child: Container(
        width: double.infinity,
        decoration: gradasiHijau(radius: 0),
        child: Stack(
          children: [
            const Positioned.fill(child: LatarGelembung(jumlah: 10, drum: false)),
            SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 12, 56),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const DaunKilap(ukuran: 24, warna: Colors.white),
                            const SizedBox(width: 6),
                            Text('KILAP', style: Huruf.serif(20, warna: Colors.white)),
                            const Spacer(),
                            const TombolTema(warna: Colors.white),
                            IconButton(
                              onPressed: onAkun,
                              icon: CircleAvatar(
                                radius: 17,
                                backgroundColor: Colors.white,
                                child: Text(inisial,
                                    style: Huruf.isi(14, tebal: FontWeight.w700, warna: const Color(0xFF0E8C9B))),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: Muncul(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Semangat hari ini,',
                                        style: Huruf.isi(13.5, warna: const Color(0xFFD9F3F6))),
                                    Text('Hai, ${nama.split(' ').first} 🛵',
                                        style: Huruf.judul(28, warna: Colors.white)),
                                  ],
                                ),
                              ),
                            ),
                            const _MotorJalan(),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _Angka(Icons.inbox_rounded, baru, 'Tugas baru'),
                            const SizedBox(width: 10),
                            _Angka(Icons.route_rounded, milik, 'Dibawa'),
                            const SizedBox(width: 10),
                            _Angka(Icons.verified_rounded, selesai, 'Selesai'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Angka extends StatelessWidget {
  final IconData ikon;
  final int nilai;
  final String label;
  const _Angka(this.ikon, this.nilai, this.label);

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(38),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withAlpha(60)),
          ),
          child: Row(
            children: [
              Icon(ikon, color: const Color(0xFFFFD66B), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AngkaNaik(nilai, style: Huruf.judul(22, warna: Colors.white), format: (n) => '$n'),
                    Text(label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Huruf.isi(11.5, warna: const Color(0xFFD9F3F6))),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

/// Ikon motor yang maju-mundur pelan seperti sedang jalan.
class _MotorJalan extends StatefulWidget {
  const _MotorJalan();

  @override
  State<_MotorJalan> createState() => _MotorJalanState();
}

class _MotorJalanState extends State<_MotorJalan> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, child) => Transform.translate(
          offset: Offset(math.sin(_c.value * math.pi) * 10 - 5, math.sin(_c.value * math.pi * 4) * 1.5),
          child: child,
        ),
        child: Container(
          width: 64,
          height: 64,
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black.withAlpha(30), blurRadius: 14, offset: const Offset(0, 6))],
          ),
          child: const Icon(Icons.delivery_dining_rounded, size: 38, color: Color(0xFFF0843F)),
        ),
      );
}

/// Tombol pilihan tab berbentuk pil.
class _PilihTab extends StatelessWidget {
  final int aktif;
  final List<int> jumlah;
  final ValueChanged<int> onPilih;
  const _PilihTab({required this.aktif, required this.jumlah, required this.onPilih});

  @override
  Widget build(BuildContext context) {
    const label = ['Tugas baru', 'Tugas saya'];
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 420),
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Warna.kartu,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(22), blurRadius: 18, offset: const Offset(0, 8))],
        ),
        child: Row(
          children: [
            for (var i = 0; i < 2; i++)
              Expanded(
                child: GestureDetector(
                  onTap: () => onPilih(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: aktif == i ? Warna.hijau : Colors.transparent,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(label[i],
                            style: Huruf.isi(14,
                                tebal: FontWeight.w700,
                                warna: aktif == i ? Colors.white : Warna.abu)),
                        if (jumlah[i] > 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                            decoration: BoxDecoration(
                              color: aktif == i ? Colors.white : Warna.oranye,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text('${jumlah[i]}',
                                style: Huruf.isi(11.5,
                                    tebal: FontWeight.w700,
                                    warna: aktif == i ? Warna.hijau : Colors.white)),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Daftar extends StatelessWidget {
  final List<OrderLaundry> tugas;
  final String kosong;
  const _Daftar(this.tugas, {super.key, required this.kosong});

  @override
  Widget build(BuildContext context) {
    if (tugas.isEmpty) {
      return Center(
        child: Muncul(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(color: Warna.hijauMuda, shape: BoxShape.circle),
              child: Icon(Icons.two_wheeler_rounded, size: 54, color: Warna.hijau),
            ),
            const SizedBox(height: 14),
            Text(kosong, style: Huruf.judul(18)),
            const SizedBox(height: 4),
            Text('Santai dulu, tugas baru akan muncul di sini.',
                style: Huruf.isi(13.5, warna: Warna.abu)),
          ]),
        ),
      );
    }
    return LayoutBuilder(builder: (context, k) {
      // Laptop: 2 kolom kartu. HP: 1 kolom.
      final kolom = k.maxWidth >= 900 ? 2 : 1;
      final lebar = (k.maxWidth - 32 - 12 * (kolom - 1)) / kolom;
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final (i, o) in tugas.indexed)
                SizedBox(width: lebar, child: Muncul(urutan: i, child: _KartuTugas(o))),
            ],
          ),
        ],
      );
    });
  }
}

class _KartuTugas extends StatelessWidget {
  final OrderLaundry o;
  const _KartuTugas(this.o);

  @override
  Widget build(BuildContext context) {
    final d = DataLaundry.instance;
    final p = d.pengaturan;
    final jemput = o.status == StatusOrder.jemput;
    final milikSaya = o.kurirUid != null;
    final judul = jemput ? 'Jemput cucian' : 'Antar cucian';
    final tagih = jemput ? 0 : o.sisa;

    final aksen = jemput ? Warna.oranye : Warna.hijau;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Warna.kartu,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Warna.garis),
        boxShadow: [BoxShadow(color: aksen.withAlpha(28), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---------- Pita atas berwarna ----------
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [aksen, aksen.withAlpha(200)]),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: Icon(jemput ? Icons.move_to_inbox_rounded : Icons.local_shipping_rounded,
                      color: aksen, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(judul, style: Huruf.isi(16, tebal: FontWeight.w700, warna: Colors.white)),
                      Text(jemput ? o.jadwalJemput : o.labelStatus,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Huruf.isi(12.5, warna: Colors.white.withAlpha(225))),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(60),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(o.kode, style: Huruf.isi(12.5, tebal: FontWeight.w700, warna: Colors.white)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
          const SizedBox(height: 10),
          _Info(Icons.person_outline, '${o.nama} · ${o.wa.isEmpty ? 'tanpa nomor' : o.wa}'),
          _Info(Icons.location_on_outlined, '${o.alamat} (${o.zonaNama.split(' ·').first})'),
          _Info(Icons.local_laundry_service_outlined, o.ringkasanLayanan),
          if (o.catatan.isNotEmpty) _Info(Icons.notes, o.catatan),
          _Info(
            Icons.payments_outlined,
            tagih > 0 ? 'TAGIH ${rupiah(tagih)} (${o.metodeRencana.isEmpty ? 'saat antar' : o.metodeRencana})'
                : (jemput ? 'Bayar saat cucian diantar' : 'Sudah lunas'),
            tebal: tagih > 0,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TombolKecil(
                  ikon: Icons.map_outlined,
                  teks: 'Buka Maps',
                  onPressed: o.alamat.isEmpty ? null : () => bukaMaps(o.alamat),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TombolKecil(
                  ikon: Icons.chat_outlined,
                  teks: 'WhatsApp',
                  onPressed: o.wa.isEmpty ? null : () => kirimWa(o.wa, teksKurir(o, p, jemput: jemput)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TombolKecil(
                  ikon: Icons.forum_outlined,
                  teks: 'Chat',
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => ChatPage(order: o))),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: !milikSaya
                ? TombolKecil(
                    ikon: Icons.back_hand_outlined,
                    teks: jemput ? 'Ambil tugas jemput' : 'Ambil tugas antar',
                    penuh: true,
                    onPressed: () {
                      d.ambilTugas(o);
                      tampilkanPesan(context, 'Tugas ${o.kode} masuk ke "Tugas saya"');
                    },
                  )
                : jemput
                    ? TombolKecil(
                        ikon: Icons.check,
                        teks: 'Sudah dijemput & diserahkan ke laundry',
                        penuh: true,
                        onPressed: () async {
                          if (await konfirmasi(context, 'Sudah dijemput?',
                              'Cucian ${o.kode} sudah diserahkan ke laundry untuk ditimbang.',
                              ya: 'Ya, sudah')) {
                            d.sudahDijemput(o);
                          }
                        },
                      )
                    : o.status == StatusOrder.siap
                        ? TombolKecil(
                            ikon: Icons.local_shipping_outlined,
                            teks: 'Mulai antar',
                            penuh: true,
                            onPressed: () => d.mulaiAntar(o),
                          )
                        : TombolKecil(
                            ikon: Icons.task_alt,
                            teks: 'Sudah sampai',
                            penuh: true,
                            onPressed: () => _selesai(context, o),
                          ),
          ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Selesai antar: kalau belum lunas, catat uang yang diterima kurir.
  void _selesai(BuildContext context, OrderLaundry o) {
    if (o.lunas) {
      DataLaundry.instance.selesaiAntar(o);
      tampilkanPesan(context, 'Order ${o.kode} selesai ✓');
      return;
    }
    var metode = o.metodeRencana.isEmpty || o.metodeRencana == 'Bayar saat diantar'
        ? MetodeBayar.tunai
        : o.metodeRencana;
    if (!MetodeBayar.semua.contains(metode)) metode = MetodeBayar.tunai;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLokal) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Terima pembayaran', style: Huruf.judul(24)),
                const SizedBox(height: 6),
                Text('${o.kode} · ${o.nama}', style: Huruf.isi(13.5, warna: Warna.abu)),
                const SizedBox(height: 12),
                Text(rupiah(o.sisa), style: Huruf.judul(36)),
                const SizedBox(height: 10),
                PilihMetode(nilai: metode, onPilih: (m) => setLokal(() => metode = m)),
                const SizedBox(height: 18),
                TombolUtama(
                  teks: 'Sudah dibayar & selesai',
                  panah: false,
                  onPressed: () {
                    DataLaundry.instance.selesaiAntar(o, bayar: o.sisa, metode: metode);
                    Navigator.pop(ctx);
                    tampilkanPesan(context, 'Order ${o.kode} selesai ✓');
                  },
                ),
                TextButton(
                  onPressed: () {
                    DataLaundry.instance.selesaiAntar(o);
                    Navigator.pop(ctx);
                    tampilkanPesan(context, 'Selesai, pembayaran ditagih nanti');
                  },
                  child: const Text('Belum dibayar (ditagih nanti)'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final IconData ikon;
  final String teks;
  final bool tebal;
  const _Info(this.ikon, this.teks, {this.tebal = false});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(ikon, size: 17, color: tebal ? Warna.oranye : Warna.abu),
            const SizedBox(width: 8),
            Expanded(
              child: Text(teks,
                  style: Huruf.isi(13.5,
                      tinggi: 1.35,
                      tebal: tebal ? FontWeight.w700 : FontWeight.w400,
                      warna: tebal ? Warna.oranye : Warna.teks)),
            ),
          ],
        ),
      );
}

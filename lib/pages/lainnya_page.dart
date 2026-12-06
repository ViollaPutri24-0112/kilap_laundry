import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/akun.dart';
import '../models/pengaturan.dart';
import '../services/auth_service.dart';
import '../services/data_laundry.dart';
import '../services/whatsapp.dart';
import '../theme/app_theme.dart';
import '../widgets/animasi.dart';
import '../widgets/ui_dasar.dart';
import 'kelola_akun_page.dart';
import 'papan_order_page.dart' show KepalaKilap, RiwayatOrderPage;

// =====================================================================
//  LAINNYA: akun, profil laundry, kelola kasir, daftar isi,
//  pengingat, data contoh. Menu pengaturan hanya untuk pemilik.
// =====================================================================

class LainnyaPage extends StatelessWidget {
  const LainnyaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([DataLaundry.instance, AuthService.instance]),
      builder: (context, _) {
        final d = DataLaundry.instance;
        final p = d.pengaturan;
        final akun = AuthService.instance.akun;
        final pemilik = akun?.pemilik ?? false;
        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const KepalaKilap(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: Text('Lainnya', style: Huruf.judul(32)),
            ),
            Muncul(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Material(
                  borderRadius: BorderRadius.circular(22),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: pemilik ? () => _profil(context, p) : null,
                    child: SizedBox(
                      height: 150,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset('assets/images/hero.jpg', fit: BoxFit.cover),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [Color(0xF00E8C9B), Color(0x990E8C9B), Color(0x220E8C9B)],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(p.namaLaundry, style: Huruf.judul(28, warna: Colors.white)),
                                const SizedBox(height: 4),
                                Text(
                                  [
                                    if (p.waUsaha.isNotEmpty) p.waUsaha,
                                    if (p.alamat.isNotEmpty) p.alamat,
                                  ].join(' · ').ifEmpty(pemilik ? 'Atur profil laundry' : ''),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Huruf.isi(13, warna: const Color(0xFFE6F7F9)),
                                ),
                              ],
                            ),
                          ),
                          if (pemilik)
                            const Positioned(
                              top: 12,
                              right: 12,
                              child: CircleAvatar(
                                radius: 17,
                                backgroundColor: Color(0x33FFFFFF),
                                child: Icon(Icons.edit_rounded, color: Colors.white, size: 18),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // ---------- Akun yang sedang masuk ----------
            if (akun != null)
              Kartu(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Warna.hijauMuda,
                      child: Text(akun.inisial,
                          style: Huruf.isi(16, tebal: FontWeight.w700, warna: Warna.hijau)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(akun.nama, style: Huruf.isi(15, tebal: FontWeight.w700)),
                          Text('${Peran.label(akun.peran)} · ${akun.email}',
                              style: Huruf.isi(12.5, warna: Warna.abu)),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        if (await konfirmasi(context, 'Keluar?', 'Kamu akan keluar dari akun ini.',
                            ya: 'Keluar')) {
                          await AuthService.instance.keluar();
                        }
                      },
                      child: Text('Keluar',
                          style: Huruf.isi(14, tebal: FontWeight.w600, warna: Warna.merah)),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 14),
            Kartu(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListenableBuilder(
                    listenable: Tema.instance,
                    builder: (context, _) => SwitchListTile(
                      value: Tema.instance.gelap,
                      onChanged: (_) => Tema.instance.ganti(),
                      activeTrackColor: Warna.hijau,
                      secondary: Icon(Icons.dark_mode_outlined, color: Warna.hijau),
                      title: Text('Mode gelap', style: Huruf.isi(15, tebal: FontWeight.w600)),
                    ),
                  ),
                  if (pemilik)
                    _Menu(
                      ikon: Icons.group_outlined,
                      judul: 'Kelola akun',
                      sub: 'Jadikan admin, kurir, atau pelanggan',
                      onTap: () => Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => const KelolaAkunPage())),
                    ),
                  if (pemilik)
                    _Menu(
                      ikon: Icons.delivery_dining_outlined,
                      judul: 'Zona & ongkir antar-jemput',
                      sub: p.daftarZona.map((z) => '${z.nama.split(' ·').first} ${rupiah(z.ongkir)}').join(', '),
                      onTap: () => _zona(context, p),
                    ),
                  if (pemilik)
                    _Menu(
                      ikon: Icons.chat_outlined,
                      judul: 'Nomor WhatsApp laundry',
                      sub: p.waUsaha.isEmpty
                          ? '⚠️ Belum diisi, pelanggan belum bisa chat WhatsApp'
                          : '${p.waUsaha} · ketuk untuk ubah',
                      onTap: () => _profil(context, p),
                    ),
                  if (pemilik && p.waUsaha.isNotEmpty)
                    _Menu(
                      ikon: Icons.send_outlined,
                      judul: 'Tes nomor WhatsApp',
                      sub: 'Buka WhatsApp ke nomor laundry',
                      onTap: () => kirimWa(p.waUsaha, 'Tes dari aplikasi ${p.namaLaundry} ✅'),
                    ),
                  if (pemilik)
                    _Menu(
                      ikon: Icons.local_offer_outlined,
                      judul: 'Voucher promo',
                      sub: p.daftarPromo.isEmpty
                          ? 'Belum ada voucher'
                          : p.daftarPromo.map((x) => '${x.kode} ${x.persen}%').join(', '),
                      onTap: () => _promo(context, p),
                    ),
                  if (pemilik)
                  _Menu(
                    ikon: Icons.checklist,
                    judul: 'Daftar rincian isi',
                    sub: p.daftarIsi.join(', '),
                    onTap: () => _daftarIsi(context, p),
                  ),
                  if (pemilik)
                  _Menu(
                    ikon: Icons.notifications_active_outlined,
                    judul: 'Pengingat belum diambil',
                    sub: 'Muncul setelah ${p.batasHariAmbil} hari',
                    onTap: () => _batasHari(context, p),
                  ),
                  _Menu(
                    ikon: Icons.history,
                    judul: 'Riwayat order',
                    sub: 'Sudah diambil & dibatalkan',
                    onTap: () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => const RiwayatOrderPage())),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (pemilik)
            Kartu(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _Menu(
                    ikon: Icons.delete_forever_outlined,
                    judul: 'Hapus semua order',
                    sub: 'Layanan & profil tidak ikut terhapus',
                    bahaya: true,
                    onTap: () async {
                      if (await konfirmasi(context, 'Hapus semua order?',
                          'Semua order dan pembayaran (${d.order.length} order) akan hilang. '
                              'Tidak bisa dikembalikan.',
                          ya: 'Hapus semua')) {
                        try {
                          await d.hapusSemua();
                          if (context.mounted) tampilkanPesan(context, 'Semua order dihapus');
                        } catch (e) {
                          if (context.mounted) tampilkanPesan(context, 'Gagal (butuh internet): $e');
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  void _profil(BuildContext context, Pengaturan p) {
    final nama = TextEditingController(text: p.namaLaundry);
    final wa = TextEditingController(text: p.waUsaha);
    final alamat = TextEditingController(text: p.alamat);
    _lembar(context, 'Profil laundry', [
      _kolom(nama, 'Nama laundry (muncul di nota)', 'Contoh: Laundry Bagas'),
      _kolom(wa, 'Nomor WhatsApp usaha', '0812...', keyboard: TextInputType.phone),
      _kolom(alamat, 'Alamat (muncul di nota)', 'Jalan, nomor, kota'),
    ], () {
      if (nama.text.trim().isEmpty) return false;
      if (wa.text.trim().isNotEmpty && !nomorWaBenar(wa.text)) {
        tampilkanPesan(context, 'Nomor WhatsApp belum benar, contoh: 081234567890');
        return false;
      }
      DataLaundry.instance.simpanPengaturan(p.salin(
        namaLaundry: nama.text.trim(),
        waUsaha: wa.text.trim(),
        alamat: alamat.text.trim(),
      ));
      return true;
    });
  }

  void _daftarIsi(BuildContext context, Pengaturan p) {
    final c = TextEditingController(text: p.daftarIsi.join(', '));
    _lembar(context, 'Daftar rincian isi', [
      Text('Pisahkan dengan koma.', style: Huruf.isi(13, warna: Warna.abu)),
      const SizedBox(height: 8),
      _kolom(c, 'Item', 'Kemeja, Kaos, Celana', baris: 3),
    ], () {
      final list = c.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      if (list.isEmpty) return false;
      DataLaundry.instance.simpanPengaturan(p.salin(daftarIsi: list));
      return true;
    });
  }

  void _promo(BuildContext context, Pengaturan p) {
    final baris = [
      for (final x in p.daftarPromo)
        (
          TextEditingController(text: x.kode),
          TextEditingController(text: '${x.persen}'),
          TextEditingController(text: x.minimal > 0 ? '${x.minimal}' : ''),
        ),
    ];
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
                Text('Voucher promo', style: Huruf.judul(24)),
                Text('Tampil sebagai voucher di Beranda & halaman Pesan. Potongan berlaku untuk harga layanan.',
                    style: Huruf.isi(13, warna: Warna.abu)),
                const SizedBox(height: 14),
                for (var i = 0; i < baris.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(children: [
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: baris[i].$1,
                            textCapitalization: TextCapitalization.characters,
                            decoration: const InputDecoration(
                                labelText: 'Kode', border: OutlineInputBorder(), isDense: true),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: baris[i].$2,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: const InputDecoration(
                                labelText: 'Potongan', suffixText: '%', border: OutlineInputBorder(), isDense: true),
                          ),
                        ),
                        IconButton(
                          onPressed: () => setLokal(() => baris.removeAt(i)),
                          icon: Icon(Icons.delete_outline, color: Warna.merah),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: baris[i].$3,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                          labelText: 'Minimal belanja (kosongkan kalau tanpa minimal)',
                          prefixText: 'Rp ',
                          border: OutlineInputBorder(),
                          isDense: true),
                    ),
                    ]),
                  ),
                TextButton.icon(
                  onPressed: () => setLokal(() => baris.add(
                      (TextEditingController(), TextEditingController(text: '10'), TextEditingController()))),
                  icon: Icon(Icons.add, color: Warna.hijau),
                  label: Text('Tambah promo', style: Huruf.isi(14, warna: Warna.hijau)),
                ),
                const SizedBox(height: 8),
                TombolUtama(
                  teks: 'Simpan',
                  panah: false,
                  onPressed: () {
                    final promo = [
                      for (final b in baris)
                        if (b.$1.text.trim().isNotEmpty)
                          Promo(b.$1.text.trim().toUpperCase().replaceAll(' ', ''),
                              (int.tryParse(b.$2.text) ?? 0).clamp(1, 90),
                              minimal: int.tryParse(b.$3.text) ?? 0),
                    ];
                    DataLaundry.instance.simpanPengaturan(p.salin(daftarPromo: promo));
                    Navigator.pop(ctx);
                    tampilkanPesan(context, 'Voucher disimpan');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _zona(BuildContext context, Pengaturan p) {
    final baris = [
      for (final z in p.daftarZona)
        (TextEditingController(text: z.nama), TextEditingController(text: '${z.ongkir}')),
    ];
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
                Text('Zona & ongkir', style: Huruf.judul(24)),
                Text('Pelanggan memilih zona saat memesan antar-jemput. '
                    'Ongkir dihitung sekali untuk jemput + antar.',
                    style: Huruf.isi(13, warna: Warna.abu)),
                const SizedBox(height: 14),
                for (var i = 0; i < baris.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: baris[i].$1,
                            decoration: const InputDecoration(
                                labelText: 'Nama zona', border: OutlineInputBorder(), isDense: true),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: baris[i].$2,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: const InputDecoration(
                                labelText: 'Ongkir',
                                prefixText: 'Rp ',
                                border: OutlineInputBorder(),
                                isDense: true),
                          ),
                        ),
                        IconButton(
                          onPressed: () => setLokal(() => baris.removeAt(i)),
                          icon: Icon(Icons.delete_outline, color: Warna.merah),
                        ),
                      ],
                    ),
                  ),
                TextButton.icon(
                  onPressed: () => setLokal(() => baris.add((TextEditingController(), TextEditingController()))),
                  icon: Icon(Icons.add, color: Warna.hijau),
                  label: Text('Tambah zona', style: Huruf.isi(14, warna: Warna.hijau)),
                ),
                const SizedBox(height: 8),
                TombolUtama(
                  teks: 'Simpan',
                  panah: false,
                  onPressed: () {
                    final zona = [
                      for (final b in baris)
                        if (b.$1.text.trim().isNotEmpty)
                          Zona(b.$1.text.trim(), int.tryParse(b.$2.text) ?? 0),
                    ];
                    if (zona.isEmpty) {
                      tampilkanPesan(context, 'Isi minimal satu zona');
                      return;
                    }
                    DataLaundry.instance.simpanPengaturan(p.salin(daftarZona: zona));
                    Navigator.pop(ctx);
                    tampilkanPesan(context, 'Zona disimpan');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _batasHari(BuildContext context, Pengaturan p) {
    final c = TextEditingController(text: '${p.batasHariAmbil}');
    _lembar(context, 'Pengingat belum diambil', [
      _kolom(c, 'Ingatkan setelah berapa hari?', '3',
          keyboard: TextInputType.number, angkaSaja: true),
    ], () {
      final n = int.tryParse(c.text) ?? 0;
      if (n <= 0) return false;
      DataLaundry.instance.simpanPengaturan(p.salin(batasHariAmbil: n));
      return true;
    });
  }

  Widget _kolom(TextEditingController c, String label, String petunjuk,
          {TextInputType? keyboard, bool angkaSaja = false, int baris = 1}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          keyboardType: keyboard,
          maxLines: baris,
          inputFormatters: angkaSaja ? [FilteringTextInputFormatter.digitsOnly] : null,
          decoration: InputDecoration(
            labelText: label,
            hintText: petunjuk,
            border: const OutlineInputBorder(),
          ),
        ),
      );

  void _lembar(BuildContext context, String judul, List<Widget> isi, bool Function() simpan) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 24, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(judul, style: Huruf.judul(24)),
              const SizedBox(height: 14),
              ...isi,
              const SizedBox(height: 6),
              TombolUtama(
                teks: 'Simpan',
                panah: false,
                onPressed: () {
                  if (simpan()) {
                    Navigator.pop(ctx);
                    tampilkanPesan(context, 'Tersimpan');
                  } else {
                    tampilkanPesan(context, 'Isian belum benar');
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String sub;
  final VoidCallback onTap;
  final bool bahaya;

  const _Menu({
    required this.ikon,
    required this.judul,
    required this.sub,
    required this.onTap,
    this.bahaya = false,
  });

  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        leading: Icon(ikon, color: bahaya ? Warna.merah : Warna.hijau),
        title: Text(judul,
            style: Huruf.isi(15, tebal: FontWeight.w600, warna: bahaya ? Warna.merah : Warna.teks)),
        subtitle: Text(sub,
            maxLines: 2, overflow: TextOverflow.ellipsis, style: Huruf.isi(12.5, warna: Warna.abu)),
        trailing: Icon(Icons.chevron_right, color: Warna.abu),
      );
}

extension on String {
  String ifEmpty(String ganti) => isEmpty ? ganti : this;
}

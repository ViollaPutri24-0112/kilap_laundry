import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/format.dart';
import '../models/layanan.dart';
import '../models/order.dart';
import '../models/pengaturan.dart';
import '../widgets/voucher.dart';
import '../pages/order_baru_page.dart' show Penghitung;
import '../services/auth_service.dart';
import '../services/data_laundry.dart';
import '../theme/app_theme.dart';
import '../widgets/animasi.dart';
import '../widgets/logo_kilap.dart';
import '../widgets/ui_dasar.dart';
import 'pelanggan_shell.dart';
import 'terima_kasih_page.dart';
import 'profil_sheet.dart';

// =====================================================================
//  PESAN ANTAR-JEMPUT (pelanggan)
//  Pilih layanan & perkiraan berat -> alamat & zona -> jadwal -> bayar.
//  Berat asli ditimbang kasir saat cucian sampai di laundry.
// =====================================================================

class PesanPage extends StatefulWidget {
  const PesanPage({super.key});

  @override
  State<PesanPage> createState() => _PesanPageState();
}

class _PesanPageState extends State<PesanPage> {
  String? _layananId;
  double _jumlah = 3;
  final _kg = TextEditingController(text: '3');
  final _catatan = TextEditingController();
  int _jadwal = 0;
  int _bayar = 0;
  bool _mengirim = false;
  final _kodePromo = TextEditingController();
  Promo? _promo;
  String? _galatPromo;

  bool _kodeManual = false;

  void _pakaiPromo(int estimasi) {
    final kode = _kodePromo.text.trim();
    if (kode.isEmpty) return;
    final p = DataLaundry.instance.pengaturan.promo(kode);
    FocusScope.of(context).unfocus();
    setState(() {
      if (p == null) {
        _galatPromo = 'Kode voucher tidak ditemukan';
      } else if (!p.bisaDipakai(estimasi)) {
        _galatPromo = 'Minimal ${rupiah(p.minimal)}';
      } else {
        _promo = p;
        _galatPromo = null;
      }
    });
  }

  /// Voucher yang dipilih dari Beranda.
  void _dariVoucher() {
    final kode = voucherDipilih.value;
    if (kode == null) return;
    final p = DataLaundry.instance.pengaturan.promo(kode);
    if (p != null && mounted) setState(() => _promo = p);
    voucherDipilih.value = null;
  }

  static const _metode = [
    (MetodeBayar.tunai, 'Bayar saat diantar', 'Tunai ke kurir', Icons.payments_outlined),
    (MetodeBayar.qris, 'QRIS', 'Scan QR dari aplikasi bank / e-wallet', Icons.qr_code_2),
    (MetodeBayar.transfer, 'Transfer bank', 'Virtual account, cek otomatis', Icons.account_balance),
    (MetodeBayar.ewallet, 'E-wallet', 'GoPay, OVO, DANA, ShopeePay', Icons.account_balance_wallet_outlined),
  ];
  int _bank = 0;
  int _dompet = 0;

  /// Teks metode yang disimpan, misal "Transfer BCA" atau "E-wallet DANA".
  String _metodeTeks() => switch (_metode[_bayar].$1) {
        MetodeBayar.transfer => 'Transfer ${MetodeBayar.bank[_bank]}',
        MetodeBayar.ewallet => 'E-wallet ${MetodeBayar.dompet[_dompet]}',
        final m => m,
      };

  Widget _pilihanSub(List<String> daftar, int dipilih, ValueChanged<int> onPilih) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < daftar.length; i++)
              ChoiceChip(
                avatar: CircleAvatar(
                  backgroundColor: i == dipilih ? Colors.white : Warna.hijauMuda,
                  child: Text(daftar[i][0],
                      style: Huruf.isi(11, tebal: FontWeight.w700, warna: Warna.hijau)),
                ),
                label: Text(daftar[i]),
                selected: i == dipilih,
                showCheckmark: false,
                onSelected: (_) => onPilih(i),
                selectedColor: Warna.hijau,
                backgroundColor: Warna.kartu,
                side: BorderSide(color: i == dipilih ? Warna.hijau : Warna.garis),
                labelStyle: Huruf.isi(13,
                    tebal: FontWeight.w600, warna: i == dipilih ? Colors.white : Warna.teks),
              ),
          ],
        ),
      );

  @override
  void initState() {
    super.initState();
    _layananId = layananDipilih.value;
    layananDipilih.addListener(_dariBeranda);
    voucherDipilih.addListener(_dariVoucher);
    WidgetsBinding.instance.addPostFrameCallback((_) => _dariVoucher());
  }

  @override
  void dispose() {
    layananDipilih.removeListener(_dariBeranda);
    voucherDipilih.removeListener(_dariVoucher);
    _kg.dispose();
    _catatan.dispose();
    _kodePromo.dispose();
    super.dispose();
  }

  void _dariBeranda() {
    final id = layananDipilih.value;
    if (id != null) setState(() => _layananId = id);
  }

  /// 4 pilihan jadwal: hari ini & besok, pagi & siang.
  List<(String, String)> get _pilihanJadwal {
    final kini = DateTime.now();
    final besok = kini.add(const Duration(days: 1));
    return [
      ('Hari ini', '${tglHari(kini)}, 08.00–12.00'),
      ('Hari ini', '${tglHari(kini)}, 12.00–16.00'),
      ('Besok', '${tglHari(besok)}, 08.00–12.00'),
      ('Besok', '${tglHari(besok)}, 12.00–16.00'),
    ];
  }

  Layanan? _layanan(DataLaundry d) {
    if (d.layanan.isEmpty) return null;
    return d.layanan.firstWhere((l) => l.id == _layananId, orElse: () => d.layanan.first);
  }

  Future<void> _kirim() async {
    final d = DataLaundry.instance;
    final a = AuthService.instance.akun!;
    final l = _layanan(d);
    final zona = d.pengaturan.zona(a.zonaNama);
    if (l == null) return;
    if (a.wa.isEmpty || a.alamat.isEmpty || zona == null) {
      tampilkanPesan(context, 'Lengkapi WhatsApp, alamat, dan zona dulu');
      profilSheet(context);
      return;
    }
    if (_jumlah <= 0) {
      tampilkanPesan(context, 'Isi perkiraan berat / jumlah');
      return;
    }
    setState(() => _mengirim = true);
    try {
      final o = await d.pesanAntarJemput(
        pelanggan: a,
        items: [
          ItemOrder(layananId: l.id, nama: l.nama, harga: l.harga, satuan: l.satuan, jumlah: _jumlah),
        ],
        zona: zona,
        jadwal: _pilihanJadwal[_jadwal].$2,
        metode: _metodeTeks(),
        catatan: _catatan.text,
        promo: _promo != null && _promo!.bisaDipakai((l.harga * _jumlah).round()) ? _promo : null,
      );
      if (!mounted) return;
      setState(() => _mengirim = false);
      _catatan.clear();
      _kodePromo.clear();
      _promo = null;
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => TerimaKasihPage(order: o)),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _mengirim = false);
        tampilkanPesan(context, 'Gagal memesan: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([DataLaundry.instance, AuthService.instance]),
      builder: (context, _) {
        final d = DataLaundry.instance;
        final a = AuthService.instance.akun;
        final l = _layanan(d);
        if (a == null) return const SizedBox();
        final zona = d.pengaturan.zona(a.zonaNama);
        final estimasi = l == null ? 0 : (l.harga * _jumlah).round();
        final ongkir = zona?.ongkir ?? 0;
        final potongan = _promo == null || !_promo!.bisaDipakai(estimasi)
            ? 0
            : (estimasi * _promo!.persen / 100).round();
        return ListView(
          padding: const EdgeInsets.only(bottom: 28),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(children: [LogoKilap(ukuranDaun: 28, ukuranTeks: 22), Spacer(), TombolTema()]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Muncul(child: Text('Pesan Antar-Jemput', style: Huruf.judul(32))),
            ),

            // ---------- 1. Layanan ----------
            const _Judul('1. Pilih layanan'),
            if (l == null)
              const PesanKosong('Daftar layanan belum tersedia.')
            else ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final x in d.layanan)
                      ChoiceChip(
                        label: Text('${x.nama} · ${rupiah(x.harga)}/${x.satuan}'),
                        selected: x.id == l.id,
                        showCheckmark: false,
                        selectedColor: Warna.hijau,
                        backgroundColor: Warna.kartu,
                        side: BorderSide(color: x.id == l.id ? Warna.hijau : Warna.garis),
                        labelStyle: Huruf.isi(13,
                            tebal: FontWeight.w600, warna: x.id == l.id ? Colors.white : Warna.teks),
                        onSelected: (_) => setState(() {
                          _layananId = x.id;
                          _jumlah = x.kiloan ? 3 : 1;
                          _kg.text = '3';
                        }),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 14, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.kiloan ? 'Perkiraan berat (boleh koma)' : 'Jumlah ${l.satuan}',
                        style: Huruf.isi(14),
                      ),
                    ),
                    if (l.kiloan)
                      SizedBox(
                        width: 100,
                        child: TextField(
                          controller: _kg,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                          textAlign: TextAlign.right,
                          style: Huruf.isi(17, tebal: FontWeight.w700),
                          onChanged: (v) => setState(
                              () => _jumlah = double.tryParse(v.replaceAll(',', '.')) ?? 0),
                          decoration: InputDecoration(
                            isDense: true,
                            suffixText: 'kg',
                            filled: true,
                            fillColor: Warna.kartu,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      )
                    else
                      Penghitung(
                        nilai: _jumlah.toInt(),
                        satuan: l.satuan,
                        onUbah: (v) => setState(() => _jumlah = v.toDouble()),
                      ),
                  ],
                ),
              ),
            ],

            // ---------- 2. Alamat ----------
            const _Judul('2. Alamat penjemputan'),
            Kartu(
              onTap: () => profilSheet(context),
              padding: EdgeInsets.zero,
              child: Column(
                children: [
              Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.location_on, color: Warna.hijau, size: 26),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.alamat.isEmpty ? 'Alamat belum diisi' : a.alamat,
                            style: Huruf.isi(14.5,
                                tebal: FontWeight.w600,
                                warna: a.alamat.isEmpty ? Warna.merah : Warna.teks)),
                        const SizedBox(height: 2),
                        Text(
                          zona == null
                              ? 'Zona belum dipilih'
                              : '${zona.nama} · ongkir ${rupiah(zona.ongkir)}',
                          style: Huruf.isi(12.5, warna: zona == null ? Warna.merah : Warna.abu),
                        ),
                        Text(a.wa.isEmpty ? 'WhatsApp belum diisi' : 'WA ${a.wa}',
                            style: Huruf.isi(12.5, warna: a.wa.isEmpty ? Warna.merah : Warna.abu)),
                      ],
                    ),
                  ),
                  Text('Ubah', style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.hijau)),
                ],
              ),
              ),
                  SizedBox(
                    height: 110,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset('assets/images/map.jpg', fit: BoxFit.cover),
                        if (Tema.instance.gelap) const ColoredBox(color: Color(0x88000000)),
                        Center(
                          child: Berdenyut(
                            child: Icon(Icons.location_on_rounded, color: Warna.oranye, size: 38),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ---------- 3. Jadwal ----------
            const _Judul('3. Pilih jadwal penjemputan'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  for (var i = 0; i < _pilihanJadwal.length; i++) ...[
                    if (i > 0) const SizedBox(width: 7),
                    Expanded(child: _kotakJadwal(i)),
                  ],
                ],
              ),
            ),

            // ---------- 4. Pembayaran ----------
            const _Judul('4. Metode pembayaran'),
            Kartu(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < _metode.length; i++)
                    Container(
                      color: i == _bayar ? Warna.hijauPilih : null,
                      child: Column(children: [
                        ListTile(
                          onTap: () => setState(() => _bayar = i),
                          leading: Icon(_metode[i].$4, color: Warna.hijau, size: 28),
                          title: Text(_metode[i].$2, style: Huruf.isi(14.5, tebal: FontWeight.w700)),
                          subtitle: Text(_metode[i].$3, style: Huruf.isi(12.5, warna: Warna.abu)),
                          trailing: Icon(
                              i == _bayar ? Icons.radio_button_checked : Icons.radio_button_off,
                              color: Warna.hijau),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 250),
                          child: i != _bayar
                              ? const SizedBox(width: double.infinity)
                              : switch (_metode[i].$1) {
                                  MetodeBayar.transfer =>
                                    _pilihanSub(MetodeBayar.bank, _bank, (v) => setState(() => _bank = v)),
                                  MetodeBayar.ewallet =>
                                    _pilihanSub(MetodeBayar.dompet, _dompet, (v) => setState(() => _dompet = v)),
                                  _ => const SizedBox(width: double.infinity),
                                },
                        ),
                      ]),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _catatan,
                decoration: InputDecoration(
                  labelText: 'Catatan untuk kurir / laundry (opsional)',
                  hintText: 'Contoh: rumah pagar hijau, jangan pakai pewangi',
                  filled: true,
                  fillColor: Warna.kartu,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),

            // ---------- Voucher ----------
            _Judul('Voucher untukmu', aksi: _kodeManual ? null : 'Punya kode?', onAksi: () => setState(() => _kodeManual = true)),
            SizedBox(
              height: 120,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                children: [
                  for (final v in d.pengaturan.daftarPromo)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: KartuVoucher(
                        promo: v,
                        hargaLayanan: estimasi,
                        dipakai: _promo?.kode == v.kode,
                        onPakai: () => setState(() {
                          _promo = _promo?.kode == v.kode ? null : v;
                          _galatPromo = null;
                        }),
                      ),
                    ),
                ],
              ),
            ),
            if (_kodeManual && _promo == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _kodePromo,
                        textCapitalization: TextCapitalization.characters,
                        onSubmitted: (_) => _pakaiPromo(estimasi),
                        decoration: InputDecoration(
                          hintText: 'Ketik kode voucher',
                          prefixIcon: Icon(Icons.local_offer_outlined, color: Warna.hijau),
                          errorText: _galatPromo,
                          filled: true,
                          fillColor: Warna.kartu,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 56,
                      child: FilledButton(
                        onPressed: () => _pakaiPromo(estimasi),
                        style: FilledButton.styleFrom(
                          backgroundColor: Warna.hijau,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Pakai'),
                      ),
                    ),
                  ],
                ),
              ),
            if (_promo != null && !_promo!.bisaDipakai(estimasi))
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                child: Text(
                  'Voucher ${_promo!.kode} butuh minimal ${rupiah(_promo!.minimal)}. Tambah jumlah cucian dulu.',
                  style: Huruf.isi(12.5, warna: Warna.merah),
                ),
              ),

            // ---------- Ringkasan ----------
            Kartu(
              margin: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Detail pesanan', style: Huruf.isi(15, tebal: FontWeight.w700)),
                  const SizedBox(height: 8),
                  if (l != null)
                    _baris('${l.nama} (${angka(_jumlah)} ${l.satuan})', rupiah(estimasi)),
                  if (potongan > 0) _baris('Promo ${_promo!.kode} (−${_promo!.persen}%)', '−${rupiah(potongan)}'),
                  _baris('Ongkir antar-jemput', zona == null ? 'Pilih zona' : rupiah(ongkir)),
                  Divider(height: 20, color: Warna.garis),
                  Row(children: [
                    Text('Perkiraan total', style: Huruf.isi(15, tebal: FontWeight.w700)),
                    const Spacer(),
                    Text(rupiah(estimasi - potongan + ongkir),
                        style: Huruf.isi(20, tebal: FontWeight.w700, warna: Warna.hijau)),
                  ]),
                  const SizedBox(height: 4),
                  Text('Total akhir mengikuti hasil timbang.',
                      style: Huruf.isi(12, warna: Warna.abu)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: TombolUtama(
                teks: _mengirim ? 'Memproses...' : 'Pesan Kurir Sekarang',
                ikonDepan: Icons.local_shipping,
                onPressed: _mengirim || l == null ? null : _kirim,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _kotakJadwal(int i) {
    final j = _pilihanJadwal[i];
    final on = i == _jadwal;
    final warna = on ? Colors.white : Warna.teks;
    return Material(
      color: on ? Warna.hijau : Warna.kartu,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: on ? Warna.hijau : Warna.garis),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _jadwal = i),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
          child: Column(
            children: [
              Icon(Icons.calendar_today_outlined, size: 20, color: warna),
              const SizedBox(height: 4),
              Text(j.$1, style: Huruf.isi(12, tebal: FontWeight.w700, warna: warna)),
              Text(j.$2.split(', ').last,
                  textAlign: TextAlign.center, style: Huruf.isi(10.5, warna: warna)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _baris(String kiri, String kanan) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Expanded(child: Text(kiri, style: Huruf.isi(14))),
            Text(kanan, style: Huruf.isi(14, tebal: FontWeight.w600)),
          ],
        ),
      );
}

class _Judul extends StatelessWidget {
  final String teks;
  final String? aksi;
  final VoidCallback? onAksi;
  const _Judul(this.teks, {this.aksi, this.onAksi});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 22, aksi == null ? 20 : 8, 10),
        child: Row(children: [
          Expanded(child: Text(teks, style: Huruf.isi(17, tebal: FontWeight.w700, warna: Warna.hijau))),
          if (aksi != null)
            TextButton(
              onPressed: onAksi,
              child: Text(aksi!, style: Huruf.isi(13, tebal: FontWeight.w700, warna: Warna.oranye)),
            ),
        ]),
      );
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/layanan.dart';
import '../models/order.dart';
import '../services/data_laundry.dart';
import '../services/whatsapp.dart';
import '../theme/app_theme.dart';
import '../widgets/hiasan.dart';
import '../widgets/ui_dasar.dart';
import 'app_shell.dart';
import 'papan_order_page.dart' show KepalaKilap;

// =====================================================================
//  ORDER BARU
//  Isi yang perlu saja. Nota bisa langsung dikirim ke WhatsApp.
// =====================================================================

enum _CaraBayar { nanti, lunas, dp }

class OrderBaruPage extends StatefulWidget {
  const OrderBaruPage({super.key});

  @override
  State<OrderBaruPage> createState() => _OrderBaruPageState();
}

class _OrderBaruPageState extends State<OrderBaruPage> {
  final _nama = TextEditingController();
  final _wa = TextEditingController();
  final _catatan = TextEditingController();
  final _dp = TextEditingController();

  /// Jumlah per layanan (id -> jumlah).
  final Map<String, double> _jumlah = {};
  final Map<String, TextEditingController> _kolomKg = {};
  final Map<String, int> _isi = {};
  _CaraBayar _cara = _CaraBayar.nanti;
  String _metode = MetodeBayar.tunai;
  bool _menyimpan = false;

  @override
  void dispose() {
    for (final c in [_nama, _wa, _catatan, _dp, ..._kolomKg.values]) {
      c.dispose();
    }
    super.dispose();
  }

  void _reset() {
    _nama.clear();
    _wa.clear();
    _catatan.clear();
    _dp.clear();
    for (final c in _kolomKg.values) {
      c.clear();
    }
    setState(() {
      _jumlah.clear();
      _isi.clear();
      _cara = _CaraBayar.nanti;
      _metode = MetodeBayar.tunai;
    });
  }

  List<ItemOrder> get _items {
    final d = DataLaundry.instance;
    return [
      for (final l in d.layanan)
        if ((_jumlah[l.id] ?? 0) > 0)
          ItemOrder(
            layananId: l.id,
            nama: l.nama,
            harga: l.harga,
            satuan: l.satuan,
            jumlah: _jumlah[l.id]!,
          ),
    ];
  }

  int get _total => _items.fold(0, (a, i) => a + i.subtotal);

  TextEditingController _kolom(String id) =>
      _kolomKg.putIfAbsent(id, () => TextEditingController());

  Future<void> _simpan() async {
    final nama = _nama.text.trim();
    final items = _items;
    if (nama.isEmpty) {
      tampilkanPesan(context, 'Isi nama pelanggan');
      return;
    }
    if (items.isEmpty) {
      tampilkanPesan(context, 'Isi berat/jumlah minimal satu layanan');
      return;
    }

    Pembayaran? bayar;
    if (_cara == _CaraBayar.lunas) {
      bayar = Pembayaran(jumlah: _total, metode: _metode, waktu: DateTime.now(),
          kasir: DataLaundry.instance.namaKasir);
    } else if (_cara == _CaraBayar.dp) {
      final n = int.tryParse(_dp.text) ?? 0;
      if (n <= 0 || n >= _total) {
        tampilkanPesan(context, 'Nominal DP harus lebih dari 0 dan kurang dari total');
        return;
      }
      bayar = Pembayaran(jumlah: n, metode: _metode, waktu: DateTime.now(),
          kasir: DataLaundry.instance.namaKasir);
    }

    setState(() => _menyimpan = true);
    final o = await DataLaundry.instance.buatOrder(
      nama: nama,
      wa: _wa.text,
      items: items,
      isi: Map.of(_isi)..removeWhere((k, v) => v <= 0),
      catatan: _catatan.text,
      bayar: bayar,
    );
    if (!mounted) return;
    setState(() => _menyimpan = false);
    _reset();
    await _setelahSimpan(o);
    bukaTab(MenuTab.order);
  }

  Future<void> _setelahSimpan(OrderLaundry o) {
    final p = DataLaundry.instance.pengaturan;
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(Icons.check_circle, color: Warna.hijau, size: 30),
                const SizedBox(width: 10),
                Text('Order ${o.kode} tersimpan', style: Huruf.judul(24)),
              ]),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Warna.hijauLembut,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(teksNota(o, p).replaceAll('*', ''),
                    style: Huruf.isi(13.5, tinggi: 1.45)),
              ),
              const SizedBox(height: 16),
              if (o.wa.isNotEmpty)
                TombolUtama(
                  teks: 'Kirim nota ke WhatsApp',
                  ikonDepan: Icons.chat,
                  panah: false,
                  onPressed: () {
                    Navigator.pop(ctx);
                    kirimWa(o.wa, teksNota(o, p));
                  },
                )
              else
                Text('Nomor WhatsApp tidak diisi, jadi nota tidak dikirim.',
                    style: Huruf.isi(13, warna: Warna.abu)),
              const SizedBox(height: 6),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text('Selesai', style: Huruf.isi(15, warna: Warna.hijau)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DataLaundry.instance,
      builder: (context, _) {
        final d = DataLaundry.instance;
        final cari = _nama.text.trim().toLowerCase();
        final saran = cari.length < 2
            ? <MapEntry<String, String>>[]
            : d.pelanggan
                .where((e) => e.key.toLowerCase().contains(cari) && e.key.toLowerCase() != cari)
                .take(4)
                .toList();
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 20),
                children: [
                  const KepalaKilap(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: Text('Order baru', style: Huruf.judul(32)),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                    child: Text(
                        'Catat cucian pelanggan, nota langsung terkirim.',
                        style: Huruf.isi(14, warna: Warna.abu, tinggi: 1.4)),
                  ),

                  // ---------- Pelanggan ----------
                  const _Judul('Pelanggan'),
                  _Isian(label: 'Nama', controller: _nama, petunjuk: 'Contoh: Dodi',
                      onChanged: (_) => setState(() {})),
                  if (saran.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                      child: Wrap(
                        spacing: 8,
                        children: [
                          for (final s in saran)
                            ActionChip(
                              avatar: const Icon(Icons.person_outline, size: 16),
                              label: Text(s.key),
                              onPressed: () => setState(() {
                                _nama.text = s.key;
                                _wa.text = s.value;
                              }),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 10),
                  _Isian(
                    label: 'Nomor WhatsApp (untuk kirim nota)',
                    controller: _wa,
                    petunjuk: '0812 3456 7890',
                    keyboard: TextInputType.phone,
                  ),

                  // ---------- Layanan ----------
                  const _Judul('Layanan'),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Text('Isi berat dalam kg, boleh koma (3,5).',
                        style: Huruf.isi(12.5, warna: Warna.abu)),
                  ),
                  if (d.layanan.isEmpty)
                    const PesanKosong('Belum ada layanan. Tambahkan di menu Layanan.'),
                  for (final l in d.layanan) _barisLayanan(l),

                  // ---------- Rincian isi ----------
                  const _Judul('Rincian isi (opsional)'),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Text('Agar tidak ada yang tertukar.',
                        style: Huruf.isi(12.5, warna: Warna.abu)),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: Warna.kartu,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Warna.garis),
                    ),
                    child: Column(
                      children: [
                        for (final nama in d.pengaturan.daftarIsi) _barisIsi(nama),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _Isian(
                    label: 'Catatan (opsional)',
                    controller: _catatan,
                    petunjuk: 'Contoh: noda di kerah, jangan pakai pewangi',
                  ),

                  // ---------- Pembayaran ----------
                  const _Judul('Pembayaran'),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: SegmentedButton<_CaraBayar>(
                      segments: const [
                        ButtonSegment(value: _CaraBayar.nanti, label: Text('Bayar nanti')),
                        ButtonSegment(value: _CaraBayar.lunas, label: Text('Lunas')),
                        ButtonSegment(value: _CaraBayar.dp, label: Text('DP')),
                      ],
                      selected: {_cara},
                      showSelectedIcon: false,
                      onSelectionChanged: (s) => setState(() => _cara = s.first),
                      style: SegmentedButton.styleFrom(
                        selectedBackgroundColor: Warna.hijau,
                        selectedForegroundColor: Colors.white,
                        backgroundColor: Warna.kartu,
                      ),
                    ),
                  ),
                  if (_cara != _CaraBayar.nanti) ...[
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: PilihMetode(
                          nilai: _metode, onPilih: (m) => setState(() => _metode = m)),
                    ),
                  ],
                  if (_cara == _CaraBayar.dp) ...[
                    const SizedBox(height: 10),
                    _Isian(
                      label: 'Nominal DP (Rp)',
                      controller: _dp,
                      petunjuk: 'Contoh: 10000',
                      keyboard: TextInputType.number,
                      angkaSaja: true,
                    ),
                  ],
                ],
              ),
            ),

            // ---------- Total + simpan ----------
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              decoration: BoxDecoration(
                color: Warna.kartu,
                border: Border(top: BorderSide(color: Warna.garis)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text('Total', style: Huruf.isi(15, tebal: FontWeight.w600)),
                      const Spacer(),
                      Text(rupiah(_total),
                          style: Huruf.isi(22, tebal: FontWeight.w700, warna: Warna.hijau)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TombolUtama(
                    teks: _menyimpan ? 'Menyimpan...' : 'Simpan order',
                    panah: false,
                    onPressed: _menyimpan ? null : _simpan,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _barisLayanan(Layanan l) {
    final n = _jumlah[l.id] ?? 0;
    final dipilih = n > 0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      decoration: BoxDecoration(
        color: dipilih ? Warna.hijauPilih : Warna.kartu,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: dipilih ? Warna.hijau : Warna.garis, width: dipilih ? 1.5 : 1),
      ),
      child: Row(
        children: [
          GambarLayanan(l, ukuran: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.nama, style: Huruf.isi(15, tebal: FontWeight.w700)),
                Text('${rupiah(l.harga)}/${l.satuan} · ${l.durasiTeks}',
                    style: Huruf.isi(12.5, warna: Warna.abu)),
              ],
            ),
          ),
          if (l.kiloan)
            SizedBox(
              width: 92,
              child: TextField(
                controller: _kolom(l.id),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                textAlign: TextAlign.right,
                style: Huruf.isi(17, tebal: FontWeight.w700),
                onChanged: (v) => setState(() {
                  _jumlah[l.id] = double.tryParse(v.replaceAll(',', '.')) ?? 0;
                }),
                decoration: InputDecoration(
                  isDense: true,
                  suffixText: 'kg',
                  hintText: '0',
                  filled: true,
                  fillColor: Warna.krem,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            )
          else
            Penghitung(
              nilai: n.toInt(),
              satuan: l.satuan,
              onUbah: (v) => setState(() => _jumlah[l.id] = v.toDouble()),
            ),
        ],
      ),
    );
  }

  Widget _barisIsi(String nama) {
    final n = _isi[nama] ?? 0;
    return Container(
      color: n > 0 ? Warna.hijauPilih : null,
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
      child: Row(
        children: [
          Expanded(child: Text(nama, style: Huruf.isi(15))),
          Penghitung(nilai: n, onUbah: (v) => setState(() => _isi[nama] = v)),
        ],
      ),
    );
  }
}

/// Tombol − angka + .
class Penghitung extends StatelessWidget {
  final int nilai;
  final String satuan;
  final ValueChanged<int> onUbah;
  const Penghitung({super.key, required this.nilai, required this.onUbah, this.satuan = ''});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: nilai > 0 ? () => onUbah(nilai - 1) : null,
            icon: const Icon(Icons.remove_circle_outline),
            color: Warna.hijau,
          ),
          SizedBox(
            width: satuan.isEmpty ? 26 : 62,
            child: Text(satuan.isEmpty ? '$nilai' : '$nilai $satuan',
                textAlign: TextAlign.center,
                style: Huruf.isi(15, tebal: FontWeight.w700)),
          ),
          IconButton(
            onPressed: () => onUbah(nilai + 1),
            icon: const Icon(Icons.add_circle),
            color: Warna.hijau,
          ),
        ],
      );
}

/// Pilihan metode bayar: Tunai / QRIS / Transfer.
class PilihMetode extends StatelessWidget {
  final String nilai;
  final ValueChanged<String> onPilih;
  const PilihMetode({super.key, required this.nilai, required this.onPilih});

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        children: [
          for (final m in MetodeBayar.semua)
            ChoiceChip(
              label: Text(m),
              selected: nilai == m,
              showCheckmark: false,
              onSelected: (_) => onPilih(m),
              selectedColor: Warna.hijau,
              backgroundColor: Warna.kartu,
              side: BorderSide(color: nilai == m ? Warna.hijau : Warna.garis),
              labelStyle: Huruf.isi(13.5,
                  tebal: FontWeight.w600, warna: nilai == m ? Colors.white : Warna.teks),
            ),
        ],
      );
}

class _Judul extends StatelessWidget {
  final String teks;
  const _Judul(this.teks);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
        child: Text(teks, style: Huruf.isi(16, tebal: FontWeight.w700)),
      );
}

class _Isian extends StatelessWidget {
  final String label;
  final String petunjuk;
  final TextEditingController controller;
  final TextInputType? keyboard;
  final bool angkaSaja;
  final ValueChanged<String>? onChanged;

  const _Isian({
    required this.label,
    required this.controller,
    required this.petunjuk,
    this.keyboard,
    this.angkaSaja = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Huruf.isi(13, warna: Warna.abu)),
            const SizedBox(height: 4),
            TextField(
              controller: controller,
              keyboardType: keyboard,
              onChanged: onChanged,
              inputFormatters: angkaSaja ? [FilteringTextInputFormatter.digitsOnly] : null,
              style: Huruf.isi(15.5),
              decoration: InputDecoration(
                hintText: petunjuk,
                hintStyle: Huruf.isi(15, warna: Warna.samar),
                filled: true,
                fillColor: Warna.kartu,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Warna.garis),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Warna.hijau, width: 1.5),
                ),
              ),
            ),
          ],
        ),
      );
}

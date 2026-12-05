import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/awal.dart';
import '../models/layanan.dart';
import '../services/auth_service.dart';
import '../services/data_laundry.dart';
import '../theme/app_theme.dart';
import '../widgets/animasi.dart';
import '../widgets/hiasan.dart';
import '../widgets/ui_dasar.dart';
import 'papan_order_page.dart' show KepalaKilap;

// =====================================================================
//  LAYANAN & HARGA
// =====================================================================

class LayananPage extends StatelessWidget {
  const LayananPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([DataLaundry.instance, AuthService.instance]),
      builder: (context, _) {
        final list = DataLaundry.instance.layanan;
        final pemilik = AuthService.instance.akun?.pemilik ?? false;
        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const KepalaKilap(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Text('Layanan', style: Huruf.judul(32)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
              child: Text(
                  pemilik
                      ? 'Atur harga dan lama pengerjaan.'
                      : 'Daftar harga layanan.',
                  style: Huruf.isi(13.5, warna: Warna.abu)),
            ),
            for (final (i, l) in list.indexed)
              Muncul(urutan: i, child: Kartu(
                margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                onTap: pemilik ? () => formLayanan(context, l) : null,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    GambarLayanan(l, ukuran: 52),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.nama, style: Huruf.isi(15.5, tebal: FontWeight.w700)),
                          Text('${rupiah(l.harga)}/${l.satuan} · ${l.durasiTeks}',
                              style: Huruf.isi(13, warna: Warna.abu)),
                        ],
                      ),
                    ),
                    if (pemilik) Icon(Icons.edit_outlined, color: Warna.abu, size: 20),
                  ],
                ),
              )),
            if (pemilik)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: TombolUtama(
                teks: 'Tambah layanan',
                ikonDepan: Icons.add,
                panah: false,
                onPressed: () => formLayanan(context, null),
              ),
            ),
          ],
        );
      },
    );
  }
}

void formLayanan(BuildContext context, Layanan? l) {
  final nama = TextEditingController(text: l?.nama ?? '');
  final harga = TextEditingController(text: l == null ? '' : '${l.harga}');
  var satuan = l?.satuan ?? 'kg';
  var hari = (l?.durasiJam ?? 48) ~/ 24;
  var jamSisa = (l?.durasiJam ?? 48) % 24;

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
              Text(l == null ? 'Layanan baru' : 'Ubah layanan', style: Huruf.judul(24)),
              const SizedBox(height: 14),
              TextField(
                controller: nama,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                    labelText: 'Nama layanan', hintText: 'Contoh: Cuci setrika',
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: harga,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                    labelText: 'Harga', prefixText: 'Rp ', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              Text('Satuan', style: Huruf.isi(13, warna: Warna.abu)),
              Wrap(
                spacing: 8,
                children: [
                  for (final s in satuanPilihan)
                    ChoiceChip(
                      label: Text(s == 'kg' ? 'per kg (kiloan)' : 'per $s'),
                      selected: satuan == s,
                      showCheckmark: false,
                      selectedColor: Warna.hijauMuda,
                      onSelected: (_) => setLokal(() => satuan = s),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text('Lama pengerjaan', style: Huruf.isi(13, warna: Warna.abu)),
              Row(
                children: [
                  IconButton(
                      onPressed: hari > 0 ? () => setLokal(() => hari--) : null,
                      icon: const Icon(Icons.remove_circle_outline)),
                  Text('$hari hari', style: Huruf.isi(15, tebal: FontWeight.w700)),
                  IconButton(
                      onPressed: () => setLokal(() => hari++),
                      icon: const Icon(Icons.add_circle_outline)),
                  const SizedBox(width: 10),
                  IconButton(
                      onPressed: jamSisa > 0 ? () => setLokal(() => jamSisa--) : null,
                      icon: const Icon(Icons.remove_circle_outline)),
                  Text('$jamSisa jam', style: Huruf.isi(15, tebal: FontWeight.w700)),
                  IconButton(
                      onPressed: jamSisa < 23 ? () => setLokal(() => jamSisa++) : null,
                      icon: const Icon(Icons.add_circle_outline)),
                ],
              ),
              const SizedBox(height: 14),
              TombolUtama(
                teks: 'Simpan',
                panah: false,
                onPressed: () async {
                  final h = int.tryParse(harga.text) ?? 0;
                  final durasi = hari * 24 + jamSisa;
                  if (nama.text.trim().isEmpty || h <= 0 || durasi <= 0) {
                    tampilkanPesan(context, 'Isi nama, harga, dan lama pengerjaan');
                    return;
                  }
                  await DataLaundry.instance.simpanLayanan(Layanan(
                    id: l?.id ?? 'L${DateTime.now().millisecondsSinceEpoch}',
                    nama: nama.text.trim(),
                    harga: h,
                    satuan: satuan,
                    durasiJam: durasi,
                  ));
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
              if (l != null)
                Center(
                  child: TextButton.icon(
                    onPressed: () async {
                      Navigator.pop(ctx);
                      if (await konfirmasi(context, 'Hapus layanan?',
                          '${l.nama} tidak akan muncul lagi di order baru.',
                          ya: 'Hapus')) {
                        await DataLaundry.instance.hapusLayanan(l);
                      }
                    },
                    icon: Icon(Icons.delete_outline, color: Warna.merah),
                    label: Text('Hapus layanan', style: Huruf.isi(14, warna: Warna.merah)),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

import 'package:flutter/material.dart';

import '../models/pengaturan.dart';
import '../services/auth_service.dart';
import '../services/data_laundry.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_dasar.dart';

/// Lembar ubah profil pelanggan: nama, WhatsApp, alamat & zona antar-jemput.
Future<void> profilSheet(BuildContext context) {
  final a = AuthService.instance.akun!;
  final nama = TextEditingController(text: a.nama);
  final wa = TextEditingController(text: a.wa);
  final alamat = TextEditingController(text: a.alamat);
  var zona = a.zonaNama;

  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLokal) {
        final daftar = DataLaundry.instance.pengaturan.daftarZona;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 24, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Profil & alamat', style: Huruf.judul(26)),
                const SizedBox(height: 14),
                KotakInput(ikon: Icons.person_outline, label: 'Nama', petunjuk: 'Nama lengkap', controller: nama),
                const SizedBox(height: 12),
                KotakInput(
                  ikon: Icons.chat_outlined,
                  label: 'Nomor WhatsApp',
                  petunjuk: '08xxxxxxxxxx',
                  controller: wa,
                  jenisKeyboard: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                KotakInput(
                  ikon: Icons.home_outlined,
                  label: 'Alamat penjemputan',
                  petunjuk: 'Jalan, nomor rumah, RT/RW, kecamatan',
                  controller: alamat,
                ),
                const SizedBox(height: 16),
                Text('Zona antar-jemput',
                    style: Huruf.isi(15, tebal: FontWeight.w700, warna: Warna.hijau)),
                Text('Pilih yang paling sesuai jarak rumahmu ke laundry.',
                    style: Huruf.isi(12.5, warna: Warna.abu)),
                const SizedBox(height: 8),
                for (final Zona z in daftar)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: z.nama == zona ? Warna.hijauPilih : Warna.kartu,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: z.nama == zona ? Warna.hijau : Warna.garis),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => setLokal(() => zona = z.nama),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Icon(z.nama == zona ? Icons.radio_button_checked : Icons.radio_button_off,
                                  color: Warna.hijau),
                              const SizedBox(width: 10),
                              Expanded(child: Text(z.nama, style: Huruf.isi(14))),
                              Text(rupiah(z.ongkir),
                                  style: Huruf.isi(14, tebal: FontWeight.w700, warna: Warna.hijau)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                TombolUtama(
                  teks: 'Simpan',
                  panah: false,
                  onPressed: () async {
                    if (nama.text.trim().length < 2) {
                      tampilkanPesan(context, 'Isi nama');
                      return;
                    }
                    if (!RegExp(r'^0\d{8,13}$').hasMatch(wa.text.replaceAll(RegExp(r'[\s-]'), ''))) {
                      tampilkanPesan(context, 'Nomor WhatsApp diawali 0, contoh 081234567890');
                      return;
                    }
                    if (alamat.text.trim().length < 5) {
                      tampilkanPesan(context, 'Alamat belum lengkap');
                      return;
                    }
                    if (zona.isEmpty || DataLaundry.instance.pengaturan.zona(zona) == null) {
                      tampilkanPesan(context, 'Pilih zona antar-jemput');
                      return;
                    }
                    Navigator.pop(ctx);
                    try {
                      await AuthService.instance.ubahProfil(
                        nama: nama.text,
                        wa: wa.text.replaceAll(RegExp(r'[\s-]'), ''),
                        alamat: alamat.text,
                        zonaNama: zona,
                      );
                      if (context.mounted) tampilkanPesan(context, 'Profil disimpan');
                    } catch (e) {
                      if (context.mounted) tampilkanPesan(context, 'Gagal menyimpan: $e');
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

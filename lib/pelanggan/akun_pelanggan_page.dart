import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/data_laundry.dart';
import '../services/whatsapp.dart';
import '../theme/app_theme.dart';
import '../widgets/animasi.dart';
import '../widgets/logo_kilap.dart';
import '../widgets/ui_dasar.dart';
import 'profil_sheet.dart';

// =====================================================================
//  AKUN PELANGGAN
// =====================================================================

class AkunPelangganPage extends StatelessWidget {
  const AkunPelangganPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([AuthService.instance, DataLaundry.instance]),
      builder: (context, _) {
        final a = AuthService.instance.akun;
        final p = DataLaundry.instance.pengaturan;
        if (a == null) return const SizedBox();
        final zona = p.zona(a.zonaNama);
        Widget baris(IconData ikon, String label, String isi) => ListTile(
              leading: Icon(ikon, color: Warna.hijau),
              title: Text(label, style: Huruf.isi(12.5, warna: Warna.abu)),
              subtitle: Text(isi.isEmpty ? 'Belum diisi' : isi,
                  style: Huruf.isi(15, warna: isi.isEmpty ? Warna.merah : Warna.teks)),
            );
        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(children: [LogoKilap(ukuranDaun: 28, ukuranTeks: 22), Spacer(), TombolTema()]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: Text('Akun', style: Huruf.judul(32)),
            ),
            Kartu(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Warna.hijau,
                    child: Text(a.inisial,
                        style: Huruf.isi(22, tebal: FontWeight.w700, warna: Colors.white)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.nama, style: Huruf.isi(17, tebal: FontWeight.w700)),
                        Text(a.email, style: Huruf.isi(13, warna: Warna.abu)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Kartu(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  baris(Icons.chat_outlined, 'WhatsApp', a.wa),
                  baris(Icons.home_outlined, 'Alamat penjemputan', a.alamat),
                  baris(Icons.delivery_dining_outlined, 'Zona antar-jemput',
                      zona == null ? '' : '${zona.nama} · ongkir ${rupiah(zona.ongkir)}'),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
                    child: TombolKecil(
                      ikon: Icons.edit_outlined,
                      teks: 'Ubah profil & alamat',
                      penuh: true,
                      onPressed: () => profilSheet(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Kartu(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  if (p.waUsaha.isNotEmpty)
                    ListTile(
                      leading: Icon(Icons.support_agent, color: Warna.hijau),
                      title: Text('Hubungi ${p.namaLaundry}', style: Huruf.isi(15)),
                      subtitle: Text(p.waUsaha, style: Huruf.isi(12.5, warna: Warna.abu)),
                      trailing: Icon(Icons.chevron_right, color: Warna.abu),
                      onTap: () => kirimWa(p.waUsaha, 'Halo ${p.namaLaundry}, saya mau bertanya.'),
                    ),
                  if (p.alamat.isNotEmpty)
                    ListTile(
                      leading: Icon(Icons.storefront_outlined, color: Warna.hijau),
                      title: Text('Alamat laundry', style: Huruf.isi(15)),
                      subtitle: Text(p.alamat, style: Huruf.isi(12.5, warna: Warna.abu)),
                    ),
                  ListTile(
                    leading: Icon(Icons.logout, color: Warna.merah),
                    title: Text('Keluar', style: Huruf.isi(15, warna: Warna.merah)),
                    onTap: () async {
                      if (await konfirmasi(context, 'Keluar?', 'Kamu akan keluar dari akun ini.',
                          ya: 'Keluar')) {
                        await AuthService.instance.keluar();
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
}

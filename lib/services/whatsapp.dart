import 'package:url_launcher/url_launcher.dart';

import '../data/format.dart';
import '../models/order.dart';
import '../models/pengaturan.dart';
import '../theme/app_theme.dart';

// =====================================================================
//  PESAN WHATSAPP: nota, kabar siap diambil, tagihan
// =====================================================================

/// Semua bentuk nomor diubah ke format WhatsApp internasional:
/// 0812-3456-7890 / +62 812 3456 7890 / 812 3456 7890  ->  6281234567890
String nomorInternasional(String wa) {
  var n = wa.replaceAll(RegExp(r'[^0-9]'), '');
  if (n.startsWith('0')) n = '62${n.substring(1)}';
  if (n.startsWith('8')) n = '62$n';
  return n;
}

/// Nomor dianggap benar kalau setelah diubah panjangnya 10-15 angka.
bool nomorWaBenar(String wa) {
  final n = nomorInternasional(wa);
  return n.length >= 10 && n.length <= 15;
}

Future<bool> kirimWa(String wa, String pesan) {
  final uri = Uri.parse(
      'https://wa.me/${nomorInternasional(wa)}?text=${Uri.encodeComponent(pesan)}');
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

String _keteranganBayar(OrderLaundry o) {
  if (o.lunas) return 'LUNAS';
  if (o.dp) return 'DP ${rupiah(o.dibayar)}, sisa ${rupiah(o.sisa)}';
  return 'bayar saat ambil';
}

/// Nota setelah order disimpan.
String teksNota(OrderLaundry o, Pengaturan p) {
  final b = StringBuffer()
    ..writeln('Halo ${o.nama} 👋')
    ..writeln('Terima kasih sudah laundry di *${p.namaLaundry}*.')
    ..writeln()
    ..writeln('*Nota ${o.kode}* · ${tglNota(o.dibuat)}');
  for (final i in o.items) {
    b.writeln('${i.nama} ${angka(i.jumlah)} ${i.satuan} × ${rupiah(i.harga)} = ${rupiah(i.subtotal)}');
  }
  if (o.diskon > 0) b.writeln('Promo ${o.promoKode} (-${o.diskonPersen}%) = -${rupiah(o.diskon)}');
  if (o.ongkir > 0) b.writeln('Ongkir antar-jemput = ${rupiah(o.ongkir)}');
  if (o.ringkasanIsi.isNotEmpty) b.writeln('Isi: ${o.ringkasanIsi}');
  if (o.catatan.isNotEmpty) b.writeln('Catatan: ${o.catatan}');
  b
    ..writeln('*Total: ${rupiah(o.total)}* (${_keteranganBayar(o)})')
    ..writeln()
    ..writeln('Estimasi selesai: ${tglPendek(o.estimasi)}');
  if (p.alamat.isNotEmpty) b.writeln('Alamat: ${p.alamat}');
  return b.toString().trim();
}

/// Kabar cucian sudah selesai.
String teksSiap(OrderLaundry o, Pengaturan p) {
  final b = StringBuffer()
    ..writeln('Halo ${o.nama} 👋')
    ..writeln(o.antarJemput
        ? 'Cucian ${o.kode} (${o.ringkasanLayanan}) sudah *selesai* dan akan segera diantar kurir ${p.namaLaundry}.'
        : 'Cucian ${o.kode} (${o.ringkasanLayanan}) sudah *selesai* dan siap diambil di ${p.namaLaundry}.');
  if (!o.lunas) b.writeln('Sisa pembayaran: *${rupiah(o.sisa)}*.');
  b.writeln('Terima kasih 🙏');
  return b.toString().trim();
}

/// Pengingat cucian belum diambil.
String teksIngatkan(OrderLaundry o, Pengaturan p) {
  final hari = DateTime.now().difference(o.siapPada ?? o.estimasi).inDays;
  return 'Halo ${o.nama} 👋\n'
      'Cucian ${o.kode} sudah siap sejak $hari hari lalu dan masih menunggu di ${p.namaLaundry}.\n'
      '${o.lunas ? '' : 'Sisa pembayaran: *${rupiah(o.sisa)}*.\n'}'
      'Kapan bisa diambil? Terima kasih 🙏';
}

/// Tagihan untuk order yang belum lunas.
String teksTagih(OrderLaundry o, Pengaturan p) =>
    'Halo ${o.nama} 👋\n'
    'Mengingatkan pembayaran laundry ${o.kode} di ${p.namaLaundry}:\n'
    '${o.ringkasanLayanan}\n'
    'Total ${rupiah(o.total)}${o.dibayar > 0 ? ', sudah dibayar ${rupiah(o.dibayar)}' : ''}.\n'
    '*Sisa: ${rupiah(o.sisa)}*\n'
    'Bisa dibayar tunai, QRIS, atau transfer. Terima kasih 🙏';

/// Pesan kurir ke pelanggan.
String teksKurir(OrderLaundry o, Pengaturan p, {required bool jemput}) =>
    'Halo ${o.nama} 👋\n'
    'Saya kurir ${p.namaLaundry}, sedang menuju alamatmu untuk '
    '${jemput ? 'menjemput cucian' : 'mengantar cucian'} ${o.kode}.\n'
    '${!jemput && !o.lunas ? 'Total yang perlu dibayar: *${rupiah(o.sisa)}*.\n' : ''}'
    'Terima kasih 🙏';

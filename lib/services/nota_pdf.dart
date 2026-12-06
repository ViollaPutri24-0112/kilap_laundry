import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../data/format.dart';
import '../models/order.dart';
import '../theme/app_theme.dart' show rupiah;
import 'data_laundry.dart';

// =====================================================================
//  NOTA PESANAN (PDF) untuk pelanggan
//  Laptop/Chrome : langsung terunduh. HP : simpan / bagikan.
// =====================================================================

const _toska = PdfColor.fromInt(0xFF0E8C9B);
const _abu = PdfColor.fromInt(0xFF5E7782);
const _garis = PdfColor.fromInt(0xFFD5E6EA);

Future<void> unduhNota(OrderLaundry o) async {
  final p = DataLaundry.instance.pengaturan;
  final huruf = pw.Font.ttf(await rootBundle.load('assets/fonts/PlusJakartaSans-Regular.ttf'));
  final tebal = pw.Font.ttf(await rootBundle.load('assets/fonts/PlusJakartaSans-Bold.ttf'));
  final judul = pw.Font.ttf(await rootBundle.load('assets/fonts/DMSerifDisplay-Regular.ttf'));

  final doc = pw.Document(
    title: 'Nota ${o.kode} - ${p.namaLaundry}',
    author: p.namaLaundry,
    theme: pw.ThemeData.withFont(base: huruf, bold: tebal),
  );

  pw.Widget baris(String kiri, String kanan, {bool besar = false, PdfColor? warna}) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 3),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Text(kiri, style: pw.TextStyle(fontSize: besar ? 12 : 10, color: besar ? null : _abu)),
            ),
            pw.SizedBox(width: 12),
            pw.Text(kanan,
                style: pw.TextStyle(
                    fontSize: besar ? 14 : 10,
                    fontWeight: besar ? pw.FontWeight.bold : pw.FontWeight.normal,
                    color: warna)),
          ],
        ),
      );

  pw.Widget pemisah() => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 8),
        child: pw.Divider(color: _garis, thickness: 0.8, borderStyle: pw.BorderStyle.dashed),
      );

  doc.addPage(
    pw.Page(
      // Ukuran seperti struk (lebar 80 mm), tinggi menyesuaikan isi.
      pageFormat: const PdfPageFormat(80 * PdfPageFormat.mm, double.infinity, marginAll: 6 * PdfPageFormat.mm),
      build: (ctx) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Center(
            child: pw.Text(p.namaLaundry, style: pw.TextStyle(font: judul, fontSize: 20, color: _toska)),
          ),
          if (p.alamat.isNotEmpty)
            pw.Center(
              child: pw.Text(p.alamat,
                  textAlign: pw.TextAlign.center, style: const pw.TextStyle(fontSize: 8.5, color: _abu)),
            ),
          if (p.waUsaha.isNotEmpty)
            pw.Center(child: pw.Text('WA ${p.waUsaha}', style: const pw.TextStyle(fontSize: 8.5, color: _abu))),
          pemisah(),
          pw.Center(
            child: pw.Text('NOTA ${o.kode}', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
          ),
          pw.SizedBox(height: 6),
          baris('Pelanggan', o.nama),
          baris('Masuk', '${tglNota(o.dibuat)} ${jam(o.dibuat)}'),
          baris('Estimasi', '${tglNota(o.estimasi)} ${jam(o.estimasi)}'),
          baris('Status', o.labelStatus),
          if (o.antarJemput) baris('Alamat', o.alamat),
          pemisah(),
          for (final i in o.items) ...[
            pw.Text(i.nama, style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold)),
            baris('${angka(i.jumlah)} ${i.satuan} x ${rupiah(i.harga)}', rupiah(i.subtotal)),
          ],
          if (o.diskon > 0) baris('Promo ${o.promoKode} (-${o.diskonPersen}%)', '-${rupiah(o.diskon)}'),
          if (o.ongkir > 0) baris('Antar-jemput (${o.zonaNama.split(' ·').first})', rupiah(o.ongkir)),
          pemisah(),
          baris('TOTAL', rupiah(o.total), besar: true, warna: _toska),
          for (final b in o.pembayaran) baris('Bayar ${b.metode} ${tglNota(b.waktu)}', rupiah(b.jumlah)),
          if (!o.lunas && o.status != StatusOrder.batal) baris('Sisa bayar', rupiah(o.sisa), warna: PdfColors.orange800),
          pw.SizedBox(height: 6),
          pw.Center(
            child: pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: pw.BoxDecoration(
                color: o.lunas ? _toska : PdfColors.orange,
                borderRadius: pw.BorderRadius.circular(10),
              ),
              child: pw.Text(o.lunas ? 'LUNAS' : o.labelBayar.toUpperCase(),
                  style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
            ),
          ),
          pemisah(),
          pw.Center(
            child: pw.Text('Terima kasih sudah mencuci di ${p.namaLaundry}!',
                textAlign: pw.TextAlign.center, style: const pw.TextStyle(fontSize: 9, color: _abu)),
          ),
        ],
      ),
    ),
  );

  await Printing.sharePdf(
    bytes: await doc.save(),
    filename: 'Nota-KILAP-${o.kode.replaceAll('#', '')}.pdf',
  );
}

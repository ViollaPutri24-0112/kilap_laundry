import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../data/format.dart';
import '../models/order.dart';
import '../theme/app_theme.dart' show rupiah;
import 'data_laundry.dart';

// =====================================================================
//  LAPORAN KEUANGAN (PDF)
//  Laptop/Chrome : file langsung terunduh
//  HP            : muncul pilihan simpan / bagikan (WA, Drive, dll)
// =====================================================================

const _toska = PdfColor.fromInt(0xFF0E8C9B);
const _toskaMuda = PdfColor.fromInt(0xFFE3F5F7);
const _abu = PdfColor.fromInt(0xFF5E7782);
const _garis = PdfColor.fromInt(0xFFD5E6EA);

Future<void> unduhLaporan({
  required DateTime mulai,
  required DateTime akhir,
  required bool bulanan,
}) async {
  final d = DataLaundry.instance;
  final namaUsaha = d.pengaturan.namaLaundry;
  final bayar = d.pembayaranAntara(mulai, akhir).reversed.toList(); // urut lama -> baru
  final masuk = d.orderAntara(mulai, akhir)..sort((a, b) => a.dibuat.compareTo(b.dibuat));
  final belum = d.belumLunas;

  final total = bayar.fold(0, (a, b) => a + b.$2.jumlah);
  int per(String m) => bayar.where((b) => b.$2.metode == m).fold(0, (a, b) => a + b.$2.jumlah);
  final nilaiOrder = masuk.fold(0, (a, o) => a + o.total);
  final ongkir = masuk.fold(0, (a, o) => a + o.ongkir);
  final kg = masuk.fold(0.0, (a, o) => a + o.totalKg);
  final periode = bulanan ? bulanTahun(mulai) : tglPanjang(mulai);

  final huruf = pw.Font.ttf(await rootBundle.load('assets/fonts/PlusJakartaSans-Regular.ttf'));
  final hurufTebal = pw.Font.ttf(await rootBundle.load('assets/fonts/PlusJakartaSans-Bold.ttf'));
  final hurufJudul = pw.Font.ttf(await rootBundle.load('assets/fonts/DMSerifDisplay-Regular.ttf'));

  final doc = pw.Document(
    title: 'Laporan Keuangan $namaUsaha - $periode',
    author: namaUsaha,
    theme: pw.ThemeData.withFont(base: huruf, bold: hurufTebal),
  );

  pw.Widget kotak(String label, String nilai, {bool utama = false}) => pw.Expanded(
        child: pw.Container(
          padding: const pw.EdgeInsets.all(10),
          margin: const pw.EdgeInsets.only(right: 8),
          decoration: pw.BoxDecoration(
            color: utama ? _toska : _toskaMuda,
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(label,
                  style: pw.TextStyle(fontSize: 8.5, color: utama ? PdfColors.white : _abu)),
              pw.SizedBox(height: 3),
              pw.Text(nilai,
                  style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                      color: utama ? PdfColors.white : PdfColors.black)),
            ],
          ),
        ),
      );

  pw.Widget judul(String t) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 18, bottom: 6),
        child: pw.Text(t, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: _toska)),
      );

  pw.Widget tabel(List<String> kepala, List<List<String>> isi, {Set<int> kanan = const {}}) =>
      isi.isEmpty
          ? pw.Text('Tidak ada data.', style: const pw.TextStyle(fontSize: 9, color: _abu))
          : pw.TableHelper.fromTextArray(
              headers: kepala,
              data: isi,
              border: null,
              headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(color: _toska),
              cellStyle: const pw.TextStyle(fontSize: 8.5),
              cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
              rowDecoration: const pw.BoxDecoration(
                border: pw.Border(bottom: pw.BorderSide(color: _garis, width: 0.6)),
              ),
              oddRowDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFF5FAFB)),
              cellAlignments: {for (final k in kanan) k: pw.Alignment.centerRight},
            );

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(32, 30, 32, 30),
      header: (ctx) => ctx.pageNumber == 1
          ? pw.SizedBox()
          : pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 8),
              child: pw.Text('$namaUsaha · Laporan $periode',
                  style: const pw.TextStyle(fontSize: 8, color: _abu)),
            ),
      footer: (ctx) => pw.Row(
        children: [
          pw.Text('Dibuat ${tglNota(DateTime.now())}, ${jam(DateTime.now())}',
              style: const pw.TextStyle(fontSize: 8, color: _abu)),
          pw.Spacer(),
          pw.Text('Halaman ${ctx.pageNumber}/${ctx.pagesCount}',
              style: const pw.TextStyle(fontSize: 8, color: _abu)),
        ],
      ),
      build: (ctx) => [
        // ---------- Kop ----------
        pw.Container(
          padding: const pw.EdgeInsets.all(16),
          decoration: pw.BoxDecoration(color: _toska, borderRadius: pw.BorderRadius.circular(10)),
          child: pw.Row(
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(namaUsaha,
                        style: pw.TextStyle(font: hurufJudul, fontSize: 22, color: PdfColors.white)),
                    if (d.pengaturan.alamat.isNotEmpty)
                      pw.Text(d.pengaturan.alamat,
                          style: const pw.TextStyle(fontSize: 9, color: PdfColors.white)),
                  ],
                ),
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text('LAPORAN KEUANGAN',
                      style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                  pw.Text(periode, style: const pw.TextStyle(fontSize: 10, color: PdfColors.white)),
                ],
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 14),

        // ---------- Ringkasan ----------
        pw.Row(children: [
          kotak('Uang masuk', rupiah(total), utama: true),
          kotak('Order masuk', '${masuk.length} order'),
          kotak('Nilai order', rupiah(nilaiOrder)),
          kotak('Kiloan', '${angka(kg)} kg'),
        ]),
        pw.SizedBox(height: 8),
        pw.Row(children: [
          for (final m in MetodeBayar.semua) kotak(m, rupiah(per(m))),
          kotak('Ongkir antar-jemput', rupiah(ongkir)),
        ]),

        // ---------- Pembayaran ----------
        judul('Uang masuk (pembayaran)'),
        tabel(
          ['Tanggal', 'Order', 'Pelanggan', 'Metode', 'Dicatat', 'Jumlah'],
          [
            for (final (o, b) in bayar)
              [
                '${tglNota(b.waktu)} ${jam(b.waktu)}',
                o.kode,
                o.nama,
                b.metode,
                b.kasir,
                rupiah(b.jumlah),
              ],
          ],
          kanan: {5},
        ),
        if (bayar.isNotEmpty)
          pw.Container(
            alignment: pw.Alignment.centerRight,
            padding: const pw.EdgeInsets.only(top: 6, right: 6),
            child: pw.Text('Total ${rupiah(total)}',
                style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: _toska)),
          ),

        // ---------- Order masuk ----------
        judul('Order masuk'),
        tabel(
          ['Tanggal', 'Order', 'Pelanggan', 'Layanan', 'Status', 'Total'],
          [
            for (final o in masuk)
              [
                tglNota(o.dibuat),
                o.kode,
                o.nama,
                o.ringkasanLayanan,
                o.labelStatus,
                rupiah(o.total),
              ],
          ],
          kanan: {5},
        ),

        // ---------- Belum lunas ----------
        judul('Belum lunas (semua periode)'),
        tabel(
          ['Order', 'Pelanggan', 'Total', 'Dibayar', 'Sisa'],
          [
            for (final o in belum)
              [o.kode, o.nama, rupiah(o.total), rupiah(o.dibayar), rupiah(o.sisa)],
          ],
          kanan: {2, 3, 4},
        ),
      ],
    ),
  );

  final bagianNama = bulanan
      ? '${mulai.year}-${mulai.month.toString().padLeft(2, '0')}'
      : '${mulai.year}-${mulai.month.toString().padLeft(2, '0')}-${mulai.day.toString().padLeft(2, '0')}';
  await Printing.sharePdf(bytes: await doc.save(), filename: 'Laporan-KILAP-$bagianNama.pdf');
}

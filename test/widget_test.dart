import 'package:flutter_test/flutter_test.dart';
import 'package:kilap/models/order.dart';
import 'package:kilap/services/whatsapp.dart';
import 'package:kilap/models/pengaturan.dart';
import 'package:kilap/theme/app_theme.dart';

OrderLaundry contoh({List<Pembayaran> bayar = const []}) => OrderLaundry(
      nomor: 12,
      nama: 'Dodi',
      wa: '0812 3456 7890',
      items: const [
        ItemOrder(layananId: 'cs', nama: 'Cuci setrika', harga: 7000, satuan: 'kg', jumlah: 4),
      ],
      isi: const {'Kemeja': 5, 'Rok': 2},
      catatan: '',
      dibuat: DateTime(2026, 11, 30, 9, 14),
      estimasi: DateTime(2026, 12, 2, 9, 14),
      pembayaran: [...bayar],
    );

void main() {
  test('Total & status bayar', () {
    final o = contoh();
    expect(o.kode, '#0012');
    expect(o.total, 28000);
    expect(o.labelBayar, 'Belum bayar');
    o.pembayaran.add(Pembayaran(jumlah: 10000, metode: MetodeBayar.tunai, waktu: DateTime.now()));
    expect(o.labelBayar, 'DP');
    expect(o.sisa, 18000);
    o.pembayaran.add(Pembayaran(jumlah: 18000, metode: MetodeBayar.qris, waktu: DateTime.now()));
    expect(o.lunas, isTrue);
    expect(o.sisa, 0);
  });

  test('Antar-jemput: total termasuk ongkir', () {
    final o = OrderLaundry(
      nomor: 20,
      nama: 'Sari',
      wa: '081234567890',
      items: const [
        ItemOrder(layananId: 'cs', nama: 'Cuci setrika', harga: 7000, satuan: 'kg', jumlah: 3.5),
      ],
      isi: const {},
      catatan: '',
      dibuat: DateTime(2026, 12, 5),
      estimasi: DateTime(2026, 12, 7),
      antarJemput: true,
      ongkir: 10000,
      status: StatusOrder.jemput,
    );
    expect(o.subtotalLayanan, 24500);
    expect(o.total, 34500);
    expect(o.labelStatus, 'Menunggu dijemput');
    expect(OrderLaundry.dariMap(o.keMap()).ongkir, 10000);
  });

  test('Kiloan koma', () {
    expect(angka(3.5), '3,5');
    expect(angka(4), '4');
    expect(rupiah(28000), 'Rp28.000');
  });

  test('Nota WhatsApp berisi rincian', () {
    final teks = teksNota(contoh(), const Pengaturan(namaLaundry: 'Laundry Bagas'));
    expect(teks, contains('Nota #0012'));
    expect(teks, contains('Cuci setrika 4 kg × Rp7.000 = Rp28.000'));
    expect(teks, contains('Isi: Kemeja 5, Rok 2'));
    expect(teks, contains('bayar saat ambil'));
    expect(nomorInternasional('0812 3456 7890'), '6281234567890');
  });

  test('Simpan-muat order tetap sama', () {
    final o = contoh(bayar: [
      Pembayaran(jumlah: 5000, metode: MetodeBayar.transfer, waktu: DateTime(2026, 11, 30)),
    ]);
    final b = OrderLaundry.dariMap(o.keMap());
    expect(b.total, 28000);
    expect(b.dibayar, 5000);
    expect(b.isi['Kemeja'], 5);
  });
}

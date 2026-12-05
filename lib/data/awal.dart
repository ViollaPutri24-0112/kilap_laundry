import '../models/layanan.dart';

// =====================================================================
//  LAYANAN BAWAAN (bisa diubah di menu Layanan)
// =====================================================================

const List<Layanan> layananAwal = [
  Layanan(id: 'cs', nama: 'Cuci setrika', harga: 7000, satuan: 'kg', durasiJam: 48),
  Layanan(id: 'ckl', nama: 'Cuci kering lipat', harga: 5000, satuan: 'kg', durasiJam: 48),
  Layanan(id: 'ss', nama: 'Setrika saja', harga: 4000, satuan: 'kg', durasiJam: 24),
  Layanan(id: 'kilat', nama: 'Cuci kilat', harga: 12000, satuan: 'kg', durasiJam: 6),
  Layanan(id: 'bc', nama: 'Bed cover', harga: 25000, satuan: 'pcs', durasiJam: 72),
  Layanan(id: 'spt', nama: 'Cuci sepatu', harga: 35000, satuan: 'pasang', durasiJam: 72),
];

const List<String> satuanPilihan = ['kg', 'pcs', 'pasang', 'item', 'meter'];

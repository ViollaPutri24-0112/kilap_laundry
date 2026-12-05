/// Satu jenis layanan, misalnya "Cuci setrika Rp7.000/kg, 2 hari".
class Layanan {
  final String id;
  final String nama;
  final int harga;

  /// 'kg' (boleh koma, misal 3,5) atau satuan biji: 'pcs', 'pasang', 'item'.
  final String satuan;

  /// Lama pengerjaan dalam jam (24 = 1 hari).
  final int durasiJam;

  const Layanan({
    required this.id,
    required this.nama,
    required this.harga,
    required this.satuan,
    required this.durasiJam,
  });

  bool get kiloan => satuan == 'kg';

  String get durasiTeks => durasiJam % 24 == 0
      ? '${durasiJam ~/ 24} hari'
      : durasiJam < 24
          ? '$durasiJam jam'
          : '${durasiJam ~/ 24} hari ${durasiJam % 24} jam';

  Layanan salin({String? nama, int? harga, String? satuan, int? durasiJam}) => Layanan(
        id: id,
        nama: nama ?? this.nama,
        harga: harga ?? this.harga,
        satuan: satuan ?? this.satuan,
        durasiJam: durasiJam ?? this.durasiJam,
      );

  Map<String, dynamic> keMap() => {
        'id': id,
        'nama': nama,
        'harga': harga,
        'satuan': satuan,
        'durasiJam': durasiJam,
      };

  factory Layanan.dariMap(Map<String, dynamic> m) => Layanan(
        id: m['id'] as String,
        nama: m['nama'] as String? ?? '',
        harga: (m['harga'] as num?)?.toInt() ?? 0,
        satuan: m['satuan'] as String? ?? 'kg',
        durasiJam: (m['durasiJam'] as num?)?.toInt() ?? 48,
      );
}

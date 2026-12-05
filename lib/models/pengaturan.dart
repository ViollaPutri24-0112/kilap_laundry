/// Zona antar-jemput dan ongkirnya.
class Zona {
  final String nama;
  final int ongkir;
  const Zona(this.nama, this.ongkir);

  Map<String, dynamic> keMap() => {'nama': nama, 'ongkir': ongkir};
  factory Zona.dariMap(Map<String, dynamic> m) =>
      Zona(m['nama'] as String? ?? '', (m['ongkir'] as num?)?.toInt() ?? 0);
}

/// Profil usaha laundry (dokumen pengaturan/umum).
class Pengaturan {
  final String namaLaundry;
  final String waUsaha;
  final String alamat;
  final List<String> daftarIsi;
  final int batasHariAmbil;
  final List<Zona> daftarZona;

  const Pengaturan({
    this.namaLaundry = 'KILAP Laundry',
    this.waUsaha = '',
    this.alamat = '',
    this.daftarIsi = const [
      'Kemeja', 'Kaos', 'Celana', 'Rok', 'Jaket', 'Handuk', 'Selimut', 'Kaos kaki',
    ],
    this.batasHariAmbil = 3,
    this.daftarZona = const [
      Zona('Zona 1 · < 3 km', 5000),
      Zona('Zona 2 · 3–7 km', 10000),
      Zona('Zona 3 · 7–12 km', 15000),
    ],
  });

  Zona? zona(String nama) {
    for (final z in daftarZona) {
      if (z.nama == nama) return z;
    }
    return null;
  }

  Pengaturan salin({
    String? namaLaundry,
    String? waUsaha,
    String? alamat,
    List<String>? daftarIsi,
    int? batasHariAmbil,
    List<Zona>? daftarZona,
  }) =>
      Pengaturan(
        namaLaundry: namaLaundry ?? this.namaLaundry,
        waUsaha: waUsaha ?? this.waUsaha,
        alamat: alamat ?? this.alamat,
        daftarIsi: daftarIsi ?? this.daftarIsi,
        batasHariAmbil: batasHariAmbil ?? this.batasHariAmbil,
        daftarZona: daftarZona ?? this.daftarZona,
      );

  Map<String, dynamic> keMap() => {
        'namaLaundry': namaLaundry,
        'waUsaha': waUsaha,
        'alamat': alamat,
        'daftarIsi': daftarIsi,
        'batasHariAmbil': batasHariAmbil,
        'daftarZona': daftarZona.map((z) => z.keMap()).toList(),
      };

  factory Pengaturan.dariMap(Map<String, dynamic> m) {
    const d = Pengaturan();
    return Pengaturan(
      namaLaundry: m['namaLaundry'] as String? ?? d.namaLaundry,
      waUsaha: m['waUsaha'] as String? ?? '',
      alamat: m['alamat'] as String? ?? '',
      daftarIsi: ((m['daftarIsi'] as List?) ?? d.daftarIsi).cast<String>(),
      batasHariAmbil: (m['batasHariAmbil'] as num?)?.toInt() ?? 3,
      daftarZona: m['daftarZona'] is List
          ? (m['daftarZona'] as List)
              .map((e) => Zona.dariMap(Map<String, dynamic>.from(e as Map)))
              .toList()
          : d.daftarZona,
    );
  }
}

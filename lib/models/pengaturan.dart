/// Zona antar-jemput dan ongkirnya.
class Zona {
  final String nama;
  final int ongkir;
  const Zona(this.nama, this.ongkir);

  Map<String, dynamic> keMap() => {'nama': nama, 'ongkir': ongkir};
  factory Zona.dariMap(Map<String, dynamic> m) =>
      Zona(m['nama'] as String? ?? '', (m['ongkir'] as num?)?.toInt() ?? 0);
}

/// Kode promo: potongan persen dari harga layanan (ongkir tidak dipotong).
class Promo {
  final String kode;
  final int persen;

  /// Minimal harga layanan supaya voucher bisa dipakai (0 = tanpa minimal).
  final int minimal;
  const Promo(this.kode, this.persen, {this.minimal = 0});

  bool bisaDipakai(int hargaLayanan) => hargaLayanan >= minimal;

  Map<String, dynamic> keMap() => {'kode': kode, 'persen': persen, 'minimal': minimal};
  factory Promo.dariMap(Map<String, dynamic> m) => Promo(
        (m['kode'] as String? ?? '').toUpperCase(),
        (m['persen'] as num?)?.toInt() ?? 0,
        minimal: (m['minimal'] as num?)?.toInt() ?? 0,
      );
}

/// Profil usaha laundry (dokumen pengaturan/umum).
class Pengaturan {
  final String namaLaundry;
  final String waUsaha;
  final String alamat;
  final List<String> daftarIsi;
  final int batasHariAmbil;
  final List<Zona> daftarZona;
  final List<Promo> daftarPromo;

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
    this.daftarPromo = const [
      Promo('KILAP10', 10),
      Promo('CUCIHEMAT', 15, minimal: 30000),
      Promo('BERSIH20', 20, minimal: 60000),
    ],
  });

  /// Cari promo dari kode yang diketik pelanggan (huruf besar/kecil sama saja).
  Promo? promo(String kode) {
    final k = kode.trim().toUpperCase();
    for (final p in daftarPromo) {
      if (p.kode == k) return p;
    }
    return null;
  }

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
    List<Promo>? daftarPromo,
  }) =>
      Pengaturan(
        namaLaundry: namaLaundry ?? this.namaLaundry,
        waUsaha: waUsaha ?? this.waUsaha,
        alamat: alamat ?? this.alamat,
        daftarIsi: daftarIsi ?? this.daftarIsi,
        batasHariAmbil: batasHariAmbil ?? this.batasHariAmbil,
        daftarZona: daftarZona ?? this.daftarZona,
        daftarPromo: daftarPromo ?? this.daftarPromo,
      );

  Map<String, dynamic> keMap() => {
        'namaLaundry': namaLaundry,
        'waUsaha': waUsaha,
        'alamat': alamat,
        'daftarIsi': daftarIsi,
        'batasHariAmbil': batasHariAmbil,
        'daftarZona': daftarZona.map((z) => z.keMap()).toList(),
        'daftarPromo': daftarPromo.map((z) => z.keMap()).toList(),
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
      daftarPromo: m['daftarPromo'] is List
          ? (m['daftarPromo'] as List)
              .map((e) => Promo.dariMap(Map<String, dynamic>.from(e as Map)))
              .toList()
          : d.daftarPromo,
    );
  }
}

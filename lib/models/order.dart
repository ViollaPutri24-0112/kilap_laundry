/// Status cucian, berurutan.
///
/// Order dari kasir mulai di "diterima".
/// Order antar-jemput dari pelanggan mulai di "jemput", lalu kurir
/// menjemput -> "diterima" -> ... -> "siap" -> kurir mengantar ->
/// "diantar" -> "diambil" (selesai).
class StatusOrder {
  static const jemput = 'jemput'; // menunggu kurir menjemput
  static const diterima = 'diterima';
  static const dicuci = 'dicuci';
  static const siap = 'siap'; // siap diambil / siap diantar
  static const diantar = 'diantar'; // kurir sedang mengantar
  static const diambil = 'diambil'; // selesai
  static const batal = 'batal';

  static const aktif = [jemput, diterima, dicuci, siap, diantar];

  static String label(String s, {bool antar = false}) => switch (s) {
        jemput => 'Menunggu dijemput',
        diterima => 'Diterima',
        dicuci => 'Dicuci',
        siap => antar ? 'Siap diantar' : 'Siap ambil',
        diantar => 'Sedang diantar',
        diambil => 'Selesai',
        batal => 'Dibatalkan',
        _ => s,
      };
}

class MetodeBayar {
  static const tunai = 'Tunai';
  static const qris = 'QRIS';
  static const transfer = 'Transfer';
  static const ewallet = 'E-wallet';
  static const semua = [tunai, qris, transfer, ewallet];

  /// Pilihan bank & dompet digital (untuk simulasi pembayaran).
  static const bank = ['BCA', 'BRI', 'Mandiri', 'BNI', 'BSI'];
  static const dompet = ['GoPay', 'OVO', 'DANA', 'ShopeePay', 'LinkAja'];

  /// "Transfer BCA" -> Transfer, "DANA" -> E-wallet, "Bayar saat diantar" -> Tunai.
  static String kategori(String rencana) {
    final r = rencana.trim();
    if (r.startsWith(transfer) || bank.contains(r)) return transfer;
    if (r.startsWith(ewallet) || dompet.any(r.contains)) return ewallet;
    if (r.startsWith(qris)) return qris;
    return tunai;
  }
}

/// Satu baris layanan di dalam order, misal "Cuci setrika 4 kg".
class ItemOrder {
  final String layananId;
  final String nama;
  final int harga;
  final String satuan;
  final double jumlah;

  const ItemOrder({
    required this.layananId,
    required this.nama,
    required this.harga,
    required this.satuan,
    required this.jumlah,
  });

  int get subtotal => (harga * jumlah).round();

  Map<String, dynamic> keMap() => {
        'layananId': layananId,
        'nama': nama,
        'harga': harga,
        'satuan': satuan,
        'jumlah': jumlah,
      };

  factory ItemOrder.dariMap(Map<String, dynamic> m) => ItemOrder(
        layananId: m['layananId'] as String? ?? '',
        nama: m['nama'] as String? ?? '',
        harga: (m['harga'] as num?)?.toInt() ?? 0,
        satuan: m['satuan'] as String? ?? 'kg',
        jumlah: (m['jumlah'] as num?)?.toDouble() ?? 0,
      );
}

/// Satu kali pembayaran (order bisa dibayar DP dulu, lalu pelunasan).
class Pembayaran {
  final int jumlah;
  final String metode;
  final DateTime waktu;
  final String kasir;

  const Pembayaran({
    required this.jumlah,
    required this.metode,
    required this.waktu,
    this.kasir = '',
  });

  Map<String, dynamic> keMap() => {
        'jumlah': jumlah,
        'metode': metode,
        'waktu': waktu.millisecondsSinceEpoch,
        'kasir': kasir,
      };

  factory Pembayaran.dariMap(Map<String, dynamic> m) => Pembayaran(
        jumlah: (m['jumlah'] as num?)?.toInt() ?? 0,
        metode: m['metode'] as String? ?? MetodeBayar.tunai,
        waktu: DateTime.fromMillisecondsSinceEpoch((m['waktu'] as num?)?.toInt() ?? 0),
        kasir: m['kasir'] as String? ?? '',
      );
}

class OrderLaundry {
  /// ID dokumen Firestore.
  final String id;
  final int nomor;
  final String nama;
  final String wa;
  final List<ItemOrder> items;

  /// Rincian isi, misal {'Kemeja': 5, 'Rok': 2}.
  final Map<String, int> isi;
  final String catatan;
  final DateTime dibuat;
  final DateTime estimasi;

  // ---------- antar-jemput (order dari aplikasi pelanggan) ----------
  /// UID akun pelanggan (kosong kalau order dibuat kasir).
  final String uidPelanggan;
  final bool antarJemput;
  final String alamat;
  final String zonaNama;
  final int ongkir;
  final String jadwalJemput;
  final String metodeRencana; // metode bayar pilihan pelanggan
  final String? kurirUid;
  final String? kurirNama;

  String status;
  String rak;
  DateTime? siapPada;
  DateTime? diambilPada;
  final List<Pembayaran> pembayaran;

  // ---------- penilaian pelanggan (setelah selesai) ----------
  /// 1-5 bintang, 0 = belum dinilai.
  final int rating;
  final String ulasan;

  // ---------- kode promo ----------
  final String promoKode;
  /// Potongan persen dari harga layanan (0 = tanpa promo).
  final int diskonPersen;

  // ---------- pembayaran online (simulasi) ----------
  /// Diisi pelanggan setelah menekan "Saya sudah bayar"; admin yang mengonfirmasi.
  final String klaimMetode;
  final int klaimJumlah;
  bool get menungguKonfirmasi => klaimJumlah > 0;

  OrderLaundry({
    this.id = '',
    required this.nomor,
    required this.nama,
    required this.wa,
    required this.items,
    required this.isi,
    required this.catatan,
    required this.dibuat,
    required this.estimasi,
    this.uidPelanggan = '',
    this.antarJemput = false,
    this.alamat = '',
    this.zonaNama = '',
    this.ongkir = 0,
    this.jadwalJemput = '',
    this.metodeRencana = '',
    this.kurirUid,
    this.kurirNama,
    this.status = StatusOrder.diterima,
    this.rak = '',
    this.siapPada,
    this.diambilPada,
    List<Pembayaran>? pembayaran,
    this.rating = 0,
    this.ulasan = '',
    this.promoKode = '',
    this.diskonPersen = 0,
    this.klaimMetode = '',
    this.klaimJumlah = 0,
  }) : pembayaran = pembayaran ?? [];

  bool get sudahDinilai => rating > 0;

  String get kode => '#${nomor.toString().padLeft(4, '0')}';
  int get subtotalLayanan => items.fold(0, (a, i) => a + i.subtotal);
  /// Potongan promo (dihitung dari harga layanan, mengikuti hasil timbang).
  int get diskon => (subtotalLayanan * diskonPersen / 100).round();
  int get total => subtotalLayanan - diskon + ongkir;
  int get dibayar => pembayaran.fold(0, (a, p) => a + p.jumlah);
  int get sisa => total > dibayar ? total - dibayar : 0;
  bool get lunas => dibayar >= total && total > 0;
  bool get dp => dibayar > 0 && !lunas;
  bool get aktif => StatusOrder.aktif.contains(status);
  String get labelStatus => StatusOrder.label(status, antar: antarJemput);

  /// Total berat semua layanan kiloan.
  double get totalKg =>
      items.where((i) => i.satuan == 'kg').fold(0.0, (a, i) => a + i.jumlah);

  String get labelBayar => lunas ? 'Lunas' : (dp ? 'DP' : 'Belum bayar');

  String get ringkasanLayanan => items
      .map((i) => '${i.nama} ${angka(i.jumlah)} ${i.satuan}')
      .join(', ');

  String get ringkasanIsi =>
      isi.entries.where((e) => e.value > 0).map((e) => '${e.key} ${e.value}').join(', ');

  Map<String, dynamic> keMap() => {
        'nomor': nomor,
        'nama': nama,
        'wa': wa,
        'items': items.map((i) => i.keMap()).toList(),
        'isi': isi,
        'catatan': catatan,
        'dibuat': dibuat.millisecondsSinceEpoch,
        'estimasi': estimasi.millisecondsSinceEpoch,
        'uidPelanggan': uidPelanggan,
        'antarJemput': antarJemput,
        'alamat': alamat,
        'zonaNama': zonaNama,
        'ongkir': ongkir,
        'jadwalJemput': jadwalJemput,
        'metodeRencana': metodeRencana,
        'kurirUid': kurirUid,
        'kurirNama': kurirNama,
        'status': status,
        'rak': rak,
        'siapPada': siapPada?.millisecondsSinceEpoch,
        'diambilPada': diambilPada?.millisecondsSinceEpoch,
        'pembayaran': pembayaran.map((p) => p.keMap()).toList(),
        'promoKode': promoKode,
        'diskonPersen': diskonPersen,
      };

  static DateTime? _tgl(Object? v) =>
      v is num ? DateTime.fromMillisecondsSinceEpoch(v.toInt()) : null;

  factory OrderLaundry.dariMap(Map<String, dynamic> m, {String id = ''}) => OrderLaundry(
        id: id,
        nomor: (m['nomor'] as num?)?.toInt() ?? 0,
        nama: m['nama'] as String? ?? '',
        wa: m['wa'] as String? ?? '',
        items: ((m['items'] as List?) ?? const [])
            .map((e) => ItemOrder.dariMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        isi: Map<String, dynamic>.from((m['isi'] as Map?) ?? const {})
            .map((k, v) => MapEntry(k, (v as num).toInt())),
        catatan: m['catatan'] as String? ?? '',
        dibuat: _tgl(m['dibuat']) ?? DateTime.now(),
        estimasi: _tgl(m['estimasi']) ?? DateTime.now(),
        uidPelanggan: m['uidPelanggan'] as String? ?? '',
        antarJemput: m['antarJemput'] as bool? ?? false,
        alamat: m['alamat'] as String? ?? '',
        zonaNama: m['zonaNama'] as String? ?? '',
        ongkir: (m['ongkir'] as num?)?.toInt() ?? 0,
        jadwalJemput: m['jadwalJemput'] as String? ?? '',
        metodeRencana: m['metodeRencana'] as String? ?? '',
        kurirUid: m['kurirUid'] as String?,
        kurirNama: m['kurirNama'] as String?,
        status: m['status'] as String? ?? StatusOrder.diterima,
        rak: m['rak'] as String? ?? '',
        siapPada: _tgl(m['siapPada']),
        diambilPada: _tgl(m['diambilPada']),
        pembayaran: ((m['pembayaran'] as List?) ?? const [])
            .map((e) => Pembayaran.dariMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        rating: (m['rating'] as num?)?.toInt() ?? 0,
        ulasan: m['ulasan'] as String? ?? '',
        promoKode: m['promoKode'] as String? ?? '',
        diskonPersen: (m['diskonPersen'] as num?)?.toInt() ?? 0,
        klaimMetode: m['klaimMetode'] as String? ?? '',
        klaimJumlah: (m['klaimJumlah'] as num?)?.toInt() ?? 0,
      );
}

/// 4.0 -> "4", 3.5 -> "3,5"
String angka(double n) {
  if (n == n.roundToDouble()) return n.toInt().toString();
  return n.toStringAsFixed(1).replaceAll('.', ',');
}

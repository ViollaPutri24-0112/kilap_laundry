import 'package:cloud_firestore/cloud_firestore.dart';

/// Peran akun di KILAP Laundry. Satu aplikasi, tampilannya menyesuaikan peran.
class Peran {
  static const pelanggan = 'pelanggan'; // pesan antar-jemput, lacak cucian
  static const kasir = 'kasir'; // (akun lama) sudah tidak dipakai -> diperlakukan seperti pelanggan
  static const kurir = 'kurir'; // jemput & antar cucian
  static const pemilik = 'pemilik'; // ADMIN: order, pembayaran, harga, akun
  static const nonaktif = 'nonaktif';
  static const menunggu = 'menunggu'; // (akun lama) diperlakukan seperti pelanggan

  static const bisaDipilih = [pelanggan, kurir, pemilik, nonaktif];

  static String label(String p) => switch (p) {
        pelanggan || menunggu || kasir => 'Pelanggan',
        kurir => 'Kurir',
        pemilik => 'Admin',
        nonaktif => 'Nonaktif',
        _ => p,
      };
}

/// Data akun di koleksi `users/{uid}`.
class Akun {
  final String uid;
  final String nama;
  final String email;
  final String peran;
  final String wa;
  final String alamat;
  final String zonaNama;

  const Akun({
    required this.uid,
    required this.nama,
    required this.email,
    required this.peran,
    this.wa = '',
    this.alamat = '',
    this.zonaNama = '',
  });

  bool get pemilik => peran == Peran.pemilik;
  /// Admin = mengurus order & pembayaran (dulu dikerjakan kasir).
  bool get kasir => peran == Peran.pemilik;
  bool get kurir => peran == Peran.kurir;
  bool get pelanggan => peran == Peran.pelanggan || peran == Peran.menunggu || peran == Peran.kasir;
  bool get nonaktif => peran == Peran.nonaktif;

  /// Pegawai laundry (boleh melihat semua order).
  bool get staf => kasir || kurir;

  String get inisial => nama.trim().isEmpty ? '?' : nama.trim()[0].toUpperCase();

  factory Akun.dariDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Akun(
      uid: d.id,
      nama: m['nama'] as String? ?? '',
      email: m['email'] as String? ?? '',
      peran: m['peran'] as String? ?? Peran.pelanggan,
      wa: m['wa'] as String? ?? '',
      alamat: m['alamat'] as String? ?? '',
      zonaNama: m['zonaNama'] as String? ?? '',
    );
  }
}

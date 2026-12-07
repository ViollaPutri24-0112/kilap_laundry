import 'dart:async';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../data/awal.dart';
import '../theme/app_theme.dart' show rupiah;
import '../data/format.dart';
import '../models/akun.dart';
import '../models/layanan.dart';
import '../models/order.dart';
import '../models/pengaturan.dart';
import '../widgets/ui_dasar.dart' show pesanGlobal;
import 'auth_service.dart';

// =====================================================================
//  SEMUA DATA LAUNDRY (Cloud Firestore)
//
//  Koleksi:
//    order/{id}            satu dokumen per order (kasir & antar-jemput)
//    layanan/{id}          daftar layanan & harga
//    pengaturan/umum       profil laundry + zona ongkir
//    pengaturan/nomor      penghitung nomor order
//
//  Kasir, kurir & pemilik melihat SEMUA order.
//  Pelanggan hanya melihat order miliknya sendiri.
//
//  Halaman cukup memakai DataLaundry.instance dan mendengarkan
//  perubahannya dengan ListenableBuilder. Data otomatis tersinkron
//  ke semua HP/laptop yang masuk dengan akun laundry yang sama.
//  Penulisan tidak ditunggu sampai server menjawab, jadi tetap
//  lancar walau sinyal lemah (Firestore menyimpannya dulu di HP).
// =====================================================================

/// Satu pemberitahuan di dalam aplikasi (lonceng 🔔).
class Kabar {
  final String teks;
  final String orderId;
  final DateTime waktu;
  Kabar(this.teks, this.orderId) : waktu = DateTime.now();
}

class DataLaundry extends ChangeNotifier {
  DataLaundry._();
  static final DataLaundry instance = DataLaundry._();

  static FirebaseFirestore get _db => FirebaseFirestore.instance;
  static CollectionReference<Map<String, dynamic>> get _order => _db.collection('order');
  static CollectionReference<Map<String, dynamic>> get _layanan => _db.collection('layanan');
  static DocumentReference<Map<String, dynamic>> get _pengaturan =>
      _db.collection('pengaturan').doc('umum');

  Pengaturan pengaturan = const Pengaturan();
  List<Layanan> layanan = [];
  List<OrderLaundry> order = [];

  /// true setelah data pertama dari Firestore diterima.
  bool siap = false;

  /// Pemberitahuan terbaru (paling baru di depan).
  final List<Kabar> kabar = [];
  int belumDibaca = 0;
  void tandaiDibaca() {
    if (belumDibaca == 0) return;
    belumDibaca = 0;
    notifyListeners();
  }

  /// Status terakhir tiap order, untuk mendeteksi perubahan.
  final Map<String, String> _jejak = {};

  final List<StreamSubscription> _sub = [];
  bool _sudahIsiLayanan = false;

  String get namaKasir => AuthService.instance.akun?.nama ?? '';
  bool get pemilik => AuthService.instance.akun?.pemilik ?? false;

  // ---------------------------------------------------------------
  //  Mulai & berhenti mendengarkan Firestore
  // ---------------------------------------------------------------

  String? _uidAktif;

  void mulai(Akun akun) {
    if (_sub.isNotEmpty && _uidAktif == '${akun.uid}|${akun.staf}') return;
    berhenti();
    _akunAktif = akun;
    _uidAktif = '${akun.uid}|${akun.staf}';
    final q = akun.staf ? _order : _order.where('uidPelanggan', isEqualTo: akun.uid);
    _sub.add(_pengaturan.snapshots().listen((d) {
      pengaturan = d.exists ? Pengaturan.dariMap(d.data()!) : const Pengaturan();
      notifyListeners();
    }, onError: _galat));
    _sub.add(_layanan.snapshots().listen((s) {
      layanan = s.docs.map((d) => Layanan.dariMap({...d.data(), 'id': d.id})).toList()
        ..sort((a, b) => a.nama.compareTo(b.nama));
      // Pertama kali dipakai: isi layanan bawaan (hanya pemilik yang boleh).
      if (layanan.isEmpty && pemilik && !_sudahIsiLayanan && !s.metadata.isFromCache) {
        _sudahIsiLayanan = true;
        isiLayananBawaan();
      }
      // Kalau daftar layanan di database masih kosong (admin belum pernah
      // masuk), pelanggan & kurir tetap melihat layanan bawaan.
      if (layanan.isEmpty && !pemilik) layanan = [...layananAwal];
      _cobaUlang = 0;
      notifyListeners();
    }, onError: _galat));
    _sub.add(q.snapshots().listen((s) {
      order = s.docs.map((d) => OrderLaundry.dariMap(d.data(), id: d.id)).toList()
        ..sort((a, b) => b.dibuat.compareTo(a.dibuat));
      _cekPerubahan(akun);
      siap = true;
      notifyListeners();
    }, onError: _galat));
  }

  void berhenti() {
    for (final s in _sub) {
      s.cancel();
    }
    _sub.clear();
    _akunAktif = null;
    _uidAktif = null;
    _jejak.clear();
    kabar.clear();
    belumDibaca = 0;
    order = [];
    layanan = [];
    siap = false;
    _sudahIsiLayanan = false;
  }

  /// Bandingkan dengan data sebelumnya, lalu beri kabar kalau ada yang berubah.
  /// Data pertama kali dimuat tidak dianggap kabar baru.
  void _cekPerubahan(Akun akun) {
    final awal = !siap;
    final baru = <Kabar>[];
    for (final o in order) {
      final jejak = '${o.status}|${o.kurirUid ?? ''}|${o.klaimJumlah}';
      final lama = _jejak[o.id];
      _jejak[o.id] = jejak;
      if (awal || lama == jejak) continue;
      final klaimBaru = o.menungguKonfirmasi && (lama == null || lama.split('|').last == '0');
      final teks = akun.kasir && klaimBaru
          ? '💳 ${o.nama} sudah bayar ${rupiah(o.klaimJumlah)} lewat ${o.klaimMetode}. '
              'Cek & konfirmasi (${o.kode})'
          : _teksKabar(o, akun, lama == null, lama?.split('|').first);
      if (teks != null) baru.add(Kabar(teks, o.id));
    }
    if (baru.isEmpty) return;
    kabar.insertAll(0, baru);
    if (kabar.length > 30) kabar.removeRange(30, kabar.length);
    belumDibaca += baru.length;
    pesanGlobal(baru.first.teks);
  }

  String? _teksKabar(OrderLaundry o, Akun akun, bool orderBaru, String? statusLama) {
    final k = o.kode;
    // Admin & kurir: pesanan antar-jemput baru / cucian siap diantar.
    if (akun.staf) {
      if (orderBaru && o.status == StatusOrder.jemput) return '🛎️ Pesanan antar-jemput baru $k dari ${o.nama}';
      if (akun.kurir && o.antarJemput && o.status == StatusOrder.siap && statusLama != StatusOrder.siap) {
        return '📦 Cucian $k siap diantar';
      }
      if (akun.kasir && o.antarJemput && o.status == StatusOrder.diterima && statusLama == StatusOrder.jemput) {
        return '🧺 Cucian $k sudah dijemput kurir, siap ditimbang';
      }
      return null;
    }
    // Pelanggan: setiap langkah cuciannya.
    if (statusLama == o.status) {
      return o.status == StatusOrder.jemput && o.kurirNama != null
          ? '🛵 Kurir ${o.kurirNama} menuju rumahmu ($k)'
          : null;
    }
    return switch (o.status) {
      StatusOrder.diterima => '📦 Cucian $k sudah sampai di laundry',
      StatusOrder.dicuci => '🫧 Cucian $k sedang dicuci',
      StatusOrder.siap => o.antarJemput ? '✨ Cucian $k sudah bersih, segera diantar' : '✨ Cucian $k siap diambil',
      StatusOrder.diantar => '🛵 Cucian $k sedang diantar ke rumahmu',
      StatusOrder.diambil => '✅ Pesanan $k selesai. Jangan lupa beri bintang ⭐',
      StatusOrder.batal => '❌ Pesanan $k dibatalkan',
      _ => null,
    };
  }

  Akun? _akunAktif;
  int _cobaUlang = 0;
  bool _menungguUlang = false;

  /// Data gagal dimuat (misal akun baru belum tersimpan di server):
  /// coba lagi otomatis beberapa kali sebelum menampilkan pesan.
  void _galat(Object e) {
    final a = _akunAktif;
    if (a != null && _cobaUlang < 5) {
      if (_menungguUlang) return; // sudah dijadwalkan
      _menungguUlang = true;
      _cobaUlang++;
      Future.delayed(Duration(seconds: _cobaUlang * 2), () {
        _menungguUlang = false;
        if (_akunAktif?.uid != a.uid) return;
        _uidAktif = null; // paksa mulai ulang
        mulai(a);
      });
      return;
    }
    pesanGlobal('Gagal memuat data: $e');
  }

  /// Kirim ke Firestore tanpa menunggu server (aman saat offline).
  void _tulis(Future<void> f) {
    f.catchError((Object e) => pesanGlobal('Gagal menyimpan: $e'));
  }

  // ---------------------------------------------------------------
  //  Daftar & ringkasan
  // ---------------------------------------------------------------

  List<OrderLaundry> denganStatus(String s) =>
      order.where((o) => o.status == s).toList()..sort((a, b) => a.estimasi.compareTo(b.estimasi));

  List<OrderLaundry> get aktif => order.where((o) => o.aktif).toList();

  List<OrderLaundry> get belumLunas =>
      order.where((o) => !o.lunas && o.status != StatusOrder.batal).toList()
        ..sort((a, b) => a.dibuat.compareTo(b.dibuat));

  int get totalBelumDibayar => belumLunas.fold(0, (a, o) => a + o.sisa);

  List<OrderLaundry> get lamaBelumDiambil {
    final batas = Duration(days: pengaturan.batasHariAmbil);
    return order
        .where((o) =>
            o.status == StatusOrder.siap &&
            !o.antarJemput &&
            DateTime.now().difference(o.siapPada ?? o.estimasi) >= batas)
        .toList();
  }

  OrderLaundry? cari(int nomor) {
    for (final o in order) {
      if (o.nomor == nomor) return o;
    }
    return null;
  }

  List<MapEntry<String, String>> get pelanggan {
    final m = <String, String>{};
    for (final o in order) {
      m.putIfAbsent(o.nama, () => o.wa);
    }
    return m.entries.toList();
  }

  int get _nomorBerikut =>
      order.isEmpty ? 1 : order.map((e) => e.nomor).reduce((a, b) => a > b ? a : b) + 1;

  bool get _staf => AuthService.instance.akun?.staf ?? false;

  /// Ambil nomor order berikutnya dari penghitung di Firestore.
  /// Kalau sedang offline, kasir memakai nomor terbesar + 1.
  Future<int> _ambilNomor() async {
    final ref = _db.collection('pengaturan').doc('nomor');
    try {
      return await _db.runTransaction<int>((tx) async {
        final d = await tx.get(ref);
        final tersimpan = (d.data()?['berikut'] as num?)?.toInt() ?? 1;
        final n = _staf ? math.max(tersimpan, _nomorBerikut) : tersimpan;
        tx.set(ref, {'berikut': n + 1});
        return n;
      }).timeout(const Duration(seconds: 6));
    } catch (e) {
      if (_staf) return _nomorBerikut;
      rethrow;
    }
  }

  List<(OrderLaundry, Pembayaran)> pembayaranAntara(DateTime mulai, DateTime akhir) {
    final hasil = <(OrderLaundry, Pembayaran)>[];
    for (final o in order) {
      for (final p in o.pembayaran) {
        if (!p.waktu.isBefore(mulai) && p.waktu.isBefore(akhir)) hasil.add((o, p));
      }
    }
    hasil.sort((a, b) => b.$2.waktu.compareTo(a.$2.waktu));
    return hasil;
  }

  List<OrderLaundry> orderAntara(DateTime mulai, DateTime akhir) => order
      .where((o) =>
          o.status != StatusOrder.batal && !o.dibuat.isBefore(mulai) && o.dibuat.isBefore(akhir))
      .toList();

  // ---------------------------------------------------------------
  //  Ubah order
  // ---------------------------------------------------------------

  Future<OrderLaundry> buatOrder({
    required String nama,
    required String wa,
    required List<ItemOrder> items,
    required Map<String, int> isi,
    required String catatan,
    Pembayaran? bayar,
  }) async {
    final kini = DateTime.now();
    var durasi = 0;
    for (final i in items) {
      final l = layanan.where((e) => e.id == i.layananId);
      final jamL = l.isEmpty ? 48 : l.first.durasiJam;
      if (jamL > durasi) durasi = jamL;
    }
    final ref = _order.doc();
    final nomor = await _ambilNomor();
    final o = OrderLaundry(
      id: ref.id,
      nomor: nomor,
      nama: nama.trim(),
      wa: wa.trim(),
      items: items,
      isi: isi,
      catatan: catatan.trim(),
      dibuat: kini,
      estimasi: kini.add(Duration(hours: durasi)),
      pembayaran: bayar == null ? [] : [bayar],
    );
    _tulis(ref.set({...o.keMap(), 'dibuatOleh': namaKasir}));
    return o;
  }

  Future<void> ubahStatus(OrderLaundry o, String status, {String? rak}) async {
    final data = <String, dynamic>{'status': status, 'diubahOleh': namaKasir};
    if (status == StatusOrder.siap) {
      data['siapPada'] = DateTime.now().millisecondsSinceEpoch;
      if (rak != null) data['rak'] = rak;
    }
    if (status == StatusOrder.diambil) {
      data['diambilPada'] = DateTime.now().millisecondsSinceEpoch;
    }
    _tulis(_order.doc(o.id).update(data));
  }

  Future<void> catatBayar(OrderLaundry o, int jumlah, String metode) async {
    final p = Pembayaran(jumlah: jumlah, metode: metode, waktu: DateTime.now(), kasir: namaKasir);
    _tulis(_order.doc(o.id).update({
      'pembayaran': FieldValue.arrayUnion([p.keMap()]),
    }));
  }

  Future<void> hapusBayarTerakhir(OrderLaundry o) async {
    if (o.pembayaran.isEmpty) return;
    _tulis(_order.doc(o.id).update({
      'pembayaran': FieldValue.arrayRemove([o.pembayaran.last.keMap()]),
    }));
  }

  Future<void> hapusOrder(OrderLaundry o) async => _tulis(_order.doc(o.id).delete());

  /// Kasir menimbang ulang / mengubah layanan (misal berat asli saat dijemput).
  Future<void> ubahRincian(OrderLaundry o, List<ItemOrder> items) async {
    _tulis(_order.doc(o.id).update({
      'items': items.map((i) => i.keMap()).toList(),
      'diubahOleh': namaKasir,
    }));
  }

  // ---------------------------------------------------------------
  //  Antar-jemput: pelanggan & kurir
  // ---------------------------------------------------------------

  /// Pelanggan memesan antar-jemput dari aplikasi.
  Future<OrderLaundry> pesanAntarJemput({
    required Akun pelanggan,
    required List<ItemOrder> items,
    required Zona zona,
    required String jadwal,
    required String metode,
    required String catatan,
    Promo? promo,
  }) async {
    var durasi = 0;
    for (final i in items) {
      final l = layanan.where((e) => e.id == i.layananId);
      final jamL = l.isEmpty ? 48 : l.first.durasiJam;
      if (jamL > durasi) durasi = jamL;
    }
    final kini = DateTime.now();
    final ref = _order.doc();
    final o = OrderLaundry(
      id: ref.id,
      nomor: await _ambilNomor(),
      nama: pelanggan.nama,
      wa: pelanggan.wa,
      items: items,
      isi: const {},
      catatan: catatan.trim(),
      dibuat: kini,
      estimasi: kini.add(Duration(hours: durasi + 24)),
      uidPelanggan: pelanggan.uid,
      antarJemput: true,
      alamat: pelanggan.alamat,
      zonaNama: zona.nama,
      ongkir: zona.ongkir,
      jadwalJemput: jadwal,
      metodeRencana: metode,
      status: StatusOrder.jemput,
      promoKode: promo?.kode ?? '',
      diskonPersen: promo?.persen ?? 0,
    );
    await ref.set(o.keMap());
    return o;
  }

  /// Pelanggan membatalkan selama belum dijemput.
  Future<void> batalkanPesanan(OrderLaundry o) =>
      _order.doc(o.id).update({'status': StatusOrder.batal, 'diubahOleh': namaKasir});

  /// Pelanggan menekan "Saya sudah bayar" (simulasi). Admin yang mengonfirmasi.
  Future<void> klaimBayar(OrderLaundry o, String metode, int jumlah) => _order.doc(o.id).update({
        'klaimMetode': metode,
        'klaimJumlah': jumlah,
        'klaimPada': DateTime.now().millisecondsSinceEpoch,
      });

  /// Admin menerima klaim: dicatat sebagai pembayaran sungguhan di aplikasi.
  Future<void> terimaKlaim(OrderLaundry o) async {
    final jumlah = o.klaimJumlah.clamp(0, o.sisa);
    if (jumlah > 0) {
      await catatBayar(o, jumlah, MetodeBayar.kategori(o.klaimMetode));
    }
    await _order.doc(o.id).update({'klaimMetode': '', 'klaimJumlah': 0});
  }

  /// Admin menolak klaim (misal uang belum masuk).
  Future<void> tolakKlaim(OrderLaundry o) =>
      _order.doc(o.id).update({'klaimMetode': '', 'klaimJumlah': 0});

  /// Pelanggan memberi bintang & ulasan setelah cucian selesai.
  Future<void> beriNilai(OrderLaundry o, int bintang, String ulasan) => _order.doc(o.id).update({
        'rating': bintang.clamp(1, 5),
        'ulasan': ulasan.trim(),
        'dinilaiPada': DateTime.now().millisecondsSinceEpoch,
      });

  /// Kurir mengambil tugas jemput / antar.
  Future<void> ambilTugas(OrderLaundry o) async {
    _tulis(_order.doc(o.id).update({'kurirUid': AuthService.instance.user?.uid, 'kurirNama': namaKasir}));
  }

  /// Kurir sudah menjemput dan menyerahkan cucian ke laundry.
  /// Kurir dilepas supaya tugas antar nanti bisa diambil kurir mana pun.
  Future<void> sudahDijemput(OrderLaundry o) async {
    _tulis(_order.doc(o.id).update({
      'status': StatusOrder.diterima,
      'kurirUid': null,
      'kurirNama': null,
      'diubahOleh': namaKasir,
    }));
  }

  Future<void> mulaiAntar(OrderLaundry o) async {
    _tulis(_order.doc(o.id).update({'status': StatusOrder.diantar, 'diubahOleh': namaKasir}));
  }

  /// Cucian sudah sampai. Kalau kurir menerima uang, catat sekalian.
  Future<void> selesaiAntar(OrderLaundry o, {int bayar = 0, String metode = MetodeBayar.tunai}) async {
    final data = <String, dynamic>{
      'status': StatusOrder.diambil,
      'diambilPada': DateTime.now().millisecondsSinceEpoch,
      'diubahOleh': namaKasir,
    };
    if (bayar > 0) {
      data['pembayaran'] = FieldValue.arrayUnion([
        Pembayaran(jumlah: bayar, metode: metode, waktu: DateTime.now(), kasir: namaKasir).keMap()
      ]);
    }
    _tulis(_order.doc(o.id).update(data));
  }

  // ---------------------------------------------------------------
  //  Layanan & pengaturan (pemilik)
  // ---------------------------------------------------------------

  Future<void> simpanLayanan(Layanan l) async {
    final m = l.keMap()..remove('id');
    _tulis(_layanan.doc(l.id).set(m));
  }

  Future<void> hapusLayanan(Layanan l) async => _tulis(_layanan.doc(l.id).delete());

  Future<void> isiLayananBawaan() async {
    final b = _db.batch();
    for (final l in layananAwal) {
      b.set(_layanan.doc(l.id), l.keMap()..remove('id'));
    }
    _tulis(b.commit());
  }

  Future<void> simpanPengaturan(Pengaturan p) async => _tulis(_pengaturan.set(p.keMap()));

  /// Hapus semua order (butuh internet).
  Future<void> hapusSemua() async {
    final semua = await _order.get();
    for (var i = 0; i < semua.docs.length; i += 400) {
      final b = _db.batch();
      for (final d in semua.docs.skip(i).take(400)) {
        b.delete(d.reference);
      }
      await b.commit();
    }
  }

  /// Isi beberapa order contoh untuk mencoba aplikasi.
  Future<void> isiContoh() async {
    if (layanan.isEmpty) {
      pesanGlobal('Layanan belum ada. Tambahkan layanan dulu.');
      return;
    }
    final kini = DateTime.now();
    var nomor = _nomorBerikut;
    Layanan l(String id) => layanan.firstWhere((e) => e.id == id, orElse: () => layanan.first);
    ItemOrder item(String id, double n) {
      final x = l(id);
      return ItemOrder(layananId: x.id, nama: x.nama, harga: x.harga, satuan: x.satuan, jumlah: n);
    }

    Pembayaran bayar(int n, String m, DateTime t) =>
        Pembayaran(jumlah: n, metode: m, waktu: t, kasir: namaKasir);

    OrderLaundry buat(String nama, String wa, List<ItemOrder> items, Map<String, int> isi,
            DateTime dibuat, String status,
            {List<Pembayaran> bayar = const [], DateTime? siap, String rak = ''}) =>
        OrderLaundry(
          nomor: nomor++,
          nama: nama,
          wa: wa,
          items: items,
          isi: isi,
          catatan: '',
          dibuat: dibuat,
          estimasi: dibuat.add(const Duration(hours: 48)),
          status: status,
          siapPada: siap,
          rak: rak,
          pembayaran: [...bayar],
        );

    final hariIni = awalHari(kini);
    final contoh = [
      buat('Fajar', '081234560003', [item('cs', 5)], {'Kemeja': 4, 'Celana': 3},
          kini.subtract(const Duration(days: 6)), StatusOrder.siap,
          siap: kini.subtract(const Duration(days: 4)), rak: 'A1'),
      buat('Wulan', '081234560009', [item('bc', 1)], {},
          kini.subtract(const Duration(days: 1)), StatusOrder.dicuci,
          bayar: [bayar(10000, MetodeBayar.tunai, kini.subtract(const Duration(days: 1)))]),
      buat('Rina', '081234560011', [item('ckl', 3.2)], {'Kaos': 6, 'Celana': 2},
          hariIni.add(const Duration(hours: 8, minutes: 40)), StatusOrder.diterima,
          bayar: [bayar(16000, MetodeBayar.qris, hariIni.add(const Duration(hours: 8, minutes: 40)))]),
      buat('Dodi', '081234567890', [item('cs', 4)], {'Kemeja': 5, 'Rok': 2},
          hariIni.add(const Duration(hours: 9, minutes: 14)), StatusOrder.diterima),
      buat('Sari', '081234560015', [item('ss', 2.5)], {},
          kini.subtract(const Duration(days: 3)), StatusOrder.diambil,
          bayar: [bayar(10000, MetodeBayar.transfer, hariIni.add(const Duration(hours: 10)))]),
    ];
    final b = _db.batch();
    for (final o in contoh) {
      b.set(_order.doc(), o.keMap());
    }
    _tulis(b.commit());
  }
}

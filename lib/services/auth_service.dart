import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../models/akun.dart';
import 'data_laundry.dart';

// =====================================================================
//  AKUN & LOGIN (Firebase Auth + koleksi users)
//  Masuk dengan email + kata sandi, atau dengan akun Google.
//  Akun baru otomatis menjadi PELANGGAN. Pemilik bisa mengubah
//  peran akun menjadi kasir / kurir / pemilik di menu Kelola akun.
// =====================================================================

class AuthService extends ChangeNotifier {
  AuthService._();
  static final AuthService instance = AuthService._();

  User? user;
  Akun? akun;
  bool memuat = true;

  StreamSubscription<User?>? _subAuth;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _subAkun;

  static CollectionReference<Map<String, dynamic>> get _users =>
      FirebaseFirestore.instance.collection('users');

  void mulai() {
    _subAuth ??= FirebaseAuth.instance.authStateChanges().listen((u) {
      user = u;
      _subAkun?.cancel();
      akun = null;
      if (u == null) {
        DataLaundry.instance.berhenti();
        memuat = false;
        notifyListeners();
        return;
      }
      memuat = true;
      notifyListeners();
      _subAkun = _users.doc(u.uid).snapshots(includeMetadataChanges: true).listen((d) {
        // Akun yang baru dibuat masih "menunggu tersimpan" di server.
        // Tunggu sampai tersimpan dulu, supaya data layanan & pesanan
        // tidak ditolak oleh aturan keamanan.
        if (d.metadata.hasPendingWrites) return;
        akun = d.exists ? Akun.dariDoc(d) : null;
        memuat = false;
        final a = akun;
        if (a == null || a.nonaktif) {
          DataLaundry.instance.berhenti();
        } else {
          DataLaundry.instance.mulai(a);
        }
        notifyListeners();
      }, onError: (Object e) {
        memuat = false;
        notifyListeners();
      });
    });
  }

  static String? cekIsian(String email, String sandi, {String? nama}) {
    if (nama != null && nama.trim().length < 2) return 'Nama wajib diisi.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim())) {
      return 'Format email belum benar.';
    }
    if (sandi.length < 6) return 'Kata sandi minimal 6 karakter.';
    return null;
  }

  Future<String?> masuk(String email, String sandi) async {
    try {
      await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email.trim(), password: sandi);
      return null;
    } on FirebaseAuthException catch (e) {
      return _pesanError(e.code);
    } catch (e) {
      return 'Gagal masuk: $e';
    }
  }

  Future<String?> daftar(String nama, String email, String sandi) async {
    try {
      final c = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email.trim(), password: sandi);
      await _users.doc(c.user!.uid).set({
        'nama': nama.trim(),
        'email': email.trim(),
        'peran': Peran.pelanggan,
        'dibuat': FieldValue.serverTimestamp(),
      });
      return null;
    } on FirebaseAuthException catch (e) {
      return _pesanError(e.code);
    } catch (e) {
      return 'Gagal mendaftar: $e';
    }
  }

  /// Kirim email untuk membuat kata sandi baru.
  Future<String?> lupaSandi(String email) async {
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim())) {
      return 'Format email belum benar.';
    }
    try {
      await FirebaseAuth.instance.setLanguageCode('id');
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      // Demi keamanan, email yang tidak terdaftar tidak diberi tahu.
      if (e.code == 'user-not-found') return null;
      return _pesanError(e.code);
    } catch (e) {
      return 'Gagal mengirim email: $e';
    }
  }

  /// Masuk / daftar dengan akun Google.
  /// Kalau baru pertama kali, otomatis dibuatkan akun PELANGGAN
  /// memakai nama & email dari Google.
  Future<String?> masukGoogle() async {
    try {
      final penyedia = GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'});
      final c = kIsWeb
          ? await FirebaseAuth.instance.signInWithPopup(penyedia)
          : await FirebaseAuth.instance.signInWithProvider(penyedia);
      final u = c.user;
      if (u == null) return 'Gagal masuk dengan Google.';
      final doc = await _users.doc(u.uid).get();
      if (!doc.exists) {
        await _users.doc(u.uid).set({
          'nama': (u.displayName ?? '').trim().isEmpty
              ? (u.email ?? 'Pelanggan').split('@').first
              : u.displayName!.trim(),
          'email': u.email ?? '',
          'peran': Peran.pelanggan,
          'dibuat': FieldValue.serverTimestamp(),
        });
      }
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'popup-closed-by-user' ||
          e.code == 'cancelled-popup-request' ||
          e.code == 'web-context-canceled') {
        return null; // jendela Google ditutup, bukan error
      }
      if (e.code == 'operation-not-allowed') {
        return 'Masuk dengan Google belum diaktifkan di Firebase.';
      }
      if (e.code == 'unauthorized-domain') {
        return 'Alamat web ini belum diizinkan di Firebase.';
      }
      if (e.code == 'popup-blocked') {
        return 'Jendela Google diblokir browser. Izinkan pop-up lalu coba lagi.';
      }
      if (e.code == 'account-exists-with-different-credential') {
        return 'Email ini sudah terdaftar dengan kata sandi. Masuk pakai email & sandi.';
      }
      return _pesanError(e.code);
    } catch (e) {
      return 'Gagal masuk dengan Google: $e';
    }
  }

  /// Kalau akun sudah ada di Auth tapi datanya belum ada di Firestore.
  Future<void> buatData(String nama) async {
    final u = user;
    if (u == null) return;
    await _users.doc(u.uid).set({
      'nama': nama.trim(),
      'email': u.email ?? '',
      'peran': Peran.pelanggan,
      'dibuat': FieldValue.serverTimestamp(),
    });
  }

  Future<void> keluar() => FirebaseAuth.instance.signOut();

  /// Ubah profil sendiri (nama, WA, alamat & zona antar-jemput).
  Future<void> ubahProfil({
    required String nama,
    required String wa,
    required String alamat,
    required String zonaNama,
  }) async {
    final u = user;
    if (u == null) return;
    await _users.doc(u.uid).update({
      'nama': nama.trim(),
      'wa': wa.trim(),
      'alamat': alamat.trim(),
      'zonaNama': zonaNama,
    });
  }

  // ----------------------- khusus pemilik -----------------------

  Stream<List<Akun>> semuaAkun() => _users.snapshots().map((s) =>
      s.docs.map(Akun.dariDoc).toList()..sort((a, b) => a.nama.compareTo(b.nama)));

  Future<void> ubahPeran(Akun a, String peran) => _users.doc(a.uid).update({'peran': peran});

  /// Pemilik membuatkan akun untuk orang lain (kasir/kurir/pelanggan)
  /// tanpa harus keluar dari akunnya sendiri. Caranya: pakai "aplikasi
  /// Firebase kedua" khusus untuk mendaftarkan akun baru.
  Future<String?> buatAkunLain({
    required String nama,
    required String email,
    required String sandi,
    required String peran,
  }) async {
    final err = cekIsian(email, sandi, nama: nama);
    if (err != null) return err;
    try {
      FirebaseApp app2;
      try {
        app2 = Firebase.app('pembuat-akun');
      } catch (_) {
        app2 = await Firebase.initializeApp(name: 'pembuat-akun', options: Firebase.app().options);
      }
      final auth2 = FirebaseAuth.instanceFor(app: app2);
      final c = await auth2.createUserWithEmailAndPassword(email: email.trim(), password: sandi);
      final uid = c.user!.uid;
      // Data akun ditulis oleh akun baru itu sendiri (sebagai pelanggan)...
      await FirebaseFirestore.instanceFor(app: app2).collection('users').doc(uid).set({
        'nama': nama.trim(),
        'email': email.trim(),
        'peran': Peran.pelanggan,
        'dibuat': FieldValue.serverTimestamp(),
      });
      await auth2.signOut();
      // ...lalu pemilik mengubah perannya.
      if (peran != Peran.pelanggan) await _users.doc(uid).update({'peran': peran});
      return null;
    } on FirebaseAuthException catch (e) {
      return _pesanError(e.code);
    } catch (e) {
      return 'Gagal membuat akun: $e';
    }
  }

  static String _pesanError(String kode) {
    switch (kode) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Email atau kata sandi salah.';
      case 'invalid-email':
        return 'Format email belum benar.';
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      case 'operation-not-allowed':
        return 'Login Email/Password belum diaktifkan di Firebase.';
      default:
        return 'Terjadi kesalahan ($kode).';
    }
  }
}

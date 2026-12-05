# KILAP Laundry (Flutter + Firebase)

**Satu aplikasi untuk pelanggan, kurir, dan admin**, dengan layar pembuka beranimasi, mode terang/gelap, dan tampilan HP & laptop. Setelah masuk, tampilannya otomatis menyesuaikan peran akun:

| Peran | Tampilan | Bisa apa |
|---|---|---|
| **Pelanggan** | Beranda · Pesan · Pesanan · Akun | Lihat harga, pesan antar-jemput (pilih layanan, alamat, zona, jadwal, cara bayar), lacak cucian, batalkan sebelum dijemput |
| **Kurir** | Tugas baru · Tugas saya | Ambil tugas jemput/antar, buka rute Google Maps, chat WhatsApp pelanggan, tandai dijemput/diantar, terima pembayaran |
| **Admin** | Order · Baru · Rekap · Layanan · Lainnya | Catat order di toko, kirim nota WhatsApp, timbang ulang cucian jemputan, ubah status, catat pembayaran, rekap & download laporan keuangan (PDF), ubah harga, zona & ongkir, ubah peran akun |

## Alur order antar-jemput
1. **Pelanggan** pesan → status *Menunggu dijemput*
2. **Kurir** ambil tugas jemput → jemput → *Sudah dijemput* → cucian masuk papan admin (*Diterima*)
3. **Admin** timbang ulang (berat asli) → *Mulai dicuci* → *Tandai siap diantar*
4. **Kurir** ambil tugas antar → *Mulai antar* → *Sudah sampai* (sekalian catat pembayaran)
5. Pelanggan bisa melacak setiap langkah dari menu **Pesanan**.

Order yang datang langsung ke toko dicatat admin lewat menu **Baru**, sama seperti sebelumnya.

## Susunan folder
```
lib/
├── main.dart                ← Gerbang: arahkan ke tampilan sesuai peran
├── firebase_options.dart    ← sambungan ke proyek Firebase
├── theme/                   ← warna, huruf, ukuran layar (HP/laptop)
├── models/                  ← akun (peran), layanan, order, pengaturan (zona)
├── data/                    ← layanan bawaan, format tanggal
├── services/                ← auth, data_laundry (Firestore), whatsapp, peta
├── widgets/                 ← logo, kerangka menu, kartu order, komponen dasar
├── pages/                   ← KASIR & PEMILIK: papan order, order baru, detail,
│                              rekap, layanan, lainnya, kelola akun, login
├── pelanggan/               ← PELANGGAN: beranda, pesan, pesanan saya, akun
└── kurir/                   ← KURIR: daftar tugas
firestore.rules              ← aturan keamanan (salin ke Firebase Console)
```

## Setup
Kalau proyek Firebase sudah dibuat (Authentication Email/Password + Firestore aktif):
1. Salin isi **`firestore.rules`** ke Firebase Console → Firestore Database → **Rules**, lalu klik **Publish**.
2. Pastikan `lib/firebase_options.dart` berisi data proyekmu.
3. Jalankan:
   ```
   flutter pub get
   flutter run -d chrome
   ```

### Jadikan akunmu pemilik
1. Di aplikasi, **Daftar** dengan email dan sandi. Akun baru otomatis menjadi **pelanggan**.
2. Di Firebase Console → Firestore → **users**, klik dokumen akunmu, lalu ubah `peran` menjadi `pemilik`.
3. Setelah itu, peran akun lain cukup diubah dari aplikasi: **Lainnya → Kelola akun**.

### Atur dulu (pemilik)
- **Lainnya → Profil laundry**: nama, nomor WhatsApp laundry, alamat
- **Lainnya → Zona & ongkir antar-jemput**
- **Layanan**: harga dan lama pengerjaan

## Mencoba 3 peran sekaligus di satu laptop
Buka aplikasi di Chrome biasa (pemilik), lalu salin alamatnya (`localhost:xxxxx`) ke **jendela Incognito** (pelanggan). Untuk kurir, pakai browser lain seperti Edge. Daftarkan akun berbeda di masing-masing, lalu ubah perannya di **Kelola akun**.

## APK Android
Lihat langkah "Untuk HP Android" di bawah: daftarkan aplikasi Android di Firebase, isi bagian `android` di `firebase_options.dart`, tambahkan izin INTERNET, dan atur `minSdk` 23. Setelah itu jalankan `flutter build apk --release`. Bisa juga lewat GitHub Actions (folder `.github`).

### Untuk HP Android
1. Firebase Console → Project settings → **Add app → Android**. Isi package `com.kilap.kilap`, lalu download `google-services.json`.
2. Salin `current_key` ke `apiKey` dan `mobilesdk_app_id` ke `appId` di bagian **android** pada `lib/firebase_options.dart`.
3. Di `android/app/src/main/AndroidManifest.xml`, tambahkan baris ini di atas `<application`:
   `<uses-permission android:name="android.permission.INTERNET"/>`
4. Di `android/app/build.gradle.kts`, ubah `minSdk = flutter.minSdkVersion` menjadi `minSdk = maxOf(23, flutter.minSdkVersion)`.

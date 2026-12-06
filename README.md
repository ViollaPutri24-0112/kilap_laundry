<div align="center">

# 🧺 KILAP Laundry

**Satu aplikasi laundry untuk pelanggan, kurir, dan admin.**
Pesan cuci dari rumah, cucian dijemput kurir, pantau setiap langkahnya, lalu diantar kembali bersih & wangi.

### 🌐 [Coba aplikasinya di sini](https://viollaputri24-0112.github.io/kilap_laundry/)

`https://viollaputri24-0112.github.io/kilap_laundry/`

Bisa dibuka di HP maupun laptop tanpa instal apa pun.
Daftar pakai **email** atau **akun Google**.

<img src="docs/1-pembuka.png" width="230" alt="Layar pembuka"> &nbsp;
<img src="docs/2-perkenalan.png" width="230" alt="Halaman perkenalan"> &nbsp;
<img src="docs/3-login.png" width="230" alt="Halaman masuk">

</div>

---

## ✨ Fitur

### 👤 Pelanggan
- Beranda berisi sapaan, alamat, pencarian layanan, banner promo, dan **cara kerja 4 langkah**
- **Pesan antar-jemput**: pilih layanan, perkiraan berat, zona & ongkir, jadwal jemput, dan cara bayar
- **Lacak cucian** dengan penanda tahapan dan animasi mesin cuci yang berputar saat dicuci
- 🔔 **Pemberitahuan** setiap kali status cucian berubah
- 🧾 **Download nota (PDF)** untuk setiap pesanan
- ⭐ **Beri penilaian** (bintang + ulasan) setelah cucian selesai
- 🎟️ **Voucher** gaya belanja online: tinggal ketuk *Pakai* (ada syarat minimal belanja)
- 💳 **Bayar online (simulasi)**: QRIS, transfer bank (BCA, BRI, Mandiri, BNI, BSI), dan e-wallet (GoPay, OVO, DANA, ShopeePay, LinkAja)
- 💬 **Chat dengan laundry** langsung di aplikasi, per pesanan
- 📍 **Peta posisi kurir** (simulasi) saat kurir menjemput atau mengantar
- Batalkan pesanan selama kurir belum menjemput
- Chat laundry lewat WhatsApp

### 🛵 Kurir
- Ringkasan hari ini: tugas baru, tugas yang dibawa, dan yang selesai
- Ambil tugas **jemput** dan **antar**
- Buka rute di **Google Maps** dan chat pelanggan lewat **WhatsApp**
- Catat pembayaran saat cucian sampai
- 💬 Chat pelanggan di dalam aplikasi

### 🛠️ Admin
- Papan order per status, catat order langsung di toko, timbang ulang cucian jemputan
- Catat pembayaran (Tunai / QRIS / Transfer, bisa DP) dan kirim nota lewat WhatsApp
- **Rekap** harian & bulanan dengan grafik, plus **rata-rata penilaian pelanggan**
- 📊 **Download laporan keuangan (PDF)**
- Atur layanan & harga, zona ongkir, **voucher promo**, profil laundry & nomor WhatsApp
- 💳 Konfirmasi pembayaran online dari pelanggan
- 💬 Chat pelanggan langsung dari detail order
- **Kelola akun**: jadikan admin, kurir, atau pelanggan

### 🎨 Tampilan
- Layar pembuka beranimasi dan 3 halaman perkenalan
- **Mode gelap**
- Tampilan HP dan laptop (di laptop tampil di dalam **bingkai HP**)
- Login dengan email & kata sandi, **akun Google**, dan **lupa kata sandi**

---

## 🔄 Alur pesanan antar-jemput

```
Pelanggan pesan ─▶ Kurir menjemput ─▶ Admin menimbang ─▶ Dicuci ─▶ Siap ─▶ Kurir mengantar ─▶ Selesai ⭐
 (Menunggu dijemput)                    (Diterima)                                    (Sedang diantar)
```

Setiap perubahan langsung terlihat oleh pelanggan, kurir, dan admin, karena semua memakai data yang sama di Firebase.

---

## 🧰 Teknologi

| Bagian | Yang dipakai |
|---|---|
| Aplikasi | **Flutter** (Dart), Material 3 |
| Login | **Firebase Authentication** (email & Google) |
| Database | **Cloud Firestore** (data tersinkron langsung) |
| Keamanan data | `firestore.rules`: tiap peran hanya bisa mengakses datanya sendiri |
| PDF | paket `pdf` + `printing` |
| Web online | **GitHub Pages** (otomatis lewat GitHub Actions) |
| APK Android | dirakit otomatis lewat **GitHub Actions** → bagian **Releases** |

---

## 📁 Susunan folder

```
lib/
├── main.dart              ← memilih tampilan sesuai peran akun
├── firebase_options.dart  ← sambungan ke proyek Firebase
├── theme/                 ← warna, huruf, ukuran layar
├── models/                ← akun, layanan, order, pengaturan
├── data/                  ← layanan bawaan, format tanggal
├── services/              ← login, data Firestore, WhatsApp, peta, laporan & nota PDF
├── widgets/               ← animasi, ilustrasi, bingkai HP, komponen dasar
├── pages/                 ← ADMIN: order, order baru, rekap, layanan, lainnya, login
├── pelanggan/             ← PELANGGAN: beranda, pesan, pesanan, lacak, akun
└── kurir/                 ← KURIR: daftar tugas
firestore.rules            ← aturan keamanan database
.github/workflows/         ← rakit APK & terbitkan web otomatis
```

---

## ▶️ Menjalankan di laptop

```bash
flutter pub get
flutter run -d chrome
```

### Pengaturan Firebase (sekali saja)
1. **Authentication → Sign-in method**: aktifkan **Email/Password** dan **Google**.
2. **Authentication → Settings → Authorized domains**: tambahkan `viollaputri24-0112.github.io`.
3. **Firestore Database → Rules**: salin isi `firestore.rules`, lalu klik **Publish**.

### Menjadikan akun sebagai admin
1. Daftar lewat aplikasi. Akun baru otomatis menjadi **pelanggan**.
2. Di Firebase Console → Firestore → `users`, buka dokumen akunmu dan ubah `peran` menjadi `pemilik`.
3. Peran akun lain cukup diubah dari aplikasi: **Lainnya → Kelola akun**.

---

## 🚀 Memperbarui aplikasi

Setiap kali kode dikirim ke GitHub (**Commit → Sync Changes** di VS Code):
- versi **web** otomatis diperbarui (±3 menit), dan
- file **APK** baru otomatis muncul di **Releases** (±7 menit).

> Catatan: sejak 2026 Android memblokir pemasangan APK dari pembuat yang belum terverifikasi Google,
> jadi cara termudah untuk mencoba aplikasi ini adalah lewat **versi web**.

---

<div align="center">
Dibuat oleh <b>Violla Putri</b> · 2026
</div>

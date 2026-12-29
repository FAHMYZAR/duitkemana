<div align="center">

<img src="assets/logo/app-icon.svg" alt="Logo DuitKemana" width="120">

# Duit Kemana

**Catat 5 detik, tahu duitmu ke mana.**

Aplikasi pencatat pengeluaran untuk mahasiswa Universitas Alma Ata — Android (arm64), terhubung ke REST API yang sudah live. Versi saat ini: **1.1.0** (build 1), rilis bertanda tangan di halaman [Releases](https://github.com/FAHMYZAR/duitkemana/releases/tag/v1.1).

</div>

## Tentang Aplikasi

DuitKemana membantu mahasiswa mencatat pemasukan dan pengeluaran harian, melihat sisa saldo, memfilter transaksi per bulan dan kategori, serta membaca laporan pengeluaran/pemasukan per kategori. Pendaftaran khusus email kampus `@almaata.ac.id`. Backend Express + SQLite di `https://duitkemana.cpetro.tech` (Swagger di `/api/docs`); backend tidak perlu diubah untuk memakai aplikasi ini.

## Screenshot

Semua screenshot di bawah diambil langsung dari aplikasi di device (RMX1971, 1080×2340), tema gelap default.

| Splash | Beranda |
|---|---|
| <img src="docs/screenshots/splash.png" width="260" alt="Splash screen DuitKemana"> | <img src="docs/screenshots/beranda.png" width="260" alt="Beranda DuitKemana"> |

| Transaksi | Laporan |
|---|---|
| <img src="docs/screenshots/transaksi.png" width="260" alt="Daftar transaksi DuitKemana"> | <img src="docs/screenshots/laporan.png" width="260" alt="Laporan keuangan DuitKemana"> |

| Form Tambah | Profil |
|---|---|
| <img src="docs/screenshots/form.png" width="260" alt="Form tambah transaksi DuitKemana"> | <img src="docs/screenshots/profil.png" width="260" alt="Profil DuitKemana"> |

### Dokumen desain (mockup UI/UX)

Spesifikasi visual awal aplikasi ada di `Reference/duit-kemana-uiux.pdf`. Dua halamannya:

| Mockup Beranda | Mockup Login & Profil |
|---|---|
| <img src="docs/screenshots/mockup-beranda.png" width="320" alt="Mockup Beranda"> | <img src="docs/screenshots/mockup-login-profil.png" width="320" alt="Mockup Login dan Profil"> |

## Fitur

- **Autentikasi** — daftar khusus `@almaata.ac.id`, login, logout. Token (berlaku 30 hari) disimpan di secure storage; respons 401 otomatis mengarahkan kembali ke login.
- **Beranda** — sapaan dan saldo total sepanjang waktu, kartu Pemasukan/Pengeluaran bulan berjalan (angka beranimasi), transaksi terakhir.
- **Transaksi** — daftar lengkap dengan filter bulan dan kategori yang dikerjakan server, tarik-untuk-refresh.
- **Laporan** — pie chart pemasukan/pengeluaran per kategori dengan legend terurut, kategori terboros, dan daftar transaksi bulan terpilih yang mengikuti toggle.
- **Form tambah/edit** — nominal dulu (keyboard angka, format ribuan otomatis, kursor terjaga), kategori sekali ketuk dalam grid ringkas, catatan dan tanggal di bagian "Detail opsional", hapus lewat dialog konfirmasi. Draf yang belum disimpan dilindungi dari kehilangan tidak sengaja.
- **Navigasi** — PageView 4 halaman yang bisa digeser, bottom bar melayang 5 slot dengan indikator mengikuti jari, tombol tambah membuka modal bottom sheet (halaman belakang mengecil, tombol Simpan selalu terlihat di atas keyboard).
- **Splash screen** — langit malam dengan logo beranimasi `letup`, dilengkapi SFX chime; splash native Android memakai latar dan ikon aplikasi yang sama.
- **Tema gelap default** mengikuti design system `Kedai-Fahmyzzx.html` (token lengkap di `docs/DESAIN-DARI-KEDAI.md`): warna biru `#2563eb`, font Inter, ikon SVG sprite, gradasi ubin kategori, dan gerak kurva `pegas`/`lenting`.

## Teknologi dan Arsitektur

Flutter 3.41 / Dart 3.11, Android-only (arm64-v8a). Dependensi runtime sengaja ringan: `http`, `flutter_secure_storage`, `flutter_svg`, dan `audioplayers`. Tidak ada library state-management — halaman memakai `StatefulWidget` + `Future` dengan pola data lama tetap tampil saat refresh berlangsung.

```
lib/
  main.dart            titik masuk: cek token, splash, lalu Home/Login
  core/                theme (token terang/gelap Kedai), format Rupiah &
                       tanggal, kategori (nilai API, warna gradasi ubin, ikon)
  models/              User, Transaksi, Ringkasan (fromJson)
  services/            ApiService (satu-satunya akses HTTP), AuthService,
                       Session (secure storage), auth guard 401
  widgets/             kartu transaksi, chip kategori, pie/donut (custom painter),
                       pemilih bulan, nav bawah kaca, tombol ala .tombol,
                       langit malam, angka beranimasi, ikon SVG sprite
  pages/               splash, login, register, home (shell), beranda,
                       transaksi, laporan, form (sheet), profil
assets/
  icons/               100 ikon SVG hasil ekstraksi sprite Kedai-Fahmyzzx
  logo/                logo DuitKemana (app-icon.svg + markah transparan)
  fonts/               Inter statis 400–900 (dari Inter Variable referensi)
  audio/               splash.wav (SFX chime splash)
docs/
  DESAIN-DARI-KEDAI.md dokumen design system lengkap hasil bedah referensi
  screenshots/         screenshot aplikasi untuk README ini
Reference/
  duit-kemana-uiux.pdf spesifikasi UI/UX awal (8 halaman)
  Kedai-Fahmyzzx.html  file referensi design system (HTML satu file)
```

API yang dipakai: `POST /api/auth/register|login|logout`, `GET /api/auth/me`, `GET/POST /api/transaksi`, `PUT/DELETE /api/transaksi/:id`, `GET /api/ringkasan?bulan=YYYY-MM`. Semua respons berbentuk `{ success, data }` atau `{ success: false, message }`; pesan error API ditampilkan apa adanya.

## Menjalankan

Prasyarat: Flutter 3.41+ dan device/emulator Android arm64.

```bash
flutter pub get
flutter run
```

Debug APK arm64 (split per ABI):

```bash
flutter build apk --target-platform android-arm64 --split-per-abi --debug
```

## Build Release (bertanda tangan)

Release memakai signing key yang **tidak ada di repository**. Untuk build di mesin lain:

1. Salin file keystore (`.jks`) ke `android/app/`.
2. Buat `android/key.properties` (sudah tercakup `.gitignore`) berisi:

   ```properties
   storeFile=<nama-file>.jks
   storePassword=<kata-sandi-store>
   keyAlias=<alias>
   keyPassword=<kata-sandi-key>
   ```

3. Build:

   ```bash
   flutter build apk --target-platform android-arm64 --split-per-abi --release
   ```

Hasil di `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`. Bila `android/key.properties` tidak ada, build release otomatis jatuh kembali ke debug key bawaan template (hanya untuk pengembangan lokal, jangan didistribusikan).

## Rilis

- **v1.1** — `1.1.0+1`, APK arm64 release di halaman [GitHub Releases](https://github.com/FAHMYZAR/duitkemana/releases/tag/v1.1).
- Branch `old` menyimpan snapshot `main` sebelum rilis v1.1 sebagai titik kembali.

## Keamanan

- File keystore, `key.properties`, dan `local.properties` tercakup `.gitignore` dan tidak pernah ter-commit.
- Token sesi disimpan di secure storage perangkat, bukan SharedPreferences biasa.
- Tidak ada fitur anggaran, notifikasi, foto profil, dan admin — sesuai spesifikasi, fitur-fitur itu memang tidak dibuat.

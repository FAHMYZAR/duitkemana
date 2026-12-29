# Desain UI/UX dari Kedai Fahmyzzx — Acuan Implementasi DuitKemana

Sumber: `Reference/Kedai-Fahmyzzx.html` — satu file utuh (2,9 MB, 22.043 baris):
HTML + CSS + JS aplikasi demo "Kedai Fahmyzzx" (kasir/stok/meja/pusat kendali),
font dan gambar tertanam sebagai data-URI. Tema bawaan file: `data-tema="gelap"`,
dengan varian terang lengkap. Dokumen ini adalah hasil bedah file tersebut —
semua token di bawah disalin persis dari CSS-nya, bukan perkiraan.

## 1. Token warna

### Tema terang (`:root`)

| Token | Nilai | Padanan Flutter |
|---|---|---|
| `--biru` (utama) | `#2563eb` | `AppColors.primary` |
| `--biru-tekan` | `#1d4ed8` | `primaryDark` (hover/pressed) |
| `--biru-teks` | `#1d4ed8` | teks link/tab aktif |
| `--biru-muda` | `#e4ecff` | `cardBlue` (tint biru) |
| `--tinta` | `#000` | `textDark` |
| `--redup` | `#5c5d66` | `textGrey` (sekunder) |
| `--pudar` | `#70717a` | abu lebih muda |
| `--samar` | `#b9bac2` | ikon nonaktif / placeholder |
| `--latar` | `#f2f2f7` | background layar |
| `--sel` | `#fff` | permukaan kartu/sheet |
| `--tekan` | `#e4e4ea` | background saat ditekan |
| `--garis` | `#3c3c4329` | divider/border (hitam 16%) |
| `--isi-abu` | `#7676801f` | isian abu transparan (tab track, indikator) |
| `--hijau` / `--hijau-muda` | `#0b6b3a` / `#dcf5e5` | pemasukan, sukses |
| `--kuning` / `--kuning-muda` | `#7d4a00` / `#ffefcf` | peringatan/menunggu |
| `--merah` / `--merah-muda` | `#c4190f` / `#ffe5e3` | pengeluaran, bahaya |
| `--abu` / `--abu-muda` | `#55565f` / `#e6e6ec` | lencana netral |
| `--kaca` | `#ffffffd4` | kaca nav bawah (putih 83%) |
| `--kaca-tepi` | `#ffffffd9` | tepi kaca |
| `--kaca-bayang` | `0 8px 32px #0000001f, 0 1px 3px #00000014` | bayangan kaca |

### Tema gelap (`[data-tema="gelap"]`)

`--biru-teks #8db4ff`, `--biru-muda #1a2a4d`, `--tinta #fff`, `--redup #a5a6b0`,
`--samar #5b5c66`, `--pudar #9596a0`, `--latar #000`, `--sel #1c1c1e`,
`--tekan #333337`, `--garis #54545899`, `--isi-abu #7676803d`,
`--hijau #6ee7a0`, `--hijau-muda #0e3320`, `--kuning #ffd07a`, `--kuning-muda #3d2b06`,
`--merah #ff9d96`, `--merah-muda #43130f`, `--abu #b9bac4`, `--abu-muda #2c2c30`,
`--kaca #2a2a2ed4`, `--kaca-tepi #ffffff24`, `--kaca-bayang 0 8px 32px #0009`.
Sheet di tema gelap: latar `#1c1c1e`, permukaan `#2c2c2e`, tekan `#47474b`.

## 2. Tipografi

- Font tertanam: **Inter Variable** (woff2, weight 100–900, 2 file subset
  latin + latin-ext, total ±148 KB). Stack CSS:
  `-apple-system, "SF Pro Text", "Inter Variable", Inter, system-ui, sans-serif`.
  Di Flutter diekstrak menjadi TTF statis per-weight di `assets/fonts/`
  (Inter-400/500/600/700/800/900) dan didaftarkan sebagai family `Inter`.
- Skala ukuran yang dipakai: 11–44px. Yang menonjol:
  judul nav 17/600, judul kartu 20, judul akun (login) 28 dengan
  `letter-spacing: -0.03em`, angka statistik 32/700 `tabular-nums`,
  label kecil 11/600 (nav bawah, `letter-spacing: -0.01em`),
  teks baris 14 untuk subjudul, label field 13.
- Pola: judul rapat (letter-spacing negatif), angka selalu tabular.

## 3. Bentuk, bayangan, kaca

- Radius: `--s1: 16px`, `--s2: 26px` (kartu, list, kartu angka),
  `--s3: 99px` (pill: tombol, tab, lencana, cari, nav bawah).
  Sheet: atas 36px (`32px` saat mengecil), dialog 36px, sheet akun 38px,
  ubin ikon 9px.
- Ubin ikon (`.ubin` 32×32, radius 9, putih, `inset 0 0.5px #ffffff70`):
  gradasi default biru `#6d9bff→#1d55f0`, varian `emas #ffc64a→#f59300`,
  `jingga #ff8b5e→#f4481a`, `toska #45d7cd→#0f9f98`, `hijau #53d98b→#14a05a`,
  `merah #ff7d74→#e62b1e`, `nila #8f8bff→#4b3fd6`, `abu #a3a7b4→#6b6f7e`,
  `malam #5b6687→#1c2540`. Di Flutter warna ubin kategori memakai titik
  tengah gradasi ini.
- Kaca (`.kaca`, nav bawah, nav kiri): `blur(22px) saturate(1.8)`,
  tepi inset `0 0 0 0.75px --kaca-tepi` + `--kaca-bayang`.
- Bayangan lembar: `0 30px 90px #0005`; sheet akun `0 -14px 50px -16px #04285766`.

## 4. Gerak (motion)

- Kurva: `--pegas: cubic-bezier(0.32, 0.72, 0, 1)` (standard),
  `--lenting: cubic-bezier(0.3, 1.45, 0.5, 1)` (overshoot, untuk indikator & pop).
- Tombol: transisi `transform .25s pegas`; tekan `scale(.96)` + opacity .85.
- Baris list: background `.3s`; tekan langsung ke `--tekan`.
- Nav bawah: indikator pill meluncur `translate .5s lenting`;
  item tekan `scale(.9)`. Judul nav muncul `.25s` (fade + translateY 8px)
  setelah scroll melewati titik tertentu.
- Sheet bawah: animasi `naik .5s pegas` (dari translateY 100%);
  halaman di belakang mengecil `scale(.925) translateY(6px)` radius 32;
  tutup: translateY 100%. Dialog tengah: `tumbuh .5s pegas` (scale .93→1);
  objek/ilustrasi: `letup .55–.6s lenting` (scale .6 + fade).
- Lainnya: `pulau .55s pegas` (scale .35,.6 translateY -30px → normal),
  `muncul .3/.5s` (fade), `goyang .4s`, spinner `putar .8s linear`,
  `napas 1.8s` (scale .95 loop), `redupkan 1.3s` (opacity .45 loop),
  `hanyut 70s` (dekorasi langit), sakelar `.35s pegas`.
- `@media (prefers-reduced-motion: reduce)` didukung — padanannya di Flutter
  adalah `MediaQuery.disableAnimations`.

## 5. Komponen (dari 249 class CSS)

- **Tombol (`.tombol`)**: pill 99px, min-height 50px, padding 0 22px, gap 8,
  weight 600. Varian: `utama` (biru, teks putih, hover `--biru-tekan`),
  `kedua` (isi-abu, teks biru), `halus` (teks biru saja), `bahaya`
  (merah-muda/merah), `lebar` (full), `kecil` (36px/15px), `bulat` (50px),
  `jalan` (loading: spinner 20px border 2.5px berputar).
- **Kartu & daftar (`.kartu`, `.daftar`, `.baris`)**: grup kartu radius 26
  putih di atas latar; judul grup 20px + aksi kecil di kepala kartu;
  baris min-height 52px, padding 11px 16px, gap 13px; divider 1px `--garis`
  dengan inset 16px (61px bila ada ubin, 69px bila ada lambang);
  subjudul 14px `--redup`; ikon kanan `--samar`; baris aksi teks biru,
  bahaya merah. Di Flutter: `KartuTransaksi`.
- **Ubin & lambang**: ubin 32px gradasi (seksi 3); lambang lingkaran untuk
  avatar/kategori.
- **Lencana (`.lencana`)**: pill 99px, 13px/600, padding 4px 10px;
  varian berhasil/menunggu/diperiksa/gagal memakai pasangan muda-teksnya.
- **Field (`.kolom`)**: label 13px di atas, berubah biru saat fokus;
  input tanpa border, ring fokus inset 2px biru-teks radius 21px;
  status salah: label+teks merah. **Cari (`.cari`)**: pill 44px isi-abu.
  **Sakelar**: track 64×28 abu `#7878808c`, aktif hijau `#2aa952`,
  knob 39×24 meluncur 21px `.35s pegas`. Centang 24px accent biru.
- **Tab/segmen (`.tab`)**: track pill isi-abu padding 3px; tombol 36px/15px
  weight 500 radius 99px; terpilih: permukaan putih, weight 600,
  bayangan `0 2px 8px #0000001a` (+ gelap: `#636366`); badge angka merah.
- **Sheet (`.lembar`)**: maks lebar 460px (luas 720px), radius atas 36px,
  kepala sticky berpagar gradasi latar, pegangan geser, animasi naik.
  Di Flutter: form transaksi & dialog konfirmasi.
- **Nav bawah (`.menu-bawah`)**: melayang, inset 16px dari tepi,
  bawah 14px + safe-area×0.6, maks lebar 430px, padding 4px, radius 99px,
  kaca blur; indikator pill isi-abu meluncur; item min-height 54px,
  ikon + label 11px; aktif biru-teks; tekan scale .9.
- **Nav atas (`.nav`)**: kaca, judul 17/600 yang muncul saat scroll.
- **Kartu angka (`.angka-kartu`)**: radius 26 putih, padding 14/16,
  ubin di atas, angka 32/700 tabular, label 14px redup; tekan scale .96.
  Di Flutter: kartu saldo/pemasukan/pengeluaran di Beranda.
- **Bilah simpan melayang (`.bilah-simpan`)**: pill sticky berisi ringkasan
  + tombol — pola untuk bar aksi form di layar kecil.
- **Akun (`.akun-kotak`)**: sheet bawah radius atas 38px untuk login/daftar/
  pulih, judul 28px, ilustrasi `letup`, kaki berisi tautan masuk/daftar.
- **Input kode (`.kode`)**: kotak OTP dengan ring biru saat fokus.
- **Laporan**: batang (`.batang`) dengan label nilai tabular —
  padanan pie/donut di DuitKemana (data sama: per kategori).
- Keadaan: `memuat` (loading), `kosong` (empty + tombol), `galat` (error),
  `sambut` (welcome), `cincin` (progress ring), `pita` (banner/pita info).

## 6. Inventaris layar (dari kunci lokalisasi JS)

Akun: **masuk** (email, kata sandi, passkey, lupa sandi), **daftar**
(usaha baru, undangan), **pulih/sandiBaru** (kode pulih, ganti sandi).
Utama: **beranda** (hari ini, kasir, pesanan menunggu, produk menipis,
tim, passkey), **toko/kasir** (etalase kategori Makanan/Minuman,
keranjang, pelanggan, meja, catatan, subtotal, potongan, cara bayar,
kembalian, checkout, bayar nanti), **bayar** (periksa, sudah masuk),
**pesanan/dapur** (menunggu, siap, dibatalkan, lunas), **produk**
(kode, harga, modal, stok awal, batas tipis, satuan, pilihan, aktif),
**pelanggan** (termasuk kasbon), **meja** (QR meja), **laporan**
(per hari/per jam, untung/rugi), **belanja**, **struk** (cetak),
**tim** (undang, peran), **usaha** (alamat, kaki struk, dapur),
**aman** (keamanan: ganti email/sandi, passkey, kode), **perangkat**
(sesi lain), **aktivitas** (log).

Pemetaan ke DuitKemana (layar referensi PDF tetap dipakai untuk isi):
Beranda ← kartu angka + kartu kepala + daftar baris; Transaksi ← daftar
baris + ubin + tab kategori; Laporan ← tab segmen + batang/pie;
Form ← lembar + kolom + tab tipe; Login/Daftar ← akun-kotak + sheet;
Profil ← daftar baris + akun.

## 7. Aset yang diekstrak

- **Ikon sprite: 100 simbol** → `assets/icons/<id>.svg` per file.
  Kelompok: `i-*` ikon garis 20×20 (grid, list, link, wallet, store, code,
  add, search, chevron, down, check, clock, x, copy, qr, alert, wifi,
  sound, moon, menu, download, refresh, user, users, doc, chart, key,
  shield, box, settings, bell, filter, calendar, mail, help, monitor,
  printer, activity, arrows, palette, lock, inbox, terminal, globe, play),
  `i-v5-*` ikon fitur 24×24 (invoice, paylink, settle, dispute, terminal,
  quota, journal, refund, reconcile, webhook, team, archive, api, ledger,
  qrframe, cashbox, identity, layers, spark, verify, shop, notice, route,
  clockwise), `f-*` ikon filled 24×24 (home, users, user, store, activity,
  shield, key, doc, mail, lock, monitor, check, settings, alert, bell,
  palette, text, menu, more, tag, badge, spark, help, chart, moon, keluar,
  kasir, struk, kotak, qr, hati). Dirender lewat `flutter_svg` dengan tint.
- **Logo aplikasi (dibuat khusus DuitKemana, bukan markah Kedai)**:
  `assets/logo/app-icon.svg` — kotak membulat 400×400 gradasi biru Kedai
  (`#2f7bff→#2563eb→#1d4ed8`), markah pin tujuan putih berisi koin biru
  dengan panah turun (uang menuju tujuan), plus `duitkemana-mark.svg`
  versi transparan. PNG yang sama dirender ke mipmap launcher Android
  (48–192px). Markah Fahmyzzx dari HTML hanya disimpan sebagai referensi
  ekstraksi di riwayat git, tidak dipakai aplikasi.
- **Font**: Inter Variable woff2 (2 subset) → statis
  `assets/fonts/Inter-{400,500,600,700,800,900}.ttf`
  (subset Latin terverifikasi lengkap ASCII A-Z/a-z/0-9; subset Latin Extended tidak digabung karena merge VarStore gagal - aksen langka dikorbankan, teks Indonesia ter-cover).
- **Foto webp: 91 gambar ±1,5 MB** — foto produk/ilustrasi demo Kedai.
  **Tidak disalin** ke project: bukan aset yang relevan untuk aplikasi
  keuangan, dan foto raster tidak masuk akal dijadikan SVG. Inventarisnya
  dicatat di sini; bila sewaktu-waktu dibutuhkan, ekstraksi ulang dari
  file HTML tinggal dijalankan lagi.
- **PNG data-URI tunggal** adalah apple-touch-icon di atas.

## 8. Status implementasi di Flutter

- `lib/core/theme.dart`: token terang penuh (tabel seksi 1), token gelap
  tersedia sebagai konstanta, `AppRadii` (16/26/99/36), `AppMotion`
  (pegas & lenting persis cubic-bezier sumber), font Inter.
- `lib/widgets/bottom_nav.dart`: nav bawah melayang gaya `.menu-bawah`
  (kaca blur 22, pill indikator meluncur 500ms `lenting`).
- `lib/widgets/app_button.dart`: replika `.tombol` (pill 99px, tinggi 50,
  weight 600, tekan scale .96 kurva pegas, varian utama/kedua/bahaya/halus,
  disabled opacity .42, spinner loading gaya `.jalan`). Dipakai di login,
  daftar, form simpan/hapus.
- Chip kategori & filter gaya `.tab`: belum dipilih isian abu transparan,
  terpilih permukaan putih berbayang. Logo login memakai animasi
  `letup` (scale .6→1, kurva lenting, 600ms) seperti `.objek` di akun.
- `lib/widgets/app_icon.dart`: render ikon SVG sprite dengan tint.
- Tekstur objek ala Kedai: ubin kategori memakai gradasi `.ubin` persis
  (#6d9bff→#1d55f0 dst) dengan kilau atas dan bayangan warna; pie chart
  memakai shader gradasi yang sama; header Beranda/Laporan bergradasi
  token biru + orb glow putih; login/daftar berlatar langit malam
  `.langit.malam` (gradasi #070f29→#16285a→#28438f, bulan `f3f6ff`
  dengan glow #b8c9ff66, awan opacity 0.16, bintang).
- Ikon nav memakai sprite Kedai: aktif filled (`f-home`, `f-struk`,
  `f-chart`, `f-user`), nonaktif outline (`i-list`, `i-chart`, `i-user`;
  Beranda outline memakai Material karena sprite tidak menyediakan
  ikon rumah garis), tambah `i-add`. Ikon kalender, centang snackbar,
  alert, refresh, dan inbox juga dari sprite (`i-calendar`, `f-check`,
  `i-alert`, `i-refresh`, `i-inbox`).
- Warna ubin kategori mengikuti gradasi `.ubin` (seksi 3).
- **Mode gelap adalah tema default aplikasi** (`themeMode: ThemeMode.dark`
  di `main.dart`, mengikuti `data-tema="gelap"` bawaan Kedai). Semua
  warna halaman memakai token konteks `context.t` (`AppTokens`), dan
  kartu yang sebelumnya putih kini memakai permukaan tema
  (`#1c1c1e` di gelap). Tema terang tetap tersedia penuh di
  `AppTheme.light`.
- Verifikasi visual per piksel terhadap HTML belum dilakukan: screenshot
  headless gagal dibuat di mesin ini (Firefox headless tidak menghasilkan
  file), jadi acuan presisi saat ini adalah aturan CSS di atas. Kirim
  screenshot dari HP untuk penyetelan per-piksel berikutnya.

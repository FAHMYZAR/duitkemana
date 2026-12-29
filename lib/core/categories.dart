import 'package:flutter/material.dart';

class KategoriInfo {
  final String value;
  final String label;
  final Color color;
  final Color gradA;
  final Color gradB;
  final IconData icon;
  final bool isMasuk;

  const KategoriInfo(
    this.value,
    this.label,
    this.color,
    this.gradA,
    this.gradB,
    this.icon,
    this.isMasuk,
  );
}

/// Warna ubin menyusul gradasi `.ubin` Kedai-Fahmyzzx persis:
/// biru (default) #6d9bff→#1d55f0, jingga #ff8b5e→#f4481a,
/// nila #8f8bff→#4b3fd6, toska #45d7cd→#0f9f98, merah #ff7d74→#e62b1e,
/// abu #a3a7b4→#6b6f7e, hijau #53d98b→#14a05a, emas #ffc64a→#f59300,
/// malam #5b6687→#1c2540. Field `color` adalah titik tengah untuk
/// ring donut, legenda, dan ikon chip.
const semuaKategori = [
  KategoriInfo('makan', 'Makan', Color(0xFF2563EB), Color(0xFF6D9BFF),
      Color(0xFF1D55F0), Icons.restaurant, false),
  KategoriInfo('transport', 'Transport', Color(0xFFF85D25),
      Color(0xFFFF8B5E), Color(0xFFF4481A), Icons.directions_car, false),
  KategoriInfo('kos', 'Kos', Color(0xFF6A63E6), Color(0xFF8F8BFF),
      Color(0xFF4B3FD6), Icons.home, false),
  KategoriInfo('kuliah', 'Kuliah', Color(0xFF1DB3A6), Color(0xFF45D7CD),
      Color(0xFF0F9F98), Icons.book, false),
  KategoriInfo('nongkrong', 'Nongkrong', Color(0xFFF04A3C),
      Color(0xFFFF7D74), Color(0xFFE62B1E), Icons.local_cafe, false),
  KategoriInfo('langganan', 'Langganan', Color(0xFF7C8DA6),
      Color(0xFFA3A7B4), Color(0xFF6B6F7E), Icons.play_circle_outline, false),
  KategoriInfo('kiriman', 'Kiriman', Color(0xFF22B573), Color(0xFF53D98B),
      Color(0xFF14A05A), Icons.download, true),
  KategoriInfo('beasiswa', 'Beasiswa', Color(0xFFF5A623), Color(0xFFFFC64A),
      Color(0xFFF59300), Icons.school, true),
  KategoriInfo('kerja', 'Kerja', Color(0xFF39466B), Color(0xFF5B6687),
      Color(0xFF1C2540), Icons.work, true),
  KategoriInfo('lain-lain', 'Lain-lain', Color(0xFF8A8F9C),
      Color(0xFFB4B9C4), Color(0xFF7E8494), Icons.more_horiz, false),
];

final keluarKategori =
    semuaKategori.where((e) => !e.isMasuk).toList(growable: false);

final masukKategori = [
  ...semuaKategori.where((e) => e.isMasuk),
  semuaKategori.firstWhere((e) => e.value == 'lain-lain'),
];

KategoriInfo kategoriOf(String value) => semuaKategori.firstWhere(
      (e) => e.value == value,
      orElse: () => semuaKategori.last,
    );

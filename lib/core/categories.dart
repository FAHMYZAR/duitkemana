import 'package:flutter/material.dart';

class KategoriInfo {
  final String value;
  final String label;
  final Color color;
  final IconData icon;
  final bool isMasuk;

  const KategoriInfo(
    this.value,
    this.label,
    this.color,
    this.icon,
    this.isMasuk,
  );
}

/// Warna ubin menyusul gradasi `.ubin` Kedai-Fahmyzzx:
/// biru, jingga, nila, toska, merah, abu, hijau, malam
/// (nilai di bawah adalah titik tengah tiap gradasi).
const semuaKategori = [
  KategoriInfo('makan', 'Makan', Color(0xFF2563EB), Icons.restaurant, false),
  KategoriInfo(
      'transport', 'Transport', Color(0xFFF85D25), Icons.directions_car, false),
  KategoriInfo('kos', 'Kos', Color(0xFF6A63E6), Icons.home, false),
  KategoriInfo('kuliah', 'Kuliah', Color(0xFF1DB3A6), Icons.book, false),
  KategoriInfo(
      'nongkrong', 'Nongkrong', Color(0xFFF04A3C), Icons.local_cafe, false),
  KategoriInfo('langganan', 'Langganan', Color(0xFF7C8DA6),
      Icons.play_circle_outline, false),
  KategoriInfo('kiriman', 'Kiriman', Color(0xFF22B573), Icons.download, true),
  KategoriInfo('beasiswa', 'Beasiswa', Color(0xFF0F9F98), Icons.school, true),
  KategoriInfo('kerja', 'Kerja', Color(0xFF39466B), Icons.work, true),
  KategoriInfo(
      'lain-lain', 'Lain-lain', Color(0xFF8A8F9C), Icons.more_horiz, false),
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

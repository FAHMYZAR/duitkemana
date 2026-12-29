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

const semuaKategori = [
  KategoriInfo('makan', 'Makan', Color(0xFF1E88E5), Icons.restaurant, false),
  KategoriInfo(
      'transport', 'Transport', Color(0xFFFF9800), Icons.directions_car, false),
  KategoriInfo('kos', 'Kos', Color(0xFF7C4DFF), Icons.home, false),
  KategoriInfo('kuliah', 'Kuliah', Color(0xFF009688), Icons.book, false),
  KategoriInfo(
      'nongkrong', 'Nongkrong', Color(0xFFEC407A), Icons.local_cafe, false),
  KategoriInfo('langganan', 'Langganan', Color(0xFF607D8B),
      Icons.play_circle_outline, false),
  KategoriInfo('kiriman', 'Kiriman', Color(0xFF0E9F6E), Icons.download, true),
  KategoriInfo('beasiswa', 'Beasiswa', Color(0xFF00897B), Icons.school, true),
  KategoriInfo('kerja', 'Kerja', Color(0xFF1565C0), Icons.work, true),
  KategoriInfo(
      'lain-lain', 'Lain-lain', Color(0xFF9AA0A6), Icons.more_horiz, false),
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

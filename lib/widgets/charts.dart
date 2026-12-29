import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/categories.dart';
import '../models/ringkasan.dart';

/// Mini donut per kategori untuk Beranda: ring berwarna + ikon di tengah.
class MiniDonut extends StatelessWidget {
  final KategoriInfo info;
  final double fraction; // 0..1
  const MiniDonut({super.key, required this.info, required this.fraction});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 62,
      height: 62,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 62,
            height: 62,
            child: CircularProgressIndicator(
              value: fraction.clamp(0, 1),
              strokeWidth: 7,
              backgroundColor: info.color.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation(info.color),
            ),
          ),
          Icon(info.icon, size: 24, color: info.color),
        ],
      ),
    );
  }
}

/// Pie chart kategori (Laporan) digambar manual, tanpa library chart.
class PieKategori extends StatelessWidget {
  final List<KategoriTotal> data;
  final double size;
  const PieKategori({super.key, required this.data, this.size = 150});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _PiePainter(data)),
      );
}

class _PiePainter extends CustomPainter {
  final List<KategoriTotal> data;
  _PiePainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    final total = data.fold<int>(0, (s, e) => s + e.total);
    if (total <= 0) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.fill
          ..color = const Color(0xFFE4E9F0),
      );
      return;
    }
    var start = -math.pi / 2;
    for (final d in data) {
      final sweep = d.total / total * 2 * math.pi;
      final paint = Paint()
        ..style = PaintingStyle.fill
        ..color = kategoriOf(d.kategori).color;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        true,
        paint,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_PiePainter old) => old.data != data;
}

import 'package:flutter/material.dart';

/// Latar langit malam dari `.langit.malam` Kedai-Fahmyzzx:
/// gradasi #070f29 → #16285a (60%) → #28438f, bulan `#f3f6ff` dengan
/// glow biru lembut, awan opacity 0.16, dan bintang-bintang kecil.
/// Dipakai di layar login/daftar (`.akun-*` di referensi).
class LangitMalam extends StatelessWidget {
  const LangitMalam({super.key});

  Widget _bintang(double s, double a) => Container(
        width: s,
        height: s,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: a),
        ),
      );

  Widget _awan(double w) {
    final c = Colors.white;
    return SizedBox(
      width: w,
      height: w * 0.45,
      child: Opacity(opacity: 0.16, child: Stack(
        children: [
          Positioned(
            left: w * 0.18,
            top: 0,
            child: Container(
              width: w * 0.42,
              height: w * 0.42,
              decoration: BoxDecoration(shape: BoxShape.circle, color: c),
            ),
          ),
          Positioned(
            right: w * 0.16,
            top: w * 0.08,
            child: Container(
              width: w * 0.32,
              height: w * 0.32,
              decoration: BoxDecoration(shape: BoxShape.circle, color: c),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: w * 0.3,
              decoration: BoxDecoration(
                color: c,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF070F29),
                  Color(0xFF16285A),
                  Color(0xFF28438F),
                ],
                stops: [0, 0.6, 1],
              ),
            ),
          ),
          Positioned(left: 36, top: 92, child: _bintang(3, 0.85)),
          Positioned(left: 92, top: 150, child: _bintang(2.5, 0.6)),
          Positioned(left: 150, top: 70, child: _bintang(2, 0.7)),
          Positioned(left: 300, top: 190, child: _bintang(3, 0.55)),
          Positioned(left: 60, top: 230, child: _bintang(2, 0.5)),
          Positioned(left: 210, top: 120, child: _bintang(2.5, 0.65)),
          // Bulan sabit: lingkaran terang + bayangan offset di atasnya.
          Positioned(
            top: 58,
            right: 34,
            child: Stack(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFF3F6FF),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x66B8C9FF),
                        blurRadius: 60,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(left: -30, top: 120, child: _awan(150)),
          Positioned(left: 170, top: 64, child: _awan(96)),
          Positioned(left: 90, top: 190, child: _awan(116)),
        ],
      ),
    );
  }
}

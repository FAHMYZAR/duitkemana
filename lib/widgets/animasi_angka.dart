import 'package:flutter/material.dart';
import '../core/format.dart';
import '../core/theme.dart';

/// Angka yang beranimasi halus dari nilai lama ke nilai baru
/// (saldo setelah transaksi tersimpan tidak meloncat).
class AngkaBeranimasi extends StatelessWidget {
  final int nilai;
  final TextStyle? style;
  const AngkaBeranimasi({super.key, required this.nilai, this.style});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: nilai, end: nilai),
      duration: const Duration(milliseconds: 550),
      curve: AppMotion.pegas,
      builder: (context, v, _) =>
          Text(formatRupiah(v), style: style),
    );
  }
}

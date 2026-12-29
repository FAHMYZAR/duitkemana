import 'package:flutter/material.dart';
import '../core/categories.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../models/transaksi.dart';

String angkaSaja(int n) => formatRupiah(n).replaceFirst('Rp ', '');

class KartuTransaksi extends StatelessWidget {
  final Transaksi transaksi;
  final VoidCallback? onTap;
  const KartuTransaksi({super.key, required this.transaksi, this.onTap});

  @override
  Widget build(BuildContext context) {
    final kat = kategoriOf(transaksi.kategori);
    final judul = transaksi.catatan.trim().isNotEmpty
        ? transaksi.catatan.trim()
        : kat.label;
    final masuk = transaksi.isMasuk;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 2),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: kat.color,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(kat.icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatTanggal(transaksi.tanggal),
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.textGrey),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${masuk ? '+' : '-'} ${angkaSaja(transaksi.nominal)}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: masuk ? AppColors.income : AppColors.expense,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

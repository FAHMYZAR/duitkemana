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
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [kat.gradA, kat.gradB],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: kat.gradB.withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Kilau atas khas .ubin (inset highlight).
                  Positioned(
                    top: 0,
                    left: 6,
                    right: 6,
                    height: 16,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.38),
                            Colors.white.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Icon(kat.icon, color: Colors.white, size: 24),
                ],
              ),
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
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: context.t.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatTanggal(transaksi.tanggal),
                    style: TextStyle(
                        fontSize: 13, color: context.t.textGrey),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8),
            Text(
              '${masuk ? '+' : '-'} ${angkaSaja(transaksi.nominal)}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: masuk ? context.t.income : context.t.expense,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

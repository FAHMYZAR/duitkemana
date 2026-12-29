import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'app_icon.dart';

/// Nav bawah melayang gaya `.menu-bawah` Kedai-Fahmyzzx.html:
/// pill kaca (blur 22) yang mengambang 16px dari tepi, indikator biru
/// muda meluncur 500ms kurva lenting ke tab aktif.
/// Slot: 0 Beranda, 1 Laporan, 2 tombol tambah, 3 Profil.
/// current 2 = halaman Transaksi (tidak ada indikator aktif).
class AppBottomNav extends StatelessWidget {
  final int current;
  final ValueChanged<int> onTapTab;
  final VoidCallback onAdd;
  const AppBottomNav({
    super.key,
    required this.current,
    required this.onTapTab,
    required this.onAdd,
  });

  Widget _tab(String svg, String label, int index) {
    final aktif = current == index;
    final warna = aktif ? AppColors.biruTeks : AppColors.textGrey;
    return Expanded(
      child: InkWell(
        onTap: () => onTapTab(index),
        borderRadius: BorderRadius.circular(99),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppIcon(name: svg, size: 22, color: warna),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.11,
                    color: warna)),
          ],
        ),
      ),
    );
  }

  Widget _tambah() {
    return Expanded(
      child: Center(
        child: Material(
          color: AppColors.primary,
          shape: const CircleBorder(),
          elevation: 2,
          shadowColor: AppColors.primary.withValues(alpha: 0.35),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onAdd,
            child: const SizedBox(
              width: 48,
              height: 48,
              child: AppIcon(name: 'i-add', size: 24, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bawah = MediaQuery.of(context).padding.bottom;
    final slotAktif = current == 2 ? -1 : current;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 6, 16, 12 + bawah * 0.6),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(99),
          boxShadow: AppColors.kacaBayang,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
            child: Container(
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.kaca,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: AppColors.kacaTepi, width: 0.75),
              ),
              child: LayoutBuilder(
                builder: (context, cons) {
                  final slotW = (cons.maxWidth - 8) / 4;
                  return Stack(
                    children: [
                      AnimatedPositioned(
                        left: slotAktif < 0 ? 4 : 4 + slotAktif * slotW,
                        top: 4,
                        bottom: 4,
                        width: slotW,
                        duration: const Duration(milliseconds: 500),
                        curve: AppMotion.lenting,
                        child: AnimatedOpacity(
                          opacity: slotAktif < 0 ? 0 : 1,
                          duration: const Duration(milliseconds: 200),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.biruMuda,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          _tab('f-home', 'Beranda', 0),
                          _tab('f-chart', 'Laporan', 1),
                          _tambah(),
                          _tab('f-user', 'Profil', 3),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

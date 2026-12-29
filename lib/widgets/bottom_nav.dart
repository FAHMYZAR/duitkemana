import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Nav bawah: Beranda, Laporan, tombol + di tengah, Profil.
/// Tab aktif dianimasikan: pil biru muda muncul halus di belakang ikon,
/// ikon sedikit membesar, label berubah warna. Animasi 240ms easeOutCubic.
/// current: 0=beranda, 1=laporan, 2=transaksi (tidak ada tab aktif), 3=profil.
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

  Widget _tab(IconData icon, String label, int index) {
    final aktif = current == index;
    final warna = aktif ? AppColors.primary : AppColors.textGrey;
    return Expanded(
      child: InkWell(
        onTap: () => onTapTab(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              width: 54,
              height: 31,
              decoration: BoxDecoration(
                color: aktif
                    ? AppColors.primary.withValues(alpha: 0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: AnimatedScale(
                  scale: aktif ? 1.1 : 1.0,
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  child: Icon(icon, size: 25, color: warna),
                ),
              ),
            ),
            const SizedBox(height: 3),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              style: TextStyle(
                fontSize: 11,
                fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
                color: warna,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              _tab(Icons.home_outlined, 'Beranda', 0),
              _tab(Icons.pie_chart_outline, 'Laporan', 1),
              Expanded(
                child: Center(
                  child: Material(
                    color: AppColors.primary,
                    shape: const CircleBorder(),
                    elevation: 2,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onAdd,
                      child: const SizedBox(
                        width: 52,
                        height: 52,
                        child: Icon(Icons.add, color: Colors.white, size: 30),
                      ),
                    ),
                  ),
                ),
              ),
              _tab(Icons.person_outline, 'Profil', 3),
            ],
          ),
        ),
      ),
    );
  }
}

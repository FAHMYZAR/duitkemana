import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'app_icon.dart';

/// Nav bawah melayang 5 slot gaya `.menu-bawah` Kedai-Fahmyzzx:
/// Beranda | Transaksi | Tambah | Laporan | Profil.
/// PageView hanya punya 4 halaman (0..3); tombol tambah adalah aksi
/// membuka sheet, bukan halaman. Indikator posisinya mengikuti
/// `PageController.page` secara real-time (mengikuti jari saat swipe,
/// ikut kembali saat swipe dibatalkan).
class AppBottomNav extends StatelessWidget {
  final PageController controller;
  final int currentPage;
  final ValueChanged<int> onTapPage;
  final VoidCallback onAdd;
  const AppBottomNav({
    super.key,
    required this.controller,
    required this.currentPage,
    required this.onTapPage,
    required this.onAdd,
  });

  // page index -> slot index (slot 2 adalah tombol tambah)
  static double _slotUntukPage(double page) {
    if (page <= 1) return page;
    if (page <= 2) return 1 + (page - 1) * 2;
    return 3 + (page - 2);
  }

  Widget _tab(AppTokens t, String label, Widget Function(Color) ikonAktif,
      Widget Function(Color) ikonTidakAktif, double pageFloat, int page) {
    final activity = (1 - (pageFloat - page).abs()).clamp(0.0, 1.0);
    final warna = Color.lerp(t.textGrey, t.biruTeks, activity)!;
    final terisi = activity > 0.5;
    return Expanded(
      child: InkWell(
        onTap: () => onTapPage(page),
        borderRadius: BorderRadius.circular(99),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: ScaleTransition(scale: anim, child: child),
              ),
              child: KeyedSubtree(
                  key: ValueKey(terisi),
                  child: terisi ? ikonAktif(warna) : ikonTidakAktif(warna)),
            ),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: activity > 0.5
                        ? FontWeight.w600
                        : FontWeight.w500,
                    letterSpacing: -0.11,
                    color: warna)),
          ],
        ),
      ),
    );
  }

  Widget _tambah(AppTokens t) {
    return Expanded(
      child: Center(
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onAdd,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [t.primary, t.primaryDark],
              ),
              boxShadow: [
                BoxShadow(
                  color: t.primary.withValues(alpha: 0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Center(
              child: AppIcon(name: 'i-add', size: 26, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bawah = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 6, 16, 12 + bawah * 0.6),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(99),
          boxShadow: context.t.kacaBayang,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
            child: Container(
              height: 64,
              decoration: BoxDecoration(
                color: context.t.kaca,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: context.t.kacaTepi, width: 0.75),
              ),
              child: LayoutBuilder(
                builder: (context, cons) {
                  final slotW = (cons.maxWidth - 8) / 5;
                  return AnimatedBuilder(
                    animation: controller,
                    builder: (context, _) {
                      final pageFloat = controller.hasClients
                          ? (controller.page ?? currentPage.toDouble())
                          : currentPage.toDouble();
                      final slot = _slotUntukPage(pageFloat).clamp(0.0, 4.0);
                      return Stack(
                        children: [
                          Positioned(
                            left: 4 + slot * slotW,
                            top: 4,
                            bottom: 4,
                            width: slotW,
                            child: Container(
                              decoration: BoxDecoration(
                                color: context.t.biruMuda,
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              _tab(context.t, 'Beranda',
                                  (c) => AppIcon(name: 'f-home', size: 23, color: c),
                                  (c) => Icon(Icons.home_outlined, size: 23, color: c),
                                  pageFloat, 0),
                              _tab(context.t, 'Transaksi',
                                  (c) => AppIcon(name: 'f-struk', size: 23, color: c),
                                  (c) => AppIcon(name: 'i-list', size: 23, color: c),
                                  pageFloat, 1),
                              _tambah(context.t),
                              _tab(context.t, 'Laporan',
                                  (c) => AppIcon(name: 'f-chart', size: 23, color: c),
                                  (c) => AppIcon(name: 'i-chart', size: 23, color: c),
                                  pageFloat, 2),
                              _tab(context.t, 'Profil',
                                  (c) => AppIcon(name: 'f-user', size: 23, color: c),
                                  (c) => AppIcon(name: 'i-user', size: 23, color: c),
                                  pageFloat, 3),
                            ],
                          ),
                        ],
                      );
                    },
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

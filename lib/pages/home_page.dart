import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../models/transaksi.dart';
import 'beranda_page.dart';
import 'form_page.dart';
import 'laporan_page.dart';
import 'profil_page.dart';
import 'transaksi_page.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/app_icon.dart';

/// Shell utama dengan PageView 4 halaman:
/// 0 Beranda, 1 Transaksi, 2 Laporan, 3 Profil.
/// Tombol tambah di nav bawah membuka form sebagai modal bottom sheet
/// (halaman di belakang sedikit mengecil, interaksi di belakangnya
/// tertutup modal). Indeks halaman selalu sama dengan posisi tab-nya.
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;
  DateTime _trxBulan = DateTime.now();
  int _trxSeq = 0;
  final ValueNotifier<int> _tick = ValueNotifier<int>(0);
  final ValueNotifier<int> _scrollTop = ValueNotifier<int>(0);
  final PageController _controller = PageController();
  bool _sheetTerbuka = false;

  @override
  void dispose() {
    _tick.dispose();
    _scrollTop.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _pindahTab(int i) {
    if (i == _index) {
      _scrollTop.value++;
      return;
    }
    HapticFeedback.selectionClick();
    final dari = _index;
    setState(() => _index = i);
    final jarak = (i - dari).abs();
    if (jarak > 1) {
      // Lompat ke halaman tepat sebelum tujuan, lalu animasikan satu
      // halaman: transisi langsung tanpa melintasi semua halaman tengah.
      final sebelum = i - (i > dari ? 1 : -1);
      _controller.jumpToPage(sebelum);
    }
    _controller.animateToPage(
      i,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _openForm(Transaksi? tx) async {
    setState(() => _sheetTerbuka = true);
    final saved = await tampilkanFormSheet(context, transaksi: tx);
    if (!mounted) return;
    setState(() => _sheetTerbuka = false);
    if (saved == true) {
      _tick.value++;
      HapticFeedback.lightImpact();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            backgroundColor: context.t.textDark,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(99)),
            duration: const Duration(seconds: 2),
            content: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppIcon(name: 'f-check', size: 18, color: Colors.white),
                SizedBox(width: 8),
                Text('Transaksi tersimpan'),
              ],
            ),
          ),
        );
    }
  }

  void _keTransaksi(DateTime bulan) {
    setState(() {
      _trxBulan = DateTime(bulan.year, bulan.month);
      _trxSeq++;
    });
    _pindahTab(1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedScale(
        scale: _sheetTerbuka ? 0.925 : 1.0,
        duration: const Duration(milliseconds: 500),
        curve: AppMotion.pegas,
        alignment: Alignment.center,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_sheetTerbuka ? 32 : 0),
          child: PageView(
            controller: _controller,
            allowImplicitScrolling: true,
            onPageChanged: (i) {
              if (i != _index) setState(() => _index = i);
            },
            children: [
              _TetapHidup(
                child: BerandaPage(
                  refreshTick: _tick,
                  scrollTopTick: _scrollTop,
                  onSeeAll: () => _keTransaksi(DateTime.now()),
                  onOpenProfil: () => _pindahTab(3),
                  onOpenForm: _openForm,
                ),
              ),
              _TetapHidup(
                child: TransaksiPage(
                  key: ValueKey('trx-${bulanParam(_trxBulan)}-$_trxSeq'),
                  refreshTick: _tick,
                  scrollTopTick: _scrollTop,
                  initialBulan: _trxBulan,
                  onOpenForm: _openForm,
                ),
              ),
              _TetapHidup(
                child: LaporanPage(
                  refreshTick: _tick,
                  scrollTopTick: _scrollTop,
                  onSeeAll: _keTransaksi,
                  onOpenForm: _openForm,
                ),
              ),
              _TetapHidup(
                child:
                    ProfilPage(refreshTick: _tick, scrollTopTick: _scrollTop),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        controller: _controller,
        currentPage: _index,
        onTapPage: _pindahTab,
        onAdd: () => _openForm(null),
      ),
    );
  }
}

/// Menjaga state halaman tetap hidup di dalam PageView agar tidak dimuat
/// ulang (spinner muncul lagi) setiap kali user berpindah layar.
class _TetapHidup extends StatefulWidget {
  final Widget child;
  const _TetapHidup({required this.child});
  @override
  State<_TetapHidup> createState() => _TetapHidupState();
}

class _TetapHidupState extends State<_TetapHidup>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

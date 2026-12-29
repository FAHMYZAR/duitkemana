import 'package:flutter/material.dart';
import '../core/format.dart';
import '../models/transaksi.dart';
import 'beranda_page.dart';
import 'form_page.dart';
import 'laporan_page.dart';
import 'profil_page.dart';
import 'transaksi_page.dart';
import '../widgets/bottom_nav.dart';

/// Shell utama. PageView: Beranda, Laporan, Transaksi, Profil bisa digeser
/// kiri/kanan; ketuk nav bawah menganimasikan halaman yang sama.
/// Form tambah/edit dibuka di dalam shell (naik dari bawah) sehingga
/// bottom bar tetap terlihat selama form terbuka.
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;
  DateTime _trxBulan = DateTime.now();
  final ValueNotifier<int> _tick = ValueNotifier<int>(0);
  final PageController _controller = PageController();

  bool _showForm = false;
  Transaksi? _formTx;
  int _formSeq = 0;

  @override
  void dispose() {
    _tick.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _pindahTab(int i) {
    final jarak = (i - _index).abs();
    _controller.animateToPage(
      i,
      // Makin jauh pindahannya, makin lama animasinya agar tetap halus.
      duration: Duration(milliseconds: 260 + jarak * 110),
      curve: Curves.easeInOutCubic,
    );
  }

  void _openForm(Transaksi? tx) {
    setState(() {
      _formTx = tx;
      _showForm = true;
      _formSeq++;
    });
  }

  void _formSelesai(bool saved) {
    setState(() => _showForm = false);
    if (saved) _tick.value++;
  }

  void _keTransaksi(DateTime bulan) {
    setState(() {
      _trxBulan = DateTime(bulan.year, bulan.month);
    });
    _pindahTab(2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _controller,
            allowImplicitScrolling: true,
            onPageChanged: (i) => setState(() => _index = i),
            children: [
              _TetapHidup(
                child: BerandaPage(
                  refreshTick: _tick,
                  onSeeAll: () => _keTransaksi(DateTime.now()),
                  onOpenProfil: () => _pindahTab(3),
                  onOpenForm: _openForm,
                ),
              ),
              _TetapHidup(
                child: LaporanPage(
                  refreshTick: _tick,
                  onSeeAll: _keTransaksi,
                  onOpenForm: _openForm,
                ),
              ),
              _TetapHidup(
                child: TransaksiPage(
                  key: ValueKey(bulanParam(_trxBulan)),
                  refreshTick: _tick,
                  initialBulan: _trxBulan,
                  onOpenForm: _openForm,
                ),
              ),
              _TetapHidup(child: ProfilPage(refreshTick: _tick)),
            ],
          ),
          if (_showForm)
            TweenAnimationBuilder<double>(
              key: ValueKey(_formSeq),
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              builder: (context, v, child) => Transform.translate(
                offset: Offset(0, (1 - v) * MediaQuery.sizeOf(context).height),
                child: child,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 18,
                      offset: Offset(0, -6),
                    ),
                  ],
                ),
                child: FormTransaksiPage(
                  transaksi: _formTx,
                  onDone: _formSelesai,
                  onCancel: () => setState(() => _showForm = false),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        current: _index,
        onTapTab: _pindahTab,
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

import 'package:flutter/material.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../models/ringkasan.dart';
import '../models/transaksi.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/auth_guard.dart';
import '../services/auth_service.dart';
import '../widgets/animasi_angka.dart';
import '../widgets/kartu_transaksi.dart';
import '../widgets/state_view.dart';

class BerandaPage extends StatefulWidget {
  final ValueNotifier<int> refreshTick;
  final ValueNotifier<int> scrollTopTick;
  final VoidCallback onSeeAll;
  final VoidCallback onOpenProfil;
  final ValueChanged<Transaksi?> onOpenForm;
  const BerandaPage({
    super.key,
    required this.refreshTick,
    required this.scrollTopTick,
    required this.onSeeAll,
    required this.onOpenProfil,
    required this.onOpenForm,
  });
  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  User? _user;
  Ringkasan? _ringkasan;
  List<Transaksi> _terakhir = const [];
  String? _error;
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    widget.refreshTick.addListener(_muat);
    widget.scrollTopTick.addListener(_keAtas);
    _muat();
  }

  @override
  void dispose() {
    widget.refreshTick.removeListener(_muat);
    widget.scrollTopTick.removeListener(_keAtas);
    _scroll.dispose();
    super.dispose();
  }

  void _keAtas() {
    if (_scroll.hasClients) {
      _scroll.animateTo(0,
          duration: const Duration(milliseconds: 300), curve: AppMotion.pegas);
    }
  }

  Future<void> _muat() async {
    try {
      final api = ApiService();
      final userFut =
          _user == null ? AuthService(api).me() : Future.value(_user!);
      final results = await Future.wait([
        userFut,
        api.getRingkasan(bulanParam(DateTime.now())),
        api.getTransaksi(),
      ]);
      if (!mounted) return;
      setState(() {
        _user = results[0] as User;
        _ringkasan = results[1] as Ringkasan;
        _terakhir = (results[2] as List<Transaksi>).take(5).toList();
        _error = null;
      });
    } catch (e) {
      if (mounted && await tanganiErrorApi(context, e)) return;
      if (mounted) setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _ringkasan;
    if (r == null) {
      if (_error != null) return ErrorView(message: _error!, onRetry: _muat);
      return LoadingView();
    }
    final user = _user!;
    return RefreshIndicator(
      color: context.t.primary,
      onRefresh: _muat,
      child: ListView(
        controller: _scroll,
        padding: EdgeInsets.zero,
        children: [
          _header(context, user, r),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Transaksi Terakhir',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: context.t.textDark)),
                    const Spacer(),
                    InkWell(
                      onTap: widget.onSeeAll,
                      child: Text('Lihat semua',
                          style: TextStyle(
                              fontSize: 14, color: context.t.textGrey)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (_terakhir.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                        'Belum ada transaksi. Ketuk + untuk catat transaksi pertamamu.',
                        style: TextStyle(color: context.t.textGrey)),
                  )
                else
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [context.t.surface, context.t.tekan],
        ),
                      borderRadius: BorderRadius.circular(26),
                    ),
                    clipBehavior: Clip.antiAlias,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 6),
                    child: Column(
                      children: [
                        for (final tx in _terakhir)
                          KartuTransaksi(
                              transaksi: tx,
                              onTap: () => widget.onOpenForm(tx)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuTotal(String label, int nominal, Color warna, IconData ikon) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        // Gradasi lawanan header biru: putih ke biru-muda dengan efek
        // timbul (bayangan jatuh #0b1c4a, kilau atas, bayang bawah).
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFE4ECFF)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.65)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x240B1C4A),
            blurRadius: 18,
            offset: Offset(0, 9),
          ),
          BoxShadow(
            color: Color(0x290B1C4A),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 22,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.55),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 14,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    const Color(0x140B1C4A),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(label,
                        style: const TextStyle(
                            fontSize: 13, color: Color(0xFF5C5D66))),
                    const Spacer(),
                    Icon(ikon, size: 18, color: warna),
                  ],
                ),
                const SizedBox(height: 8),
                AngkaBeranimasi(
                    nilai: nominal,
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: warna)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _orb(double size, double alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              Colors.white.withValues(alpha: alpha),
              Colors.white.withValues(alpha: 0),
            ],
          ),
        ),
      );

  Widget _header(BuildContext context, User user, Ringkasan r) {
    final namaDepan = user.nama.trim().split(' ').first;
    final inisial = user.nama.trim().isEmpty
        ? '?'
        : user.nama.trim()[0].toUpperCase();
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [context.t.primary, context.t.primaryDark],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 20, 20, 20),
      child: Stack(
        children: [
          Positioned(top: -70, right: -50, child: _orb(180, 0.14)),
          Positioned(bottom: -80, left: -40, child: _orb(150, 0.08)),
          Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hi, $namaDepan',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    const Text('Uang kamu tersisa',
                        style: TextStyle(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 2),
                    AngkaBeranimasi(
                        nilai: r.saldoTotal,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              InkWell(
                onTap: widget.onOpenProfil,
                borderRadius: BorderRadius.circular(30),
                child: CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white,
                  child: Text(inisial,
                      style: TextStyle(
                          color: context.t.primary,
                          fontSize: 22,
                          fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
          SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                  child: _kartuTotal('Pemasukan', r.totalMasuk,
                      const Color(0xFF0B6B3A), Icons.north_east)),
              SizedBox(width: 12),
              Expanded(
                  child: _kartuTotal('Pengeluaran', r.totalKeluar,
                      const Color(0xFFC4190F), Icons.south_east)),
            ],
          ),
          const SizedBox(height: 14),
          Text(bulanLabel(DateTime.now()),
              style: const TextStyle(color: Colors.white70, fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }
}

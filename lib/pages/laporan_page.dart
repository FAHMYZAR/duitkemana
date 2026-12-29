import 'package:flutter/material.dart';
import '../core/categories.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../models/ringkasan.dart';
import '../models/transaksi.dart';
import '../services/api_service.dart';
import '../services/auth_guard.dart';
import '../widgets/bulan_picker.dart';
import '../widgets/charts.dart';
import '../widgets/kartu_transaksi.dart';
import '../widgets/state_view.dart';

class LaporanPage extends StatefulWidget {
  final ValueNotifier<int> refreshTick;
  final ValueNotifier<int> scrollTopTick;
  final ValueChanged<DateTime> onSeeAll;
  final ValueChanged<Transaksi?> onOpenForm;
  const LaporanPage({
    super.key,
    required this.refreshTick,
    required this.scrollTopTick,
    required this.onSeeAll,
    required this.onOpenForm,
  });
  @override
  State<LaporanPage> createState() => _LaporanPageState();
}

class _LaporanPageState extends State<LaporanPage> {
  DateTime _bulan = DateTime(DateTime.now().year, DateTime.now().month);
  bool _pengeluaran = true;
  Ringkasan? _ringkasan;
  List<Transaksi> _semuaTx = const [];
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
      final r = await api.getRingkasan(bulanParam(_bulan));
      final tx = await api.getTransaksi(bulan: bulanParam(_bulan));
      if (!mounted) return;
      setState(() {
        _ringkasan = r;
        _semuaTx = tx;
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
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(32),
              bottomRight: Radius.circular(32),
            ),
          ),
          padding: EdgeInsets.fromLTRB(
              20, MediaQuery.of(context).padding.top + 20, 20, 22),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned(top: -60, right: -40, child: _orb(160, 0.12)),
              Positioned(bottom: -70, left: -30, child: _orb(130, 0.07)),
              Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Laporan Keuangan',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    _segmen('Pengeluaran', _pengeluaran,
                        () => setState(() => _pengeluaran = true)),
                    _segmen('Pemasukan', !_pengeluaran,
                        () => setState(() => _pengeluaran = false)),
                  ],
                ),
              ),
            ],
          ),
            ],
          ),
        ),
        Expanded(
          child: r == null
              ? (_error != null
                  ? ErrorView(message: _error!, onRetry: _muat)
                  : const LoadingView())
              : _isi(r),
        ),
      ],
    );
  }

  Widget _isi(Ringkasan r) {
    final data = _pengeluaran
        ? r.pengeluaranPerKategori
        : r.pemasukanPerKategori;
    final urut = [...data]..sort((a, b) => b.total.compareTo(a.total));
    final ditampilkan = _semuaTx
        .where((t) => _pengeluaran ? !t.isMasuk : t.isMasuk)
        .toList();
    final terboros = _pengeluaran &&
        r.kategoriTerboros != null &&
        r.kategoriTerboros!.isNotEmpty;
    return RefreshIndicator(
      color: context.t.primary,
      onRefresh: _muat,
      child: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (urut.isEmpty)
                    Column(
                      children: [
                        SizedBox(height: 24),
                        Center(child: PieKategori(data: [], warnaKosong: context.t.tekan)),
                        SizedBox(height: 12),
                        Center(
                          child: Text('Belum ada data',
                              style: TextStyle(color: context.t.textGrey)),
                        ),
                        SizedBox(height: 24),
                      ],
                    )
                  else
                    LayoutBuilder(
                      builder: (context, cons) {
                        final pieSize =
                            (cons.maxWidth * 0.42).clamp(120.0, 160.0);
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PieKategori(data: urut, size: pieSize),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (final k in urut) ...[
                                    Row(
                                      children: [
                                        Container(
                                          width: 12,
                                          height: 12,
                                          decoration: BoxDecoration(
                                            color:
                                                kategoriOf(k.kategori).color,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                              kategoriOf(k.kategori).label,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700,
                                                  color: context.t.textDark)),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(formatSingkat(k.total),
                                            style: TextStyle(
                                                fontSize: 14,
                                                color: context.t.textGrey)),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  if (terboros) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Kategori terboros: ${kategoriOf(r.kategoriTerboros!).label}',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: context.t.expense),
                    ),
                  ],
                  const SizedBox(height: 22),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: BulanPickerButton(
                      value: _bulan,
                      onChanged: (d) {
                        _bulan = DateTime(d.year, d.month);
                        setState(() {
                          _ringkasan = null;
                          _semuaTx = const [];
                          _error = null;
                        });
                        _muat();
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Text('Transaksi',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: context.t.textDark)),
                      const Spacer(),
                      InkWell(
                        onTap: () => widget.onSeeAll(_bulan),
                        child: Text('Lihat semua',
                            style: TextStyle(
                                fontSize: 14, color: context.t.textGrey)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
          if (ditampilkan.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('Belum ada transaksi bulan ini.',
                    style: TextStyle(color: context.t.textGrey)),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverList.builder(
                itemCount: ditampilkan.length,
                itemBuilder: (context, i) {
                  final t = ditampilkan[i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [context.t.surface, context.t.tekan],
        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      clipBehavior: Clip.antiAlias,
                      padding:
                          const EdgeInsets.symmetric(horizontal: 16),
                      child: KartuTransaksi(
                          transaksi: t,
                          onTap: () => widget.onOpenForm(t)),
                    ),
                  );
                },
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

  Widget _segmen(String label, bool aktif, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: aktif ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: aktif
                ? [
                    const BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(label,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: aktif ? context.t.primary : Colors.white70)),
        ),
      ),
    );
  }
}

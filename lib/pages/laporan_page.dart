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
  final ValueChanged<DateTime> onSeeAll;
  final ValueChanged<Transaksi?> onOpenForm;
  const LaporanPage({
    super.key,
    required this.refreshTick,
    required this.onSeeAll,
    required this.onOpenForm,
  });
  @override
  State<LaporanPage> createState() => _LaporanPageState();
}

class _LaporanPageState extends State<LaporanPage> {
  DateTime _bulan = DateTime(DateTime.now().year, DateTime.now().month);
  bool _pengeluaran = true;
  late Future<(Ringkasan, List<Transaksi>)> _future;

  @override
  void initState() {
    super.initState();
    widget.refreshTick.addListener(_refresh);
    _future = _load();
  }

  @override
  void dispose() {
    widget.refreshTick.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() => _future = _load());
  }

  Future<void> _tarikRefresh() async {
    _refresh();
    try {
      await _future;
    } catch (_) {}
  }

  Future<(Ringkasan, List<Transaksi>)> _load() async {
    try {
      final api = ApiService();
      final r = await api.getRingkasan(bulanParam(_bulan));
      final tx = await api.getTransaksi(bulan: bulanParam(_bulan));
      return (r, tx);
    } catch (e) {
      if (mounted && await tanganiErrorApi(context, e)) {
        return (
          const Ringkasan(
            bulan: '',
            saldoTotal: 0,
            totalMasuk: 0,
            totalKeluar: 0,
            jumlahTransaksi: 0,
            pengeluaranPerKategori: [],
            pemasukanPerKategori: [],
            kategoriTerboros: null,
          ),
          const <Transaksi>[],
        );
      }
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: const BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(32),
              bottomRight: Radius.circular(32),
            ),
          ),
          padding: EdgeInsets.fromLTRB(
              20, MediaQuery.of(context).padding.top + 20, 20, 22),
          child: Column(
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
                    _segmen('Pemasukan', !_pengeluaran,
                        () => setState(() => _pengeluaran = false)),
                    _segmen('Pengeluaran', _pengeluaran,
                        () => setState(() => _pengeluaran = true)),
                  ],
                ),
              ),
            ],
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -16),
          child: BulanPickerButton(
            value: _bulan,
            filled: true,
            onChanged: (d) => setState(() {
              _bulan = DateTime(d.year, d.month);
              _future = _load();
            }),
          ),
        ),
        Expanded(
          child: FutureBuilder<(Ringkasan, List<Transaksi>)>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const LoadingView();
              }
              if (snap.hasError) {
                return ErrorView(
                    message: snap.error.toString(), onRetry: _refresh);
              }
              final (r, tx) = snap.data!;
              final data = _pengeluaran
                  ? r.pengeluaranPerKategori
                  : r.pemasukanPerKategori;
              final urut = [...data]..sort((a, b) => b.total.compareTo(a.total));
              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _tarikRefresh,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  children: [
                    if (urut.isEmpty)
                      const Column(
                        children: [
                          SizedBox(height: 40),
                          Center(child: PieKategori(data: [])),
                          SizedBox(height: 12),
                          Text('Belum ada data',
                              style: TextStyle(color: AppColors.textGrey)),
                          SizedBox(height: 40),
                        ],
                      )
                    else
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PieKategori(data: urut),
                          const SizedBox(width: 18),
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
                                      Text(kategoriOf(k.kategori).label,
                                          style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textDark)),
                                      const SizedBox(width: 8),
                                      Text(formatSingkat(k.total),
                                          style: const TextStyle(
                                              fontSize: 14,
                                              color: AppColors.textGrey)),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    if (_pengeluaran &&
                        r.kategoriTerboros != null &&
                        r.kategoriTerboros!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Kategori terboros: ${kategoriOf(r.kategoriTerboros!).label}',
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.expense),
                      ),
                    ],
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        const Text('Transaksi',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDark)),
                        const Spacer(),
                        InkWell(
                          onTap: () => widget.onSeeAll(_bulan),
                          child: const Text('Lihat semua',
                              style: TextStyle(
                                  fontSize: 14, color: AppColors.textGrey)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (tx.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text('Belum ada transaksi bulan ini.',
                            style: TextStyle(color: AppColors.textGrey)),
                      )
                    else
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(26),
                        ),
                        clipBehavior: Clip.antiAlias,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        child: Column(
                          children: [
                            for (final t in tx)
                              KartuTransaksi(
                                  transaksi: t,
                                  onTap: () => widget.onOpenForm(t)),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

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
          ),
          child: Text(label,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: aktif ? AppColors.primary : Colors.white70)),
        ),
      ),
    );
  }
}

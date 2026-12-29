import 'package:flutter/material.dart';
import '../core/categories.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../models/ringkasan.dart';
import '../models/transaksi.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/auth_guard.dart';
import '../services/auth_service.dart';
import '../widgets/charts.dart';
import '../widgets/kartu_transaksi.dart';
import '../widgets/state_view.dart';

class BerandaPage extends StatefulWidget {
  final ValueNotifier<int> refreshTick;
  final VoidCallback onSeeAll;
  final VoidCallback onOpenProfil;
  final ValueChanged<Transaksi?> onOpenForm;
  const BerandaPage({
    super.key,
    required this.refreshTick,
    required this.onSeeAll,
    required this.onOpenProfil,
    required this.onOpenForm,
  });
  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  late Future<(User, Ringkasan, List<Transaksi>)> _future;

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

  Future<(User, Ringkasan, List<Transaksi>)> _load() async {
    try {
      final api = ApiService();
      final results = await Future.wait([
        AuthService(api).me(),
        api.getRingkasan(bulanParam(DateTime.now())),
        api.getTransaksi(),
      ]);
      return (
        results[0] as User,
        results[1] as Ringkasan,
        results[2] as List<Transaksi>,
      );
    } catch (e) {
      if (mounted && await tanganiErrorApi(context, e)) {
        return (
          const User(id: 0, nama: '', email: ''),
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
    return FutureBuilder<(User, Ringkasan, List<Transaksi>)>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const LoadingView();
        }
        if (snap.hasError) {
          return ErrorView(
              message: snap.error.toString(), onRetry: _refresh);
        }
        final (user, ringkasan, semua) = snap.data!;
        final terakhir = semua.take(5).toList();
        final top = [...ringkasan.pengeluaranPerKategori]
          ..sort((a, b) => b.total.compareTo(a.total));
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _tarikRefresh,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _header(context, user, ringkasan),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Pengeluaran per Kategori',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark)),
                    const SizedBox(height: 14),
                    if (top.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text('Belum ada pengeluaran bulan ini.',
                            style: TextStyle(color: AppColors.textGrey)),
                      )
                    else
                      Row(
                        children: [
                          for (final k in top.take(3)) ...[
                            Expanded(child: _ubinKategori(k, ringkasan.totalKeluar)),
                            const SizedBox(width: 12),
                          ],
                        ],
                      ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        const Text('Transaksi Terakhir',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDark)),
                        const Spacer(),
                        InkWell(
                          onTap: widget.onSeeAll,
                          child: const Text('Lihat semua',
                              style: TextStyle(
                                  fontSize: 14, color: AppColors.textGrey)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (terakhir.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                            'Belum ada transaksi. Ketuk + untuk catat transaksi pertamamu.',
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
                            for (final tx in terakhir)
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
      },
    );
  }

  Widget _ubinKategori(KategoriTotal k, int totalKeluar) {
    final info = kategoriOf(k.kategori);
    final persen = totalKeluar == 0 ? 0 : (k.total / totalKeluar * 100).round();
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          MiniDonut(
              info: info,
              fraction: totalKeluar == 0 ? 0 : k.total / totalKeluar),
          const SizedBox(height: 10),
          Text('${info.label} $persen%',
              style: const TextStyle(fontSize: 13, color: AppColors.textGrey)),
        ],
      ),
    );
  }

  Widget _kartuTotal(String label, int nominal, Color warna, IconData ikon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textGrey)),
              const Spacer(),
              Icon(ikon, size: 18, color: warna),
            ],
          ),
          const SizedBox(height: 8),
          Text(formatRupiah(nominal),
              style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w800, color: warna)),
        ],
      ),
    );
  }

  Widget _header(BuildContext context, User user, Ringkasan r) {
    final namaDepan = user.nama.trim().split(' ').first;
    final inisial = user.nama.trim().isEmpty
        ? '?'
        : user.nama.trim()[0].toUpperCase();
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 20, 20, 20),
      child: Column(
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
                    Text(formatRupiah(r.saldoTotal),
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
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 22,
                          fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                  child: _kartuTotal('Pemasukan', r.totalMasuk,
                      AppColors.income, Icons.north_east)),
              const SizedBox(width: 12),
              Expanded(
                  child: _kartuTotal('Pengeluaran', r.totalKeluar,
                      AppColors.expense, Icons.south_east)),
            ],
          ),
          const SizedBox(height: 14),
          Text(bulanLabel(DateTime.now()),
              style: const TextStyle(color: Colors.white70, fontSize: 13)),
        ],
      ),
    );
  }
}

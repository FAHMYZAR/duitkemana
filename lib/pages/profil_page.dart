import 'package:flutter/material.dart';
import '../core/categories.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../models/ringkasan.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/auth_guard.dart';
import '../services/auth_service.dart';
import '../widgets/state_view.dart';
import 'login_page.dart';

class ProfilPage extends StatefulWidget {
  final ValueNotifier<int> refreshTick;
  const ProfilPage({super.key, required this.refreshTick});
  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  late Future<(User, Ringkasan)> _future;
  bool _keluarLoading = false;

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

  Future<(User, Ringkasan)> _load() async {
    try {
      final api = ApiService();
      final user = await AuthService(api).me();
      final r = await api.getRingkasan(bulanParam(DateTime.now()));
      return (user, r);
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
        );
      }
      rethrow;
    }
  }

  Future<void> _keluar() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Keluar akun?'),
        content: const Text('Kamu perlu masuk lagi untuk melihat data.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.expense),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (yakin != true || !mounted) return;
    setState(() => _keluarLoading = true);
    await AuthService().logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  Widget _baris(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Text(label,
              style: const TextStyle(fontSize: 15, color: AppColors.textGrey)),
          const Spacer(),
          Text(nilai,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<(User, Ringkasan)>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const LoadingView();
        }
        if (snap.hasError) {
          return ErrorView(message: snap.error.toString(), onRetry: _refresh);
        }
        final (user, r) = snap.data!;
        final inisial =
            user.nama.trim().isEmpty ? '?' : user.nama.trim()[0].toUpperCase();
        final terboros = (r.kategoriTerboros == null ||
                r.kategoriTerboros!.isEmpty)
            ? '-'
            : kategoriOf(r.kategoriTerboros!).label;
        return ListView(
          padding: EdgeInsets.fromLTRB(
              20, MediaQuery.of(context).padding.top + 12, 20, 24),
          children: [
            const Text('Profil',
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark)),
            const SizedBox(height: 18),
            Center(
              child: Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(
                    color: AppColors.primary, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Text(inisial,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 42,
                        fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(height: 16),
            Text(user.nama,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark)),
            const SizedBox(height: 4),
            Text(user.email,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 14, color: AppColors.textGrey)),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: AppColors.cardBlue,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Text('Saldo total',
                      style: TextStyle(
                          fontSize: 14, color: AppColors.textGrey)),
                  const SizedBox(height: 6),
                  Text(formatRupiah(r.saldoTotal),
                      style: const TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary)),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
              ),
              clipBehavior: Clip.antiAlias,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _baris(
                      'Transaksi bulan ini', '${r.jumlahTransaksi} transaksi'),
                  const Divider(color: AppColors.divider, height: 1),
                  _baris('Kategori terboros', terboros),
                ],
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: _keluarLoading ? null : _keluar,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.expense,
                side: const BorderSide(color: AppColors.expense),
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                textStyle:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              child: _keluarLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          color: AppColors.expense, strokeWidth: 2.5))
                  : const Text('Keluar'),
            ),
          ],
        );
      },
    );
  }
}

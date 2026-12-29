import 'package:flutter/material.dart';
import '../core/categories.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../models/ringkasan.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/auth_guard.dart';
import '../services/auth_service.dart';
import '../widgets/animasi_angka.dart';
import '../widgets/state_view.dart';
import 'login_page.dart';

class ProfilPage extends StatefulWidget {
  final ValueNotifier<int> refreshTick;
  final ValueNotifier<int> scrollTopTick;
  const ProfilPage({
    super.key,
    required this.refreshTick,
    required this.scrollTopTick,
  });
  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  User? _user;
  Ringkasan? _ringkasan;
  String? _error;
  bool _keluarLoading = false;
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
      final user = _user ?? await AuthService(api).me();
      final r = await api.getRingkasan(bulanParam(DateTime.now()));
      if (!mounted) return;
      setState(() {
        _user = user;
        _ringkasan = r;
        _error = null;
      });
    } catch (e) {
      if (mounted && await tanganiErrorApi(context, e)) return;
      if (mounted) setState(() => _error = e.toString());
    }
  }

  Future<void> _keluar() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: const Text('Keluar akun?'),
        content: const Text('Kamu perlu masuk lagi untuk melihat data.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: context.t.expense),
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
              style: TextStyle(fontSize: 15, color: context.t.textGrey)),
          const Spacer(),
          Text(nilai,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: context.t.textDark)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = _ringkasan;
    if (r == null) {
      if (_error != null) return ErrorView(message: _error!, onRetry: _muat);
      return const LoadingView();
    }
    final user = _user!;
    final inisial =
        user.nama.trim().isEmpty ? '?' : user.nama.trim()[0].toUpperCase();
    final terboros =
        (r.kategoriTerboros == null || r.kategoriTerboros!.isEmpty)
            ? '-'
            : kategoriOf(r.kategoriTerboros!).label;
    return ListView(
      controller: _scroll,
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 12, 20, 24),
      children: [
        Text('Profil',
            style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: context.t.textDark)),
        const SizedBox(height: 18),
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                  ),
                ),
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
            style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: context.t.textDark)),
        const SizedBox(height: 4),
        Text(user.email,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: context.t.textGrey)),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [context.t.cardBlue, context.t.bg],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Text('Saldo total',
                  style: TextStyle(fontSize: 14, color: context.t.textGrey)),
              const SizedBox(height: 6),
              AngkaBeranimasi(
                  nilai: r.saldoTotal,
                  style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                      color: context.t.biruTeks)),
            ],
          ),
        ),
        SizedBox(height: 18),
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
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              _baris('Transaksi bulan ini', '${r.jumlahTransaksi} transaksi'),
              Divider(color: context.t.divider, height: 1),
              _baris('Kategori terboros', terboros),
            ],
          ),
        ),
        SizedBox(height: 24),
        OutlinedButton(
          onPressed: _keluarLoading ? null : _keluar,
          style: OutlinedButton.styleFrom(
            foregroundColor: context.t.expense,
            side: BorderSide(color: context.t.expense),
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            textStyle:
                const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          child: _keluarLoading
              ? SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      color: context.t.expense, strokeWidth: 2.5))
              : const Text('Keluar'),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../core/categories.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../models/transaksi.dart';
import '../services/api_service.dart';
import '../services/auth_guard.dart';
import '../widgets/bulan_picker.dart';
import '../widgets/kartu_transaksi.dart';
import '../widgets/kategori_chip.dart';
import '../widgets/state_view.dart';

class TransaksiPage extends StatefulWidget {
  final ValueNotifier<int> refreshTick;
  final ValueNotifier<int> scrollTopTick;
  final DateTime? initialBulan;
  final ValueChanged<Transaksi?> onOpenForm;
  const TransaksiPage({
    super.key,
    required this.refreshTick,
    required this.scrollTopTick,
    this.initialBulan,
    required this.onOpenForm,
  });
  @override
  State<TransaksiPage> createState() => _TransaksiPageState();
}

class _TransaksiPageState extends State<TransaksiPage> {
  late DateTime _bulan;
  String? _kategori; // null = Semua
  List<Transaksi>? _data;
  String? _error;
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    final b = widget.initialBulan ?? DateTime.now();
    _bulan = DateTime(b.year, b.month);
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
      final hasil = await ApiService().getTransaksi(
        bulan: bulanParam(_bulan),
        kategori: _kategori,
      );
      if (!mounted) return;
      setState(() {
        _data = hasil;
        _error = null;
      });
    } catch (e) {
      if (mounted && await tanganiErrorApi(context, e)) return;
      if (mounted) setState(() => _error = e.toString());
    }
  }

  void _gantiFilter() {
    setState(() {
      _data = null;
      _error = null;
    });
    _muat();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                Text('Transaksi',
                    style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: context.t.textDark)),
                const Spacer(),
                BulanPickerButton(
                  value: _bulan,
                  onChanged: (d) {
                    _bulan = DateTime(d.year, d.month);
                    _gantiFilter();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: semuaKategori.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                if (i == 0) {
                  return TeksChip(
                    label: 'Semua',
                    selected: _kategori == null,
                    onTap: () {
                      _kategori = null;
                      _gantiFilter();
                    },
                  );
                }
                final info = semuaKategori[i - 1];
                return TeksChip(
                  label: info.label,
                  selected: _kategori == info.value,
                  onTap: () {
                    _kategori = info.value;
                    _gantiFilter();
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(child: _isi()),
        ],
      ),
    );
  }

  Widget _isi() {
    final data = _data;
    if (data == null) {
      if (_error != null) return ErrorView(message: _error!, onRetry: _muat);
      return LoadingView();
    }
    if (data.isEmpty) {
      return RefreshIndicator(
        color: context.t.primary,
        onRefresh: _muat,
        child: ListView(
          controller: _scroll,
          children: const [
            SizedBox(height: 160),
            EmptyView(message: 'Belum ada transaksi.'),
          ],
        ),
      );
    }
    return RefreshIndicator(
      color: context.t.primary,
      onRefresh: _muat,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [context.t.surface, context.t.tekan],
        ),
            borderRadius: BorderRadius.circular(26),
          ),
          clipBehavior: Clip.antiAlias,
          child: ListView.separated(
            controller: _scroll,
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
            itemCount: data.length,
            separatorBuilder: (_, _) => Padding(
              padding: EdgeInsets.only(left: 45),
              child: Divider(height: 1, color: context.t.divider),
            ),
            itemBuilder: (_, i) => KartuTransaksi(
              transaksi: data[i],
              onTap: () => widget.onOpenForm(data[i]),
            ),
          ),
        ),
      ),
    );
  }
}

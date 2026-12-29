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
  final DateTime? initialBulan;
  final ValueChanged<Transaksi?> onOpenForm;
  const TransaksiPage({
    super.key,
    required this.refreshTick,
    this.initialBulan,
    required this.onOpenForm,
  });
  @override
  State<TransaksiPage> createState() => _TransaksiPageState();
}

class _TransaksiPageState extends State<TransaksiPage> {
  late DateTime _bulan;
  String? _kategori; // null = Semua
  late Future<List<Transaksi>> _future;

  @override
  void initState() {
    super.initState();
    final b = widget.initialBulan ?? DateTime.now();
    _bulan = DateTime(b.year, b.month);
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

  Future<List<Transaksi>> _load() async {
    try {
      return await ApiService().getTransaksi(
        bulan: bulanParam(_bulan),
        kategori: _kategori,
      );
    } catch (e) {
      if (mounted && await tanganiErrorApi(context, e)) return const [];
      rethrow;
    }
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
                const Text('Transaksi',
                    style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark)),
                const Spacer(),
                BulanPickerButton(
                  value: _bulan,
                  onChanged: (d) => setState(() {
                    _bulan = DateTime(d.year, d.month);
                    _future = _load();
                  }),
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
                    onTap: () => setState(() {
                      _kategori = null;
                      _future = _load();
                    }),
                  );
                }
                final info = semuaKategori[i - 1];
                return TeksChip(
                  label: info.label,
                  selected: _kategori == info.value,
                  onTap: () => setState(() {
                    _kategori = info.value;
                    _future = _load();
                  }),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: FutureBuilder<List<Transaksi>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const LoadingView();
                }
                if (snap.hasError) {
                  return ErrorView(
                      message: snap.error.toString(), onRetry: _refresh);
                }
                final data = snap.data ?? const [];
                if (data.isEmpty) {
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: _tarikRefresh,
                    child: ListView(
                      children: const [
                        SizedBox(height: 160),
                        EmptyView(message: 'Belum ada transaksi.'),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _tarikRefresh,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(26),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                            vertical: 6, horizontal: 16),
                        itemCount: data.length,
                        separatorBuilder: (_, _) => const Padding(
                          padding: EdgeInsets.only(left: 45),
                          child: Divider(height: 1, color: AppColors.divider),
                        ),
                        itemBuilder: (_, i) => KartuTransaksi(
                          transaksi: data[i],
                          onTap: () => widget.onOpenForm(data[i]),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

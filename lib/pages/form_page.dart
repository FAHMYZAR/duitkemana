import 'package:flutter/material.dart';
import '../core/categories.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../models/transaksi.dart';
import '../services/api_service.dart';
import '../services/auth_guard.dart';
import '../widgets/kategori_chip.dart';

class FormTransaksiPage extends StatefulWidget {
  final Transaksi? transaksi;

  /// Jika diisi, form berjalan embedded di dalam shell (bottom bar tetap
  /// terlihat): sukses/pindah memanggil callback ini, bukan Navigator.pop.
  final ValueChanged<bool>? onDone;
  final VoidCallback? onCancel;
  const FormTransaksiPage({super.key, this.transaksi, this.onDone, this.onCancel});
  @override
  State<FormTransaksiPage> createState() => _FormTransaksiPageState();
}

class _FormTransaksiPageState extends State<FormTransaksiPage> {
  final _nominal = TextEditingController();
  final _catatan = TextEditingController();
  String _tipe = 'keluar';
  String _kategori = 'makan';
  DateTime _tanggal = DateTime.now();
  bool _submitting = false;
  bool _deleting = false;

  bool get _edit => widget.transaksi != null;
  List<KategoriInfo> get _daftar =>
      _tipe == 'masuk' ? masukKategori : keluarKategori;

  void _selesai(bool saved) {
    if (widget.onDone != null) {
      widget.onDone!(saved);
    } else if (mounted) {
      Navigator.pop(context, saved);
    }
  }

  void _batal() {
    if (widget.onCancel != null) {
      widget.onCancel!();
    } else if (mounted) {
      Navigator.pop(context, false);
    }
  }

  @override
  void initState() {
    super.initState();
    final tx = widget.transaksi;
    if (tx != null) {
      _tipe = tx.isMasuk ? 'masuk' : 'keluar';
      _kategori = tx.kategori;
      _nominal.text = formatRupiah(tx.nominal).replaceFirst('Rp ', '');
      _catatan.text = tx.catatan;
      final p = tx.tanggal.split('-');
      if (p.length == 3) {
        final y = int.tryParse(p[0]);
        final m = int.tryParse(p[1]);
        final d = int.tryParse(p[2]);
        if (y != null && m != null && d != null) _tanggal = DateTime(y, m, d);
      }
    }
  }

  @override
  void dispose() {
    _nominal.dispose();
    _catatan.dispose();
    super.dispose();
  }

  int _parseNominal() =>
      int.tryParse(_nominal.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  void _formatNominal(String v) {
    final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return;
    final n = int.parse(digits);
    final formatted = formatRupiah(n).replaceFirst('Rp ', '');
    if (formatted != v) {
      _nominal.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
  }

  void _gantiTipe(String tipe) {
    setState(() {
      _tipe = tipe;
      final daftar = tipe == 'masuk' ? masukKategori : keluarKategori;
      if (!daftar.any((e) => e.value == _kategori)) {
        _kategori = daftar.first.value;
      }
    });
  }

  Future<void> _simpan() async {
    final nominal = _parseNominal();
    if (nominal <= 0) {
      tampilkanPesan(context, const ApiException('Nominal harus lebih dari 0.'));
      return;
    }
    setState(() => _submitting = true);
    final input = <String, dynamic>{
      'tipe': _tipe,
      'nominal': nominal,
      'kategori': _kategori,
      'catatan': _catatan.text.trim(),
      'tanggal': tanggalKirim(_tanggal),
    };
    try {
      final api = ApiService();
      if (_edit) {
        await api.updateTransaksi(widget.transaksi!.id, input);
      } else {
        await api.createTransaksi(input);
      }
      if (mounted) _selesai(true);
    } catch (e) {
      if (!mounted) return;
      if (await tanganiErrorApi(context, e)) return;
      if (mounted) tampilkanPesan(context, e);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _hapus() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus transaksi?'),
        content: const Text('Transaksi ini akan dihapus permanen.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.expense),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true || !mounted) return;
    setState(() => _deleting = true);
    try {
      await ApiService().deleteTransaksi(widget.transaksi!.id);
      if (mounted) _selesai(true);
    } catch (e) {
      if (!mounted) return;
      if (await tanganiErrorApi(context, e)) return;
      if (mounted) tampilkanPesan(context, e);
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (hasil != null) setState(() => _tanggal = hasil);
  }

  Widget _label(String t) => Text(t,
      style: const TextStyle(fontSize: 14, color: AppColors.textGrey));

  Widget _segmen(String label, bool aktif, Color warnaAktif, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: aktif ? warnaAktif : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(label,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: aktif ? Colors.white : AppColors.textGrey)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = _submitting || _deleting;
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text(_edit ? 'Edit Transaksi' : 'Tambah Transaksi'),
        leading: IconButton(
          icon: const Icon(Icons.chevron_left,
              color: AppColors.primary, size: 28),
          onPressed: _batal,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.cardBlue,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  _segmen('Pengeluaran', _tipe == 'keluar', AppColors.expense,
                      () => _gantiTipe('keluar')),
                  _segmen('Pemasukan', _tipe == 'masuk', AppColors.income,
                      () => _gantiTipe('masuk')),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _label('Nominal'),
            TextField(
              controller: _nominal,
              keyboardType: TextInputType.number,
              autofocus: !_edit,
              style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark),
              decoration: InputDecoration(
                hintText: '0',
                prefixText: 'Rp ',
                prefixStyle: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark),
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: AppColors.primary, width: 2),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: AppColors.primary, width: 2),
                ),
                border: const UnderlineInputBorder(
                  borderSide: BorderSide(color: AppColors.primary, width: 2),
                ),
              ),
              onChanged: _formatNominal,
            ),
            const SizedBox(height: 22),
            _label('Kategori'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final k in _daftar)
                  KategoriChip(
                    info: k,
                    selected: _kategori == k.value,
                    onTap: () => setState(() => _kategori = k.value),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            _label('Catatan (boleh kosong)'),
            const SizedBox(height: 8),
            TextField(
              controller: _catatan,
              maxLength: 200,
              decoration: const InputDecoration(
                hintText: 'Contoh: Nasi kucing angkringan',
                counterText: '',
              ),
            ),
            const SizedBox(height: 18),
            _label('Tanggal'),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pilihTanggal,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.divider),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Text(formatTanggal(tanggalKirim(_tanggal)),
                        style: const TextStyle(
                            fontSize: 15, color: AppColors.textDark)),
                    const Spacer(),
                    const Icon(Icons.calendar_month_outlined,
                        color: AppColors.textGrey),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: busy ? null : _simpan,
              child: _submitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2.5))
                  : const Text('Simpan'),
            ),
            if (_edit) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: busy ? null : _hapus,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.expense,
                  side: const BorderSide(color: AppColors.expense),
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  textStyle: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700),
                ),
                child: _deleting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: AppColors.expense, strokeWidth: 2.5))
                    : const Text('Hapus'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

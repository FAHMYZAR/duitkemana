import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/categories.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../models/transaksi.dart';
import '../services/api_service.dart';
import '../services/auth_guard.dart';
import '../widgets/app_button.dart';
import '../widgets/kategori_chip.dart';

/// Buka form tambah/edit sebagai modal bottom sheet (gaya `.lembar` Kedai:
/// radius atas 36, naik dengan pegas, halaman belakang terhalang modal).
/// Return true jika transaksi tersimpan.
Future<bool?> tampilkanFormSheet(BuildContext context,
    {Transaksi? transaksi}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => FractionallySizedBox(
      heightFactor: 0.92,
      alignment: Alignment.bottomCenter,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
        child: Container(
          color: AppColors.bg,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
                child: Container(
                  width: 36,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.samar,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Expanded(
                child: _FormBody(
                  transaksi: transaksi,
                  embedded: true,
                  onSelesai: (v) => Navigator.of(ctx).pop(v),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Halaman form penuh (dipakai bila dibuka sebagai route biasa).
class FormTransaksiPage extends StatefulWidget {
  final Transaksi? transaksi;
  const FormTransaksiPage({super.key, this.transaksi});
  @override
  State<FormTransaksiPage> createState() => _FormTransaksiPageState();
}

class _FormTransaksiPageState extends State<FormTransaksiPage> {
  final _key = GlobalKey<_FormBodyState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text(widget.transaksi != null
            ? 'Edit Transaksi'
            : 'Tambah Transaksi'),
        leading: IconButton(
          icon: const Icon(Icons.chevron_left,
              color: AppColors.primary, size: 28),
          onPressed: () => _key.currentState?.mintaTutup(),
        ),
      ),
      body: _FormBody(
        key: _key,
        transaksi: widget.transaksi,
        embedded: false,
        onSelesai: (v) => Navigator.of(context).pop(v),
      ),
    );
  }
}

class _FormBody extends StatefulWidget {
  final Transaksi? transaksi;
  final bool embedded;
  final ValueChanged<bool> onSelesai;
  const _FormBody({
    super.key,
    this.transaksi,
    required this.embedded,
    required this.onSelesai,
  });
  @override
  State<_FormBody> createState() => _FormBodyState();
}

class _FormBodyState extends State<_FormBody> {
  final _nominal = TextEditingController();
  final _catatan = TextEditingController();
  final _fokus = FocusNode();
  String _tipe = 'keluar';
  String _kategori = 'makan';
  DateTime _tanggal = DateTime.now();
  bool _submitting = false;
  bool _deleting = false;
  bool _detailTerbuka = false;
  bool _bolehTutup = false;
  late String _awal;

  bool get _edit => widget.transaksi != null;
  List<KategoriInfo> get _daftar =>
      _tipe == 'masuk' ? masukKategori : keluarKategori;
  String get _snapshot =>
      '$_tipe|$_kategori|${_nominal.text}|${_catatan.text}|${tanggalKirim(_tanggal)}';
  bool get _kotor => _snapshot != _awal;

  @override
  void initState() {
    super.initState();
    final tx = widget.transaksi;
    if (tx != null) {
      _tipe = tx.isMasuk ? 'masuk' : 'keluar';
      _kategori = tx.kategori;
      _nominal.text = formatRupiah(tx.nominal).replaceFirst('Rp ', '');
      _catatan.text = tx.catatan;
      _detailTerbuka = true;
      final p = tx.tanggal.split('-');
      if (p.length == 3) {
        final y = int.tryParse(p[0]);
        final m = int.tryParse(p[1]);
        final d = int.tryParse(p[2]);
        if (y != null && m != null && d != null) _tanggal = DateTime(y, m, d);
      }
    }
    _awal = _snapshot;
    if (widget.embedded) {
      // Keyboard muncul setelah sheet hampir selesai naik.
      Future.delayed(const Duration(milliseconds: 450), () {
        if (mounted) _fokus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _nominal.dispose();
    _catatan.dispose();
    _fokus.dispose();
    super.dispose();
  }

  void _tutupSheet(bool saved) {
    setState(() => _bolehTutup = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onSelesai(saved);
    });
  }

  Future<void> mintaTutup() async {
    if (!_kotor) {
      _tutupSheet(false);
      return;
    }
    final buang = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: const Text('Buang transaksi?'),
        content: const Text('Isian yang belum disimpan akan hilang.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Lanjut mengisi')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.expense),
            child: const Text('Buang'),
          ),
        ],
      ),
    );
    if (buang == true) _tutupSheet(false);
  }

  int _parseNominal() =>
      int.tryParse(_nominal.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  void _formatNominal(String v) {
    final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return;
    final sel = _nominal.selection.baseOffset;
    final sebelum =
        v.substring(0, sel.clamp(0, v.length)).replaceAll(RegExp(r'[^0-9]'), '').length;
    final formatted =
        formatRupiah(int.parse(digits)).replaceFirst('Rp ', '');
    if (formatted == v) return;
    var pos = formatted.length;
    var hitung = 0;
    for (var i = 0; i < formatted.length; i++) {
      final c = formatted.codeUnitAt(i);
      if (c >= 48 && c <= 57) {
        hitung++;
        if (hitung == sebelum) {
          pos = i + 1;
          break;
        }
      }
    }
    _nominal.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: pos),
    );
  }

  void _gantiTipe(String tipe) {
    if (tipe == _tipe) return;
    HapticFeedback.selectionClick();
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
      if (mounted) _tutupSheet(true);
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
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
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
      if (mounted) _tutupSheet(true);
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

  Widget _segmenTipe() {
    final keluarAktif = _tipe == 'keluar';
    return LayoutBuilder(
      builder: (context, cons) {
        final slotW = (cons.maxWidth - 8) / 2;
        return Container(
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.isiAbu,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Stack(
            children: [
              AnimatedPositioned(
                left: keluarAktif ? 4 : 4 + slotW,
                top: 4,
                bottom: 4,
                width: slotW,
                duration: const Duration(milliseconds: 300),
                curve: AppMotion.pegas,
                child: Container(
                  decoration: BoxDecoration(
                    color: keluarAktif ? AppColors.expense : AppColors.income,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              Row(
                children: [
                  _segBtn('Pengeluaran', keluarAktif, () => _gantiTipe('keluar')),
                  _segBtn('Pemasukan', !keluarAktif, () => _gantiTipe('masuk')),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _segBtn(String label, bool aktif, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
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
    final mq = MediaQuery.of(context);
    return PopScope(
      canPop: !_kotor || _bolehTutup,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) mintaTutup();
      },
      child: Column(
        children: [
          if (widget.embedded)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 8, 2),
              child: Row(
                children: [
                  Text(_edit ? 'Edit Transaksi' : 'Tambah Transaksi',
                      style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.textGrey),
                    onPressed: mintaTutup,
                  ),
                ],
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _segmenTipe(),
                  const SizedBox(height: 22),
                  _label('Nominal'),
                  TextField(
                    controller: _nominal,
                    focusNode: _fokus,
                    keyboardType: TextInputType.number,
                    autofocus: !widget.embedded && !_edit,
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
                      filled: false,
                      enabledBorder: const UnderlineInputBorder(
                          borderSide:
                              BorderSide(color: AppColors.primary, width: 2)),
                      focusedBorder: const UnderlineInputBorder(
                          borderSide:
                              BorderSide(color: AppColors.primary, width: 2)),
                      border: const UnderlineInputBorder(
                          borderSide:
                              BorderSide(color: AppColors.primary, width: 2)),
                    ),
                    onChanged: _formatNominal,
                  ),
                  const SizedBox(height: 20),
                  _label('Kategori'),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 2.5,
                    children: [
                      for (final k in _daftar)
                        Center(
                          child: KategoriChip(
                            info: k,
                            compact: true,
                            selected: _kategori == k.value,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _kategori = k.value);
                            },
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: () => setState(
                        () => _detailTerbuka = !_detailTerbuka),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          const Text('Detail opsional',
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.biruTeks)),
                          const Spacer(),
                          AnimatedRotation(
                            turns: _detailTerbuka ? 0.5 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: const Icon(Icons.expand_more,
                                color: AppColors.biruTeks),
                          ),
                        ],
                      ),
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: AppMotion.pegas,
                    alignment: Alignment.topCenter,
                    child: _detailTerbuka
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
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
                              const SizedBox(height: 16),
                              _label('Tanggal'),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: _pilihTanggal,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.field),
                                child: Container(
                                  height: 56,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    border: Border.all(
                                        color: AppColors.divider),
                                    borderRadius: BorderRadius.circular(
                                        AppRadii.field),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                          formatTanggal(
                                              tanggalKirim(_tanggal)),
                                          style: const TextStyle(
                                              fontSize: 15,
                                              color: AppColors.textDark)),
                                      const Spacer(),
                                      const Icon(
                                          Icons.calendar_month_outlined,
                                          color: AppColors.textGrey),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              color: AppColors.bg,
              border: Border(top: BorderSide(color: AppColors.divider)),
            ),
            padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                12 +
                    mq.padding.bottom +
                    (widget.embedded ? mq.viewInsets.bottom : 0)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppButton(
                  label: 'Simpan',
                  onPressed: busy ? null : _simpan,
                  loading: _submitting,
                ),
                if (_edit) ...[
                  const SizedBox(height: 10),
                  AppButton(
                    label: 'Hapus',
                    variant: AppButtonVariant.bahaya,
                    onPressed: busy ? null : _hapus,
                    loading: _deleting,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

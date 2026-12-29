import 'package:flutter/material.dart';
import '../core/format.dart';
import '../core/theme.dart';
import 'app_icon.dart';

const _bulanSingkat = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

/// Tombol pil pemilih bulan dengan ikon kalender. Default outlined;
/// saat dialog dibuka (diklik) pill menjadi filled bergradasi timbul,
/// dan kembali outlined setelah dialog ditutup.
class BulanPickerButton extends StatefulWidget {
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final bool filled;
  const BulanPickerButton({
    super.key,
    required this.value,
    required this.onChanged,
    this.filled = false,
  });

  @override
  State<BulanPickerButton> createState() => _BulanPickerButtonState();
}

class _BulanPickerButtonState extends State<BulanPickerButton> {
  bool _terbuka = false;

  @override
  Widget build(BuildContext context) {
    final gradasi = widget.filled || _terbuka;
    final tombol = OutlinedButton(
      onPressed: () async {
        setState(() => _terbuka = true);
        final hasil = await showDialog<DateTime>(
          context: context,
          builder: (_) => _BulanDialog(initial: widget.value),
        );
        if (mounted) setState(() => _terbuka = false);
        if (hasil != null) widget.onChanged(hasil);
      },
      style: OutlinedButton.styleFrom(
        minimumSize: Size.zero,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        backgroundColor: gradasi ? Colors.transparent : context.t.surface,
        foregroundColor: gradasi ? Colors.white : context.t.primary,
        side: BorderSide(
            color: gradasi ? Colors.transparent : context.t.primary),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle:
            const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(
              name: 'i-calendar',
              size: 18,
              color: gradasi ? Colors.white : context.t.primary),
          const SizedBox(width: 7),
          Text(bulanLabel(widget.value)),
        ],
      ),
    );
    if (!gradasi) return tombol;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [context.t.primary, context.t.primaryDark],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: context.t.primary.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: tombol,
    );
  }
}

class _BulanDialog extends StatefulWidget {
  final DateTime initial;
  const _BulanDialog({required this.initial});
  @override
  State<_BulanDialog> createState() => _BulanDialogState();
}

class _BulanDialogState extends State<_BulanDialog> {
  late int _year;
  late int _month;

  @override
  void initState() {
    super.initState();
    _year = widget.initial.year;
    _month = widget.initial.month;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Pilih Bulan',
          style: TextStyle(fontWeight: FontWeight.w800)),
      content: SizedBox(
        width: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => setState(() => _year--),
                  icon: const Icon(Icons.chevron_left),
                ),
                Text('$_year',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
                IconButton(
                  onPressed: () => setState(() => _year++),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 2.2,
              ),
              itemCount: 12,
              itemBuilder: (_, i) {
                final m = i + 1;
                final aktif = m == _month;
                return InkWell(
                  onTap: () => setState(() => _month = m),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: aktif ? context.t.primary : context.t.cardBlue,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _bulanSingkat[i],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: aktif ? Colors.white : context.t.textDark,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, DateTime(_year, _month)),
          style: FilledButton.styleFrom(backgroundColor: context.t.primary),
          child: const Text('Pilih'),
        ),
      ],
    );
  }
}

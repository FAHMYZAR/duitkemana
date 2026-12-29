import 'package:flutter/material.dart';
import '../core/format.dart';
import '../core/theme.dart';

const _bulanSingkat = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

/// Tombol pil pemilih bulan. Ketuk membuka dialog bulan/tahun.
class BulanPickerButton extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () async {
        final hasil = await showDialog<DateTime>(
          context: context,
          builder: (_) => _BulanDialog(initial: value),
        );
        if (hasil != null) onChanged(hasil);
      },
      style: OutlinedButton.styleFrom(
        minimumSize: Size.zero,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
        backgroundColor: filled ? AppColors.primary : Colors.white,
        foregroundColor: filled ? Colors.white : AppColors.primary,
        side: BorderSide(color: filled ? AppColors.primary : AppColors.primary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
      child: Text(bulanLabel(value)),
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
                      color: aktif ? AppColors.primary : AppColors.cardBlue,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _bulanSingkat[i],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: aktif ? Colors.white : AppColors.textDark,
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
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, DateTime(_year, _month)),
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          child: const Text('Pilih'),
        ),
      ],
    );
  }
}

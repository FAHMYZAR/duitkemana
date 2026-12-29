import 'package:flutter/material.dart';
import '../core/categories.dart';
import '../core/theme.dart';

/// Chip gaya `.tab` Kedai: belum dipilih = isian abu transparan,
/// dipilih = permukaan putih dengan bayangan lembut dan teks tegas.
class KategoriChip extends StatelessWidget {
  final KategoriInfo info;
  final bool selected;
  final VoidCallback? onTap;
  final bool withIcon;
  final bool compact;
  const KategoriChip({
    super.key,
    required this.info,
    required this.selected,
    this.onTap,
    this.withIcon = true,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      elevation: selected ? 1.5 : 0,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Container(
          padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 16, vertical: compact ? 8 : 10),
          decoration: BoxDecoration(
            gradient: selected
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [context.t.biruMuda, context.t.tekan],
                    )
                  : null,
                color: selected ? null : context.t.isiAbu,
                borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: selected ? Colors.transparent : context.t.divider,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (withIcon) ...[
                Icon(info.icon, size: compact ? 16 : 18, color: info.color),
                SizedBox(width: compact ? 6 : 8),
              ],
              Text(
                info.label,
                style: TextStyle(
                  fontSize: compact ? 13 : 15,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: context.t.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Chip teks polos untuk filter "Semua" dsb, gaya `.tab` yang sama.
class TeksChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  const TeksChip({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      elevation: selected ? 1.5 : 0,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            gradient: selected
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [context.t.biruMuda, context.t.tekan],
                    )
                  : null,
                color: selected ? null : context.t.isiAbu,
                borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? Colors.transparent : context.t.divider,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: context.t.textDark,
            ),
          ),
        ),
      ),
    );
  }
}

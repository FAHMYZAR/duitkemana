import 'package:flutter/material.dart';
import '../core/categories.dart';
import '../core/theme.dart';

/// Chip kategori untuk filter (teks saja) dan form (dengan ikon).
class KategoriChip extends StatelessWidget {
  final KategoriInfo info;
  final bool selected;
  final VoidCallback? onTap;
  final bool withIcon;
  const KategoriChip({
    super.key,
    required this.info,
    required this.selected,
    this.onTap,
    this.withIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.divider,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (withIcon) ...[
                Icon(
                  info.icon,
                  size: 18,
                  color: selected ? Colors.white : info.color,
                ),
                const SizedBox(width: 8),
              ],
              Text(
                info.label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Chip teks polos untuk filter "Semua" dsb.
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
      color: selected ? AppColors.primary : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.divider,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}

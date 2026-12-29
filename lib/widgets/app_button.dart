import 'package:flutter/material.dart';
import '../core/theme.dart';

enum AppButtonVariant { utama, kedua, bahaya, halus }

/// Replika `.tombol` Kedai-Fahmyzzx.html: pill 99px, tinggi 50px,
/// weight 600, tekan menyusut scale .96 kurva pegas 250ms,
/// disabled opacity .42, loading berupa spinner di tengah (`.jalan`).
class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool loading;
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.utama,
    this.loading = false,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _tekan = false;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (widget.variant) {
      AppButtonVariant.utama => (context.t.primary, Colors.white),
      AppButtonVariant.kedua => (context.t.isiAbu, context.t.biruTeks),
      AppButtonVariant.bahaya => (context.t.expenseSoft, context.t.expense),
      AppButtonVariant.halus => (Colors.transparent, context.t.biruTeks),
    };
    final aktif = widget.onPressed != null && !widget.loading;
    final redup = widget.onPressed == null && !widget.loading;
    return GestureDetector(
      onTapDown: aktif ? (_) => setState(() => _tekan = true) : null,
      onTapUp: (_) => setState(() => _tekan = false),
      onTapCancel: () => setState(() => _tekan = false),
      onTap: aktif ? widget.onPressed : null,
      child: AnimatedScale(
        scale: _tekan ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 250),
        curve: AppMotion.pegas,
        child: Opacity(
          opacity: redup ? 0.42 : 1,
          child: Container(
            height: widget.variant == AppButtonVariant.halus ? 44 : 50,
            decoration: BoxDecoration(
              color: widget.variant == AppButtonVariant.utama ? null : bg,
              gradient: widget.variant == AppButtonVariant.utama
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [context.t.primary, context.t.primaryDark],
                    )
                  : null,
              borderRadius: BorderRadius.circular(AppRadii.pill),
              boxShadow: widget.variant == AppButtonVariant.utama
                  ? [
                      BoxShadow(
                        color: context.t.primary.withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: widget.loading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        color: fg, strokeWidth: 2.5),
                  )
                : Text(widget.label,
                    style: TextStyle(
                        color: fg, fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ),
      ),
    );
  }
}

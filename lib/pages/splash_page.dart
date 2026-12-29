import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../core/theme.dart';
import '../widgets/langit.dart';
import 'home_page.dart';
import 'login_page.dart';

/// Splash screen DuitKemana: langit malam, logo muncul dengan animasi
/// `letup` (scale dari .6, kurva lenting, bayangan objek seperti `.objek`
/// Kedai), judul dan tagline naik bergantian, titik memuat berdenyut,
/// disertai SFX chime lembut. Setelah ±1,9 detik berpindah ke
/// Home/Login sesuai token yang sudah dibaca di main.
class SplashPage extends StatefulWidget {
  final bool hasToken;
  const SplashPage({super.key, required this.hasToken});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with TickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final AnimationController _dots;
  final AudioPlayer _player = AudioPlayer();
  bool _sudahPindah = false;

  late final Animation<double> _logo;
  late final Animation<double> _judul;
  late final Animation<double> _tagline;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1900));
    _dots = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _logo = CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0, 0.55, curve: AppMotion.lenting));
    _judul = CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.3, 0.65, curve: Curves.easeOutCubic));
    _tagline = CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.45, 0.82, curve: Curves.easeOutCubic));
    _ctrl.forward();
    _mainSfx();
    _keTujuan();
  }

  Future<void> _mainSfx() async {
    try {
      await _player.play(AssetSource('audio/splash.wav'));
    } catch (_) {
      // SFX gagal diputar tidak boleh menggagalkan splash.
    }
  }

  Future<void> _keTujuan() async {
    await Future.delayed(const Duration(milliseconds: 1900));
    if (!mounted || _sudahPindah) return;
    _sudahPindah = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => widget.hasToken ? const HomePage() : const LoginPage(),
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _dots.dispose();
    _player.dispose();
    super.dispose();
  }

  Widget _fadeNaik(Animation<double> anim, Widget child, double jarak) {
    return AnimatedBuilder(
      animation: anim,
      builder: (context, c) => Opacity(
        opacity: anim.value.clamp(0, 1),
        child: Transform.translate(
            offset: Offset(0, jarak * (1 - anim.value)), child: c),
      ),
      child: child,
    );
  }

  Widget _titikMemuat() {
    return AnimatedBuilder(
      animation: _dots,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Opacity(
                opacity: 0.35 + 0.65 * _dots.value,
                child: Transform.scale(
                  scale: 0.75 + 0.45 * _dots.value,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF6D9BFF),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const LangitMalam(),
          SafeArea(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: _logo,
                    builder: (context, child) {
                      final v = _logo.value;
                      return Opacity(
                        opacity: v.clamp(0, 1),
                        child: Transform.translate(
                          offset: Offset(0, -36 * (1 - v)),
                          child: Transform.scale(
                              scale: 0.6 + 0.4 * v, child: child),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x2E0B1C4A),
                            blurRadius: 12,
                            offset: Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: SvgPicture.asset(
                          'assets/logo/app-icon.svg',
                          width: 128,
                          height: 128,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  _fadeNaik(
                    _judul,
                    const Text('Duit Kemana',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8)),
                    18,
                  ),
                  const SizedBox(height: 8),
                  _fadeNaik(
                    _tagline,
                    const Text('Catat 5 detik, tahu duitmu ke mana.',
                        style: TextStyle(color: Colors.white70, fontSize: 15)),
                    14,
                  ),
                  const SizedBox(height: 40),
                  _titikMemuat(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

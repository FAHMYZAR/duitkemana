import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../widgets/app_button.dart';
import '../widgets/langit.dart';
import '../core/theme.dart';
import '../pages/home_page.dart';
import '../pages/register_page.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _sembunyi = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    final email = _email.text.trim();
    final pass = _password.text;
    if (email.isEmpty || pass.isEmpty) {
      setState(() => _error = 'Email dan password wajib diisi.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AuthService().login(email, pass);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomePage()),
        (_) => false,
      );
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Terjadi kesalahan. Coba lagi.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const LangitMalam(),
          SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),
              Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 600),
                  curve: AppMotion.lenting,
                  builder: (context, v, child) => Opacity(
                    opacity: v.clamp(0, 1),
                    child: Transform.scale(scale: 0.6 + 0.4 * v, child: child),
                  ),
                  child: SvgPicture.asset(
                    'assets/logo/app-icon.svg',
                    width: 112,
                    height: 112,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text('Duit Kemana?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: context.t.textDark)),
              const SizedBox(height: 6),
              Text('Catat 5 detik, tahu duitmu ke mana',
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(fontSize: 15, color: context.t.textGrey)),
              const SizedBox(height: 36),
              Text('Email kampus',
                  style:
                      TextStyle(fontSize: 14, color: context.t.textGrey)),
              const SizedBox(height: 8),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(
                    hintText: 'email@almaata.ac.id'),
              ),
              const SizedBox(height: 18),
              Text('Password',
                  style:
                      TextStyle(fontSize: 14, color: context.t.textGrey)),
              const SizedBox(height: 8),
              TextField(
                controller: _password,
                obscureText: _sembunyi,
                onSubmitted: (_) => _masuk(),
                decoration: InputDecoration(
                  hintText: '••••••••',
                  suffixIcon: IconButton(
                    icon: Icon(_sembunyi
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined),
                    onPressed: () =>
                        setState(() => _sembunyi = !_sembunyi),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.t.expense.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(_error!,
                      style: TextStyle(color: context.t.expense)),
                ),
              ],
              const SizedBox(height: 24),
              AppButton(
                label: 'Masuk',
                onPressed: _loading ? null : _masuk,
                loading: _loading,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Belum punya akun? ',
                      style: TextStyle(color: context.t.textGrey)),
                  InkWell(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const RegisterPage()),
                    ),
                    child: Text('Daftar',
                        style: TextStyle(
                            color: context.t.primary,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text('Khusus mahasiswa Universitas Alma Ata',
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(fontSize: 13, color: context.t.textGrey)),
            ],
          ),
        ),
      ),
        ],
      ),
    );
  }
}

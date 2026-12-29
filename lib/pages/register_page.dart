import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../widgets/app_button.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'home_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _sembunyi = true;
  String? _error;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _daftar() async {
    final nama = _nama.text.trim();
    final email = _email.text.trim();
    final pass = _password.text;
    String? err;
    if (nama.isEmpty) {
      err = 'Nama wajib diisi.';
    } else if (email.isEmpty) {
      err = 'Email wajib diisi.';
    } else if (pass.length < 8) {
      err = 'Password minimal 8 karakter.';
    }
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AuthService().register(nama, email, pass);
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

  Widget _label(String t) => Text(t,
      style: TextStyle(fontSize: 14, color: context.t.textGrey));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.arrow_back,
                      color: context.t.primary),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    color: context.t.primary,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Text('Rp',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(height: 18),
              Text('Daftar',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: context.t.textDark)),
              const SizedBox(height: 6),
              Text('Pakai email kampus @almaata.ac.id',
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(fontSize: 15, color: context.t.textGrey)),
              const SizedBox(height: 32),
              _label('Nama'),
              const SizedBox(height: 8),
              TextField(
                controller: _nama,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(hintText: 'Nama lengkap'),
              ),
              const SizedBox(height: 18),
              _label('Email kampus'),
              const SizedBox(height: 8),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(
                    hintText: 'email@almaata.ac.id'),
              ),
              const SizedBox(height: 18),
              _label('Password'),
              const SizedBox(height: 8),
              TextField(
                controller: _password,
                obscureText: _sembunyi,
                onSubmitted: (_) => _daftar(),
                decoration: InputDecoration(
                  hintText: 'Minimal 8 karakter',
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
                label: 'Daftar',
                onPressed: _loading ? null : _daftar,
                loading: _loading,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Sudah punya akun? ',
                      style: TextStyle(color: context.t.textGrey)),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Text('Masuk',
                        style: TextStyle(
                            color: context.t.primary,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

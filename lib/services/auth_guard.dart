import 'package:flutter/material.dart';
import '../pages/login_page.dart';
import 'api_service.dart';
import 'session.dart';

/// Tangani error API di page. Jika 401, sesi dihapus dan diarahkan ke Login.
/// Return true jika error sudah ditangani (page tidak perlu menampilkan apa pun).
Future<bool> tanganiErrorApi(BuildContext context, Object e) async {
  if (e is ApiException && e.isUnauthorized) {
    await Session.clear();
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (_) => false,
      );
    }
    return true;
  }
  return false;
}

void tampilkanPesan(BuildContext context, Object e) {
  final msg = e is ApiException ? e.message : 'Terjadi kesalahan';
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(msg)));
}

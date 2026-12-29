import '../models/user.dart';
import 'api_service.dart';
import 'session.dart';

/// Urusan sesi: simpan/hapus token + profil user yang login.
class AuthService {
  final ApiService api;
  AuthService([ApiService? api]) : api = api ?? ApiService();

  Future<User> login(String email, String password) async {
    final d = await api.login(email, password);
    await Session.save(d.token);
    return d.user;
  }

  Future<User> register(String nama, String email, String password) async {
    final d = await api.register(nama, email, password);
    await Session.save(d.token);
    return d.user;
  }

  Future<User> me() => api.me();

  Future<void> logout() async {
    try {
      await api.logout();
    } catch (_) {
      // Token tetap dihapus lokal meski request gagal.
    } finally {
      await Session.clear();
    }
  }
}

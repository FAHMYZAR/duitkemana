import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Penyimpanan token di secure storage, bukan SharedPreferences biasa.
class Session {
  static const _key = 'duitkemana_token';
  static const _storage = FlutterSecureStorage();

  static Future<String?> token() => _storage.read(key: _key);
  static Future<void> save(String t) => _storage.write(key: _key, value: t);
  static Future<void> clear() => _storage.delete(key: _key);
  static Future<bool> hasToken() async => await token() != null;
}

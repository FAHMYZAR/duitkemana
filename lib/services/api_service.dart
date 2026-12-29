import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ringkasan.dart';
import '../models/transaksi.dart';
import '../models/user.dart';
import 'session.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, {this.statusCode});
  bool get isUnauthorized => statusCode == 401;
  @override
  String toString() => message;
}

class AuthData {
  final String token;
  final User user;
  const AuthData(this.token, this.user);
}

/// Satu-satunya tempat yang menyentuh HTTP. Page memanggil method di sini.
class ApiService {
  static const baseUrl = 'https://duitkemana.cpetro.tech';
  final http.Client _client;
  ApiService([http.Client? client]) : _client = client ?? http.Client();

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, String?>? query,
    Object? body,
    bool auth = true,
  }) async {
    final q = <String, String>{
      for (final e in (query ?? const {}).entries)
        if (e.value != null && e.value!.isNotEmpty) e.key: e.value!,
    };
    final uri = Uri.parse('$baseUrl$path').replace(
      queryParameters: q.isEmpty ? null : q,
    );
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (auth) {
      final t = await Session.token();
      if (t != null) headers['Authorization'] = 'Bearer $t';
    }
    http.Response res;
    try {
      final payload = body == null ? null : jsonEncode(body);
      res = switch (method) {
        'POST' => await _client.post(uri, headers: headers, body: payload),
        'PUT' => await _client.put(uri, headers: headers, body: payload),
        'DELETE' => await _client.delete(uri, headers: headers),
        _ => await _client.get(uri, headers: headers),
      };
    } catch (_) {
      throw const ApiException(
          'Tidak dapat terhubung ke server. Periksa koneksi internetmu.');
    }
    Map<String, dynamic> decoded = {};
    if (res.body.isNotEmpty) {
      try {
        decoded = Map<String, dynamic>.from(jsonDecode(res.body) as Map);
      } catch (_) {
        decoded = {};
      }
    }
    if (res.statusCode >= 400 || decoded['success'] == false) {
      throw ApiException(
        decoded['message']?.toString() ?? 'Terjadi kesalahan (${res.statusCode})',
        statusCode: res.statusCode,
      );
    }
    return decoded;
  }

  Map<String, dynamic> _asMap(dynamic v) =>
      v is Map ? Map<String, dynamic>.from(v) : {};

  AuthData _authData(Map<String, dynamic> r) {
    final d = _asMap(r['data']);
    return AuthData(
      d['token']?.toString() ?? '',
      User.fromJson(_asMap(d['user'])),
    );
  }

  Future<AuthData> register(String nama, String email, String password) async =>
      _authData(await _request('POST', '/api/auth/register', auth: false, body: {
        'nama': nama,
        'email': email,
        'password': password,
      }));

  Future<AuthData> login(String email, String password) async =>
      _authData(await _request('POST', '/api/auth/login', auth: false, body: {
        'email': email,
        'password': password,
      }));

  Future<User> me() async =>
      User.fromJson(_asMap((await _request('GET', '/api/auth/me'))['data']));

  Future<void> logout() async =>
      _request('POST', '/api/auth/logout', body: const {});

  Future<List<Transaksi>> getTransaksi({
    String? bulan,
    String? tipe,
    String? kategori,
  }) async {
    final r = await _request('GET', '/api/transaksi', query: {
      'bulan': bulan,
      'tipe': tipe,
      'kategori': kategori,
    });
    final list = (r['data'] as List?) ?? const [];
    return list
        .whereType<Map>()
        .map((e) => Transaksi.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<Ringkasan> getRingkasan(String bulan) async {
    final r = await _request('GET', '/api/ringkasan', query: {'bulan': bulan});
    return Ringkasan.fromJson(_asMap(r['data']));
  }

  Future<Transaksi> createTransaksi(Map<String, dynamic> input) async {
    final r = await _request('POST', '/api/transaksi', body: input);
    return Transaksi.fromJson(_asMap(r['data']));
  }

  Future<Transaksi> updateTransaksi(int id, Map<String, dynamic> input) async {
    final r = await _request('PUT', '/api/transaksi/$id', body: input);
    return Transaksi.fromJson(_asMap(r['data']));
  }

  Future<void> deleteTransaksi(int id) async =>
      _request('DELETE', '/api/transaksi/$id');
}

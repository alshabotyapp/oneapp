import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/api/api_client.dart';

class AuthRepository {
  final ApiClient _api;
  final _storage = const FlutterSecureStorage();

  AuthRepository(this._api);

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String fullName,
    String role = 'customer',
  }) async {
    final resp = await _api.post('/auth/register', data: {
      'email': email,
      'password': password,
      'full_name': fullName,
      'role': role,
    });
    await _saveTokens(resp['data']);
    return resp['data'];
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final resp = await _api.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    await _saveTokens(resp['data']);
    return resp['data'];
  }

  Future<void> logout() async {
    final refresh = await _storage.read(key: 'refresh_token');
    if (refresh != null) {
      try {
        await _api.post('/auth/logout', data: {'refresh_token': refresh});
      } catch (_) {}
    }
    await _storage.deleteAll();
  }

  Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: 'access_token');
    return token != null;
  }

  Future<String?> getToken() => _storage.read(key: 'access_token');

  Future<void> _saveTokens(Map<String, dynamic> data) async {
    await _storage.write(key: 'access_token', value: data['access_token'] as String);
    await _storage.write(key: 'refresh_token', value: data['refresh_token'] as String);
    if (data['user'] != null) {
      final user = data['user'] as Map<String, dynamic>;
      await _storage.write(key: 'user_id', value: user['id'] as String);
      await _storage.write(key: 'user_email', value: user['email'] as String);
      await _storage.write(key: 'user_name', value: user['full_name'] as String);
      await _storage.write(key: 'user_role', value: user['role'] as String);
    }
  }
}

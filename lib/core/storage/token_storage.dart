import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class TokenStorage {
  Future<String?> read();

  Future<void> save(String token);

  Future<void> clear();
}

class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _tokenKey = 'auth_token';

  final FlutterSecureStorage _storage;
  String? _cached;

  @override
  Future<String?> read() async {
    final cached = _cached;
    if (cached != null) return cached;
    final token = await _storage.read(key: _tokenKey);
    _cached = token;
    return token;
  }

  @override
  Future<void> save(String token) async {
    _cached = token;
    await _storage.write(key: _tokenKey, value: token);
  }

  @override
  Future<void> clear() async {
    _cached = null;
    await _storage.delete(key: _tokenKey);
  }
}

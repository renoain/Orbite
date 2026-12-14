import 'package:orbite/core/api/api_client.dart';
import 'package:orbite/core/error/app_failure.dart';
import 'package:orbite/features/auth/data/models/auth_session.dart';
import 'package:orbite/features/auth/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthSession> login({
    required String email,
    required String password,
  });

  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  });

  Future<void> logout();

  Future<UserModel> me();
}

class ApiAuthRemoteDataSource implements AuthRemoteDataSource {
  const ApiAuthRemoteDataSource(this._client);

  static const String _deviceName = 'orbite-flutter';

  final ApiClient _client;

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      '/login',
      data: {
        'email': email,
        'password': password,
        'device_name': _deviceName,
      },
    );
    return _sessionFrom(response);
  }

  @override
  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await _client.post(
      '/register',
      data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'device_name': _deviceName,
      },
    );
    return _sessionFrom(response);
  }

  @override
  Future<void> logout() async {
    await _client.post('/logout');
  }

  @override
  Future<UserModel> me() async {
    final response = await _client.get('/me');
    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw const AppFailure(
        'Data pengguna tidak ditemukan.',
        kind: FailureKind.server,
      );
    }
    return UserModel.fromJson(data);
  }

  AuthSession _sessionFrom(Map<String, dynamic> response) {
    final token = response['token'];
    final data = response['data'];
    if (token is! String ||
        token.isEmpty ||
        data is! Map<String, dynamic>) {
      throw const AppFailure(
        'Respons autentikasi tidak valid.',
        kind: FailureKind.server,
      );
    }
    return AuthSession(token: token, user: UserModel.fromJson(data));
  }
}

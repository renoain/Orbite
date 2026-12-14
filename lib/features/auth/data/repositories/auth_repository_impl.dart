import 'package:orbite/core/error/app_failure.dart';
import 'package:orbite/core/storage/token_storage.dart';
import 'package:orbite/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:orbite/features/auth/domain/entities/user.dart';
import 'package:orbite/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remoteDataSource, this._tokenStorage);

  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;

  @override
  Future<User> login({
    required String email,
    required String password,
  }) async {
    final session = await _remoteDataSource.login(
      email: email,
      password: password,
    );
    await _tokenStorage.save(session.token);
    return session.user;
  }

  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final session = await _remoteDataSource.register(
      name: name,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
    await _tokenStorage.save(session.token);
    return session.user;
  }

  @override
  Future<void> logout() async {
    try {
      await _remoteDataSource.logout();
    } on AppFailure {
      // Token lokal tetap dihapus walau server tidak dapat dihubungi.
    } finally {
      await _tokenStorage.clear();
    }
  }

  @override
  Future<User?> currentUser() async {
    final token = await _tokenStorage.read();
    if (token == null || token.isEmpty) return null;

    try {
      return await _remoteDataSource.me();
    } on AppFailure catch (failure) {
      if (failure.kind == FailureKind.unauthorized) {
        await _tokenStorage.clear();
        return null;
      }
      rethrow;
    }
  }
}

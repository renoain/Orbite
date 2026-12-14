import 'package:flutter_test/flutter_test.dart';
import 'package:orbite/core/error/app_failure.dart';
import 'package:orbite/core/storage/token_storage.dart';
import 'package:orbite/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:orbite/features/auth/data/models/auth_session.dart';
import 'package:orbite/features/auth/data/models/user_model.dart';
import 'package:orbite/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:orbite/features/auth/domain/entities/user.dart';

const _user = UserModel(
  id: 7,
  name: 'Budi',
  email: 'budi@example.com',
);

class _MemoryTokenStorage implements TokenStorage {
  String? token;

  @override
  Future<void> clear() async => token = null;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> save(String token) async => this.token = token;
}

class _FakeRemoteDataSource implements AuthRemoteDataSource {
  Object? logoutError;
  Object? meError;
  int meCalls = 0;
  bool logoutCalled = false;

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async =>
      const AuthSession(token: 'login-token', user: _user);

  @override
  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async =>
      const AuthSession(token: 'register-token', user: _user);

  @override
  Future<void> logout() async {
    logoutCalled = true;
    if (logoutError != null) throw logoutError!;
  }

  @override
  Future<UserModel> me() async {
    meCalls++;
    if (meError != null) throw meError!;
    return _user;
  }
}

void main() {
  late _MemoryTokenStorage storage;
  late _FakeRemoteDataSource remote;
  late AuthRepositoryImpl repository;

  setUp(() {
    storage = _MemoryTokenStorage();
    remote = _FakeRemoteDataSource();
    repository = AuthRepositoryImpl(remote, storage);
  });

  test('login menyimpan token dan mengembalikan user', () async {
    final User user = await repository.login(
      email: 'budi@example.com',
      password: 'password123',
    );

    expect(user.email, 'budi@example.com');
    expect(storage.token, 'login-token');
  });

  test('register menyimpan token dan mengembalikan user', () async {
    final User user = await repository.register(
      name: 'Budi',
      email: 'budi@example.com',
      password: 'password123',
      passwordConfirmation: 'password123',
    );

    expect(user.name, 'Budi');
    expect(storage.token, 'register-token');
  });

  test('logout tetap menghapus token walau server gagal', () async {
    storage.token = 'login-token';
    remote.logoutError = const AppFailure(
      'Tidak dapat terhubung ke server.',
      kind: FailureKind.network,
    );

    await repository.logout();

    expect(remote.logoutCalled, isTrue);
    expect(storage.token, isNull);
  });

  test('currentUser null tanpa token dan tidak memanggil server', () async {
    final user = await repository.currentUser();

    expect(user, isNull);
    expect(remote.meCalls, 0);
  });

  test('currentUser menghapus token saat server membalas 401', () async {
    storage.token = 'expired-token';
    remote.meError = const AppFailure(
      'Unauthenticated.',
      kind: FailureKind.unauthorized,
      statusCode: 401,
    );

    final user = await repository.currentUser();

    expect(user, isNull);
    expect(storage.token, isNull);
  });

  test('currentUser mengembalikan user saat token valid', () async {
    storage.token = 'login-token';

    final user = await repository.currentUser();

    expect(user?.email, 'budi@example.com');
    expect(remote.meCalls, 1);
    expect(storage.token, 'login-token');
  });
}

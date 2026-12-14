import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbite/core/error/app_failure.dart';
import 'package:orbite/features/auth/domain/entities/user.dart';
import 'package:orbite/features/auth/domain/repositories/auth_repository.dart';
import 'package:orbite/features/auth/presentation/pages/login_page.dart';
import 'package:orbite/features/auth/presentation/pages/register_page.dart';

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.loginError, this.registerError});

  final Object? loginError;
  final Object? registerError;
  int loginCalls = 0;
  int registerCalls = 0;

  @override
  Future<User> login({
    required String email,
    required String password,
  }) async {
    loginCalls++;
    if (loginError != null) throw loginError!;
    return User(id: 1, name: 'Budi', email: email);
  }

  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    registerCalls++;
    if (registerError != null) throw registerError!;
    return User(id: 1, name: name, email: email);
  }

  @override
  Future<void> logout() async {}

  @override
  Future<User?> currentUser() async => null;
}

Widget _app(Widget child, {Map<String, WidgetBuilder>? routes}) {
  return MaterialApp(
    home: MediaQuery(
      data: const MediaQueryData(
        size: Size(390, 844),
        textScaler: TextScaler.linear(0.5),
      ),
      child: child,
    ),
    routes: routes ?? const {},
  );
}

Future<void> _setPhoneSize(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('login menampilkan pesan error dari server', (tester) async {
    await _setPhoneSize(tester);
    final repository = _FakeAuthRepository(
      loginError: const AppFailure(
        'Email atau password salah.',
        kind: FailureKind.unauthorized,
        statusCode: 401,
      ),
    );

    await tester.pumpWidget(_app(LoginPage(repository: repository)));
    await tester.enterText(find.byType(TextFormField).at(0), 'budi@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Email atau password salah.'), findsOneWidget);
    expect(repository.loginCalls, 1);
  });

  testWidgets('login berhasil membuka halaman home', (tester) async {
    await _setPhoneSize(tester);
    final repository = _FakeAuthRepository();

    await tester.pumpWidget(
      _app(
        LoginPage(repository: repository),
        routes: {
          '/home': (_) => const Scaffold(body: Text('HOME')),
        },
      ),
    );
    await tester.enterText(find.byType(TextFormField).at(0), 'budi@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('HOME'), findsOneWidget);
    expect(repository.loginCalls, 1);
  });

  testWidgets('register menampilkan pesan error dari server', (tester) async {
    await _setPhoneSize(tester);
    final repository = _FakeAuthRepository(
      registerError: const AppFailure(
        'Email sudah digunakan.',
        kind: FailureKind.badRequest,
        statusCode: 422,
      ),
    );

    await tester.pumpWidget(_app(RegisterPage(repository: repository)));
    await tester.enterText(find.byType(TextFormField).at(0), 'Budi');
    await tester.enterText(find.byType(TextFormField).at(1), 'budi@example.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'password123');
    await tester.enterText(find.byType(TextFormField).at(3), 'password123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Email sudah digunakan.'), findsOneWidget);
    expect(repository.registerCalls, 1);
  });
}

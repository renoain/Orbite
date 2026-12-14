import 'package:orbite/features/auth/domain/entities/user.dart';
import 'package:orbite/features/auth/domain/repositories/auth_repository.dart';

class Register {
  const Register(this._repository);

  final AuthRepository _repository;

  Future<User> call({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) =>
      _repository.register(
        name: name,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
}

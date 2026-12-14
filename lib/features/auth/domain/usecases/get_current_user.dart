import 'package:orbite/features/auth/domain/entities/user.dart';
import 'package:orbite/features/auth/domain/repositories/auth_repository.dart';

class GetCurrentUser {
  const GetCurrentUser(this._repository);

  final AuthRepository _repository;

  Future<User?> call() => _repository.currentUser();
}

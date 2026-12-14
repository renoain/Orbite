import 'package:orbite/features/auth/data/models/user_model.dart';

class AuthSession {
  const AuthSession({
    required this.token,
    required this.user,
  });

  final String token;
  final UserModel user;
}

import 'package:orbite/core/api/api_client.dart';
import 'package:orbite/core/storage/token_storage.dart';
import 'package:orbite/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:orbite/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:orbite/features/auth/domain/repositories/auth_repository.dart';
import 'package:orbite/features/auth/domain/usecases/get_current_user.dart';
import 'package:orbite/features/auth/domain/usecases/login.dart';
import 'package:orbite/features/auth/domain/usecases/logout.dart';
import 'package:orbite/features/auth/domain/usecases/register.dart';
import 'package:orbite/features/progress/data/datasources/progress_remote_data_source.dart';
import 'package:orbite/features/progress/data/repositories/progress_repository_impl.dart';
import 'package:orbite/features/progress/domain/repositories/progress_repository.dart';
import 'package:orbite/features/solar_system/data/datasources/planet_remote_data_source.dart';
import 'package:orbite/features/solar_system/data/repositories/planet_repository_impl.dart';
import 'package:orbite/features/solar_system/domain/repositories/planet_repository.dart';
import 'package:orbite/features/solar_system/domain/usecases/get_interior_layers.dart';
import 'package:orbite/features/solar_system/domain/usecases/get_planet.dart';
import 'package:orbite/features/solar_system/domain/usecases/get_planets.dart';

class AppDependencies {
  const AppDependencies._();

  static final TokenStorage tokenStorage = SecureTokenStorage();

  static final ApiClient apiClient = ApiClient(storage: tokenStorage);

  static final AuthRepository authRepository = AuthRepositoryImpl(
    ApiAuthRemoteDataSource(apiClient),
    tokenStorage,
  );

  static final Login login = Login(authRepository);
  static final Register register = Register(authRepository);
  static final Logout logout = Logout(authRepository);
  static final GetCurrentUser getCurrentUser = GetCurrentUser(authRepository);

  static final ProgressRepository progressRepository =
      ProgressRepositoryImpl(
    ProgressRemoteDataSource(apiClient),
    tokenStorage,
  );

  static final PlanetRepository planetRepository =
      PlanetRepositoryImpl(PlanetRemoteDataSource(apiClient));

  static final GetPlanets getPlanets = GetPlanets(planetRepository);
  static final GetPlanet getPlanet = GetPlanet(planetRepository);
  static final GetInteriorLayers getInteriorLayers =
      GetInteriorLayers(planetRepository);
}

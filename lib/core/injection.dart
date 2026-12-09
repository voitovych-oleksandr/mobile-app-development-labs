import 'package:get_it/get_it.dart';
import 'package:mobile_labs/data/api/api_client.dart';
import 'package:mobile_labs/data/cached_outage_repository.dart';
import 'package:mobile_labs/data/connectivity_network_service.dart';
import 'package:mobile_labs/data/local_auth_repository.dart';
import 'package:mobile_labs/data/local_outage_repository.dart';
import 'package:mobile_labs/data/mock_station.dart';
import 'package:mobile_labs/data/mqtt_telemetry_source.dart';
import 'package:mobile_labs/data/remote_outage_repository.dart';
import 'package:mobile_labs/data/secure_session_store.dart';
import 'package:mobile_labs/domain/repositories/auth_repository.dart';
import 'package:mobile_labs/domain/repositories/outage_repository.dart';
import 'package:mobile_labs/domain/repositories/session_store.dart';
import 'package:mobile_labs/domain/services/network_service.dart';
import 'package:mobile_labs/domain/services/telemetry_source.dart';
import 'package:mobile_labs/logic/auth/auth_cubit.dart';
import 'package:mobile_labs/logic/station/station_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GetIt getIt = GetIt.instance;

/// Викликається один раз у main() до runApp. Єдине місце складання залежностей.
void configureDependencies(SharedPreferences prefs) {
  getIt
    ..registerLazySingleton<SessionStore>(SecureSessionStore.new)
    ..registerLazySingleton<AuthRepository>(
      () => LocalAuthRepository(prefs, getIt<SessionStore>()),
    )
    ..registerLazySingleton<OutageRepository>(
      () => CachedOutageRepository(
        remote: RemoteOutageRepository(ApiClient()),
        cache: LocalOutageRepository(prefs),
      ),
    )
    ..registerLazySingleton<NetworkService>(ConnectivityNetworkService.new)
    ..registerLazySingleton<TelemetrySource>(MqttTelemetrySource.new)
    ..registerLazySingleton<AuthCubit>(
      () => AuthCubit(
        authRepository: getIt<AuthRepository>(),
        networkService: getIt<NetworkService>(),
      ),
    )
    ..registerLazySingleton<StationCubit>(
      () => StationCubit(station: MockStation.station),
    );
}

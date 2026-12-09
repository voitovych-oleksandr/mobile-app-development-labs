import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_labs/core/app_routes.dart';
import 'package:mobile_labs/data/api/api_client.dart';
import 'package:mobile_labs/data/cached_outage_repository.dart';
import 'package:mobile_labs/data/connectivity_network_service.dart';
import 'package:mobile_labs/data/local_auth_repository.dart';
import 'package:mobile_labs/data/local_outage_repository.dart';
import 'package:mobile_labs/data/mock_station.dart';
import 'package:mobile_labs/data/mqtt_telemetry_source.dart';
import 'package:mobile_labs/data/remote_outage_repository.dart';
import 'package:mobile_labs/logic/auth/auth_cubit.dart';
import 'package:mobile_labs/logic/station/station_cubit.dart';
import 'package:mobile_labs/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes/memory_session_store.dart';

void main() {
  testWidgets('застосунок стартує з екрана входу', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final SharedPreferences prefs = (await tester.runAsync(
      SharedPreferences.getInstance,
    ))!;

    final LocalAuthRepository auth = LocalAuthRepository(
      prefs,
      MemorySessionStore(),
    );
    final AuthCubit cubit = AuthCubit(
      authRepository: auth,
      networkService: ConnectivityNetworkService(),
    );
    final StationCubit station = StationCubit(station: MockStation.station);
    final CachedOutageRepository outages = CachedOutageRepository(
      remote: RemoteOutageRepository(ApiClient()),
      cache: LocalOutageRepository(prefs),
    );

    await tester.pumpWidget(
      PowerPlanApp(
        authCubit: cubit,
        stationCubit: station,
        outageRepository: outages,
        networkService: ConnectivityNetworkService(),
        telemetrySource: MqttTelemetrySource(),
        initialRoute: AppRoutes.login,
      ),
    );

    expect(find.text('Увійти'), findsOneWidget);
  });
}

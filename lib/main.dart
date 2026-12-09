import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_labs/core/app_routes.dart';
import 'package:mobile_labs/core/app_theme.dart';
import 'package:mobile_labs/core/injection.dart';
import 'package:mobile_labs/domain/models/user.dart';
import 'package:mobile_labs/domain/repositories/auth_repository.dart';
import 'package:mobile_labs/domain/repositories/outage_repository.dart';
import 'package:mobile_labs/domain/services/network_service.dart';
import 'package:mobile_labs/domain/services/telemetry_source.dart';
import 'package:mobile_labs/logic/auth/auth_cubit.dart';
import 'package:mobile_labs/logic/station/station_cubit.dart';
import 'package:mobile_labs/screens/dashboard_screen.dart';
import 'package:mobile_labs/screens/login_screen.dart';
import 'package:mobile_labs/screens/registration_screen.dart';
import 'package:mobile_labs/screens/user_profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  configureDependencies(prefs);

  // Сесію відновлюємо до створення AuthCubit: він бере поточного користувача.
  // Офлайн автологін дозволено, мережа не перевіряється.
  final User? restored = await getIt<AuthRepository>().restoreSession();

  runApp(
    PowerPlanApp(
      authCubit: getIt<AuthCubit>(),
      stationCubit: getIt<StationCubit>(),
      outageRepository: getIt<OutageRepository>(),
      networkService: getIt<NetworkService>(),
      telemetrySource: getIt<TelemetrySource>(),
      initialRoute: restored == null ? AppRoutes.login : AppRoutes.dashboard,
    ),
  );
}

class PowerPlanApp extends StatelessWidget {
  const PowerPlanApp({
    required this.authCubit,
    required this.stationCubit,
    required this.outageRepository,
    required this.networkService,
    required this.telemetrySource,
    required this.initialRoute,
    super.key,
  });

  final AuthCubit authCubit;
  final StationCubit stationCubit;
  final OutageRepository outageRepository;
  final NetworkService networkService;
  final TelemetrySource telemetrySource;
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthCubit>.value(
      value: authCubit,
      child: BlocProvider<StationCubit>.value(
        value: stationCubit,
        child: MaterialApp(
          title: 'PowerPlan',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          initialRoute: initialRoute,
          routes: <String, WidgetBuilder>{
            AppRoutes.login: (BuildContext context) => const LoginScreen(),
            AppRoutes.registration: (BuildContext context) =>
                const RegistrationScreen(),
            AppRoutes.dashboard: (BuildContext context) => DashboardScreen(
              outageRepository: outageRepository,
              networkService: networkService,
              telemetrySource: telemetrySource,
            ),
            AppRoutes.profile: (BuildContext context) =>
                const UserProfileScreen(),
          },
        ),
      ),
    );
  }
}

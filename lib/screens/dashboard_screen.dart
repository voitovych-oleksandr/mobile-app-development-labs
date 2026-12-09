import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_labs/core/app_routes.dart';
import 'package:mobile_labs/domain/repositories/outage_repository.dart';
import 'package:mobile_labs/domain/services/network_service.dart';
import 'package:mobile_labs/domain/services/telemetry_source.dart';
import 'package:mobile_labs/logic/connectivity/connectivity_cubit.dart';
import 'package:mobile_labs/logic/outages/outages_cubit.dart';
import 'package:mobile_labs/screens/dashboard_content.dart';

/// Кубіти створюються разом з екраном і закриваються при виході з нього.
/// Закриття ConnectivityCubit відключає MQTT.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    required this.outageRepository,
    required this.networkService,
    required this.telemetrySource,
    super.key,
  });

  final OutageRepository outageRepository;
  final NetworkService networkService;
  final TelemetrySource telemetrySource;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OutagesCubit>(
      create: (_) => OutagesCubit(repository: outageRepository)..load(),
      child: BlocProvider<ConnectivityCubit>(
        create: (_) => ConnectivityCubit(
          networkService: networkService,
          telemetrySource: telemetrySource,
        )..start(),
        child: Scaffold(
          appBar: AppBar(
            title: const Text('PowerPlan'),
            actions: <Widget>[
              IconButton(
                icon: const Icon(Icons.person),
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.profile),
              ),
            ],
          ),
          body: const DashboardContent(),
        ),
      ),
    );
  }
}

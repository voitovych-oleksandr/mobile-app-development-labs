import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_labs/core/app_spacing.dart';
import 'package:mobile_labs/logic/connectivity/connectivity_cubit.dart';
import 'package:mobile_labs/logic/connectivity/connectivity_state.dart';
import 'package:mobile_labs/logic/outages/outages_cubit.dart';
import 'package:mobile_labs/widgets/offline_banner.dart';
import 'package:mobile_labs/widgets/outages_section.dart';
import 'package:mobile_labs/widgets/station_outputs.dart';
import 'package:mobile_labs/widgets/station_overview.dart';
import 'package:mobile_labs/widgets/telemetry_card.dart';

class DashboardContent extends StatelessWidget {
  const DashboardContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<ConnectivityCubit, ConnectivityState>(
      // Перехід з офлайну в онлайн: список відключень міг змінитися на сервері.
      listenWhen: (ConnectivityState prev, ConnectivityState curr) =>
          !prev.online && curr.online,
      listener: (BuildContext context, ConnectivityState state) =>
          context.read<OutagesCubit>().load(),
      child: BlocBuilder<ConnectivityCubit, ConnectivityState>(
        builder: (BuildContext context, ConnectivityState state) {
          return Column(
            children: <Widget>[
              if (!state.online) const OfflineBanner(),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          const StationOverview(),
                          const SizedBox(height: AppSpacing.md),
                          TelemetryCard(
                            connected: state.mqttConnected,
                            reading: state.reading,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          const StationOutputs(),
                          const SizedBox(height: AppSpacing.lg),
                          const OutagesSection(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

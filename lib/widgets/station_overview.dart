import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_labs/core/app_spacing.dart';
import 'package:mobile_labs/data/power_station.dart';
import 'package:mobile_labs/logic/station/station_cubit.dart';
import 'package:mobile_labs/logic/station/station_state.dart';
import 'package:mobile_labs/widgets/battery_indicator.dart';
import 'package:mobile_labs/widgets/energy_flow_card.dart';

class StationOverview extends StatelessWidget {
  const StationOverview({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StationCubit, StationState>(
      builder: (BuildContext context, StationState state) {
        final PowerStation station = state.station;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            BatteryIndicator(percent: station.batteryPercent),
            const SizedBox(height: AppSpacing.md),
            EnergyFlowCard(
              inputWatts: station.inputWatts,
              outputWatts: station.outputWatts,
              consumptionWatts: station.consumptionWatts,
            ),
          ],
        );
      },
    );
  }
}

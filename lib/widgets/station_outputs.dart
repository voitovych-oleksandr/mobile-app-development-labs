import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_labs/core/app_spacing.dart';
import 'package:mobile_labs/data/power_station.dart';
import 'package:mobile_labs/logic/station/station_cubit.dart';
import 'package:mobile_labs/logic/station/station_state.dart';
import 'package:mobile_labs/widgets/output_card.dart';

class StationOutputs extends StatelessWidget {
  const StationOutputs({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StationCubit, StationState>(
      builder: (BuildContext context, StationState state) {
        final List<OutputPort> ports = state.station.outputs;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Виходи станції',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            ...List<Widget>.generate(ports.length, (int i) {
              final OutputPort port = ports[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: OutputCard(
                  name: port.name,
                  subtitle: port.subtitle,
                  icon: port.icon,
                  isOn: state.outputsOn[i],
                  onToggle: () => context.read<StationCubit>().toggleOutput(i),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

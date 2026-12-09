import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_labs/data/power_station.dart';
import 'package:mobile_labs/logic/station/station_state.dart';

class StationCubit extends Cubit<StationState> {
  StationCubit({required PowerStation station})
    : super(
        StationState(
          station: station,
          outputsOn: List<bool>.unmodifiable(
            station.outputs.map((OutputPort port) => port.isOn),
          ),
        ),
      );

  void toggleOutput(int index) {
    final List<bool> next = <bool>[...state.outputsOn];
    next[index] = !next[index];
    emit(
      StationState(
        station: state.station,
        outputsOn: List<bool>.unmodifiable(next),
      ),
    );
  }
}

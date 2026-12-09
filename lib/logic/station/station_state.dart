import 'package:equatable/equatable.dart';
import 'package:mobile_labs/data/power_station.dart';

class StationState extends Equatable {
  const StationState({required this.station, required this.outputsOn});

  final PowerStation station;

  /// Стан перемикачів виходів, за індексом у station.outputs.
  final List<bool> outputsOn;

  @override
  List<Object?> get props => <Object?>[station, outputsOn];
}

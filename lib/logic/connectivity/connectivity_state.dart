import 'package:equatable/equatable.dart';
import 'package:mobile_labs/domain/models/telemetry_reading.dart';

class ConnectivityState extends Equatable {
  const ConnectivityState({
    this.online = true,
    this.mqttConnected = false,
    this.reading,
  });

  final bool online;
  final bool mqttConnected;
  final TelemetryReading? reading;

  ConnectivityState copyWith({
    bool? online,
    bool? mqttConnected,
    TelemetryReading? reading,
  }) {
    return ConnectivityState(
      online: online ?? this.online,
      mqttConnected: mqttConnected ?? this.mqttConnected,
      reading: reading ?? this.reading,
    );
  }

  @override
  List<Object?> get props => <Object?>[online, mqttConnected, reading];
}

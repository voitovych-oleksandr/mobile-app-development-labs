import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_labs/domain/models/telemetry_reading.dart';
import 'package:mobile_labs/domain/services/network_service.dart';
import 'package:mobile_labs/domain/services/telemetry_source.dart';
import 'package:mobile_labs/logic/connectivity/connectivity_state.dart';

class ConnectivityCubit extends Cubit<ConnectivityState> {
  ConnectivityCubit({
    required this.networkService,
    required this.telemetrySource,
  }) : super(const ConnectivityState());

  final NetworkService networkService;
  final TelemetrySource telemetrySource;

  StreamSubscription<TelemetryReading>? _readingSub;
  StreamSubscription<bool>? _networkSub;

  /// Викликається один раз, коли відкривається дашборд.
  Future<void> start() async {
    _readingSub = telemetrySource.readings.listen(_onReading);
    _networkSub = networkService.onlineChanges.listen(_onNetworkChanged);

    // Потік мережі не надсилає поточний стан, тому читаємо його разово.
    final bool current = await networkService.isOnline();
    await _onNetworkChanged(current);
  }

  void _onReading(TelemetryReading reading) {
    emit(state.copyWith(reading: reading));
  }

  Future<void> _onNetworkChanged(bool online) async {
    emit(state.copyWith(online: online));

    if (online) {
      final bool connected = await telemetrySource.connect();
      if (isClosed) return;
      emit(state.copyWith(mqttConnected: connected));
    } else {
      await telemetrySource.disconnect();
      if (isClosed) return;
      emit(state.copyWith(mqttConnected: false));
    }
  }

  @override
  Future<void> close() async {
    await _readingSub?.cancel();
    await _networkSub?.cancel();
    await telemetrySource.disconnect();
    return super.close();
  }
}

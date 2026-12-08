import 'dart:async';

import 'package:mobile_labs/domain/models/telemetry_reading.dart';
import 'package:mobile_labs/domain/services/network_service.dart';
import 'package:mobile_labs/domain/services/telemetry_source.dart';

/// Стан мережі та MQTT для дашборда. Не знає про віджети:
/// після кожної зміни викликає [onChanged], а при відновленні зв'язку
/// викликає [onReconnected], щоб перечитати дані з сервера.
class DashboardMonitor {
  DashboardMonitor({
    required this.networkService,
    required this.telemetrySource,
    required this.onChanged,
    required this.onReconnected,
  });

  final NetworkService networkService;
  final TelemetrySource telemetrySource;
  final void Function() onChanged;
  final void Function() onReconnected;

  bool _online = true;
  bool _mqttConnected = false;
  TelemetryReading? _lastReading;

  StreamSubscription<TelemetryReading>? _readingSub;
  StreamSubscription<bool>? _networkSub;
  bool _disposed = false;

  bool get online => _online;
  bool get mqttConnected => _mqttConnected;
  TelemetryReading? get lastReading => _lastReading;

  Future<void> start() async {
    _readingSub = telemetrySource.readings.listen(_onReading);
    _networkSub = networkService.onlineChanges.listen(_onNetworkChanged);

    // Потік мережі не надсилає поточний стан, тому читаємо його разово.
    final bool current = await networkService.isOnline();
    await _onNetworkChanged(current);
  }

  void dispose() {
    _disposed = true;
    _readingSub?.cancel();
    _networkSub?.cancel();
    unawaited(telemetrySource.disconnect());
  }

  void _onReading(TelemetryReading reading) {
    if (_disposed) return;
    _lastReading = reading;
    onChanged();
  }

  Future<void> _onNetworkChanged(bool isOnline) async {
    if (_disposed) return;
    final bool wasOnline = _online;
    _online = isOnline;
    onChanged();

    if (isOnline) {
      // Перехід з офлайну в онлайн: дані з сервера могли змінитися.
      if (!wasOnline) onReconnected();
      final bool connected = await telemetrySource.connect();
      if (_disposed) return;
      _mqttConnected = connected;
    } else {
      await telemetrySource.disconnect();
      if (_disposed) return;
      _mqttConnected = false;
    }
    onChanged();
  }
}

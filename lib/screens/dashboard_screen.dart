import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mobile_labs/core/app_routes.dart';
import 'package:mobile_labs/core/app_spacing.dart';
import 'package:mobile_labs/data/mock_station.dart';
import 'package:mobile_labs/data/power_station.dart';
import 'package:mobile_labs/domain/errors/domain_exception.dart';
import 'package:mobile_labs/domain/models/outage_slot.dart';
import 'package:mobile_labs/domain/models/telemetry_reading.dart';
import 'package:mobile_labs/domain/repositories/outage_repository.dart';
import 'package:mobile_labs/domain/services/network_service.dart';
import 'package:mobile_labs/domain/services/telemetry_source.dart';
import 'package:mobile_labs/widgets/battery_indicator.dart';
import 'package:mobile_labs/widgets/energy_flow_card.dart';
import 'package:mobile_labs/widgets/offline_banner.dart';
import 'package:mobile_labs/widgets/outage_form_dialog.dart';
import 'package:mobile_labs/widgets/outage_schedule_bar.dart';
import 'package:mobile_labs/widgets/output_card.dart';
import 'package:mobile_labs/widgets/telemetry_card.dart';

class DashboardScreen extends StatefulWidget {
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
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<OutageSlot> _outages = const <OutageSlot>[];
  bool _isLoading = true;

  bool _online = true;
  bool _mqttConnected = false;
  TelemetryReading? _lastReading;

  StreamSubscription<TelemetryReading>? _readingSub;
  StreamSubscription<bool>? _networkSub;

  @override
  void initState() {
    super.initState();
    _load();
    unawaited(_startMonitoring());
  }

  @override
  void dispose() {
    _readingSub?.cancel();
    _networkSub?.cancel();
    unawaited(widget.telemetrySource.disconnect());
    super.dispose();
  }

  Future<void> _load() async {
    final List<OutageSlot> items = await widget.outageRepository.getAll();
    if (!mounted) return;
    setState(() {
      _outages = items;
      _isLoading = false;
    });
  }

  Future<void> _startMonitoring() async {
    _readingSub = widget.telemetrySource.readings.listen(_onReading);
    _networkSub = widget.networkService.onlineChanges.listen(_onNetworkChanged);

    // Потік мережі не надсилає поточний стан, тому читаємо його разово.
    final bool online = await widget.networkService.isOnline();
    if (!mounted) return;
    await _onNetworkChanged(online);
  }

  void _onReading(TelemetryReading reading) {
    if (!mounted) return;
    setState(() => _lastReading = reading);
  }

  Future<void> _onNetworkChanged(bool online) async {
    if (!mounted) return;
    setState(() => _online = online);

    if (online) {
      final bool connected = await widget.telemetrySource.connect();
      if (!mounted) return;
      setState(() => _mqttConnected = connected);
    } else {
      await widget.telemetrySource.disconnect();
      if (!mounted) return;
      setState(() => _mqttConnected = false);
    }
  }

  Future<void> _openForm(OutageSlot? existing) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final OutageSlot? result = await showDialog<OutageSlot>(
      context: context,
      builder: (BuildContext context) => OutageFormDialog(initial: existing),
    );
    if (result == null) return;

    try {
      if (existing == null) {
        await widget.outageRepository.add(result);
      } else {
        await widget.outageRepository.update(result);
      }
      if (!mounted) return;
      await _load();
    } on DomainException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _delete(OutageSlot slot) async {
    await widget.outageRepository.delete(slot.id);
    if (!mounted) return;
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    const PowerStation station = MockStation.station;
    final TextTheme text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PowerPlan'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.profile),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          if (!_online) const OfflineBanner(),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      BatteryIndicator(percent: station.batteryPercent),
                      const SizedBox(height: AppSpacing.md),
                      EnergyFlowCard(
                        inputWatts: station.inputWatts,
                        outputWatts: station.outputWatts,
                        consumptionWatts: station.consumptionWatts,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TelemetryCard(
                        connected: _mqttConnected,
                        reading: _lastReading,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text('Виходи станції', style: text.titleMedium),
                      const SizedBox(height: AppSpacing.sm),
                      ...station.outputs.map<Widget>(
                        (OutputPort port) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: OutputCard(
                            name: port.name,
                            subtitle: port.subtitle,
                            icon: port.icon,
                            initiallyOn: port.isOn,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      OutageScheduleBar(outages: _outages),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text('Відключення', style: text.titleMedium),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add),
                            tooltip: 'Додати',
                            onPressed: () => _openForm(null),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (_isLoading)
                        const Center(child: CircularProgressIndicator())
                      else if (_outages.isEmpty)
                        const Text('Записів немає')
                      else
                        ..._outages.map<Widget>(
                          (OutageSlot slot) => Card(
                            margin: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: ListTile(
                              title: Text(
                                '${slot.startHour}:00 – ${slot.endHour}:00',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined),
                                    tooltip: 'Редагувати',
                                    onPressed: () => _openForm(slot),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    tooltip: 'Видалити',
                                    onPressed: () => _delete(slot),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:mobile_labs/core/app_spacing.dart';
import 'package:mobile_labs/data/mock_station.dart';
import 'package:mobile_labs/data/power_station.dart';
import 'package:mobile_labs/domain/models/outage_slot.dart';
import 'package:mobile_labs/screens/dashboard_monitor.dart';
import 'package:mobile_labs/widgets/battery_indicator.dart';
import 'package:mobile_labs/widgets/energy_flow_card.dart';
import 'package:mobile_labs/widgets/offline_banner.dart';
import 'package:mobile_labs/widgets/outages_section.dart';
import 'package:mobile_labs/widgets/output_card.dart';
import 'package:mobile_labs/widgets/telemetry_card.dart';

class DashboardContent extends StatelessWidget {
  const DashboardContent({
    required this.monitor,
    required this.outagesFuture,
    required this.onAdd,
    required this.onRetry,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final DashboardMonitor monitor;
  final Future<List<OutageSlot>> outagesFuture;
  final VoidCallback onAdd;
  final VoidCallback onRetry;
  final void Function(OutageSlot slot) onEdit;
  final void Function(OutageSlot slot) onDelete;

  @override
  Widget build(BuildContext context) {
    const PowerStation station = MockStation.station;
    final TextTheme text = Theme.of(context).textTheme;

    return Column(
      children: <Widget>[
        if (!monitor.online) const OfflineBanner(),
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
                      connected: monitor.mqttConnected,
                      reading: monitor.lastReading,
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
                    OutagesSection(
                      future: outagesFuture,
                      onAdd: onAdd,
                      onRetry: onRetry,
                      onEdit: onEdit,
                      onDelete: onDelete,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

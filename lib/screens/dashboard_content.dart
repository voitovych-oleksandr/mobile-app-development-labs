import 'package:material_ui/material_ui.dart';
import 'package:mobile_labs/core/app_spacing.dart';
import 'package:mobile_labs/domain/models/outage_slot.dart';
import 'package:mobile_labs/screens/dashboard_monitor.dart';
import 'package:mobile_labs/widgets/offline_banner.dart';
import 'package:mobile_labs/widgets/outages_section.dart';
import 'package:mobile_labs/widgets/station_outputs.dart';
import 'package:mobile_labs/widgets/station_overview.dart';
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
                    const StationOverview(),
                    const SizedBox(height: AppSpacing.md),
                    TelemetryCard(
                      connected: monitor.mqttConnected,
                      reading: monitor.lastReading,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const StationOutputs(),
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

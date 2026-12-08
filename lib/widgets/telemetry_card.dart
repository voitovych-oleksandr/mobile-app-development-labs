import 'package:material_ui/material_ui.dart';
import 'package:mobile_labs/core/app_colors.dart';
import 'package:mobile_labs/core/app_spacing.dart';
import 'package:mobile_labs/domain/models/telemetry_reading.dart';

class TelemetryCard extends StatelessWidget {
  const TelemetryCard({
    required this.connected,
    required this.reading,
    super.key,
  });

  final bool connected;
  final TelemetryReading? reading;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final String? payload = reading?.payload;
    final String status = connected
        ? 'Брокер підключено'
        : 'Немає підключення до брокера';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: <Widget>[
            Icon(
              Icons.thermostat,
              size: 32,
              color: connected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Температура (MQTT)', style: text.titleSmall),
                  Text(
                    payload == null ? 'Очікуємо дані' : '$payload °C',
                    style: text.headlineSmall,
                  ),
                  Text(
                    status,
                    style: text.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

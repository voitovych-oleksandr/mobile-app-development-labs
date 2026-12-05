import 'package:material_ui/material_ui.dart';
import 'package:mobile_labs/core/app_colors.dart';
import 'package:mobile_labs/core/app_spacing.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.danger,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: const Row(
        children: <Widget>[
          Icon(Icons.wifi_off, color: AppColors.surface, size: 20),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Немає інтернету. Дані можуть бути застарілими.',
              style: TextStyle(color: AppColors.surface),
            ),
          ),
        ],
      ),
    );
  }
}

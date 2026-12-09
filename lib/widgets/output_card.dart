import 'package:material_ui/material_ui.dart';
import 'package:mobile_labs/core/app_colors.dart';
import 'package:mobile_labs/core/app_spacing.dart';

/// Stateless: стан перемикача приходить зі StationCubit через параметри.
class OutputCard extends StatelessWidget {
  const OutputCard({
    required this.name,
    required this.icon,
    required this.subtitle,
    required this.isOn,
    required this.onToggle,
    super.key,
  });

  final String name;
  final IconData icon;
  final String subtitle;
  final bool isOn;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final Color accent = isOn ? AppColors.primary : AppColors.textSecondary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: <Widget>[
            Icon(icon, color: accent, size: 32),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    name,
                    style: Theme.of(context).textTheme.titleMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(color: AppColors.textSecondary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Switch(value: isOn, onChanged: (_) => onToggle()),
          ],
        ),
      ),
    );
  }
}

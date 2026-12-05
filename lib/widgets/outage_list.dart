import 'package:material_ui/material_ui.dart';
import 'package:mobile_labs/core/app_spacing.dart';
import 'package:mobile_labs/domain/models/outage_slot.dart';

class OutageList extends StatelessWidget {
  const OutageList({
    required this.outages,
    required this.isLoading,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final List<OutageSlot> outages;
  final bool isLoading;
  final void Function(OutageSlot slot) onEdit;
  final void Function(OutageSlot slot) onDelete;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (outages.isEmpty) {
      return const Text('Записів немає');
    }

    return Column(
      children: <Widget>[
        for (final OutageSlot slot in outages)
          Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: ListTile(
              title: Text('${slot.startHour}:00 – ${slot.endHour}:00'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: 'Редагувати',
                    onPressed: () => onEdit(slot),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Видалити',
                    onPressed: () => onDelete(slot),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

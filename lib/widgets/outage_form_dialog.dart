import 'package:material_ui/material_ui.dart';
import 'package:mobile_labs/core/app_spacing.dart';
import 'package:mobile_labs/domain/models/outage_draft.dart';
import 'package:mobile_labs/domain/models/outage_slot.dart';
import 'package:mobile_labs/widgets/app_text_field.dart';

/// StatefulWidget лише для TextEditingController (дозволений виняток).
class OutageFormDialog extends StatefulWidget {
  const OutageFormDialog({this.initial, super.key});

  final OutageSlot? initial;

  @override
  State<OutageFormDialog> createState() => _OutageFormDialogState();
}

class _OutageFormDialogState extends State<OutageFormDialog> {
  late final TextEditingController _startController;
  late final TextEditingController _endController;

  @override
  void initState() {
    super.initState();
    _startController = TextEditingController(
      text: widget.initial?.startHour.toString() ?? '',
    );
    _endController = TextEditingController(
      text: widget.initial?.endHour.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  void _save() {
    Navigator.of(context).pop(
      OutageDraft(
        id: widget.initial?.id,
        start: _startController.text,
        end: _endController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.initial == null ? 'Нове відключення' : 'Редагувати відключення',
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppTextField(
            label: 'Початок (година)',
            controller: _startController,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Кінець (година)',
            controller: _endController,
            keyboardType: TextInputType.number,
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Скасувати'),
        ),
        ElevatedButton(onPressed: _save, child: const Text('Зберегти')),
      ],
    );
  }
}

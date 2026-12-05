import 'package:material_ui/material_ui.dart';
import 'package:mobile_labs/core/app_spacing.dart';
import 'package:mobile_labs/domain/errors/domain_exception.dart';
import 'package:mobile_labs/domain/models/outage_slot.dart';
import 'package:mobile_labs/widgets/outage_list.dart';
import 'package:mobile_labs/widgets/outage_schedule_bar.dart';

/// Розділ відключень. Стани Loading, Success і Error показує FutureBuilder:
/// екран передає лише Future і колбеки.
class OutagesSection extends StatelessWidget {
  const OutagesSection({
    required this.future,
    required this.onAdd,
    required this.onRetry,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final Future<List<OutageSlot>> future;
  final VoidCallback onAdd;
  final VoidCallback onRetry;
  final void Function(OutageSlot slot) onEdit;
  final void Function(OutageSlot slot) onDelete;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return FutureBuilder<List<OutageSlot>>(
      future: future,
      builder: (BuildContext context, AsyncSnapshot<List<OutageSlot>> snap) {
        final List<OutageSlot>? outages = snap.data;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (outages != null) ...<Widget>[
              OutageScheduleBar(outages: outages),
              const SizedBox(height: AppSpacing.lg),
            ],
            Row(
              children: <Widget>[
                Expanded(child: Text('Відключення', style: text.titleMedium)),
                IconButton(
                  icon: const Icon(Icons.add),
                  tooltip: 'Додати',
                  onPressed: onAdd,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            _body(snap),
          ],
        );
      },
    );
  }

  Widget _body(AsyncSnapshot<List<OutageSlot>> snap) {
    final List<OutageSlot>? outages = snap.data;
    if (outages != null) {
      return OutageList(outages: outages, onEdit: onEdit, onDelete: onDelete);
    }
    if (snap.hasError) {
      return _ErrorView(message: _messageFor(snap.error), onRetry: onRetry);
    }
    return const Center(child: CircularProgressIndicator());
  }

  String _messageFor(Object? error) => error is DomainException
      ? error.message
      : 'Не вдалося завантажити відключення.';
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(message, textAlign: TextAlign.center),
        TextButton(onPressed: onRetry, child: const Text('Повторити')),
      ],
    );
  }
}

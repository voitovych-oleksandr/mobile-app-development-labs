import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_labs/core/app_spacing.dart';
import 'package:mobile_labs/domain/models/outage_slot.dart';
import 'package:mobile_labs/logic/outages/outages_cubit.dart';
import 'package:mobile_labs/logic/outages/outages_state.dart';
import 'package:mobile_labs/widgets/outage_form_dialog.dart';
import 'package:mobile_labs/widgets/outage_list.dart';
import 'package:mobile_labs/widgets/outage_schedule_bar.dart';

/// Розділ відключень. Дані приходять зі OutagesCubit. Віджет лише надсилає
/// події (load, add, update, delete) і показує стан.
class OutagesSection extends StatelessWidget {
  const OutagesSection({super.key});

  Future<void> _openForm(BuildContext context, OutageSlot? existing) async {
    final OutageSlot? result = await showDialog<OutageSlot>(
      context: context,
      builder: (BuildContext dialogContext) =>
          OutageFormDialog(initial: existing),
    );
    if (result == null || !context.mounted) return;
    final OutagesCubit cubit = context.read<OutagesCubit>();
    if (existing == null) {
      await cubit.add(result);
    } else {
      await cubit.update(result);
    }
  }

  void _onActionError(BuildContext context, OutagesState state) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(state.actionError ?? '')));
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return BlocListener<OutagesCubit, OutagesState>(
      listenWhen: (OutagesState prev, OutagesState curr) =>
          curr.actionError != null,
      listener: _onActionError,
      child: BlocBuilder<OutagesCubit, OutagesState>(
        builder: (BuildContext context, OutagesState state) {
          final List<OutageSlot>? outages = state.outages;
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
                    onPressed: () => _openForm(context, null),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              _body(context, state),
            ],
          );
        },
      ),
    );
  }

  Widget _body(BuildContext context, OutagesState state) {
    final List<OutageSlot>? outages = state.outages;
    if (outages != null) {
      return OutageList(
        outages: outages,
        onEdit: (OutageSlot slot) => _openForm(context, slot),
        onDelete: (OutageSlot slot) =>
            context.read<OutagesCubit>().delete(slot.id),
      );
    }
    final String? error = state.loadError;
    if (error != null) {
      return _ErrorView(
        message: error,
        onRetry: () => context.read<OutagesCubit>().load(),
      );
    }
    return const Center(child: CircularProgressIndicator());
  }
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

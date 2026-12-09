import 'package:equatable/equatable.dart';
import 'package:mobile_labs/domain/models/outage_slot.dart';

enum OutagesStatus { initial, loading, loaded, failure }

class OutagesState extends Equatable {
  const OutagesState({
    this.status = OutagesStatus.initial,
    this.outages,
    this.loadError,
    this.actionError,
  });

  final OutagesStatus status;

  /// Останній успішний список. Лишається на екрані під час завантаження.
  final List<OutageSlot>? outages;

  /// Текст помилки завантаження, коли списку ще немає.
  final String? loadError;

  /// Текст помилки add, update або delete для SnackBar.
  final String? actionError;

  OutagesState copyWith({
    OutagesStatus? status,
    List<OutageSlot>? outages,
    String? loadError,
    String? actionError,
    bool clearActionError = false,
  }) {
    return OutagesState(
      status: status ?? this.status,
      outages: outages ?? this.outages,
      loadError: loadError ?? this.loadError,
      actionError: clearActionError ? null : actionError ?? this.actionError,
    );
  }

  @override
  List<Object?> get props => <Object?>[status, outages, loadError, actionError];
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_labs/domain/errors/domain_exception.dart';
import 'package:mobile_labs/domain/models/outage_draft.dart';
import 'package:mobile_labs/domain/models/outage_slot.dart';
import 'package:mobile_labs/domain/repositories/outage_repository.dart';
import 'package:mobile_labs/domain/validators/validators.dart';
import 'package:mobile_labs/logic/outages/outages_state.dart';

const String _loadFailed = 'Не вдалося завантажити відключення.';
const String _notNumbers = 'Введіть години цілими числами';

class OutagesCubit extends Cubit<OutagesState> {
  OutagesCubit({required this.repository}) : super(const OutagesState());

  final OutageRepository repository;

  Future<void> load() async {
    emit(state.copyWith(status: OutagesStatus.loading));
    await _fetch();
  }

  /// Перевіряє дані форми. Некоректні дані не доходять до репозиторію.
  Future<void> save(OutageDraft draft) async {
    final int? start = int.tryParse(draft.start);
    final int? end = int.tryParse(draft.end);
    if (start == null || end == null) {
      _fail(_notNumbers);
      return;
    }
    final String? error = OutageValidator.range(start, end);
    if (error != null) {
      _fail(error);
      return;
    }
    final OutageSlot slot = OutageSlot(
      id: draft.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      startHour: start,
      endHour: end,
    );
    if (draft.id == null) {
      await add(slot);
    } else {
      await update(slot);
    }
  }

  Future<void> add(OutageSlot slot) => _mutate(() => repository.add(slot));

  Future<void> update(OutageSlot slot) =>
      _mutate(() => repository.update(slot));

  Future<void> delete(String id) => _mutate(() => repository.delete(id));

  Future<void> _fetch() async {
    try {
      final List<OutageSlot> list = await repository.getAll();
      if (isClosed) return;
      emit(OutagesState(status: OutagesStatus.loaded, outages: list));
    } on DomainException catch (e) {
      _failLoad(e.message);
    } catch (_) {
      _failLoad(_loadFailed);
    }
  }

  /// Помилку скидаємо лише якщо вона є, щоб не було зайвих станів.
  /// Однакова помилка двічі поспіль все одно змінить стан.
  Future<void> _mutate(Future<void> Function() action) async {
    _clearActionError();
    try {
      await action();
    } on DomainException catch (e) {
      _fail(e.message);
      return;
    }
    await _fetch();
  }

  void _clearActionError() {
    if (state.actionError != null) {
      emit(state.copyWith(clearActionError: true));
    }
  }

  void _fail(String message) {
    _clearActionError();
    if (!isClosed) emit(state.copyWith(actionError: message));
  }

  void _failLoad(String message) {
    if (isClosed) return;
    emit(state.copyWith(status: OutagesStatus.failure, loadError: message));
  }
}

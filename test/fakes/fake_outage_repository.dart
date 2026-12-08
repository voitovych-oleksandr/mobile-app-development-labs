import 'package:mobile_labs/domain/errors/domain_exception.dart';
import 'package:mobile_labs/domain/models/outage_slot.dart';
import 'package:mobile_labs/domain/repositories/outage_repository.dart';

/// Підміна віддаленого репозиторію: повертає список або кидає помилку
/// і запам'ятовує, які методи викликали.
class FakeOutageRepository implements OutageRepository {
  FakeOutageRepository({List<OutageSlot>? items, this.error})
    : items = items ?? <OutageSlot>[];

  final List<OutageSlot> items;
  final DomainException? error;
  final List<String> calls = <String>[];

  @override
  Future<List<OutageSlot>> getAll() async {
    calls.add('getAll');
    final DomainException? failure = error;
    if (failure != null) throw failure;
    return items;
  }

  @override
  Future<void> add(OutageSlot slot) async => calls.add('add:${slot.id}');

  @override
  Future<void> update(OutageSlot slot) async => calls.add('update:${slot.id}');

  @override
  Future<void> delete(String id) async => calls.add('delete:$id');
}

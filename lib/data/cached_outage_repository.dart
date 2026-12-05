import 'package:mobile_labs/domain/errors/domain_exception.dart';
import 'package:mobile_labs/domain/models/outage_slot.dart';
import 'package:mobile_labs/domain/repositories/outage_cache.dart';
import 'package:mobile_labs/domain/repositories/outage_repository.dart';

/// Offline-first: спершу сервер, при успіху кеш оновлюється. Якщо сервер
/// недоступний, віддаємо останній кеш. Без кешу помилка йде в UI.
class CachedOutageRepository implements OutageRepository {
  CachedOutageRepository({required this.remote, required this.cache});

  final OutageRepository remote;
  final OutageCache cache;

  @override
  Future<List<OutageSlot>> getAll() async {
    try {
      final List<OutageSlot> fresh = await remote.getAll();
      await cache.write(fresh);
      return fresh;
    } on DomainException {
      final List<OutageSlot>? cached = await cache.read();
      if (cached == null) rethrow;
      return cached;
    }
  }

  // Зміни тільки на сервері. Без інтернету вони не пройдуть, і користувач
  // побачить помилку зі SnackBar.
  @override
  Future<void> add(OutageSlot slot) => remote.add(slot);

  @override
  Future<void> update(OutageSlot slot) => remote.update(slot);

  @override
  Future<void> delete(String id) => remote.delete(id);
}

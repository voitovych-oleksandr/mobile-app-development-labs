import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_labs/data/cached_outage_repository.dart';
import 'package:mobile_labs/domain/errors/domain_exception.dart';
import 'package:mobile_labs/domain/models/outage_slot.dart';

import '../fakes/fake_outage_repository.dart';
import '../fakes/memory_outage_cache.dart';

const OutageSlot _old = OutageSlot(id: '1', startHour: 8, endHour: 12);
const OutageSlot _fresh = OutageSlot(id: '2', startHour: 16, endHour: 20);
const DomainException _offline = DomainException(
  'Сервер недоступний. Перевірте інтернет.',
);

void main() {
  test('успіх віддає свіжі дані і оновлює кеш', () async {
    final FakeOutageRepository remote = FakeOutageRepository(
      items: <OutageSlot>[_fresh],
    );
    final MemoryOutageCache cache = MemoryOutageCache(
      stored: <OutageSlot>[_old],
    );
    final CachedOutageRepository repo = CachedOutageRepository(
      remote: remote,
      cache: cache,
    );

    final List<OutageSlot> result = await repo.getAll();

    expect(result, <OutageSlot>[_fresh]);
    expect(cache.stored, <OutageSlot>[_fresh]);
    expect(cache.writes, 1);
  });

  test('немає мережі: віддає кеш і не перезаписує його', () async {
    final FakeOutageRepository remote = FakeOutageRepository(error: _offline);
    final MemoryOutageCache cache = MemoryOutageCache(
      stored: <OutageSlot>[_old],
    );
    final CachedOutageRepository repo = CachedOutageRepository(
      remote: remote,
      cache: cache,
    );

    final List<OutageSlot> result = await repo.getAll();

    expect(result, <OutageSlot>[_old]);
    expect(cache.writes, 0);
  });

  test('немає мережі і кеш порожній: помилка йде в UI', () async {
    final FakeOutageRepository remote = FakeOutageRepository(error: _offline);
    final CachedOutageRepository repo = CachedOutageRepository(
      remote: remote,
      cache: MemoryOutageCache(),
    );

    await expectLater(repo.getAll(), throwsA(isA<DomainException>()));
  });

  test('add, update і delete йдуть тільки на сервер', () async {
    final FakeOutageRepository remote = FakeOutageRepository();
    final MemoryOutageCache cache = MemoryOutageCache(
      stored: <OutageSlot>[_old],
    );
    final CachedOutageRepository repo = CachedOutageRepository(
      remote: remote,
      cache: cache,
    );

    await repo.add(_fresh);
    await repo.update(_fresh);
    await repo.delete('1');

    expect(remote.calls, <String>['add:2', 'update:2', 'delete:1']);
    expect(cache.writes, 0);
    expect(cache.stored, <OutageSlot>[_old]);
  });
}

import 'package:mobile_labs/domain/models/outage_slot.dart';
import 'package:mobile_labs/domain/repositories/outage_cache.dart';

/// Кеш у пам'яті. Лічильник writes показує, чи оновлювався кеш.
class MemoryOutageCache implements OutageCache {
  MemoryOutageCache({this.stored});

  List<OutageSlot>? stored;
  int writes = 0;

  @override
  Future<List<OutageSlot>?> read() async => stored;

  @override
  Future<void> write(List<OutageSlot> items) async {
    writes += 1;
    stored = List<OutageSlot>.of(items);
  }
}

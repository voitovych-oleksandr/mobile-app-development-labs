import 'package:mobile_labs/domain/models/outage_slot.dart';

/// Локальна копія відключень для роботи без інтернету.
abstract interface class OutageCache {
  /// Повертає null, якщо кеш ще ніколи не заповнювався.
  Future<List<OutageSlot>?> read();

  /// Замінює весь кеш новим списком із сервера.
  Future<void> write(List<OutageSlot> items);
}

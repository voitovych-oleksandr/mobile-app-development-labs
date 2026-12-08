import 'dart:convert';

import 'package:mobile_labs/domain/models/outage_slot.dart';
import 'package:mobile_labs/domain/repositories/outage_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Кеш відключень у shared_preferences. Початкових записів немає: порожній
/// кеш означає порожній список, а не вигадані дані.
class LocalOutageRepository implements OutageCache {
  LocalOutageRepository(this._prefs);

  static const String _key = 'outages.cache';

  final SharedPreferences _prefs;

  @override
  Future<List<OutageSlot>?> read() async {
    final String? raw = _prefs.getString(_key);
    if (raw == null) return null;
    try {
      final List<dynamic> list = jsonDecode(raw) as List<dynamic>;
      return list
          .map<OutageSlot>((dynamic e) => _fromJson(e as Map<String, dynamic>))
          .toList();
    } on FormatException {
      return null; // Пошкоджений кеш вважаємо відсутнім.
    } on TypeError {
      return null;
    }
  }

  @override
  Future<void> write(List<OutageSlot> items) async {
    final String encoded = jsonEncode(items.map(_toJson).toList());
    await _prefs.setString(_key, encoded);
  }

  Map<String, dynamic> _toJson(OutageSlot s) => <String, dynamic>{
    'id': s.id,
    'startHour': s.startHour,
    'endHour': s.endHour,
  };

  OutageSlot _fromJson(Map<String, dynamic> j) => OutageSlot(
    id: j['id'] as String,
    startHour: j['startHour'] as int,
    endHour: j['endHour'] as int,
  );
}

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_labs/data/local_outage_repository.dart';
import 'package:mobile_labs/domain/models/outage_slot.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late LocalOutageRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    prefs = await SharedPreferences.getInstance();
    repo = LocalOutageRepository(prefs);
  });

  test('порожній кеш дає null, а не вигадані записи', () async {
    expect(await repo.read(), isNull);
  });

  test('записаний список читається без змін', () async {
    await repo.write(const <OutageSlot>[
      OutageSlot(id: '1', startHour: 8, endHour: 12),
    ]);

    final List<OutageSlot>? items = await repo.read();

    expect(items?.single.id, '1');
    expect(items?.single.startHour, 8);
    expect(items?.single.endHour, 12);
  });

  test('пошкоджений JSON вважається відсутнім кешем', () async {
    await prefs.setString('outages.cache', 'not json');
    expect(await repo.read(), isNull);
  });

  test('JSON не того типу вважається відсутнім кешем', () async {
    await prefs.setString('outages.cache', '{"a":1}');
    expect(await repo.read(), isNull);
  });
}

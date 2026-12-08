import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_labs/data/dto/outage_dto.dart';
import 'package:mobile_labs/domain/models/outage_slot.dart';

void main() {
  test('fromJson читає рядковий id і числа', () {
    final OutageDto dto = OutageDto.fromJson(<String, dynamic>{
      'id': '3',
      'startHour': 13,
      'endHour': 15,
      'name': 'зайве поле',
    });

    expect(dto.id, '3');
    expect(dto.startHour, 13);
    expect(dto.endHour, 15);
  });

  test('fromJson перетворює числовий id на рядок', () {
    final OutageDto dto = OutageDto.fromJson(<String, dynamic>{
      'id': 7,
      'startHour': 8,
      'endHour': 12,
    });

    expect(dto.id, '7');
  });

  test('toJson не містить id', () {
    const OutageDto dto = OutageDto(id: '1', startHour: 8, endHour: 12);

    expect(dto.toJson(), <String, dynamic>{'startHour': 8, 'endHour': 12});
  });

  test('fromDomain і toDomain зберігають поля', () {
    const OutageSlot slot = OutageSlot(id: '2', startHour: 16, endHour: 20);

    final OutageSlot back = OutageDto.fromDomain(slot).toDomain();

    expect(back.id, '2');
    expect(back.startHour, 16);
    expect(back.endHour, 20);
  });
}

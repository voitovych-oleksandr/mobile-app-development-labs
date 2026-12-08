import 'package:mobile_labs/domain/models/outage_slot.dart';

/// Запис у форматі MockAPI. Доменна модель про JSON не знає.
class OutageDto {
  const OutageDto({
    required this.id,
    required this.startHour,
    required this.endHour,
  });

  factory OutageDto.fromJson(Map<String, dynamic> json) {
    return OutageDto(
      id: json['id'].toString(),
      startHour: json['startHour'] as int,
      endHour: json['endHour'] as int,
    );
  }

  factory OutageDto.fromDomain(OutageSlot slot) {
    return OutageDto(
      id: slot.id,
      startHour: slot.startHour,
      endHour: slot.endHour,
    );
  }

  final String id;
  final int startHour;
  final int endHour;

  /// Тіло запиту для POST і PUT. `id` іде в шляху URL, а не в тілі.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'startHour': startHour,
    'endHour': endHour,
  };

  OutageSlot toDomain() {
    return OutageSlot(id: id, startHour: startHour, endHour: endHour);
  }
}

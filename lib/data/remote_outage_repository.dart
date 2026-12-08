import 'package:mobile_labs/core/api_config.dart';
import 'package:mobile_labs/data/api/api_client.dart';
import 'package:mobile_labs/data/dto/outage_dto.dart';
import 'package:mobile_labs/domain/errors/domain_exception.dart';
import 'package:mobile_labs/domain/models/outage_slot.dart';
import 'package:mobile_labs/domain/repositories/outage_repository.dart';

/// Відключення з MockAPI. Реалізує той самий інтерфейс, що й локальний
/// репозиторій, тому UI не знає, звідки прийшли дані.
class RemoteOutageRepository implements OutageRepository {
  RemoteOutageRepository(this._api);

  final ApiClient _api;

  static const String _badDataMessage = 'Сервер повернув некоректні дані.';

  @override
  Future<List<OutageSlot>> getAll() async {
    final Object? json = await _api.get(ApiConfig.outagesPath);
    if (json is! List<dynamic>) {
      throw const DomainException(_badDataMessage);
    }
    try {
      return json.map<OutageSlot>((Object? item) {
        return OutageDto.fromJson(item as Map<String, dynamic>).toDomain();
      }).toList();
    } on TypeError {
      // Неправильний тип поля в JSON: не даємо виняток піти в UI.
      throw const DomainException(_badDataMessage);
    }
  }

  @override
  Future<void> add(OutageSlot slot) async {
    // id не надсилаємо: його призначає сервер.
    await _api.post(ApiConfig.outagesPath, _body(slot));
  }

  @override
  Future<void> update(OutageSlot slot) async {
    await _api.put('${ApiConfig.outagesPath}/${slot.id}', _body(slot));
  }

  @override
  Future<void> delete(String id) async {
    await _api.delete('${ApiConfig.outagesPath}/$id');
  }

  Map<String, dynamic> _body(OutageSlot slot) =>
      OutageDto.fromDomain(slot).toJson();
}

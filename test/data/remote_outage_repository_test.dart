import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_labs/data/api/api_client.dart';
import 'package:mobile_labs/data/remote_outage_repository.dart';
import 'package:mobile_labs/domain/errors/domain_exception.dart';
import 'package:mobile_labs/domain/models/outage_slot.dart';

const String _badData = 'Сервер повернув некоректні дані.';

RemoteOutageRepository _repo(http.Response reply, List<http.Request> sent) {
  return RemoteOutageRepository(
    ApiClient(
      client: MockClient((http.Request request) async {
        sent.add(request);
        return reply;
      }),
    ),
  );
}

Future<void> _expectBadData(Future<Object?> call) {
  return expectLater(
    call,
    throwsA(
      isA<DomainException>().having(
        (DomainException e) => e.message,
        'message',
        _badData,
      ),
    ),
  );
}

void main() {
  test('розбирає список і ігнорує зайві поля', () async {
    final List<http.Request> sent = <http.Request>[];
    final RemoteOutageRepository repo = _repo(
      http.Response('[{"id":"1","startHour":8,"endHour":12,"x":1}]', 200),
      sent,
    );

    final List<OutageSlot> items = await repo.getAll();

    expect(items.single.id, '1');
    expect(items.single.startHour, 8);
    expect(items.single.endHour, 12);
    expect(sent.single.method, 'GET');
  });

  test('числовий id перетворює на рядок', () async {
    final RemoteOutageRepository repo = _repo(
      http.Response('[{"id":5,"startHour":8,"endHour":12}]', 200),
      <http.Request>[],
    );

    final List<OutageSlot> items = await repo.getAll();

    expect(items.single.id, '5');
  });

  test('відповідь не є списком дає помилку даних', () async {
    await _expectBadData(
      _repo(http.Response('{"id":"1"}', 200), <http.Request>[]).getAll(),
    );
  });

  test('рядок замість числа дає помилку даних', () async {
    await _expectBadData(
      _repo(
        http.Response('[{"id":"1","startHour":"8","endHour":12}]', 200),
        <http.Request>[],
      ).getAll(),
    );
  });

  test('add шле POST без id', () async {
    final List<http.Request> sent = <http.Request>[];
    final RemoteOutageRepository repo = _repo(http.Response('{}', 201), sent);
    const OutageSlot slot = OutageSlot(id: 'tmp', startHour: 20, endHour: 21);

    await repo.add(slot);

    expect(sent.single.method, 'POST');
    expect(sent.single.url.path, '/outages');
    expect(jsonDecode(sent.single.body), <String, dynamic>{
      'startHour': 20,
      'endHour': 21,
    });
  });

  test('update шле PUT на адресу з id', () async {
    final List<http.Request> sent = <http.Request>[];
    final RemoteOutageRepository repo = _repo(http.Response('{}', 200), sent);
    const OutageSlot slot = OutageSlot(id: '2', startHour: 1, endHour: 2);

    await repo.update(slot);

    expect(sent.single.method, 'PUT');
    expect(sent.single.url.path, '/outages/2');
  });

  test('delete шле DELETE на адресу з id', () async {
    final List<http.Request> sent = <http.Request>[];
    final RemoteOutageRepository repo = _repo(http.Response('', 200), sent);

    await repo.delete('1');

    expect(sent.single.method, 'DELETE');
    expect(sent.single.url.path, '/outages/1');
  });
}

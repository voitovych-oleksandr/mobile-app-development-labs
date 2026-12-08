import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_labs/data/api/api_client.dart';
import 'package:mobile_labs/domain/errors/domain_exception.dart';

ApiClient _clientWith(Future<http.Response> Function(http.Request) handler) {
  return ApiClient(client: MockClient(handler));
}

Future<http.Response> Function(http.Request) _status(int code) {
  return (http.Request request) async => http.Response('', code);
}

Future<void> _expectMessage(
  Future<http.Response> Function(http.Request) handler,
  String message,
) {
  return expectLater(
    _clientWith(handler).get('/outages'),
    throwsA(
      isA<DomainException>().having(
        (DomainException e) => e.message,
        'message',
        message,
      ),
    ),
  );
}

void main() {
  test('2xx з JSON повертає розібране тіло', () async {
    final ApiClient client = _clientWith(
      (http.Request request) async => http.Response('[]', 200),
    );

    expect(await client.get('/outages'), isA<List<dynamic>>());
  });

  test('2xx без тіла повертає null', () async {
    final ApiClient client = _clientWith(_status(204));

    expect(await client.get('/outages'), isNull);
  });

  test('некоректний JSON дає повідомлення про дані', () async {
    await _expectMessage(
      (http.Request request) async => http.Response('not json', 200),
      'Сервер повернув некоректні дані.',
    );
  });

  test('400 дає повідомлення про некоректний запит', () async {
    await _expectMessage(_status(400), 'Некоректний запит.');
  });

  test('401 і 403 дають повідомлення про доступ', () async {
    await _expectMessage(_status(401), 'Доступ заборонено.');
    await _expectMessage(_status(403), 'Доступ заборонено.');
  });

  test('404 пропонує оновити список', () async {
    await _expectMessage(_status(404), 'Запис не знайдено. Оновіть список.');
  });

  test('500 і 503 дають повідомлення про сервер', () async {
    await _expectMessage(_status(500), 'Помилка сервера. Спробуйте пізніше.');
    await _expectMessage(_status(503), 'Помилка сервера. Спробуйте пізніше.');
  });

  test('інші коди дають загальне повідомлення з кодом', () async {
    await _expectMessage(_status(418), 'Помилка запиту (код 418).');
  });

  test('немає мережі дає повідомлення про інтернет', () async {
    await _expectMessage((http.Request request) async {
      throw const SocketException('немає мережі');
    }, 'Сервер недоступний. Перевірте інтернет.');
  });

  test('таймаут дає повідомлення про відповідь сервера', () async {
    await _expectMessage((http.Request request) async {
      throw TimeoutException('тест');
    }, 'Сервер не відповідає. Спробуйте пізніше.');
  });
}

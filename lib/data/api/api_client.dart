import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mobile_labs/core/api_config.dart';
import 'package:mobile_labs/domain/errors/domain_exception.dart';

/// Обгортка над пакетом http. Будь-яка помилка мережі або статус, відмінний
/// від 2xx, перетворюється на DomainException з текстом для користувача.
class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const Map<String, String> _jsonHeaders = <String, String>{
    'Content-Type': 'application/json',
  };

  Future<Object?> get(String path) => _request('GET', path);

  Future<Object?> post(String path, Map<String, dynamic> body) =>
      _request('POST', path, body);

  Future<Object?> put(String path, Map<String, dynamic> body) =>
      _request('PUT', path, body);

  Future<Object?> delete(String path) => _request('DELETE', path);

  Future<Object?> _request(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final http.Request request = http.Request(method, _uri(path));
    if (body != null) {
      request.headers.addAll(_jsonHeaders);
      request.body = jsonEncode(body);
    }
    final http.Response response = await _send(request);
    return _decode(response);
  }

  Uri _uri(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  Future<http.Response> _send(http.BaseRequest request) async {
    try {
      final http.StreamedResponse streamed = await _client
          .send(request)
          .timeout(ApiConfig.timeout);
      return await http.Response.fromStream(streamed)
          .timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw const DomainException('Сервер не відповідає. Спробуйте пізніше.');
    } on Exception {
      throw const DomainException('Сервер недоступний. Перевірте інтернет.');
    }
  }

  Object? _decode(http.Response response) {
    final int code = response.statusCode;
    if (code < 200 || code >= 300) {
      throw DomainException(_messageFor(code));
    }
    if (response.body.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const DomainException('Сервер повернув некоректні дані.');
    }
  }

  String _messageFor(int code) {
    if (code == 400) return 'Некоректний запит.';
    if (code == 401 || code == 403) return 'Доступ заборонено.';
    if (code == 404) return 'Запис не знайдено. Оновіть список.';
    if (code >= 500) return 'Помилка сервера. Спробуйте пізніше.';
    return 'Помилка запиту (код $code).';
  }
}

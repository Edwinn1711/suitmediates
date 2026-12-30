import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:suitmediates/data/services/api_exception.dart';
import 'package:suitmediates/data/services/api_service.dart';

import '../support/fakes.dart';

const _emptyPage = {
  'page': 1,
  'per_page': 10,
  'total': 0,
  'total_pages': 0,
  'data': <Object>[],
};

ApiService _service(FakeHttpAdapter adapter, {String apiKey = 'test-key'}) =>
    ApiService(apiKey: apiKey, dio: Dio()..httpClientAdapter = adapter);

Matcher _throwsApiError(ApiErrorType type) =>
    throwsA(isA<ApiException>().having((e) => e.type, 'type', type));

void main() {
  test('sends the documented request', () async {
    final adapter = FakeHttpAdapter.json(_emptyPage);
    await _service(adapter).getUsers(page: 2, perPage: 10);

    final request = adapter.lastRequest!;
    expect(request.method, 'GET');
    expect(
      request.uri.toString(),
      'https://reqres.in/api/users?page=2&per_page=10',
    );
    expect(request.headers['x-api-key'], 'test-key');
    expect(request.headers['Accept'], 'application/json');
  });

  test('omits the key header when no key is configured', () async {
    final adapter = FakeHttpAdapter.json(_emptyPage);
    await _service(adapter, apiKey: '').getUsers(page: 1, perPage: 10);

    expect(adapter.lastRequest!.headers, isNot(contains('x-api-key')));
  });

  test('returns an empty page for an empty data array', () async {
    final page = await _service(FakeHttpAdapter.json(_emptyPage))
        .getUsers(page: 1, perPage: 10);

    expect(page.users, isEmpty);
  });

  const statusCases = {
    400: ApiErrorType.badRequest,
    401: ApiErrorType.unauthorized,
    403: ApiErrorType.unauthorized,
    404: ApiErrorType.notFound,
    429: ApiErrorType.rateLimited,
    500: ApiErrorType.server,
    503: ApiErrorType.server,
  };
  for (final MapEntry(key: status, value: type) in statusCases.entries) {
    test('maps HTTP $status to ${type.name}', () {
      final service = _service(
        FakeHttpAdapter.json({'error': 'x'}, statusCode: status),
      );
      expect(service.getUsers(page: 1, perPage: 10), _throwsApiError(type));
    });
  }

  const invalidBodies = {
    'broken JSON': '{"page":',
    'an empty body': '',
    'a JSON array': '[]',
    'missing fields': '{"page":1}',
  };
  for (final MapEntry(key: name, value: body) in invalidBodies.entries) {
    test('maps $name to invalidResponse', () {
      expect(
        _service(FakeHttpAdapter.text(body)).getUsers(page: 1, perPage: 10),
        _throwsApiError(ApiErrorType.invalidResponse),
      );
    });
  }

  test('maps a refused connection to noConnection', () {
    final adapter = FakeHttpAdapter(
      (options) async => throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
        error: const SocketException('offline'),
      ),
    );
    expect(
      _service(adapter).getUsers(page: 1, perPage: 10),
      _throwsApiError(ApiErrorType.noConnection),
    );
  });

  test('maps a timeout to timeout', () {
    final adapter = FakeHttpAdapter(
      (options) async => throw DioException.receiveTimeout(
        timeout: const Duration(seconds: 15),
        requestOptions: options,
      ),
    );
    expect(
      _service(adapter).getUsers(page: 1, perPage: 10),
      _throwsApiError(ApiErrorType.timeout),
    );
  });
}

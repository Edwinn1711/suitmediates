import 'package:dio/dio.dart';

import '../../core/config/app_config.dart';
import '../models/user_page_model.dart';
import 'api_exception.dart';

class ApiService {
  ApiService({String apiKey = AppConfig.apiKey, Dio? dio})
    : _dio = dio ?? Dio() {
    _dio.options
      ..baseUrl = AppConfig.baseUrl
      ..connectTimeout = const Duration(seconds: 10)
      ..receiveTimeout = const Duration(seconds: 15)
      ..headers = {
        'Accept': 'application/json',
        // Reqres rejects an unknown key with 403, but serves its shared demo
        // quota when the header is absent.
        if (apiKey.isNotEmpty) 'x-api-key': apiKey,
      };
  }

  final Dio _dio;

  /// Throws an [ApiException] for every failure.
  Future<UserPageModel> getUsers({
    required int page,
    required int perPage,
  }) async {
    try {
      final response = await _dio.get<Object?>(
        '/api/users',
        queryParameters: {'page': page, 'per_page': perPage},
      );
      final body = response.data;
      if (body is! Map<String, dynamic>) {
        throw const FormatException('Expected a JSON object');
      }
      return UserPageModel.fromJson(body);
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on FormatException {
      throw const ApiException(ApiErrorType.invalidResponse);
    }
  }

  ApiException _mapDioException(DioException error) {
    if (error.error is FormatException) {
      return const ApiException(ApiErrorType.invalidResponse);
    }
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => const ApiException(
        ApiErrorType.timeout,
      ),
      DioExceptionType.connectionError => const ApiException(
        ApiErrorType.noConnection,
      ),
      DioExceptionType.badResponse => ApiException.fromStatusCode(
        error.response?.statusCode,
      ),
      _ => const ApiException(ApiErrorType.unknown),
    };
  }
}

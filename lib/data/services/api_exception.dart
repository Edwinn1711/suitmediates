enum ApiErrorType {
  noConnection('No internet connection. Check your network and try again.'),
  timeout('The request took too long. Please try again.'),
  badRequest('The request was not valid. Please try again.'),
  unauthorized('Access denied. Check the configured Reqres API key.'),
  notFound('The user list could not be found.'),
  rateLimited('The daily request limit was reached. Please try again later.'),
  server('The server has a problem. Please try again later.'),
  invalidResponse('The server sent an unexpected response.'),
  unknown('An unexpected error occurred. Please try again.');

  const ApiErrorType(this.message);

  /// Text that is safe to show to the user.
  final String message;
}

class ApiException implements Exception {
  const ApiException(this.type, {this.statusCode});

  factory ApiException.fromStatusCode(int? statusCode) {
    final type = switch (statusCode) {
      401 || 403 => ApiErrorType.unauthorized,
      404 => ApiErrorType.notFound,
      408 => ApiErrorType.timeout,
      429 => ApiErrorType.rateLimited,
      final code? when code >= 400 && code < 500 => ApiErrorType.badRequest,
      final code? when code >= 500 => ApiErrorType.server,
      _ => ApiErrorType.unknown,
    };
    return ApiException(type, statusCode: statusCode);
  }

  final ApiErrorType type;
  final int? statusCode;

  String get message => type.message;

  @override
  String toString() => 'ApiException(${type.name}, statusCode: $statusCode)';
}

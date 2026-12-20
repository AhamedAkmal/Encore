import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String code;
  final String message;
  final Map<String, String>? fields;
  final int? statusCode;

  const ApiException({
    required this.code,
    required this.message,
    this.fields,
    this.statusCode,
  });

  @override
  String toString() => 'ApiException($code): $message';
}

ApiException mapDioError(DioException e) {
  if (e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.sendTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.connectionError) {
    return const ApiException(
      code: 'NETWORK_ERROR',
      message: 'Unable to connect to the server. Please check your connection.',
    );
  }

  final response = e.response;
  if (response != null) {
    final data = response.data;
    final statusCode = response.statusCode;

    String? serverMessage;
    Map<String, String>? fields;
    if (data is Map<String, dynamic>) {
      final error = data['error'];
      if (error is Map<String, dynamic>) {
        serverMessage = error['message'] as String?;
        final rawFields = error['fields'];
        if (rawFields is List) {
          fields = <String, String>{};
          for (final f in rawFields) {
            if (f is Map && f['field'] != null && f['message'] != null) {
              fields[f['field'].toString()] = f['message'].toString();
            }
          }
        } else if (rawFields is Map<String, dynamic>) {
          fields = rawFields.map((k, v) => MapEntry(k.toString(), v.toString()));
        }
      } else if (data['message'] != null) {
        serverMessage = data['message'].toString();
      }
    }

    switch (statusCode) {
      case 400:
        return ApiException(code: 'VALIDATION_ERROR', message: serverMessage ?? 'Invalid input data', fields: fields, statusCode: 400);
      case 401:
        return const ApiException(code: 'AUTH_EXPIRED', message: 'Your session has expired. Please sign in again.', statusCode: 401);
      case 403:
        return const ApiException(code: 'FORBIDDEN', message: 'You do not have permission.', statusCode: 403);
      case 404:
        return const ApiException(code: 'NOT_FOUND', message: 'Resource not found.', statusCode: 404);
      case 409:
        return ApiException(code: 'CONFLICT', message: serverMessage ?? 'A conflict occurred.', statusCode: 409);
      case 500:
      case 502:
      case 503:
        return const ApiException(code: 'SERVER_ERROR', message: 'Something went wrong on our end. Please try again later.', statusCode: 500);
      default:
        return ApiException(code: 'HTTP_$statusCode', message: serverMessage ?? 'Unexpected error (HTTP $statusCode)', statusCode: statusCode);
    }
  }

  return ApiException(code: 'UNKNOWN_ERROR', message: e.message ?? 'An unexpected error occurred');
}

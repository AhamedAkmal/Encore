import 'package:dio/dio.dart';
import '../models/session_log_model.dart';
import '../../../authentication/data/services/auth_api_service.dart';

class SessionApiService {
  final Dio _dio;
  final Future<String?> Function() _getToken;

  static const String _baseUrl = 'http://10.219.11.217:3000/api/v1'; 

  SessionApiService(this._dio, this._getToken);

  Future<List<SessionLogModel>> getSessions() async {
    try {
      final token = await _getToken();
      final response = await _dio.get(
        '$_baseUrl/sessions',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final List<dynamic> data = response.data['data'];
      return data.map((json) => SessionLogModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<List<SessionLogModel>> getSessionsByExperience(String experienceId) async {
    try {
      final token = await _getToken();
      final response = await _dio.get(
        '$_baseUrl/experiences/$experienceId/sessions',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final List<dynamic> data = response.data['data'];
      return data.map((json) => SessionLogModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<SessionLogModel> createSession(SessionLogModel session) async {
    try {
      final token = await _getToken();
      final response = await _dio.post(
        '$_baseUrl/sessions',
        data: session.toJson(includeExperienceId: true),
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return SessionLogModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<SessionLogModel> updateSession(String id, SessionLogModel session) async {
    try {
      final token = await _getToken();
      final response = await _dio.put(
        '$_baseUrl/sessions/$id',
        data: session.toJson(includeExperienceId: false),
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return SessionLogModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteSession(String id) async {
    try {
      final token = await _getToken();
      await _dio.delete(
        '$_baseUrl/sessions/$id',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Exception _handleDioError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout) {
      return Exception('Connection timed out.');
    }
    if (e.type == DioExceptionType.connectionError) {
      return Exception('Unable to connect to server.');
    }
    if (e.response != null) {
      final statusCode = e.response!.statusCode;
      final data = e.response!.data;
      if (data is Map<String, dynamic> && data.containsKey('error')) {
        final message = data['error']['message'] ?? 'Session operation failed';
        if (statusCode == 401) return AuthException(message, AuthErrorCode.unauthorized);
        if (statusCode == 400) return SessionException(message, SessionErrorCode.validationError);
        if (statusCode == 404) return SessionException(message, SessionErrorCode.notFound);
      }
    }
    return Exception('An unexpected error occurred.');
  }
}

class SessionException implements Exception {
  final String message;
  final SessionErrorCode code;
  SessionException(this.message, this.code);
  @override
  String toString() => message;
}

enum SessionErrorCode { validationError, notFound, unknown }
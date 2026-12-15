import 'package:dio/dio.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';

class AuthApiService {
  final Dio _dio;

  static const String _baseUrl = 'http://10.148.248.217:3000/api/v1';

  AuthApiService(this._dio);

  /// Register a new user.
  Future<AuthResponseModel> register({
    required String displayName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    
    try {
      final response = await _dio.post(
        '$_baseUrl/auth/register',
        data: {
          'displayName': displayName,
          'email': email,
          'password': password,
          'confirmPassword': confirmPassword,
        },
      );
      return AuthResponseModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Login with email and password.
  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '$_baseUrl/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );
      return AuthResponseModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Get current authenticated user.
  Future<UserModel> getCurrentUser(String token) async {
    try {
      final response = await _dio.get(
        '$_baseUrl/auth/me',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      return UserModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Convert Dio exceptions to meaningful authentication exceptions.
  Exception _handleDioError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return Exception('Connection timed out. Please check your internet connection.');
    }
    
    if (e.type == DioExceptionType.connectionError) {
      return Exception('Unable to connect to server. Please try again later.');
    }

    if (e.response != null) {
      final statusCode = e.response!.statusCode;
      final data = e.response!.data;
      
      if (data is Map<String, dynamic> && data.containsKey('error')) {
        final error = data['error'];
        final message = error['message'] ?? 'Authentication failed';
        
        if (statusCode == 401) {
          return AuthException(message, AuthErrorCode.unauthorized);
        }
        if (statusCode == 409) {
          return AuthException(message, AuthErrorCode.emailExists);
        }
        if (statusCode == 400) {
          return AuthException(message, AuthErrorCode.validationError);
        }
      }
    }

    return Exception('An unexpected error occurred. Please try again.');
  }
}

/// Custom exception for authentication errors.
class AuthException implements Exception {
  final String message;
  final AuthErrorCode code;

  AuthException(this.message, this.code);

  @override
  String toString() => message;
}

enum AuthErrorCode {
  unauthorized,
  emailExists,
  validationError,
  unknown,
}
import 'package:dio/dio.dart';
import '../models/review_model.dart';
import '../../../authentication/data/services/auth_api_service.dart';

class ReviewApiService {
  final Dio _dio;
  final Future<String?> Function() _getToken;

  static const String _baseUrl = 'http://10.219.11.217:3000/api/v1'; // Update IP if changed

  ReviewApiService(this._dio, this._getToken);

  Future<ReviewModel?> getReview(String experienceId) async {
    try {
      final token = await _getToken();
      final response = await _dio.get(
        '$_baseUrl/experiences/$experienceId/review',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return ReviewModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      if (e.response != null && e.response!.statusCode == 404) {
        final data = e.response!.data;
        if (data is Map<String, dynamic>) {
          final error = data['error'];
          if (error is Map<String, dynamic> && error['code'] == 'REVIEW_NOT_FOUND') {
            return null;
          }
        }
      }
      throw _handleDioError(e);
    }
  }

    /// All reviews belonging to the authenticated user (cache seeding).
  Future<List<ReviewModel>> getMyReviews() async {
    try {
      final token = await _getToken();
      final response = await _dio.get(
        '$_baseUrl/reviews',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final list = response.data['data'] as List<dynamic>;
      return list.map((e) => ReviewModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<ReviewModel> upsertReview(String experienceId, ReviewModel review) async {
    try {
      final token = await _getToken();
      final response = await _dio.put(
        '$_baseUrl/experiences/$experienceId/review',
        data: review.toJson(),
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return ReviewModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteReview(String experienceId) async {
    try {
      final token = await _getToken();
      await _dio.delete(
        '$_baseUrl/experiences/$experienceId/review',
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
        final message = data['error']['message'] ?? 'Review operation failed';
        if (statusCode == 401) return AuthException(message, AuthErrorCode.unauthorized);
        if (statusCode == 400) return ReviewException(message, ReviewErrorCode.validationError);
        if (statusCode == 404) return ReviewException(message, ReviewErrorCode.notFound);
      }
    }
    return Exception('An unexpected error occurred.');
  }
}

class ReviewException implements Exception {
  final String message;
  final ReviewErrorCode code;
  ReviewException(this.message, this.code);
  @override
  String toString() => message;
}

enum ReviewErrorCode { validationError, notFound, unknown }
import 'package:dio/dio.dart';
import '../models/experience_model.dart';
import '../../../authentication/data/services/auth_api_service.dart';

class ExperienceApiService {
  final Dio _dio;
  final Future<String?> Function() _getToken;

  static const String _baseUrl = 'http://10.219.11.217:3000/api/v1';

  ExperienceApiService(this._dio, this._getToken);

  Future<List<ExperienceModel>> getExperiences({
    String? search,
    String? categoryId,
    String? status,
    bool? favourite,
    String? sortBy,
    String? sortOrder,
  }) async {
    try {
      final token = await _getToken();
      
      final queryParams = <String, dynamic>{};
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (categoryId != null) queryParams['categoryId'] = categoryId;
      if (status != null) queryParams['status'] = status;
      if (favourite != null) queryParams['favourite'] = favourite.toString();
      if (sortBy != null) queryParams['sortBy'] = sortBy;
      if (sortOrder != null) queryParams['sortOrder'] = sortOrder;

      final response = await _dio.get(
        '$_baseUrl/experiences',
        queryParameters: queryParams,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      
      final List<dynamic> data = response.data['data'];
      return data.map((json) => ExperienceModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<ExperienceModel> getExperienceById(String id) async {
    try {
      final token = await _getToken();
      final response = await _dio.get(
        '$_baseUrl/experiences/$id',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return ExperienceModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<ExperienceModel> createExperience(ExperienceModel experience) async {
    try {
      final token = await _getToken();
      final response = await _dio.post(
        '$_baseUrl/experiences',
        data: experience.toJson(),
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return ExperienceModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<ExperienceModel> updateExperience(String id, ExperienceModel experience) async {
    try {
      final token = await _getToken();
      final response = await _dio.put(
        '$_baseUrl/experiences/$id',
        data: experience.toJson(),
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return ExperienceModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteExperience(String id) async {
    try {
      final token = await _getToken();
      await _dio.delete(
        '$_baseUrl/experiences/$id',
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
        final message = data['error']['message'] ?? 'Experience operation failed';
        if (statusCode == 401) return AuthException(message, AuthErrorCode.unauthorized);
        if (statusCode == 400) return ExperienceException(message, ExperienceErrorCode.validationError);
        if (statusCode == 404) return ExperienceException(message, ExperienceErrorCode.notFound);
      }
    }
    return Exception('An unexpected error occurred.');
  }
}

class ExperienceException implements Exception {
  final String message;
  final ExperienceErrorCode code;
  ExperienceException(this.message, this.code);
  @override
  String toString() => message;
}

enum ExperienceErrorCode { validationError, notFound, unknown }
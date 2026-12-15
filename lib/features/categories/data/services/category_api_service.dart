import 'package:dio/dio.dart';
import '../models/category_model.dart';
import '../../../authentication/data/services/auth_api_service.dart';

class CategoryApiService {
  final Dio _dio;
  final Future<String?> Function() _getToken;

  static const String _baseUrl = 'http://10.148.248.217:3000/api/v1';
  
  CategoryApiService(this._dio, this._getToken);

  Future<List<CategoryModel>> getCategories() async {
    try {
      final token = await _getToken();
      final response = await _dio.get(
        '$_baseUrl/categories',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      
      final List<dynamic> data = response.data['data'];
      return data.map((json) => CategoryModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<CategoryModel> getCategoryById(String id) async {
    try {
      final token = await _getToken();
      final response = await _dio.get(
        '$_baseUrl/categories/$id',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return CategoryModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<CategoryModel> createCategory(CategoryModel category) async {
    try {
      final token = await _getToken();
      final response = await _dio.post(
        '$_baseUrl/categories',
        data: category.toJson(),
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return CategoryModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<CategoryModel> updateCategory(String id, CategoryModel category) async {
    try {
      final token = await _getToken();
      final response = await _dio.put(
        '$_baseUrl/categories/$id',
        data: category.toJson(),
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return CategoryModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteCategory(String id) async {
    try {
      final token = await _getToken();
      await _dio.delete(
        '$_baseUrl/categories/$id',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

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
        final message = error['message'] ?? 'Category operation failed';
        
        if (statusCode == 401) {
          return AuthException(message, AuthErrorCode.unauthorized);
        }
        if (statusCode == 404) {
          return CategoryException(message, CategoryErrorCode.notFound);
        }
        if (statusCode == 409) {
          return CategoryException(message, CategoryErrorCode.duplicate);
        }
        if (statusCode == 400) {
          return CategoryException(message, CategoryErrorCode.validationError);
        }
      }
    }

    return Exception('An unexpected error occurred. Please try again.');
  }
}

class CategoryException implements Exception {
  final String message;
  final CategoryErrorCode code;

  CategoryException(this.message, this.code);

  @override
  String toString() => message;
}

enum CategoryErrorCode {
  notFound,
  duplicate,
  validationError,
  hasExperiences,
  unknown,
}
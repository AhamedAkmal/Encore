import 'package:dio/dio.dart';
import '../models/dashboard_summary_model.dart';
import '../../../authentication/data/services/auth_api_service.dart';

class DashboardApiService {
  final Dio _dio;
  final Future<String?> Function() _getToken;

  static const String _baseUrl = 'http://10.219.11.217:3000/api/v1'; 

  DashboardApiService(this._dio, this._getToken);

  Future<DashboardSummaryModel> getSummary() async {
    try {
      final token = await _getToken();
      final response = await _dio.get(
        '$_baseUrl/dashboard/summary',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return DashboardSummaryModel.fromJson(response.data['data'] as Map<String, dynamic>);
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
        final message = data['error']['message'] ?? 'Dashboard operation failed';
        if (statusCode == 401) return AuthException(message, AuthErrorCode.unauthorized);
      }
    }
    return Exception('An unexpected error occurred.');
  }
}
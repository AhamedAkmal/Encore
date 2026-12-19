import 'package:dio/dio.dart';
import '../network/api_config.dart';

class SyncApiClient {
  final Dio _dio;
  final Future<String?> Function() _getToken;

  SyncApiClient(this._dio, this._getToken);

  Options _auth(String token) =>
      Options(headers: {'Authorization': 'Bearer $token'});

  Future<bool> isBackendReachable() async {
    try {
      await _dio.get(
        '${ApiConfig.baseUrl}/health',
        options: Options(receiveTimeout: const Duration(seconds: 4)),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>> pull({required String since}) async {
    final token = await _getToken();
    final response = await _dio.get(
      '${ApiConfig.baseUrl}/sync/pull',
      queryParameters: {'since': since},
      options: _auth(token!),
    );
    return (response.data['data'] as Map<String, dynamic>);
  }

  Future<List<Map<String, dynamic>>> push(
    List<Map<String, dynamic>> operations,
  ) async {
    final token = await _getToken();
    final response = await _dio.post(
      '${ApiConfig.baseUrl}/sync/push',
      data: {'operations': operations},
      options: _auth(token!),
    );
    return (response.data['results'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
  }
}
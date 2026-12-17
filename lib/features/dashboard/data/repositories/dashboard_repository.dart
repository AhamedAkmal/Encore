import '../models/dashboard_summary_model.dart';
import '../services/dashboard_api_service.dart';

class DashboardRepository {
  final DashboardApiService _apiService;
  DashboardRepository({required DashboardApiService apiService}) : _apiService = apiService;

  Future<DashboardSummaryModel> getSummary() => _apiService.getSummary();
}
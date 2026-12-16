import '../models/experience_model.dart';
import '../services/experience_api_service.dart';

class ExperienceRepository {
  final ExperienceApiService _apiService;
  ExperienceRepository({required ExperienceApiService apiService}) : _apiService = apiService;

  Future<List<ExperienceModel>> getExperiences({
    String? search, String? categoryId, String? status, bool? favourite, String? sortBy, String? sortOrder,
  }) => _apiService.getExperiences(
    search: search, categoryId: categoryId, status: status, 
    favourite: favourite, sortBy: sortBy, sortOrder: sortOrder,
  );

  Future<ExperienceModel> getExperienceById(String id) => _apiService.getExperienceById(id);
  Future<ExperienceModel> createExperience(ExperienceModel exp) => _apiService.createExperience(exp);
  Future<ExperienceModel> updateExperience(String id, ExperienceModel exp) => _apiService.updateExperience(id, exp);
  Future<void> deleteExperience(String id) => _apiService.deleteExperience(id);
}
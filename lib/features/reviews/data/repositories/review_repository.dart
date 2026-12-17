import '../models/review_model.dart';
import '../services/review_api_service.dart';

class ReviewRepository {
  final ReviewApiService _apiService;
  ReviewRepository({required ReviewApiService apiService}) : _apiService = apiService;

  Future<ReviewModel?> getReview(String experienceId) => _apiService.getReview(experienceId);
  Future<ReviewModel> upsertReview(String experienceId, ReviewModel review) =>
      _apiService.upsertReview(experienceId, review);
  Future<void> deleteReview(String experienceId) => _apiService.deleteReview(experienceId);
}
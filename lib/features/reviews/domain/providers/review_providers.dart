import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/review_model.dart';
import '../../data/repositories/review_repository.dart';
import '../../data/services/review_api_service.dart';
import '../../../authentication/domain/providers/auth_providers.dart';

final reviewApiServiceProvider = Provider<ReviewApiService>((ref) {
  final dio = ref.watch(dioProvider);
  final secureStorage = ref.watch(secureStorageProvider);
  return ReviewApiService(dio, () => secureStorage.getToken());
});

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return ReviewRepository(apiService: ref.watch(reviewApiServiceProvider));
});

class ReviewState {
  final String? experienceId;
  final ReviewModel? review;
  final bool isLoading;
  final bool isLoaded;
  final String? errorMessage;

  const ReviewState({
    this.experienceId,
    this.review,
    this.isLoading = false,
    this.isLoaded = false,
    this.errorMessage,
  });

  ReviewState copyWith({
    String? experienceId,
    ReviewModel? review,
    bool? isLoading,
    bool? isLoaded,
    String? errorMessage,
    bool clearError = false,
    bool clearReview = false,
  }) {
    return ReviewState(
      experienceId: experienceId ?? this.experienceId,
      review: clearReview ? null : (review ?? this.review),
      isLoading: isLoading ?? this.isLoading,
      isLoaded: isLoaded ?? this.isLoaded,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ReviewNotifier extends Notifier<ReviewState> {
  @override
  ReviewState build() => const ReviewState();

  ReviewRepository get _repo => ref.read(reviewRepositoryProvider);

  Future<void> loadReview(String experienceId) async {
    state = ReviewState(experienceId: experienceId, isLoading: true);
    try {
      final review = await _repo.getReview(experienceId);
      state = ReviewState(
        experienceId: experienceId,
        review: review,
        isLoaded: true,
      );
    } catch (e) {
      state = ReviewState(
        experienceId: experienceId,
        isLoaded: true,
        errorMessage: e.toString(),
      );
    }
  }

  Future<bool> saveReview({
    required String experienceId,
    required int rating,
    String? comment,
  }) async {
    try {
      final review = await _repo.upsertReview(
        experienceId,
        ReviewModel(
          id: '',
          experienceId: experienceId,
          userId: '',
          rating: rating,
          comment: comment,
          createdAt: '',
          updatedAt: '',
        ),
      );
      state = ReviewState(experienceId: experienceId, review: review, isLoaded: true);
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> deleteReview(String experienceId) async {
    try {
      await _repo.deleteReview(experienceId);
      state = ReviewState(experienceId: experienceId, isLoaded: true);
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }
}

final reviewNotifierProvider = NotifierProvider<ReviewNotifier, ReviewState>(() => ReviewNotifier());
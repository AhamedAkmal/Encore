// lib/features/reviews/domain/providers/review_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/review_model.dart';
import '../../data/repositories/review_repository.dart';
import '../../data/services/review_api_service.dart';
import '../../../authentication/domain/providers/auth_providers.dart';
import '../../../../core/sync/sync_providers.dart';
import '../../data/local/review_local_store.dart';
import '../../../categories/domain/providers/category_providers.dart';

// --- Service Providers ---
final reviewApiServiceProvider = Provider<ReviewApiService>((ref) {
  final dio = ref.watch(dioProvider);
  final secureStorage = ref.watch(secureStorageProvider);
  return ReviewApiService(dio, () => secureStorage.getToken());
});

final reviewLocalStoreProvider = Provider<ReviewLocalStore>((ref) {
  return ReviewLocalStore();
});

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  final helper = ref.watch(secureStorageHelperProvider);
  return ReviewRepository(
    apiService: ref.watch(reviewApiServiceProvider),
    localStore: ref.watch(reviewLocalStoreProvider),
    syncQueue: ref.watch(syncQueueRepositoryProvider),
    getUserId: helper.getCurrentUserId,
  );
});

// --- Review State ---

class ReviewState {
  final String? experienceId;
  final ReviewModel? review;
  final bool isLoading;
  final String? errorMessage;

  const ReviewState({
    this.experienceId,
    this.review,
    this.isLoading = false,
    this.errorMessage,
  });

  ReviewState copyWith({
    String? experienceId,
    ReviewModel? review,
    bool? isLoading,
    String? errorMessage,
    bool clearReview = false,
    bool clearError = false,
  }) {
    return ReviewState(
      experienceId: experienceId ?? this.experienceId,
      review: clearReview ? null : (review ?? this.review),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

// --- Review Notifier ---

class ReviewNotifier extends Notifier<ReviewState> {
  @override
  ReviewState build() {
    return const ReviewState();
  }

  ReviewRepository get _repository => ref.read(reviewRepositoryProvider);

  /// Load the user's review for an experience.
  Future<void> loadReview(String experienceId) async {
    state = state.copyWith(
      experienceId: experienceId,
      isLoading: true,
      clearError: true,
    );
    try {
      final review = await _repository.getReview(experienceId);
      state = ReviewState(
        experienceId: experienceId,
        review: review,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// Create or update a review.
  Future<bool> saveReview({
    required String experienceId,
    required int rating,
    String? comment,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final review = ReviewModel(
        id: state.review?.id ?? '',
        experienceId: experienceId,
        userId: state.review?.userId ?? '',
        rating: rating,
        comment: comment,
        createdAt: state.review?.createdAt ?? '',
        updatedAt: '',
      );
      
      final result = await _repository.upsertReview(experienceId, review);
      state = ReviewState(
        experienceId: experienceId,
        review: result,
        isLoading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  /// Delete a review. Accepts the experience ID directly (screens) or
  /// falls back to the ID stored in state.
  Future<bool> deleteReview([String? experienceId]) async {
    final id = experienceId ?? state.experienceId;
    if (id == null) return false;

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repository.deleteReview(id);
      state = ReviewState(
        experienceId: id,
        isLoading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(clearError: true);
    }
  }
}

final reviewNotifierProvider =
    NotifierProvider<ReviewNotifier, ReviewState>(() {
  return ReviewNotifier();
});
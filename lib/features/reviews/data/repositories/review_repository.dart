import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../../../../core/database/user_local_store.dart';
import '../../../../core/sync/sync_models.dart';
import '../../../../core/sync/sync_queue_repository.dart';
import '../local/review_local_store.dart';
import '../models/review_model.dart';
import '../services/review_api_service.dart';

class ReviewRepository {
  final ReviewApiService _apiService;
  final ReviewLocalStore _localStore;
  final SyncQueueRepository _syncQueue;
  final Future<String?> Function() _getUserId;

  ReviewRepository({
    required ReviewApiService apiService,
    required ReviewLocalStore localStore,
    required SyncQueueRepository syncQueue,
    required Future<String?> Function() getUserId,
  })  : _apiService = apiService,
        _localStore = localStore,
        _syncQueue = syncQueue,
        _getUserId = getUserId;

  Future<ReviewModel?> getReview(String experienceId) async {
    final userId = await _getUserId();
    if (userId == null) return null;
    return _localStore.getLive(userId, experienceId);
  }

  Future<ReviewModel> upsertReview(String experienceId, ReviewModel review) async {
    final userId = await _getUserId();
    if (userId == null) {
      throw Exception('Not authenticated');
    }
    if (review.rating < 1 || review.rating > 5) {
      throw Exception('Rating must be between 1 and 5');
    }
    await UserLocalStore.ensureUser(userId);

    final now = DateTime.now().toUtc().toIso8601String();
    final existing = await _localStore.getLive(userId, experienceId);

    ReviewModel result;
    SyncOperation operation;
    if (existing != null) {
      result = existing.copyWith(
        rating: review.rating,
        comment: review.comment,
        updatedAt: now,
      );
      operation = SyncOperation.update;
    } else {
      final anyRow = await _localStore.getAny(userId, experienceId);
      result = ReviewModel(
        id: anyRow?.id ?? const Uuid().v4(),
        experienceId: experienceId,
        userId: userId,
        rating: review.rating,
        comment: review.comment,
        createdAt: anyRow?.createdAt ?? now,
        updatedAt: now,
      );
      operation = SyncOperation.create;
    }

    await _localStore.upsert(result);

    await _syncQueue.enqueue(
      entityType: SyncEntityType.review,
      entityId: result.id,
      operation: operation,
      payload: jsonEncode({
        'experience_id': experienceId,
        'rating': result.rating,
        'comment': result.comment,
      }),
    );

    return result;
  }

  Future<void> deleteReview(String experienceId) async {
    final userId = await _getUserId();
    if (userId == null) {
      throw Exception('Not authenticated');
    }
    await UserLocalStore.ensureUser(userId);

    final existing = await _localStore.getLive(userId, experienceId);
    if (existing == null) {
      throw Exception('Review not found');
    }

    await _localStore.softDeleteByExperience(userId, experienceId);

    await _syncQueue.enqueue(
      entityType: SyncEntityType.review,
      entityId: existing.id,
      operation: SyncOperation.delete,
      payload: jsonEncode({'experience_id': experienceId}),
    );
  }

  Future<void> refreshAllFromServer() async {
    final userId = await _getUserId();
    if (userId == null) return;
    await UserLocalStore.ensureUser(userId);

    final remote = await _apiService.getMyReviews();
    for (final r in remote) {
      final hasPending = await _syncQueue.hasPendingChanges(
        SyncEntityType.review.name,
        r.id,
      );
      if (!hasPending) {
        await _localStore.upsert(r);
      }
    }
  }
}
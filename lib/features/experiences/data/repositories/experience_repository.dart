import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../../../../core/database/user_local_store.dart';
import '../../../../core/sync/sync_models.dart';
import '../../../../core/sync/sync_queue_repository.dart';
import '../local/experience_local_store.dart';
import '../models/experience_model.dart';
import '../services/experience_api_service.dart';

class ExperienceRepository {
  final ExperienceApiService _apiService;
  final ExperienceLocalStore _localStore;
  final SyncQueueRepository _syncQueue;
  final Future<String?> Function() _getUserId;

  ExperienceRepository({
    required ExperienceApiService apiService,
    required ExperienceLocalStore localStore,
    required SyncQueueRepository syncQueue,
    required Future<String?> Function() getUserId,
  })  : _apiService = apiService,
        _localStore = localStore,
        _syncQueue = syncQueue,
        _getUserId = getUserId;

  Future<List<ExperienceModel>> getExperiences({
    String? search,
    String? categoryId,
    String? status,
    bool? favourite,
    String? sortBy,
    String? sortOrder,
  }) async {
    final userId = await _getUserId();
    if (userId == null) return [];

    String localSortBy = 'newest';
    if (sortBy == 'title' && sortOrder == 'asc') {
      localSortBy = 'title_asc';
    } else if (sortBy == 'title' && sortOrder == 'desc') {
      localSortBy = 'title_desc';
    } else if (sortBy == 'created_at' && sortOrder == 'asc') {
      localSortBy = 'oldest';
    }

    return _localStore.query(
      userId,
      search: search,
      status: status,
      categoryId: categoryId,
      favouritesOnly: favourite ?? false,
      sortBy: localSortBy,
    );
  }

  Future<ExperienceModel> getExperienceById(String id) async {
    final experience = await _localStore.getById(id);
    if (experience == null) {
      throw Exception('Experience not found');
    }
    return experience;
  }

  Future<ExperienceModel> createExperience(ExperienceModel exp) async {
    final userId = await _getUserId();
    if (userId == null) {
      throw Exception('Not authenticated');
    }
    await UserLocalStore.ensureUser(userId);

    final id = const Uuid().v4();
    final now = DateTime.now().toUtc().toIso8601String();
    final newExperience = exp.copyWith(
      id: id,
      userId: userId,
      createdAt: now,
      updatedAt: now,
    );

    await _localStore.upsert(newExperience);

    await _syncQueue.enqueue(
      entityType: SyncEntityType.experience,
      entityId: id,
      operation: SyncOperation.create,
      payload: jsonEncode(newExperience.toJson()),
    );

    return newExperience;
  }

  Future<ExperienceModel> updateExperience(String id, ExperienceModel exp) async {
    final userId = await _getUserId();
    if (userId == null) {
      throw Exception('Not authenticated');
    }
    await UserLocalStore.ensureUser(userId);

    final existing = await _localStore.getById(id);
    if (existing == null) {
      throw Exception('Experience not found');
    }

    final now = DateTime.now().toUtc().toIso8601String();
    final updatedExperience = exp.copyWith(
      id: id,
      userId: existing.userId,
      createdAt: existing.createdAt,
      updatedAt: now,
    );

    await _localStore.upsert(updatedExperience);

    await _syncQueue.enqueue(
      entityType: SyncEntityType.experience,
      entityId: id,
      operation: SyncOperation.update,
      payload: jsonEncode(updatedExperience.toJson()),
    );

    return updatedExperience;
  }

  Future<void> deleteExperience(String id) async {
    final userId = await _getUserId();
    if (userId == null) {
      throw Exception('Not authenticated');
    }
    await UserLocalStore.ensureUser(userId);

    final existing = await _localStore.getById(id);
    if (existing == null) {
      throw Exception('Experience not found');
    }

    await _localStore.softDelete(id);

    await _syncQueue.enqueue(
      entityType: SyncEntityType.experience,
      entityId: id,
      operation: SyncOperation.delete,
      payload: null,
    );
  }

  Future<void> refreshFromServer() async {
    final userId = await _getUserId();
    if (userId == null) return;
    await UserLocalStore.ensureUser(userId);

    final serverExperiences = await _apiService.getExperiences();
    for (final exp in serverExperiences) {
      final hasPending = await _syncQueue.hasPendingChanges(
        SyncEntityType.experience.name,
        exp.id,
      );
      if (!hasPending) {
        await _localStore.upsert(exp);
      }
    }
  }
}
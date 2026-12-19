// lib/features/categories/data/repositories/category_repository.dart
import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../../../../core/database/user_local_store.dart';
import '../../../../core/sync/sync_models.dart';
import '../../../../core/sync/sync_queue_repository.dart';
import '../local/category_local_store.dart';
import '../models/category_model.dart';
import '../services/category_api_service.dart';

class CategoryRepository {
  final CategoryApiService _apiService;
  final CategoryLocalStore _localStore;
  final SyncQueueRepository _syncQueue;
  final Future<String?> Function() _getUserId;

  CategoryRepository({
    required CategoryApiService apiService,
    required CategoryLocalStore localStore,
    required SyncQueueRepository syncQueue,
    required Future<String?> Function() getUserId,
  })  : _apiService = apiService,
        _localStore = localStore,
        _syncQueue = syncQueue,
        _getUserId = getUserId;

  /// Fetch all categories from local storage.
  Future<List<CategoryModel>> getCategories() async {
    final userId = await _getUserId();
    if (userId == null) return [];
    return _localStore.getAll(userId);
  }

  /// Get a single category by ID from local storage.
  Future<CategoryModel> getCategoryById(String id) async {
    final category = await _localStore.getById(id);
    if (category == null) {
      throw CategoryException('Category not found', CategoryErrorCode.notFound);
    }
    return category;
  }

  /// Create a category locally and enqueue for sync.
  Future<CategoryModel> createCategory(CategoryModel category) async {
    final userId = await _getUserId();
    if (userId == null) {
      throw Exception('Not authenticated');
    }
    await UserLocalStore.ensureUser(userId);

    // Duplicate-name rule (Module 04) enforced locally
    final exists = await _localStore.nameExists(userId, category.name);
    if (exists) {
      throw CategoryException('Category name already exists', CategoryErrorCode.validationError);
    }

    final id = const Uuid().v4();
    final now = DateTime.now().toUtc().toIso8601String();
    final newCategory = category.copyWith(
      id: id,
      userId: userId,
      createdAt: now,
      updatedAt: now,
    );

    await _localStore.upsert(newCategory);

    // Payload stored in backend-ready snake_case for Module 10 sync
    await _syncQueue.enqueue(
      entityType: SyncEntityType.category,
      entityId: id,
      operation: SyncOperation.create,
      payload: jsonEncode({
        'name': newCategory.name,
        'description': newCategory.description,
        'icon_name': newCategory.iconName,
        'color_code': newCategory.colorCode,
      }),
    );

    return newCategory;
  }

  /// Update a category locally and enqueue for sync.
  Future<CategoryModel> updateCategory(String id, CategoryModel category) async {
    final userId = await _getUserId();
    if (userId == null) {
      throw Exception('Not authenticated');
    }
    await UserLocalStore.ensureUser(userId);

    final existing = await _localStore.getById(id);
    if (existing == null) {
      throw CategoryException('Category not found', CategoryErrorCode.notFound);
    }

    final exists = await _localStore.nameExists(userId, category.name, excludeId: id);
    if (exists) {
      throw CategoryException('Category name already exists', CategoryErrorCode.validationError);
    }

    final now = DateTime.now().toUtc().toIso8601String();
    final updatedCategory = category.copyWith(
      id: id,
      userId: existing.userId,
      createdAt: existing.createdAt,
      updatedAt: now,
    );

    await _localStore.upsert(updatedCategory);

    // Payload stored in backend-ready snake_case for Module 10 sync
    await _syncQueue.enqueue(
      entityType: SyncEntityType.category,
      entityId: id,
      operation: SyncOperation.update,
      payload: jsonEncode({
        'name': updatedCategory.name,
        'description': updatedCategory.description,
        'icon_name': updatedCategory.iconName,
        'color_code': updatedCategory.colorCode,
      }),
    );

    return updatedCategory;
  }

  /// Soft-delete a category locally and enqueue for sync.
  Future<void> deleteCategory(String id) async {
    final userId = await _getUserId();
    if (userId == null) {
      throw Exception('Not authenticated');
    }
    await UserLocalStore.ensureUser(userId);

    final existing = await _localStore.getById(id);
    if (existing == null) {
      throw CategoryException('Category not found', CategoryErrorCode.notFound);
    }

    await _localStore.softDelete(id);

    await _syncQueue.enqueue(
      entityType: SyncEntityType.category,
      entityId: id,
      operation: SyncOperation.delete,
      payload: null,
    );
  }

  /// Refresh local cache from server (online only).
  /// Never overwrites categories with pending local changes.
  Future<void> refreshFromServer() async {
    final userId = await _getUserId();
    if (userId == null) return;
    await UserLocalStore.ensureUser(userId);

    final serverCategories = await _apiService.getCategories();
    for (final category in serverCategories) {
      final hasPending = await _syncQueue.hasPendingChanges(
        SyncEntityType.category.name,
        category.id,
      );
      if (!hasPending) {
        await _localStore.upsert(category);
      }
    }
  }
}
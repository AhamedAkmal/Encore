import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/category_model.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/services/category_api_service.dart';
import '../../../authentication/domain/providers/auth_providers.dart';

// --- Service Providers ---

final categoryApiServiceProvider = Provider<CategoryApiService>((ref) {
  final dio = ref.watch(dioProvider);
  final secureStorage = ref.watch(secureStorageProvider);
  return CategoryApiService(dio, () => secureStorage.getToken());
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(apiService: ref.watch(categoryApiServiceProvider));
});

// --- Category State ---

enum CategoryStatus { initial, loading, loaded, error }

class CategoryState {
  final CategoryStatus status;
  final List<CategoryModel> categories;
  final String? errorMessage;

  const CategoryState({
    this.status = CategoryStatus.initial,
    this.categories = const [],
    this.errorMessage,
  });

  CategoryState copyWith({
    CategoryStatus? status,
    List<CategoryModel>? categories,
    String? errorMessage,
  }) {
    return CategoryState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      errorMessage: errorMessage,
    );
  }
}

// --- Category Notifier ---

class CategoryNotifier extends Notifier<CategoryState> {
  @override
  CategoryState build() {
    return const CategoryState();
  }

  CategoryRepository get _repository => ref.read(categoryRepositoryProvider);

  /// Fetch all categories from backend.
  Future<void> fetchCategories() async {
    state = const CategoryState(status: CategoryStatus.loading);
    
    try {
      final categories = await _repository.getCategories();
      state = CategoryState(
        status: CategoryStatus.loaded,
        categories: categories,
      );
    } on CategoryException catch (e) {
      state = CategoryState(status: CategoryStatus.error, errorMessage: e.message);
    } catch (e) {
      state = CategoryState(
        status: CategoryStatus.error,
        errorMessage: 'Failed to load categories. Please try again.',
      );
    }
  }

  Future<bool> createCategory({
    required String name,
    String? description,
    String? iconName,
    String? colorCode,
  }) async {
    try {
      final newCategory = CategoryModel(
        id: '', 
        userId: '', 
        name: name,
        description: description,
        iconName: iconName,
        colorCode: colorCode,
        createdAt: '',
        updatedAt: '',
      );
      
      await _repository.createCategory(newCategory);
      await fetchCategories(); // Refresh list
      return true;
    } on CategoryException catch (e) {
      state = state.copyWith(status: CategoryStatus.error, errorMessage: e.message);
      return false;
    } catch (e) {
      state = state.copyWith(
        status: CategoryStatus.error,
        errorMessage: 'Failed to create category. Please try again.',
      );
      return false;
    }
  }

  /// Update an existing category and refresh the list.
  Future<bool> updateCategory({
    required String id,
    required String name,
    String? description,
    String? iconName,
    String? colorCode,
  }) async {
    try {
      final updatedCategory = CategoryModel(
        id: id,
        userId: '',
        name: name,
        description: description,
        iconName: iconName,
        colorCode: colorCode,
        createdAt: '',
        updatedAt: '',
      );
      
      await _repository.updateCategory(id, updatedCategory);
      await fetchCategories(); // Refresh list
      return true;
    } on CategoryException catch (e) {
      state = state.copyWith(status: CategoryStatus.error, errorMessage: e.message);
      return false;
    } catch (e) {
      state = state.copyWith(
        status: CategoryStatus.error,
        errorMessage: 'Failed to update category. Please try again.',
      );
      return false;
    }
  }

  /// Delete a category and refresh the list.
  Future<bool> deleteCategory(String id) async {
    try {
      await _repository.deleteCategory(id);
      await fetchCategories(); // Refresh list
      return true;
    } on CategoryException catch (e) {
      state = state.copyWith(status: CategoryStatus.error, errorMessage: e.message);
      return false;
    } catch (e) {
      state = state.copyWith(
        status: CategoryStatus.error,
        errorMessage: 'Failed to delete category. Please try again.',
      );
      return false;
    }
  }

  void clearError() {
    if (state.status == CategoryStatus.error) {
      state = state.copyWith(status: CategoryStatus.loaded, errorMessage: null);
    }
  }
}

final categoryNotifierProvider = NotifierProvider<CategoryNotifier, CategoryState>(() {
  return CategoryNotifier();
});

final categoriesProvider = Provider<List<CategoryModel>>((ref) {
  return ref.watch(categoryNotifierProvider).categories;
});

final categoryStatusProvider = Provider<CategoryStatus>((ref) {
  return ref.watch(categoryNotifierProvider).status;
});
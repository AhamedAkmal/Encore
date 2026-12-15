import '../models/category_model.dart';
import '../services/category_api_service.dart';

class CategoryRepository {
  final CategoryApiService _apiService;

  CategoryRepository({required CategoryApiService apiService}) : _apiService = apiService;

  Future<List<CategoryModel>> getCategories() async {
    return await _apiService.getCategories();
  }

  Future<CategoryModel> getCategoryById(String id) async {
    return await _apiService.getCategoryById(id);
  }

  Future<CategoryModel> createCategory(CategoryModel category) async {
    return await _apiService.createCategory(category);
  }

  Future<CategoryModel> updateCategory(String id, CategoryModel category) async {
    return await _apiService.updateCategory(id, category);
  }

  Future<void> deleteCategory(String id) async {
    await _apiService.deleteCategory(id);
  }
}
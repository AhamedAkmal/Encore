import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_message_widget.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../routing/routes.dart';
import '../../domain/providers/category_providers.dart';
import '../widgets/category_card.dart';

class CategoryListScreen extends ConsumerStatefulWidget {
  const CategoryListScreen({super.key});

  @override
  ConsumerState<CategoryListScreen> createState() => _CategoryListScreenState();
}

class _CategoryListScreenState extends ConsumerState<CategoryListScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch categories when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(categoryNotifierProvider.notifier).fetchCategories();
    });
  }

  Future<void> _refreshCategories() async {
    await ref.read(categoryNotifierProvider.notifier).fetchCategories();
  }

  Future<void> _confirmDelete(String categoryId, String categoryName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text('Are you sure you want to delete "$categoryName"? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final success = await ref.read(categoryNotifierProvider.notifier).deleteCategory(categoryId);
      if (!success && mounted) {
        final state = ref.read(categoryNotifierProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.errorMessage ?? 'Failed to delete category')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(categoryNotifierProvider);

    // Listen for errors
    ref.listen(categoryNotifierProvider, (previous, next) {
      if (next.status == CategoryStatus.error && next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.errorMessage!), backgroundColor: Theme.of(context).colorScheme.error),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshCategories,
          ),
        ],
      ),
      body: _buildBody(context, state),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.addCategory),
        icon: const Icon(Icons.add),
        label: const Text('Add Category'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, CategoryState state) {
    switch (state.status) {
      case CategoryStatus.initial:
      case CategoryStatus.loading:
        return const LoadingIndicator(message: 'Loading categories...');
      
      case CategoryStatus.error:
        return ErrorMessageWidget(
          message: state.errorMessage ?? 'Failed to load categories',
          onRetry: _refreshCategories,
        );
      
      case CategoryStatus.loaded:
        if (state.categories.isEmpty) {
          return EmptyStateWidget(
            title: 'No Categories Yet',
            description: 'Create your first category to organize your experiences!',
            icon: Icons.category_outlined,
            actionLabel: 'Add Category',
            onAction: () => context.push(AppRoutes.addCategory),
          );
        }
        
        return RefreshIndicator(
          onRefresh: _refreshCategories,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.categories.length,
            itemBuilder: (context, index) {
              final category = state.categories[index];
              return CategoryCard(
                category: category,
                onEdit: () => context.push('${AppRoutes.editCategory}?id=${category.id}'),
                onDelete: () => _confirmDelete(category.id, category.name),
              );
            },
          ),
        );
    }
  }
}
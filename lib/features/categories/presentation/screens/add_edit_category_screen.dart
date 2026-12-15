import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../data/models/category_model.dart';
import '../../domain/providers/category_providers.dart';

class AddEditCategoryScreen extends ConsumerStatefulWidget {
  final String? categoryId;
  const AddEditCategoryScreen({super.key, this.categoryId});

  @override
  ConsumerState<AddEditCategoryScreen> createState() => _AddEditCategoryScreenState();
}

class _AddEditCategoryScreenState extends ConsumerState<AddEditCategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedIcon;
  String? _selectedColor;

  bool get isEditing => widget.categoryId != null;
  CategoryModel? _existingCategory;

  final List<Map<String, String>> _iconOptions = [
    {'name': 'movie', 'label': 'Movie'},
    {'name': 'music', 'label': 'Music'},
    {'name': 'book', 'label': 'Book'},
    {'name': 'game', 'label': 'Game'},
    {'name': 'podcast', 'label': 'Podcast'},
    {'name': 'concert', 'label': 'Concert'},
    {'name': 'hobby', 'label': 'Hobby'},
    {'name': 'social', 'label': 'Social'},
    {'name': 'tv', 'label': 'TV Series'},
  ];

  final List<String> _colorOptions = [
    '#FF5733', '#33FF57', '#3357FF', '#FF33A1', '#33FFF5',
    '#F5FF33', '#FF8C33', '#8C33FF', '#33FF8C', '#FF3333',
  ];

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _loadExistingCategory();
    }
  }

  void _loadExistingCategory() {
    final categories = ref.read(categoriesProvider);
    _existingCategory = categories.firstWhere(
      (c) => c.id == widget.categoryId,
      orElse: () => categories.first,
    );
    
    _nameController.text = _existingCategory!.name;
    _descriptionController.text = _existingCategory!.description ?? '';
    _selectedIcon = _existingCategory!.iconName;
    _selectedColor = _existingCategory!.colorCode;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    bool success;
    if (isEditing) {
      success = await ref.read(categoryNotifierProvider.notifier).updateCategory(
            id: widget.categoryId!,
            name: _nameController.text.trim(),
            description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
            iconName: _selectedIcon,
            colorCode: _selectedColor,
          );
    } else {
      success = await ref.read(categoryNotifierProvider.notifier).createCategory(
            name: _nameController.text.trim(),
            description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
            iconName: _selectedIcon,
            colorCode: _selectedColor,
          );
    }

    if (success && mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(categoryNotifierProvider);
    final isLoading = state.status == CategoryStatus.loading;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Category' : 'Add Category')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Name field
              CustomTextField(
                label: 'Category Name',
                hintText: 'e.g., Movies, Books, Gaming',
                controller: _nameController,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Name is required';
                  if (value.trim().length < 2) return 'Name must be at least 2 characters';
                  if (value.trim().length > 50) return 'Name must not exceed 50 characters';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description field
              CustomTextField(
                label: 'Description (Optional)',
                hintText: 'Brief description of this category',
                controller: _descriptionController,
                maxLines: 3,
                validator: (value) {
                  if (value != null && value.length > 200) return 'Description must not exceed 200 characters';
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Icon selection
              Text('Icon', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _iconOptions.map((icon) {
                  final isSelected = _selectedIcon == icon['name'];
                  return ChoiceChip(
                    label: Text(icon['label']!),
                    selected: isSelected,
                    onSelected: (selected) => setState(() => _selectedIcon = selected ? icon['name'] : null),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Color selection
              Text('Color', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _colorOptions.map((color) {
                  final isSelected = _selectedColor == color;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColor = isSelected ? null : color),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Color(int.parse(color.replaceFirst('#', '0xFF'))),
                        shape: BoxShape.circle,
                        border: isSelected ? Border.all(color: Theme.of(context).colorScheme.onSurface, width: 3) : null,
                      ),
                      child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),

              // Submit button
              PrimaryButton(
                label: isEditing ? 'Update Category' : 'Create Category',
                isLoading: isLoading,
                onPressed: _handleSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
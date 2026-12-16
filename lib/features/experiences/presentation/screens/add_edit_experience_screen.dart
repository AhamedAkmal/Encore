import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../categories/domain/providers/category_providers.dart';
import '../../data/models/experience_model.dart';
import '../../domain/providers/experience_providers.dart';

class AddEditExperienceScreen extends ConsumerStatefulWidget {
  final String? experienceId;
  const AddEditExperienceScreen({super.key, this.experienceId});

  @override
  ConsumerState<AddEditExperienceScreen> createState() => _AddEditExperienceScreenState();
}

class _AddEditExperienceScreenState extends ConsumerState<AddEditExperienceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  ExperienceStatus _status = ExperienceStatus.planned;
  String? _categoryId;
  DateTime? _plannedDate;
  bool _isFavourite = false;
  bool _isSubmitting = false;

  bool get isEditing => widget.experienceId != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(categoryNotifierProvider).categories.isEmpty) {
        ref.read(categoryNotifierProvider.notifier).fetchCategories();
      }
      if (isEditing) _loadExisting();
    });
  }

  void _loadExisting() {
    final list = ref.read(experienceNotifierProvider).experiences;
    ExperienceModel? exp;
    for (final e in list) {
      if (e.id == widget.experienceId) { exp = e; break; }
    }
    if (exp == null) return;
    _titleController.text = exp.title;
    _descriptionController.text = exp.description ?? '';
    _status = exp.status;
    _categoryId = exp.categoryId;
    _isFavourite = exp.isFavourite;
    if (exp.plannedDate != null) _plannedDate = DateTime.tryParse(exp.plannedDate!);
    setState(() {});
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String _formatDateForBackend(DateTime d) {
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _plannedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _plannedDate = picked);
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate() || _isSubmitting) return;
    setState(() => _isSubmitting = true);

    final model = ExperienceModel(
      id: widget.experienceId ?? '',
      userId: '',
      categoryId: _categoryId,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      status: _status,
      plannedDate: _plannedDate == null ? null : _formatDateForBackend(_plannedDate!),
      isFavourite: _isFavourite,
      createdAt: '',
      updatedAt: '',
    );

    final notifier = ref.read(experienceNotifierProvider.notifier);
    final success = isEditing
        ? await notifier.updateExperience(widget.experienceId!, model)
        : await notifier.createExperience(model);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isEditing ? 'Experience updated' : 'Experience created')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark ? Colors.grey.shade300 : Colors.grey.shade700;
    final categories = ref.watch(categoryNotifierProvider).categories;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Experience' : 'Add Experience')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                label: 'Title',
                hintText: 'e.g., Interstellar, The Hobbit',
                controller: _titleController,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Title is required';
                  if (value.trim().length > 200) return 'Title must not exceed 200 characters';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Category selector — label above box for consistent alignment
              Text('Category (optional)', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              DropdownButtonFormField<String?>(
                initialValue: _categoryId,
                decoration: const InputDecoration(),
                items: [
                  const DropdownMenuItem(value: null, child: Text('No category')),
                  ...categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))),
                ],
                onChanged: (value) => setState(() => _categoryId = value),
              ),
              const SizedBox(height: 16),

              // Status selector — label above box for consistent alignment
              Text('Status', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              DropdownButtonFormField<ExperienceStatus>(
                initialValue: _status,
                decoration: const InputDecoration(),
                items: ExperienceStatus.values
                    .map((s) => DropdownMenuItem(value: s, child: Text(s.displayName)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _status = value);
                },
              ),
              const SizedBox(height: 16),

              CustomTextField(
                label: 'Description (Optional)',
                hintText: 'Notes about this experience',
                controller: _descriptionController,
                maxLines: 4,
                validator: (value) {
                  if (value != null && value.length > 2000) {
                    return 'Description must not exceed 2000 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Planned date picker
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.event_outlined),
                      label: Text(
                        _plannedDate == null
                            ? 'Pick planned date (optional)'
                            : _formatDateForBackend(_plannedDate!),
                      ),
                    ),
                  ),
                  if (_plannedDate != null)
                    IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(() => _plannedDate = null),
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // Favourite toggle
              SwitchListTile(
                title: Text('Mark as favourite', style: TextStyle(color: labelColor)),
                value: _isFavourite,
                activeThumbColor: Colors.red.shade400,
                onChanged: (value) => setState(() => _isFavourite = value),
              ),
              const SizedBox(height: 24),

              PrimaryButton(
                label: isEditing ? 'Update Experience' : 'Create Experience',
                isLoading: _isSubmitting,
                onPressed: _handleSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../experiences/domain/providers/experience_providers.dart';
import '../../domain/providers/review_providers.dart';
import '../widgets/star_rating.dart';

class AddEditReviewScreen extends ConsumerStatefulWidget {
  final String experienceId;
  final String experienceTitle;
  const AddEditReviewScreen({
    super.key,
    required this.experienceId,
    required this.experienceTitle,
  });

  @override
  ConsumerState<AddEditReviewScreen> createState() => _AddEditReviewScreenState();
}

class _AddEditReviewScreenState extends ConsumerState<AddEditReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _commentController = TextEditingController();

  int _rating = 0;
  bool _isEditing = false;
  bool _isSubmitting = false;
  String? _ratingError;

  @override
  void initState() {
    super.initState();
    final state = ref.read(reviewNotifierProvider);
    if (state.experienceId == widget.experienceId && state.review != null) {
      _rating = state.review!.rating;
      _commentController.text = state.review!.comment ?? '';
      _isEditing = true;
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_rating < 1 || _rating > 5) {
      setState(() => _ratingError = 'Please select a rating between 1 and 5 stars');
      return;
    }
    if (!_formKey.currentState!.validate() || _isSubmitting) return;

    setState(() {
      _isSubmitting = true;
      _ratingError = null;
    });

    final success = await ref.read(reviewNotifierProvider.notifier).saveReview(
          experienceId: widget.experienceId,
          rating: _rating,
          comment: _commentController.text.trim().isEmpty
              ? null
              : _commentController.text.trim(),
        );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (success) {
      ref.read(experienceNotifierProvider.notifier).fetchExperiences();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_isEditing ? 'Review updated' : 'Review saved')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtitleColor = isDark ? Colors.grey.shade300 : Colors.grey.shade600;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Review' : 'Add Review')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.experienceTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(color: subtitleColor),
              ),
              const SizedBox(height: 24),

              Text('Your Rating', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 4),
              StarRating(
                rating: _rating,
                onRatingChanged: (value) => setState(() {
                  _rating = value;
                  _ratingError = null;
                }),
              ),
              if (_ratingError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    _ratingError!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 24),

              CustomTextField(
                label: 'Review (Optional)',
                hintText: 'Share your thoughts about this experience...',
                controller: _commentController,
                maxLines: 5,
                validator: (value) {
                  if (value != null && value.length > 2000) {
                    return 'Review must not exceed 2000 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              PrimaryButton(
                label: _isEditing ? 'Update Review' : 'Save Review',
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
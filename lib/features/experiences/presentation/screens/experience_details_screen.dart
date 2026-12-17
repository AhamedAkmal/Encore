import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../routing/routes.dart';
import '../../../sessions/domain/providers/session_providers.dart';
import '../../../sessions/presentation/widgets/session_card.dart';
import '../../../reviews/domain/providers/review_providers.dart';
import '../../../reviews/presentation/widgets/review_card.dart';
import '../../data/models/experience_model.dart';
import '../../domain/providers/experience_providers.dart';
import '../widgets/category_badge.dart';
import '../widgets/status_badge.dart';

class ExperienceDetailsScreen extends ConsumerWidget {
  final String experienceId;
  const ExperienceDetailsScreen({super.key, required this.experienceId});

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, String title) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Experience'),
        content: Text('Are you sure you want to delete "$title"? This action cannot be undone.'),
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

    if (confirmed == true) {
      final success = await ref.read(experienceNotifierProvider.notifier).deleteExperience(experienceId);
      if (context.mounted) {
        if (success) {
          context.pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to delete experience')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(experienceNotifierProvider);
    ExperienceModel? experience;
    for (final e in state.experiences) {
      if (e.id == experienceId) { experience = e; break; }
    }

    if (experience == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Experience Details')),
        body: const Center(child: Text('Experience not found')),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtitleColor = isDark ? Colors.grey.shade300 : Colors.grey.shade600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Experience Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push('${AppRoutes.editExperience}?id=${experience!.id}'),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context, ref, experience!.title),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(experience.title, style: Theme.of(context).textTheme.headlineSmall),
              ),
              if (experience.isFavourite)
                Icon(Icons.favorite, color: Colors.red.shade400),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusBadge(status: experience.status),
              if (experience.categoryName != null)
                CategoryBadge(
                  categoryName: experience.categoryName!,
                  colorCode: experience.categoryColor,
                ),
            ],
          ),
          if (experience.plannedDate != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.event_outlined, size: 18, color: subtitleColor),
                const SizedBox(width: 8),
                Text('Planned: ${experience.plannedDate}', style: TextStyle(color: subtitleColor)),
              ],
            ),
          ],
          const SizedBox(height: 24),
          Text('Description', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            experience.description ?? 'No description provided.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: subtitleColor),
          ),
          const SizedBox(height: 32),

          _SessionsSection(experienceId: experience.id),
          const SizedBox(height: 16),

          _ReviewsSection(
            experienceId: experience.id,
            experienceTitle: experience.title,
          ),
        ],
      ),
    );
  }
}

class _SessionsSection extends ConsumerStatefulWidget {
  final String experienceId;
  const _SessionsSection({required this.experienceId});

  @override
  ConsumerState<_SessionsSection> createState() => _SessionsSectionState();
}

class _SessionsSectionState extends ConsumerState<_SessionsSection> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(sessionNotifierProvider).sessions.isEmpty) {
        ref.read(sessionNotifierProvider.notifier).fetchSessions();
      }
    });
  }

  Future<void> _confirmDeleteSession(String sessionId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Session'),
        content: const Text('Are you sure you want to delete this session log? This action cannot be undone.'),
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
      final success = await ref.read(sessionNotifierProvider.notifier).deleteSession(sessionId);
      if (!success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete session')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessions = ref.watch(sessionsForExperienceProvider(widget.experienceId));
    final isLoading = ref.watch(sessionNotifierProvider).isLoading;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtitleColor = isDark ? Colors.grey.shade300 : Colors.grey.shade600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Sessions', style: Theme.of(context).textTheme.titleMedium),
            TextButton.icon(
              onPressed: () =>
                  context.push('${AppRoutes.addSession}?experienceId=${widget.experienceId}'),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Log Session'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (isLoading && sessions.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (sessions.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Icon(Icons.timer_outlined, size: 36, color: subtitleColor),
                  const SizedBox(height: 8),
                  Text('No sessions logged yet', style: TextStyle(color: subtitleColor)),
                ],
              ),
            ),
          )
        else
          for (final session in sessions)
            SessionCard(
              session: session,
              onEdit: () => context.push('${AppRoutes.editSession}?id=${session.id}'),
              onDelete: () => _confirmDeleteSession(session.id),
            ),
      ],
    );
  }
}

class _ReviewsSection extends ConsumerStatefulWidget {
  final String experienceId;
  final String experienceTitle;
  const _ReviewsSection({required this.experienceId, required this.experienceTitle});

  @override
  ConsumerState<_ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends ConsumerState<_ReviewsSection> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(reviewNotifierProvider.notifier).loadReview(widget.experienceId);
    });
  }

  void _openForm() {
    context.push(
      '${AppRoutes.addEditReview}?experienceId=${widget.experienceId}'
      '&title=${Uri.encodeComponent(widget.experienceTitle)}',
    );
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Review'),
        content: const Text('Are you sure you want to delete your review? This action cannot be undone.'),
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
      final success = await ref.read(reviewNotifierProvider.notifier).deleteReview(widget.experienceId);
      if (!mounted) return;
      if (success) {
        ref.read(experienceNotifierProvider.notifier).fetchExperiences();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete review')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(reviewNotifierProvider);
    final isThisExperience = state.experienceId == widget.experienceId;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtitleColor = isDark ? Colors.grey.shade300 : Colors.grey.shade600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Review', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (!isThisExperience || state.isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (state.errorMessage != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(state.errorMessage!, style: TextStyle(color: subtitleColor)),
                  TextButton(
                    onPressed: () =>
                        ref.read(reviewNotifierProvider.notifier).loadReview(widget.experienceId),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          )
        else if (state.review == null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Icon(Icons.star_outline, size: 36, color: subtitleColor),
                  const SizedBox(height: 8),
                  Text('No review yet', style: TextStyle(color: subtitleColor)),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _openForm,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Review'),
                  ),
                ],
              ),
            ),
          )
        else
          ReviewCard(
            review: state.review!,
            onEdit: _openForm,
            onDelete: _confirmDelete,
          ),
      ],
    );
  }
}
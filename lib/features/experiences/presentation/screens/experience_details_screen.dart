import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../routing/routes.dart';
import '../../data/models/experience_model.dart';
import '../widgets/category_badge.dart';
import '../../domain/providers/experience_providers.dart';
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

          Card(
            child: ListTile(
              leading: const Icon(Icons.timer_outlined),
              title: const Text('Session Logs'),
              subtitle: const Text('Available in Module 06'),
              enabled: false,
              textColor: subtitleColor,
              iconColor: subtitleColor,
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.star_outline),
              title: const Text('Reviews & Ratings'),
              subtitle: const Text('Available in Module 07'),
              enabled: false,
              textColor: subtitleColor,
              iconColor: subtitleColor,
            ),
          ),
        ],
      ),
    );
  }
}
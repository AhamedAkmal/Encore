// lib/features/experiences/presentation/widgets/experience_summary_card.dart
import 'package:flutter/material.dart';
import '../../data/models/experience_model.dart';
import 'category_badge.dart';
import 'status_badge.dart';

/// Reusable summary card for displaying an experience in lists.
class ExperienceSummaryCard extends StatelessWidget {
  final ExperienceModel experience;
  final VoidCallback? onTap;

  const ExperienceSummaryCard({super.key, required this.experience, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? Colors.white : Colors.black87;
    final subtitleColor = isDark ? Colors.grey.shade300 : Colors.grey.shade600;
    final ratingColor = isDark ? Colors.amber.shade300 : Colors.amber.shade700;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      experience.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: titleColor,
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (experience.isFavourite)
                    Icon(Icons.favorite, color: Colors.red.shade400, size: 20),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusBadge(status: experience.status),
                  if (experience.categoryName != null)
                    CategoryBadge(
                      categoryName: experience.categoryName!,
                      colorCode: experience.categoryColor,
                    ),
                  // Module 07: user's own rating pill (only when a review exists)
                  if (experience.userRating != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star, size: 14, color: ratingColor),
                          const SizedBox(width: 4),
                          Text(
                            '${experience.userRating}/5',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: ratingColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (experience.plannedDate != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.event_outlined, size: 14, color: subtitleColor),
                        const SizedBox(width: 4),
                        Text(
                          _formatDate(experience.plannedDate!),
                          style: TextStyle(fontSize: 12, color: subtitleColor),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (_) {
      return isoDate;
    }
  }
}
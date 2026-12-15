// lib/features/categories/presentation/widgets/category_card.dart
import 'package:flutter/material.dart';
import '../../data/models/category_model.dart';

/// Reusable card widget for displaying a single category.
class CategoryCard extends StatelessWidget {
  final CategoryModel category;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const CategoryCard({
    super.key,
    required this.category,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    // Parse color or use default primary
    Color categoryColor = Theme.of(context).colorScheme.primary;
    if (category.colorCode != null && category.colorCode!.isNotEmpty) {
      try {
        categoryColor = Color(int.parse(category.colorCode!.replaceFirst('#', '0xFF')));
      } catch (_) {}
    }

    // Explicitly define colors for visibility on the card surface
    final Color titleColor = isDarkMode ? Colors.white : Colors.black87;
    final Color descriptionColor = isDarkMode ? Colors.grey.shade300 : Colors.grey.shade600;
    final Color actionIconColor = isDarkMode ? Colors.grey.shade300 : Colors.grey.shade600;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icon container with category color
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: categoryColor.withValues(alpha: 0.2), // Slightly higher alpha for visibility
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getIconData(category.iconName),
                  color: categoryColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              
              // Category info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: titleColor,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    if (category.description != null && category.description!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        category.description!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: descriptionColor, // Explicitly visible color
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              
              // Action buttons with explicit colors
              if (onEdit != null)
                IconButton(
                  icon: Icon(Icons.edit_outlined, size: 20, color: actionIconColor),
                  onPressed: onEdit,
                  visualDensity: VisualDensity.compact,
                ),
              if (onDelete != null)
                IconButton(
                  icon: Icon(Icons.delete_outline, size: 20, color: actionIconColor),
                  onPressed: onDelete,
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getIconData(String? iconName) {
    switch (iconName?.toLowerCase()) {
      case 'movie': return Icons.movie_outlined;
      case 'music': return Icons.music_note_outlined;
      case 'book': return Icons.book_outlined;
      case 'game': return Icons.sports_esports_outlined;
      case 'podcast': return Icons.podcasts_outlined;
      case 'concert': return Icons.event_note_outlined;
      case 'hobby': return Icons.brush_outlined;
      case 'social': return Icons.group_outlined;
      case 'tv': return Icons.tv_outlined;
      default: return Icons.category_outlined;
    }
  }
}
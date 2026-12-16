import 'package:flutter/material.dart';

class CategoryBadge extends StatelessWidget {
  final String categoryName;
  final String? colorCode;

  const CategoryBadge({
    super.key,
    required this.categoryName,
    this.colorCode,
  });

  @override
  Widget build(BuildContext context) {
    Color color = Theme.of(context).colorScheme.primary;
    if (colorCode != null && colorCode!.isNotEmpty) {
      try {
        color = Color(int.parse(colorCode!.replaceFirst('#', '0xFF')));
      } catch (_) {}
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.category_outlined, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            categoryName,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }
}
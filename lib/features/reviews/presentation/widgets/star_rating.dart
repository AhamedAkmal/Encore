import 'package:flutter/material.dart';

class StarRating extends StatelessWidget {
  final int rating;
  final ValueChanged<int>? onRatingChanged;
  final double size;

  const StarRating({
    super.key,
    required this.rating,
    this.onRatingChanged,
    this.size = 28,
  });

  @override
  Widget build(BuildContext context) {
    final color = Colors.amber.shade600;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 1; i <= 5; i++)
          IconButton(
            icon: Icon(
              i <= rating ? Icons.star : Icons.star_border,
              color: color,
              size: size,
            ),
            onPressed: onRatingChanged == null ? null : () => onRatingChanged!(i),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          ),
      ],
    );
  }
}
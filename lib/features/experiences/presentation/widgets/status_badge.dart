import 'package:flutter/material.dart';
import '../../data/models/experience_model.dart';

class StatusBadge extends StatelessWidget {
  final ExperienceStatus status;
  const StatusBadge({super.key, required this.status});

  Color get _color {
    switch (status) {
      case ExperienceStatus.planned: return Colors.blue;
      case ExperienceStatus.inProgress: return Colors.orange;
      case ExperienceStatus.completed: return Colors.green;
      case ExperienceStatus.dropped: return Colors.red;
    }
  }

  IconData get _icon {
    switch (status) {
      case ExperienceStatus.planned: return Icons.schedule_outlined;
      case ExperienceStatus.inProgress: return Icons.play_circle_outline;
      case ExperienceStatus.completed: return Icons.check_circle_outline;
      case ExperienceStatus.dropped: return Icons.cancel_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: 14, color: _color),
          const SizedBox(width: 4),
          Text(
            status.displayName,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _color),
          ),
        ],
      ),
    );
  }
}
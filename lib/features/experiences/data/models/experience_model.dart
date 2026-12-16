enum ExperienceStatus {
  planned,
  inProgress,
  completed,
  dropped;

  String get value {
    switch (this) {
      case ExperienceStatus.planned: return 'planned';
      case ExperienceStatus.inProgress: return 'in_progress';
      case ExperienceStatus.completed: return 'completed';
      case ExperienceStatus.dropped: return 'dropped';
    }
  }

  String get displayName {
    switch (this) {
      case ExperienceStatus.planned: return 'Planned';
      case ExperienceStatus.inProgress: return 'In Progress';
      case ExperienceStatus.completed: return 'Completed';
      case ExperienceStatus.dropped: return 'Dropped';
    }
  }

  static ExperienceStatus fromString(String value) {
    return ExperienceStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => ExperienceStatus.planned,
    );
  }
}

class ExperienceModel {
  final String id;
  final String userId;
  final String? categoryId;
  final String title;
  final String? description;
  final ExperienceStatus status;
  final String? plannedDate;
  final bool isFavourite;
  final String createdAt;
  final String updatedAt;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;

  const ExperienceModel({
    required this.id,
    required this.userId,
    this.categoryId,
    required this.title,
    this.description,
    required this.status,
    this.plannedDate,
    required this.isFavourite,
    required this.createdAt,
    required this.updatedAt,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
  });

  factory ExperienceModel.fromJson(Map<String, dynamic> json) {
    return ExperienceModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      categoryId: json['category_id'] as String?,
      title: json['title'] as String,
      description: json['description'] as String?,
      status: ExperienceStatus.fromString(json['status'] as String),
      plannedDate: json['planned_date'] as String?,
      isFavourite: (json['is_favourite'] as int) == 1,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
      categoryName: json['category_name'] as String?,
      categoryIcon: json['category_icon'] as String?,
      categoryColor: json['category_color'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'categoryId': categoryId,
      'title': title,
      'description': description,
      'status': status.value,
      'plannedDate': plannedDate,
      'isFavourite': isFavourite,
    };
  }

  ExperienceModel copyWith({
    String? id,
    String? userId,
    String? categoryId,
    String? title,
    String? description,
    ExperienceStatus? status,
    String? plannedDate,
    bool? isFavourite,
    String? createdAt,
    String? updatedAt,
    String? categoryName,
    String? categoryIcon,
    String? categoryColor,
  }) {
    return ExperienceModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      plannedDate: plannedDate ?? this.plannedDate,
      isFavourite: isFavourite ?? this.isFavourite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      categoryName: categoryName ?? this.categoryName,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      categoryColor: categoryColor ?? this.categoryColor,
    );
  }
}
class ReviewModel {
  final String id;
  final String experienceId;
  final String userId;
  final int rating;
  final String? comment;
  final String createdAt;
  final String updatedAt;

  const ReviewModel({
    required this.id,
    required this.experienceId,
    required this.userId,
    required this.rating,
    this.comment,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] as String,
      experienceId: json['experience_id'] as String,
      userId: json['user_id'] as String,
      rating: json['rating'] as int,
      comment: json['comment'] as String?,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rating': rating,
      'comment': comment,
    };
  }

  ReviewModel copyWith({
    String? id,
    String? experienceId,
    String? userId,
    int? rating,
    String? comment,
    String? createdAt,
    String? updatedAt,
  }) {
    return ReviewModel(
      id: id ?? this.id,
      experienceId: experienceId ?? this.experienceId,
      userId: userId ?? this.userId,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
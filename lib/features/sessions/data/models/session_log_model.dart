class SessionLogModel {
  final String id;
  final String experienceId;
  final String userId;
  final String sessionDate;
  final int? durationMinutes;
  final int? moodRating;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  final String? experienceTitle;

  const SessionLogModel({
    required this.id,
    required this.experienceId,
    required this.userId,
    required this.sessionDate,
    this.durationMinutes,
    this.moodRating,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.experienceTitle,
  });

  factory SessionLogModel.fromJson(Map<String, dynamic> json) {
    return SessionLogModel(
      id: json['id'] as String,
      experienceId: json['experience_id'] as String,
      userId: json['user_id'] as String,
      sessionDate: json['session_date'] as String,
      durationMinutes: json['duration_minutes'] as int?,
      moodRating: json['mood_rating'] as int?,
      notes: json['notes'] as String?,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
      experienceTitle: json['experience_title'] as String?,
    );
  }

  Map<String, dynamic> toJson({bool includeExperienceId = false}) {
    return {
      if (includeExperienceId) 'experienceId': experienceId,
      'sessionDate': sessionDate,
      'durationMinutes': durationMinutes,
      'moodRating': moodRating,
      'notes': notes,
    };
  }

  SessionLogModel copyWith({
    String? id,
    String? experienceId,
    String? userId,
    String? sessionDate,
    int? durationMinutes,
    int? moodRating,
    String? notes,
    String? createdAt,
    String? updatedAt,
    String? experienceTitle,
  }) {
    return SessionLogModel(
      id: id ?? this.id,
      experienceId: experienceId ?? this.experienceId,
      userId: userId ?? this.userId,
      sessionDate: sessionDate ?? this.sessionDate,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      moodRating: moodRating ?? this.moodRating,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      experienceTitle: experienceTitle ?? this.experienceTitle,
    );
  }
}
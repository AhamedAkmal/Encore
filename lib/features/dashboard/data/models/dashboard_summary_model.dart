class DashboardStatistics {
  final int totalExperiences;
  final int completedExperiences;
  final int plannedExperiences;
  final double? averageRating;

  const DashboardStatistics({
    required this.totalExperiences,
    required this.completedExperiences,
    required this.plannedExperiences,
    this.averageRating,
  });

  factory DashboardStatistics.fromJson(Map<String, dynamic> json) {
    return DashboardStatistics(
      totalExperiences: json['totalExperiences'] as int,
      completedExperiences: json['completedExperiences'] as int,
      plannedExperiences: json['plannedExperiences'] as int,
      averageRating: (json['averageRating'] as num?)?.toDouble(),
    );
  }
}

class RecentSessionModel {
  final String id;
  final String experienceId;
  final String sessionDate;
  final int? durationMinutes;
  final int? moodRating;
  final String? experienceTitle;

  const RecentSessionModel({
    required this.id,
    required this.experienceId,
    required this.sessionDate,
    this.durationMinutes,
    this.moodRating,
    this.experienceTitle,
  });

  factory RecentSessionModel.fromJson(Map<String, dynamic> json) {
    return RecentSessionModel(
      id: json['id'] as String,
      experienceId: json['experience_id'] as String,
      sessionDate: json['session_date'] as String,
      durationMinutes: json['duration_minutes'] as int?,
      moodRating: json['mood_rating'] as int?,
      experienceTitle: json['experience_title'] as String?,
    );
  }
}

class DashboardSummaryModel {
  final DashboardStatistics statistics;
  final List<RecentSessionModel> recentSessions;

  final int? pendingSyncCount;

  const DashboardSummaryModel({
    required this.statistics,
    required this.recentSessions,
    this.pendingSyncCount,
  });

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    return DashboardSummaryModel(
      statistics: DashboardStatistics.fromJson(json['statistics'] as Map<String, dynamic>),
      recentSessions: (json['recentSessions'] as List<dynamic>)
          .map((e) => RecentSessionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      pendingSyncCount: json['pendingSyncCount'] as int?,
    );
  }
}
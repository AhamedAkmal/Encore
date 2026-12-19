import '../../../../core/database/local_database.dart';
import '../../../sessions/data/models/session_log_model.dart';

class DashboardLocalStore {
  Future<Map<String, dynamic>> getStatistics(String userId) async {
    final db = await LocalDatabase.database;
    final rows = await db.rawQuery(
      '''
      SELECT
        COUNT(*) AS total_experiences,
        COALESCE(SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END), 0) AS completed_experiences,
        COALESCE(SUM(CASE WHEN status = 'planned' THEN 1 ELSE 0 END), 0) AS planned_experiences
      FROM experiences
      WHERE user_id = ? AND deleted_at IS NULL
      ''',
      [userId],
    );
    return rows.first;
  }

  Future<double?> getAverageRating(String userId) async {
    final db = await LocalDatabase.database;
    final rows = await db.rawQuery(
      '''
      SELECT AVG(rating) AS average_rating
      FROM reviews
      WHERE user_id = ? AND deleted_at IS NULL
      ''',
      [userId],
    );
    final value = rows.first['average_rating'];
    return value == null ? null : (value as num).toDouble();
  }

  Future<List<SessionLogModel>> getRecentSessions(String userId, {int limit = 5}) async {
    final db = await LocalDatabase.database;
    final rows = await db.rawQuery(
      '''
      SELECT s.*, e.title AS experience_title
      FROM session_logs s
      JOIN experiences e ON s.experience_id = e.id AND e.deleted_at IS NULL
      WHERE s.user_id = ? AND s.deleted_at IS NULL
      ORDER BY s.session_date DESC, s.created_at DESC
      LIMIT ?
      ''',
      [userId, limit],
    );

    return rows
        .map((map) => SessionLogModel(
              id: map['id'] as String,
              experienceId: map['experience_id'] as String,
              userId: map['user_id'] as String,
              sessionDate: map['session_date'] as String,
              durationMinutes: map['duration_minutes'] as int?,
              moodRating: map['mood_rating'] as int?,
              notes: map['notes'] as String?,
              createdAt: map['created_at'] as String,
              updatedAt: map['updated_at'] as String,
              experienceTitle: map['experience_title'] as String?,
            ))
        .toList();
  }
}
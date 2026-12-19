import 'package:sqflite/sqflite.dart';
import '../../../../core/database/local_database.dart';
import '../models/session_log_model.dart';

class SessionLocalStore {
  String _now() => DateTime.now().toUtc().toIso8601String();

  Future<List<SessionLogModel>> query(
    String userId, {
    String? experienceId,
  }) async {
    final db = await LocalDatabase.database;

    final where = StringBuffer('s.user_id = ? AND s.deleted_at IS NULL');
    final args = <dynamic>[userId];
    if (experienceId != null && experienceId.isNotEmpty) {
      where.write(' AND s.experience_id = ?');
      args.add(experienceId);
    }

    final rows = await db.rawQuery(
      '''
      SELECT s.*, e.title AS experience_title
      FROM session_logs s
      JOIN experiences e ON s.experience_id = e.id AND e.deleted_at IS NULL
      WHERE $where
      ORDER BY s.session_date DESC, s.created_at DESC
      ''',
      args,
    );
    return rows.map(_fromMap).toList();
  }

  Future<SessionLogModel?> getById(String id) async {
    final db = await LocalDatabase.database;
    final rows = await db.rawQuery(
      '''
      SELECT s.*, e.title AS experience_title
      FROM session_logs s
      JOIN experiences e ON s.experience_id = e.id AND e.deleted_at IS NULL
      WHERE s.id = ? AND s.deleted_at IS NULL
      ''',
      [id],
    );
    return rows.isEmpty ? null : _fromMap(rows.first);
  }

  Future<void> upsert(SessionLogModel session, {Transaction? txn}) async {
    final db = await LocalDatabase.database;
    final executor = txn ?? db;
    await executor.insert(
      'session_logs',
      _toMap(session),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> softDelete(String id, {Transaction? txn}) async {
    final db = await LocalDatabase.database;
    final executor = txn ?? db;
    await executor.update(
      'session_logs',
      {'deleted_at': _now()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  SessionLogModel _fromMap(Map<String, dynamic> map) {
    return SessionLogModel(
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
    );
  }

  Map<String, dynamic> _toMap(SessionLogModel s) {
    return {
      'id': s.id,
      'experience_id': s.experienceId,
      'user_id': s.userId,
      'session_date': s.sessionDate,
      'duration_minutes': s.durationMinutes,
      'mood_rating': s.moodRating,
      'notes': s.notes,
      'created_at': s.createdAt,
      'updated_at': s.updatedAt,
    };
  }
}
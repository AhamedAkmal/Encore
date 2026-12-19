import 'package:sqflite/sqflite.dart';
import '../../../../core/database/local_database.dart';
import '../models/review_model.dart';

class ReviewLocalStore {
  String _now() => DateTime.now().toUtc().toIso8601String();

  Future<ReviewModel?> getLive(String userId, String experienceId) async {
    final db = await LocalDatabase.database;
    final rows = await db.query(
      'reviews',
      where: 'user_id = ? AND experience_id = ? AND deleted_at IS NULL',
      whereArgs: [userId, experienceId],
      limit: 1,
    );
    return rows.isEmpty ? null : _fromMap(rows.first);
  }

  Future<ReviewModel?> getAny(String userId, String experienceId) async {
    final db = await LocalDatabase.database;
    final rows = await db.query(
      'reviews',
      where: 'user_id = ? AND experience_id = ?',
      whereArgs: [userId, experienceId],
      limit: 1,
    );
    return rows.isEmpty ? null : _fromMap(rows.first);
  }

  Future<List<ReviewModel>> getAll(String userId) async {
    final db = await LocalDatabase.database;
    final rows = await db.query(
      'reviews',
      where: 'user_id = ? AND deleted_at IS NULL',
      whereArgs: [userId],
    );
    return rows.map(_fromMap).toList();
  }

  Future<void> upsert(ReviewModel review, {Transaction? txn}) async {
    final db = await LocalDatabase.database;
    final executor = txn ?? db;
    await executor.insert(
      'reviews',
      _toMap(review),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> softDeleteByExperience(String userId, String experienceId, {Transaction? txn}) async {
    final db = await LocalDatabase.database;
    final executor = txn ?? db;
    await executor.update(
      'reviews',
      {'deleted_at': _now()},
      where: 'user_id = ? AND experience_id = ? AND deleted_at IS NULL',
      whereArgs: [userId, experienceId],
    );
  }

  ReviewModel _fromMap(Map<String, dynamic> map) {
    return ReviewModel(
      id: map['id'] as String,
      experienceId: map['experience_id'] as String,
      userId: map['user_id'] as String,
      rating: map['rating'] as int,
      comment: map['comment'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  Map<String, dynamic> _toMap(ReviewModel r) {
    return {
      'id': r.id,
      'experience_id': r.experienceId,
      'user_id': r.userId,
      'rating': r.rating,
      'comment': r.comment,
      'created_at': r.createdAt,
      'updated_at': r.updatedAt,
      'deleted_at': null,
    };
  }
}
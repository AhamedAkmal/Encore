import 'package:sqflite/sqflite.dart';
import '../../../../core/database/local_database.dart';
import '../models/experience_model.dart';

class ExperienceLocalStore {
  String _now() => DateTime.now().toUtc().toIso8601String();

  Future<List<ExperienceModel>> query(
    String userId, {
    String? search,
    String? status,
    String? categoryId,
    bool favouritesOnly = false,
    String sortBy = 'newest',
  }) async {
    final db = await LocalDatabase.database;

    final where = StringBuffer('e.user_id = ? AND e.deleted_at IS NULL');
    final args = <dynamic>[userId];

    if (search != null && search.trim().isNotEmpty) {
      where.write(' AND e.title LIKE ?');
      args.add('%${search.trim()}%');
    }
    if (status != null && status.isNotEmpty) {
      where.write(' AND e.status = ?');
      args.add(status);
    }
    if (categoryId != null && categoryId.isNotEmpty) {
      where.write(' AND e.category_id = ?');
      args.add(categoryId);
    }
    if (favouritesOnly) {
      where.write(' AND e.is_favourite = 1');
    }

    String order;
    switch (sortBy) {
      case 'oldest':
        order = 'e.created_at ASC';
        break;
      case 'title_asc':
        order = 'e.title COLLATE NOCASE ASC';
        break;
      case 'title_desc':
        order = 'e.title COLLATE NOCASE DESC';
        break;
      default:
        order = 'e.created_at DESC';
    }

    final rows = await db.rawQuery(
      '''
      SELECT e.*, 
             c.name AS category_name, 
             c.icon_name AS category_icon, 
             c.color_code AS category_color, 
             r.rating AS user_rating
      FROM experiences e
      LEFT JOIN categories c ON e.category_id = c.id AND c.deleted_at IS NULL
      LEFT JOIN reviews r ON r.experience_id = e.id AND r.user_id = e.user_id AND r.deleted_at IS NULL
      WHERE $where
      ORDER BY $order
      ''',
      args,
    );
    return rows.map(_fromMap).toList();
  }

  Future<ExperienceModel?> getById(String id) async {
    final db = await LocalDatabase.database;
    final rows = await db.rawQuery(
      '''
      SELECT e.*, 
             c.name AS category_name, 
             c.icon_name AS category_icon, 
             c.color_code AS category_color, 
             r.rating AS user_rating
      FROM experiences e
      LEFT JOIN categories c ON e.category_id = c.id AND c.deleted_at IS NULL
      LEFT JOIN reviews r ON r.experience_id = e.id AND r.user_id = e.user_id AND r.deleted_at IS NULL
      WHERE e.id = ? AND e.deleted_at IS NULL
      ''',
      [id],
    );
    return rows.isEmpty ? null : _fromMap(rows.first);
  }

  Future<void> upsert(ExperienceModel experience, {Transaction? txn}) async {
    final db = await LocalDatabase.database;
    final executor = txn ?? db;
    await executor.insert(
      'experiences',
      _toMap(experience),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> softDelete(String id, {Transaction? txn}) async {
    final db = await LocalDatabase.database;
    final executor = txn ?? db;
    await executor.update(
      'experiences',
      {'deleted_at': _now()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  ExperienceModel _fromMap(Map<String, dynamic> map) {
    return ExperienceModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      categoryId: map['category_id'] as String?,
      title: map['title'] as String,
      description: map['description'] as String?,
      status: ExperienceStatus.fromString(map['status'] as String),
      plannedDate: map['planned_date'] as String?,
      isFavourite: (map['is_favourite'] as int?) == 1,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
      categoryName: map['category_name'] as String?,
      categoryIcon: map['category_icon'] as String?,
      categoryColor: map['color_code'] as String?,
      userRating: (map['user_rating'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> _toMap(ExperienceModel e) {
    return {
      'id': e.id,
      'user_id': e.userId,
      'category_id': e.categoryId,
      'title': e.title,
      'description': e.description,
      'status': e.status.value,
      'planned_date': e.plannedDate,
      'is_favourite': e.isFavourite ? 1 : 0,
      'created_at': e.createdAt,
      'updated_at': e.updatedAt,
    };
  }
}
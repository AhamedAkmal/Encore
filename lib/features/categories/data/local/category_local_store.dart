import 'package:sqflite/sqflite.dart';
import '../../../../core/database/local_database.dart';
import '../models/category_model.dart';

class CategoryLocalStore {
  String _now() => DateTime.now().toUtc().toIso8601String();

  Future<List<CategoryModel>> getAll(String userId) async {
    final db = await LocalDatabase.database;
    final rows = await db.query(
      'categories',
      where: 'user_id = ? AND deleted_at IS NULL',
      whereArgs: [userId],
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(_fromMap).toList();
  }

  Future<CategoryModel?> getById(String id) async {
    final db = await LocalDatabase.database;
    final rows = await db.query(
      'categories',
      where: 'id = ? AND deleted_at IS NULL',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : _fromMap(rows.first);
  }

  Future<bool> nameExists(String userId, String name, {String? excludeId}) async {
    final db = await LocalDatabase.database;
    String where = 'user_id = ? AND LOWER(name) = LOWER(?) AND deleted_at IS NULL';
    final args = <dynamic>[userId, name.trim()];
    if (excludeId != null) {
      where += ' AND id != ?';
      args.add(excludeId);
    }
    final rows = await db.query('categories', where: where, whereArgs: args, limit: 1);
    return rows.isNotEmpty;
  }

  Future<void> upsert(CategoryModel category, {Transaction? txn}) async {
    final db = await LocalDatabase.database;
    final executor = txn ?? db;
    await executor.insert(
      'categories',
      _toMap(category),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> softDelete(String id, {Transaction? txn}) async {
    final db = await LocalDatabase.database;
    final executor = txn ?? db;
    await executor.update(
      'categories',
      {'deleted_at': _now()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  CategoryModel _fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      name: map['name'] as String,
      description: map['description'] as String?,
      iconName: map['icon_name'] as String?,
      colorCode: map['color_code'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  Map<String, dynamic> _toMap(CategoryModel c) {
    return {
      'id': c.id,
      'user_id': c.userId,
      'name': c.name,
      'description': c.description,
      'icon_name': c.iconName,
      'color_code': c.colorCode,
      'created_at': c.createdAt,
      'updated_at': c.updatedAt,
    };
  }
}